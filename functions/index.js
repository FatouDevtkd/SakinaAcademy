const {initializeApp} = require('firebase-admin/app');
const {getAuth} = require('firebase-admin/auth');
const {getFirestore, FieldValue} = require('firebase-admin/firestore');
const {onSchedule} = require('firebase-functions/v2/scheduler');
const {onDocumentCreated} = require('firebase-functions/v2/firestore');
const {getStorage} = require('firebase-admin/storage');
const {logger} = require('firebase-functions');

initializeApp();
const timezone = 'Europe/Paris';
const forumRooms = [
  'general', 'theologie_aqida', 'histoires_prophetes', 'sirah_nabawiyyah',
  'tafsir', 'fiqh_maliki', 'ulum_hadith', 'langue_arabe', 'al_akhdari',
];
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
      await db.runTransaction(async (transaction) => {
        const deletionChecks = await Promise.all(rows.map(({userId}) =>
          transaction.get(db.collection('accountDeletions').doc(userId)),
        ));
        rows.forEach(({userId, ...row}, index) => {
          if (!deletionChecks[index].exists) {
            transaction.set(report.collection('students').doc(userId), row);
          }
        });
      });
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
  const cutoff = new Date(now.getTime() - 24 * 60 * 60 * 1000);
  await removeMatching(
    getFirestore().collection('accountDeletions').where('completedAt', '<', cutoff),
    (doc) => doc.ref.delete(),
  );
});

async function removeMatching(query, remove) {
  for (;;) {
    const snapshot = await query.limit(50).get();
    if (snapshot.empty) return;
    await Promise.all(snapshot.docs.map(remove));
  }
}

exports.deleteSakinaAccount = onDocumentCreated({
  document: 'accountDeletions/{uid}',
  region: 'europe-west1',
  retry: true,
  timeoutSeconds: 240,
}, async (event) => {
  const {uid} = event.params;
  const marker = event.data.ref;
  const state = await marker.get();
  if (!state.exists || state.get('completedAt')) return;
  const auth = getAuth();
  const db = getFirestore();
  const user = await auth.getUser(uid).catch((error) => {
    if (error.code !== 'auth/user-not-found') throw error;
    return null;
  });
  if (user && !user.disabled) await auth.updateUser(uid, {disabled: true});

  const bucket = getStorage().bucket('sakinaacademy-72d85.firebasestorage.app');
  await bucket.deleteFiles({prefix: `teacherSubmissions/${uid}/`}).catch((error) => {
    // Projects without Firebase Storage have no uploaded attachments to remove.
    if (Number(error.code) !== 404) throw error;
  });
  await Promise.all([
    db.recursiveDelete(db.collection('studentProgress').doc(uid)),
    removeMatching(db.collection('forumBlocks').where('owner', '==', uid),
      (doc) => doc.ref.delete()),
    removeMatching(db.collection('forumBlocks').where('author', '==', uid),
      (doc) => doc.ref.delete()),
    removeMatching(db.collection('teacherSubmissions').where('studentId', '==', uid),
      (doc) => doc.ref.delete()),
    ...forumRooms.map((room) => removeMatching(
      db.collection('forum').doc(room).collection('messages').where('authorId', '==', uid),
      async (doc) => {
        const batch = db.batch();
        const chunks = await doc.ref.collection('voice').listDocuments();
        for (const chunk of chunks) batch.delete(chunk);
        batch.delete(doc.ref);
        await batch.commit();
      },
    )),
    removeMatching(db.collection('forumReports').where('reporterId', '==', uid),
      (doc) => doc.ref.delete()),
    removeMatching(db.collection('forumReports').where('authorId', '==', uid),
      (doc) => doc.ref.delete()),
    ...((await db.collection('weeklyProgressReports').listDocuments()).map(
      (report) => report.collection('students').doc(uid).delete(),
    )),
  ]);
  if (user?.email) await db.collection('teacherAccess').doc(user.email.toLowerCase()).delete();
  for (const course of await db.collection('courses').listDocuments()) {
    if ((await course.get()).get('createdBy') === uid) {
      await course.update({createdBy: 'deleted-account'});
    }
    await removeMatching(course.collection('quizzes').where('createdBy', '==', uid),
      (doc) => doc.ref.update({createdBy: 'deleted-account'}));
  }
  await auth.deleteUser(uid).catch((error) => {
    if (error.code !== 'auth/user-not-found') throw error;
  });
  await marker.update({completedAt: FieldValue.serverTimestamp()});
});
