typedef EpisodeQuestion = (String, String, String, String);

const _questions = <String, List<EpisodeQuestion>>{
  'al_akhdari': [
    (
      'Quel sujet occupe une place centrale dans le manuel d’Al Akhdari ?',
      'La purification et la prière',
      'La généalogie',
      'Les règles de succession'
    ),
    (
      'À quoi servent les ablutions avant la prière ?',
      'À retrouver la pureté rituelle requise',
      'À remplacer la prière',
      'À déterminer la direction de la prière'
    ),
    (
      'Quelle distinction faut-il faire en matière de purification ?',
      'Entre souillure matérielle et état d’impureté rituelle',
      'Entre récitation à voix haute et à voix basse',
      'Entre prière individuelle et collective'
    ),
    (
      'Dans quelle direction s’oriente-t-on pour prier, lorsqu’on le peut ?',
      'Vers la qibla',
      'Vers le nord',
      'Vers le soleil levant'
    ),
    (
      'Quel geste est un pilier de la prière ?',
      'La prosternation',
      'L’appel à la prière',
      'Le déplacement vers la mosquée'
    ),
    (
      'Quelle différence y a-t-il entre une sunna de la prière et un pilier ?',
      'Leur statut et les conséquences de leur omission diffèrent',
      'La sunna est toujours récitée à voix haute',
      'Le pilier ne concerne que la prière en groupe'
    ),
    (
      'Quel événement interrompt la validité de la prière ?',
      'La perte des ablutions',
      'Une récitation à voix basse',
      'La prosternation'
    ),
    (
      'Quelles prières peuvent être raccourcies en voyage lorsque les conditions sont réunies ?',
      'Les prières obligatoires de quatre unités',
      'Seulement la prière du coucher du soleil',
      'Toutes les prières obligatoires'
    ),
    (
      'Quelle partie du corps essuie-t-on lors des ablutions ?',
      'La tête',
      'Les avant-bras',
      'Le visage'
    ),
    (
      'Dans quelle situation le tayammum peut-il remplacer l’usage de l’eau ?',
      'Lorsque l’eau est indisponible ou que son usage est nuisible',
      'À chaque prière, par préférence',
      'Uniquement pendant le Ramadan'
    ),
    (
      'Que concerne le ghusl ?',
      'La purification rituelle de l’ensemble du corps',
      'Le lavage des mains uniquement',
      'L’essuyage des pieds uniquement'
    ),
    (
      'Quel phénomène marque le début du temps du maghrib ?',
      'Le coucher du soleil',
      'Le lever du soleil',
      'Le milieu de la journée'
    ),
    (
      'Que vérifie-t-on avant de commencer la prière ?',
      'La purification, l’heure et la direction',
      'Le nombre de personnes présentes uniquement',
      'La durée prévue de la récitation uniquement'
    ),
  ],
  'theologie_aqida': [
    (
      'Que désigne l’Aqida ?',
      'Les croyances fondamentales',
      'Les règles de grammaire',
      'Les récits de voyage'
    ),
    (
      'Que signifie le shirk dans le contexte de l’adoration ?',
      'Donner un associé à Allah',
      'Reconnaître l’unicité d’Allah',
      'Apprendre les six fondements de la foi'
    ),
    (
      'Quel exemple illustre la sincérité dans l’adoration ?',
      'Donner en aumône pour Allah, même si personne ne le voit',
      'Donner en aumône pour être admiré',
      'Faire dépendre sa prière de l’approbation des autres'
    ),
  ],
  'histoires_prophetes': [
    (
      'Quel prophète est présenté comme le premier être humain ?',
      'Adam',
      'Noé',
      'Abraham'
    ),
    (
      'Comment Noé et ceux qui l’accompagnaient ont-ils traversé le Déluge ?',
      'À bord d’une arche',
      'En empruntant un pont',
      'En traversant un désert'
    ),
    (
      'Qu’est-ce qu’Abraham appelait son peuple à délaisser ?',
      'L’adoration des idoles',
      'La générosité',
      'L’hospitalité'
    ),
  ],
  'sirah_nabawiyyah': [
    (
      'Dans quelle ville le Prophète Muhammad est-il né ?',
      'La Mecque',
      'Médine',
      'Jérusalem'
    ),
    (
      'Quel ange a transmis la révélation au Prophète Muhammad ?',
      'Jibril',
      'Mikail',
      'Israfil'
    ),
    (
      'Vers quelle ville le Prophète Muhammad a-t-il émigré lors de l’Hégire ?',
      'Médine',
      'Taïf',
      'Jérusalem'
    ),
    (
      'Où le Prophète fit-il halte avant d’entrer à Médine ?',
      'Qoubâ',
      'Badr',
      'Taïf'
    ),
    (
      'Comment appelle-t-on la mosquée du Prophète à Médine ?',
      'Masjid an-Nabawi',
      'Masjid al-Haram',
      'Masjid al-Aqsa'
    ),
    (
      'Comment appelait-on les musulmans de Médine qui accueillirent les émigrés ?',
      'Les Ansâr',
      'Les Quraysh',
      'Les Mouhâjiroun'
    ),
    (
      'Quelle sourate cite Badr au verset 123 ?',
      'Âl ‘Imrân',
      'Maryam',
      'Al-Fatiha'
    ),
    (
      'Quel événement précède Ouhoud ?',
      'Badr',
      'Le traité d’Al-Houdaybiya',
      'Le pèlerinage d’adieu'
    ),
    (
      'Quel est l’autre nom de l’épisode du Fossé ?',
      'Les Coalisés',
      'L’Hégire',
      'Le pèlerinage d’adieu'
    ),
    (
      'Avec qui la trêve d’Al-Houdaybiya fut-elle conclue ?',
      'Les Quraysh',
      'Les Ansâr',
      'Les habitants de Qoubâ'
    ),
    (
      'De quel lieu les idoles furent-elles retirées lors du retour à La Mecque ?',
      'La Kaaba',
      'La grotte de Hirâ',
      'La mosquée de Qoubâ'
    ),
    (
      'Quel lieu est associé au rassemblement du pèlerinage d’adieu ?',
      '‘Arafat',
      'Ouhoud',
      'Badr'
    ),
    (
      'Dans quelle ville le Prophète est-il mort ?',
      'Médine',
      'La Mecque',
      'Taïf'
    ),
  ],
  'tafsir': [
    (
      'Quel est le rôle du tafsir ?',
      'Expliquer le sens du Coran',
      'Enseigner la calligraphie',
      'Classer les prières par durée'
    ),
    (
      'Quel est le nom de la sourate qui ouvre le Coran ?',
      'Al-Fatiha',
      'Al-Ikhlas',
      'An-Nas'
    ),
    (
      'Que signifie le titre Al-Baqara ?',
      'La vache',
      'L’abeille',
      'La lumière'
    ),
  ],
  'fiqh_maliki': [
    (
      'Quelle pratique est particulièrement associée à l’école malikite ?',
      'La pratique des gens de Médine',
      'La mesure des vers poétiques',
      'La classification des styles calligraphiques'
    ),
    (
      'Quel terme désigne la purification en jurisprudence ?',
      'Tahara',
      'Zakat',
      'Siyam'
    ),
    (
      'Combien d’unités compte la prière obligatoire du fajr ?',
      'Deux',
      'Trois',
      'Quatre'
    ),
  ],
  'ulum_hadith': [
    (
      'Que peut rapporter un hadith ?',
      'Une parole ou un acte du Prophète',
      'Uniquement la date d’un événement',
      'Uniquement une règle de grammaire'
    ),
    (
      'Que signifie sahih lorsqu’on qualifie un hadith ?',
      'Authentique',
      'Faible',
      'Inventé'
    ),
    (
      'Que désigne l’isnad ?',
      'La chaîne des transmetteurs',
      'Le texte rapporté',
      'Le titre d’un recueil'
    ),
  ],
  'langue_arabe': [
    (
      'Dans quel sens lit-on normalement un texte arabe ?',
      'De droite à gauche',
      'De gauche à droite',
      'De bas en haut'
    ),
    ('Quel son bref indique la kasra ?', 'i', 'a', 'u'),
    ('Comment lit-on بِ ?', 'bi', 'ba', 'bu'),
  ],
};

List<Map<String, dynamic>> episodeQuestions(String courseId, int index) {
  final (prompt, correct, firstDistractor, secondDistractor) =
      _questions[courseId]![index];
  final correctOption = index % 3;
  final options = [firstDistractor, secondDistractor]
    ..insert(correctOption, correct);
  return [
    {'prompt': prompt, 'options': options, 'correctOption': correctOption},
  ];
}
