const {initializeApp} = require('firebase-admin/app');
const {getAuth} = require('firebase-admin/auth');
const {getFirestore, FieldValue} = require('firebase-admin/firestore');
const {onSchedule} = require('firebase-functions/v2/scheduler');
const {logger} = require('firebase-functions');

initializeApp();
const timezone = 'Europe/Paris';
const formatter = new Intl.DateTimeFormat('fr-CA', {
  timeZone: timezone, year: 'numeric', month: '2-digit', day: '2-digit',
});

function parisDate(date) {
  const values = Object.fromEntries(
    formatter.formatToParts(date).map(({type, value}) => [type, value]),
  );
  return `${values.year}-${values.month}-${values.day}`;
}

function reportingWeek(scheduledAt) {
  const monday = new Date(`${parisDate(scheduledAt)}T00:00:00Z`);
  monday.setUTCDate(monday.getUTCDate() - (monday.getUTCDay() + 6) % 7);
  const end = monday.toISOString().slice(0, 10);
  monday.setUTCDate(monday.getUTCDate() - 7);
  return {start: monday.toISOString().slice(0, 10), end};
}

function summarizeValidations(validations, {start, end}) {
  const totals = {readings: 0, quizzes: 0, weeklyReadings: 0, weeklyQuizzes: 0};
  const seen = new Set();
  for (const {courseId, episodeId, kind, recordedAt} of validations) {
    if (kind !== 'reading' && kind !== 'quiz') continue;
    const date = recordedAt ? parisDate(recordedAt.toDate()) : '';
    if (date && date >= end) continue;
    const key = JSON.stringify([courseId, episodeId, kind]);
    if (seen.has(key)) continue;
    seen.add(key);
    const reading = kind === 'reading';
    totals[reading ? 'readings' : 'quizzes']++;
    if (date >= start) totals[reading ? 'weeklyReadings' : 'weeklyQuizzes']++;
  }
  return totals;
}

async function generateReport(scheduledAt) {
  const week = reportingWeek(scheduledAt);
  const db = getFirestore();
  const report = db.collection('weeklyProgressReports').doc(week.start);
  if ((await report.get()).data()?.completed) return;
  let totalStudents = 0;
  let nextPage;
  do {
    const result = await getAuth().listUsers(500, nextPage);
    nextPage = result.pageToken;
    const users = result.users.filter(
      (user) => user.email || user.phoneNumber || user.providerData.length,
    );
    for (let offset = 0; offset < users.length; offset += 20) {
      const rows = await Promise.all(users.slice(offset, offset + 20).map(async (user) => {
        const progress = await db.collection('studentProgress').doc(user.uid)
          .collection('validations').get();
        const totals = summarizeValidations(
          progress.docs.map((document) => document.data()), week,
        );
        return {
          userId: user.uid,
          displayName: user.displayName || '',
          identifier: user.email || user.phoneNumber || user.uid,
          ...totals,
        };
      }));
      const batch = db.batch();
      for (const {userId, ...row} of rows) {
        batch.set(report.collection('students').doc(userId), row);
      }
      await batch.commit();
    }
    totalStudents += users.length;
  } while (nextPage);
  await report.set({
    start: week.start,
    end: week.end,
    generatedAt: FieldValue.serverTimestamp(),
    totalStudents,
    completed: true,
  });
  logger.info('Weekly progress report generated', {start: week.start, totalStudents});
}

exports.weeklyStudentProgress = onSchedule({
  schedule: '0 8 * * 1',
  timeZone: timezone,
  region: 'europe-west1',
  timeoutSeconds: 240,
  maxInstances: 1,
  retryCount: 2,
}, async (event) => {
  // A manual Scheduler run can carry the next scheduled date in its headers.
  const scheduledAt = new Date(event.scheduleTime);
  const now = new Date();
  await generateReport(scheduledAt <= now ? scheduledAt : now);
});
