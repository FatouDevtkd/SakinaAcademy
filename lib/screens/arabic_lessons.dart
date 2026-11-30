typedef ArabicLesson = ({
  String title,
  String text,
  (String, String, String, String) question,
});

const arabicLessons = <ArabicLesson>[
  (
    title: 'L’alphabet arabe',
    text:
        'L’arabe s’écrit et se lit de droite à gauche. Son alphabet compte 28 lettres. Les points distinguent des lettres qui se ressemblent : ب (bāʾ) porte un point en dessous, ت (tāʾ) deux points au-dessus et ث (thāʾ) trois points au-dessus. Exercice : recopiez les trois lettres en vérifiant leurs points.',
    question: (
      'Dans quel sens lit-on normalement un texte arabe ?',
      'De droite à gauche',
      'De gauche à droite',
      'De bas en haut'
    ),
  ),
  (
    title: 'Les voyelles courtes',
    text:
        'La fatḥa (َ) donne le son bref « a », la kasra (ِ) le son « i » et la ḍamma (ُ) le son « u », proche du « ou » français. Ainsi, بَ se lit « ba », بِ se lit « bi » et بُ se lit « bu ». Exercice : écrivez les trois formes et prononcez-les dans un ordre différent.',
    question: ('Quel son bref indique la kasra ?', 'i', 'a', 'u'),
  ),
  (
    title: 'Lecture de mots simples',
    text:
        'Lisez une lettre vocalisée à la fois, puis réunissez les syllabes. بِ se lit « bi ». بَ + دَ devient بَدَ (« bada »), tandis que كَ + تَ + بَ donne كَتَبَ (« kataba », il a écrit). Exercice : lisez كَتَبَ lentement, puis répétez le mot sans séparer ses syllabes.',
    question: ('Comment lit-on بِ ?', 'bi', 'ba', 'bu'),
  ),
  (
    title: 'Les lettres attachées',
    text:
        'Une lettre peut changer de forme selon sa place : ب, بـ, ـبـ et ـب représentent toutes la lettre bāʾ. Repérez le point sous la lettre même quand sa forme change. Exercice : retrouvez les deux ب dans بَاب (« porte »).',
    question: ('Quelle lettre reconnaît-on dans ـبـ ?', 'ب', 'ت', 'ث'),
  ),
  (
    title: 'Les lettres qui interrompent la liaison',
    text:
        'Les lettres ا، د، ذ، ر، ز، و peuvent être liées à la lettre qui les précède, mais elles ne se lient pas à celle qui les suit. Dans زَارَ (« il a rendu visite »), observez la séparation après ز. Exercice : repérez les lettres qui interrompent la liaison dans دَار (« maison »).',
    question: ('Quelle lettre ne s’attache pas à la suivante ?', 'د', 'ب', 'م'),
  ),
  (
    title: 'Le soukoun',
    text:
        'Le soukoun (ْ) indique qu’une consonne est prononcée sans voyelle après elle. Dans أَكْتُبُ (« j’écris »), le كْ donne « k » et non « ka ». Exercice : repérez le soukoun dans بِنْت (« fille »).',
    question: (
      'Quel signe indique l’absence de voyelle après la consonne ?',
      'Le soukoun',
      'La fatḥa',
      'La ḍamma'
    ),
  ),
  (
    title: 'Les voyelles longues',
    text:
        'On prolonge le son « a » dans بَا, le son « i » dans بِي et le son « u » dans بُو. Les lettres ا، ي، و marquent ici ces sons longs. Comparez بَ et بَا. Exercice : prononcez le premier brièvement, puis allongez le second.',
    question: ('Dans بِي, quelle voyelle est prolongée ?', 'i', 'a', 'u'),
  ),
  (
    title: 'La chadda',
    text:
        'La chadda (ّ) indique qu’une consonne est redoublée. Dans أُمّ (« mère »), le son m est redoublé : « umm ». Dans دَرَّسَ (« il a enseigné »), c’est le ر qui est redoublé. Exercice : comparez دَرَسَ et دَرَّسَ à voix haute.',
    question: (
      'Dans دَرَّسَ, quelle consonne porte la chadda ?',
      'ر',
      'د',
      'س'
    ),
  ),
  (
    title: 'Le tanwin',
    text:
        'Le tanwin s’écrit avec un signe double : ٌ, ً ou ٍ. En lecture liée, il ajoute un son « n » à la voyelle finale. كِتَابٌ se lit alors « kitābun ». Exercice : comparez كِتَابٌ et كِتَابٍ en lecture liée.',
    question: (
      'Quel son le tanwin ajoute-t-il en lecture liée ?',
      'n',
      'm',
      's'
    ),
  ),
  (
    title: 'La tāʾ marbūṭa',
    text:
        'La lettre ة apparaît en fin de mot, souvent dans des noms féminins comme مَدْرَسَة (« école »). En fin de groupe, elle s’entend généralement comme une finale « a » ou « ah ». Dans un groupe comme مَدْرَسَةُ الْحَيِّ (« l’école du quartier »), on entend « t ». Exercice : repérez le signe dans مَدِينَة (« ville »).',
    question: (
      'Quel mot se termine par une tāʾ marbūṭa ?',
      'مَدْرَسَة',
      'بَاب',
      'كِتَاب'
    ),
  ),
  (
    title: 'L’article défini al-',
    text:
        'L’article ال rend un nom défini. كِتَابٌ signifie « un livre », tandis que الْكِتَابُ signifie « le livre ». L’article se joint au nom. Exercice : ajoutez ال à بَيْت (« maison »).',
    question: (
      'Quelle forme signifie « le livre » ?',
      'الْكِتَابُ',
      'كِتَابٌ',
      'بَيْتٌ'
    ),
  ),
  (
    title: 'Les lettres solaires et lunaires',
    text:
        'Dans الشَّمْس (« le soleil »), on prononce « ach-chams » : le l de l’article s’assimile au ch. Dans الْقَمَر (« la lune »), on entend le l : « al-qamar ». Exercice : prononcez les deux mots et comparez la lecture de ال.',
    question: (
      'Dans quel mot entend-on le l de l’article ?',
      'الْقَمَر',
      'الشَّمْس',
      'النَّجْم'
    ),
  ),
  (
    title: 'Saluer et répondre',
    text:
        'السَّلَامُ عَلَيْكُمْ est une formule de salutation : « Que la paix soit sur vous. » On répond وَعَلَيْكُمُ السَّلَامُ. Exercice : écrivez un échange de deux lignes, avec la salutation puis la réponse.',
    question: (
      'Quelle réponse convient à السَّلَامُ عَلَيْكُمْ ?',
      'وَعَلَيْكُمُ السَّلَامُ',
      'إِلَى اللِّقَاءِ',
      'تَصْبَحُ عَلَى خَيْرٍ'
    ),
  ),
  (
    title: 'Se présenter',
    text:
        'اِسْمِي signifie « mon nom est… » et مِنْ signifie « de ». Exemple : اِسْمِي مَرْيَم، أَنَا مِنَ السِّنِغَالِ (« Je m’appelle Maryam, je viens du Sénégal »). Exercice : écrivez ces deux phrases avec votre prénom et votre pays.',
    question: (
      'Quelle expression sert à donner son prénom ?',
      'اِسْمِي',
      'أَيْنَ',
      'مَتَى'
    ),
  ),
  (
    title: 'Les pronoms personnels',
    text:
        'أَنَا signifie « je », نَحْنُ « nous », هُوَ « il » et هِيَ « elle ». أَنْتَ s’adresse à un homme et أَنْتِ à une femme. Exercice : choisissez le pronom qui convient pour parler de vous-même, puis pour parler d’une femme.',
    question: ('Quel pronom signifie « elle » ?', 'هِيَ', 'هُوَ', 'نَحْنُ'),
  ),
  (
    title: 'Le masculin et le féminin',
    text:
        'On rencontre souvent une paire comme طَالِب (« étudiant ») et طَالِبَة (« étudiante »). La terminaison ة marque le féminin dans cet exemple. Certains noms féminins, comme شَمْس (« soleil »), n’ont pas cette terminaison. Exercice : comparez مُعَلِّم (« enseignant ») et مُعَلِّمَة (« enseignante »).',
    question: (
      'Quel mot signifie « étudiante » ?',
      'طَالِبَة',
      'طَالِب',
      'مُعَلِّم'
    ),
  ),
  (
    title: 'Désigner une personne ou un objet',
    text:
        'هَذَا signifie « ce/cet » devant un nom masculin proche. هَذِهِ signifie « cette » devant un nom féminin proche. Lisez هَذَا كِتَابٌ (« C’est un livre ») et هَذِهِ حَقِيبَةٌ (« C’est un sac »). Exercice : choisissez la forme correcte devant مَدْرَسَة.',
    question: (
      'Quel démonstratif emploie-t-on devant مَدْرَسَة ?',
      'هَذِهِ',
      'هَذَا',
      'هُوَ'
    ),
  ),
  (
    title: 'Décrire avec un adjectif',
    text:
        'Dans بَيْتٌ كَبِيرٌ (« une grande maison »), l’adjectif suit le nom. Dans مَدْرَسَةٌ كَبِيرَةٌ (« une grande école »), il est au féminin comme le nom. Exercice : décrivez avec كَبِير ou كَبِيرَة un بَيْت puis une مَدْرَسَة.',
    question: (
      'Quelle expression signifie « une grande école » ?',
      'مَدْرَسَةٌ كَبِيرَةٌ',
      'مَدْرَسَةٌ كَبِيرٌ',
      'بَيْتٌ كَبِيرٌ'
    ),
  ),
  (
    title: 'La phrase nominale',
    text:
        'Une phrase nominale simple peut exprimer un état sans verbe « être » au présent. الْبَيْتُ كَبِيرٌ signifie « La maison est grande ». Le premier mot indique le sujet et le second donne une information sur lui. Exercice : composez une phrase avec الْمَدْرَسَةُ et كَبِيرَةٌ.',
    question: (
      'Que signifie الْبَيْتُ كَبِيرٌ ?',
      'La maison est grande.',
      'La maison est petite.',
      'Le livre est grand.'
    ),
  ),
  (
    title: 'Les prépositions de lieu',
    text:
        'فِي signifie « dans », عَلَى « sur » et تَحْتَ « sous ». Dans الْكِتَابُ عَلَى الطَّاوِلَةِ, le livre est sur la table. Exercice : remplacez عَلَى par تَحْتَ et traduisez la nouvelle phrase.',
    question: (
      'Quelle préposition signifie « sur » ?',
      'عَلَى',
      'فِي',
      'تَحْتَ'
    ),
  ),
  (
    title: 'Les nombres de un à dix',
    text:
        'Voici les nombres isolés de un à dix : وَاحِد، اِثْنَان، ثَلَاثَة، أَرْبَعَة، خَمْسَة، سِتَّة، سَبْعَة، ثَمَانِيَة، تِسْعَة، عَشَرَة. Exercice : lisez-les dans l’ordre, puis écrivez les mots pour trois et cinq.',
    question: (
      'Quel mot signifie « cinq » ?',
      'خَمْسَة',
      'ثَلَاثَة',
      'عَشَرَة'
    ),
  ),
  (
    title: 'La famille',
    text:
        'أَب signifie « père », أُمّ « mère », أَخ « frère » et أُخْت « sœur ». Le suffixe ـي peut indiquer « mon » ou « ma », comme dans أُخْتِي (« ma sœur »). Exercice : écrivez أَخِي et donnez son sens.',
    question: ('Que signifie أُخْتِي ?', 'Ma sœur', 'Mon frère', 'Ma mère'),
  ),
  (
    title: 'Les objets de la classe',
    text:
        'Apprenez كِتَاب (« livre »), قَلَم (« stylo »), دَفْتَر (« cahier ») et حَقِيبَة (« sac »). Lisez هَذَا قَلَمٌ (« C’est un stylo »). Exercice : montrez deux objets de la classe et nommez-les en arabe.',
    question: ('Quel mot signifie « stylo » ?', 'قَلَم', 'دَفْتَر', 'حَقِيبَة'),
  ),
  (
    title: 'Les mots interrogatifs',
    text:
        'مَنْ signifie « qui », أَيْنَ « où » et مَتَى « quand ». أَيْنَ الْكِتَابُ ؟ signifie « Où est le livre ? ». Exercice : posez une question pour demander où se trouve le stylo, puis répondez en utilisant une préposition.',
    question: (
      'Quel mot permet de demander « où » ?',
      'أَيْنَ',
      'مَنْ',
      'مَتَى'
    ),
  ),
  (
    title: 'Les verbes au présent',
    text:
        'Avec أَنَا (« je »), on dit أَكْتُبُ (« j’écris ») et أَقْرَأُ (« je lis »). Avec هُوَ (« il »), on dit يَكْتُبُ et يَقْرَأُ. Exercice : transformez أَنَا أَقْرَأُ en une phrase dont le sujet est هُوَ.',
    question: (
      'Quelle forme signifie « je lis » ?',
      'أَقْرَأُ',
      'يَقْرَأُ',
      'أَكْتُبُ'
    ),
  ),
  (
    title: 'Les verbes au passé',
    text:
        'كَتَبَ signifie « il a écrit » et كَتَبْتُ « j’ai écrit ». قَرَأَ signifie « il a lu » et قَرَأْتُ « j’ai lu ». Exercice : repérez la terminaison qui distingue « j’ai écrit » de « il a écrit ».',
    question: (
      'Quelle forme signifie « j’ai écrit » ?',
      'كَتَبْتُ',
      'كَتَبَ',
      'أَكْتُبُ'
    ),
  ),
  (
    title: 'Dire « je ne… pas » au présent',
    text:
        'Pour nier un verbe au présent dans les exemples de cette leçon, placez لَا devant le verbe. أَفْهَمُ signifie « je comprends » et لَا أَفْهَمُ « je ne comprends pas ». Exercice : mettez أَكْتُبُ à la forme négative.',
    question: (
      'Quelle phrase signifie « Je ne comprends pas » ?',
      'لَا أَفْهَمُ',
      'أَفْهَمُ',
      'لَا أَكْتُبُ'
    ),
  ),
  (
    title: 'Demander poliment de l’aide',
    text:
        'مِنْ فَضْلِكَ signifie « s’il te plaît » à un homme et مِنْ فَضْلِكِ à une femme. قُلْ ذَلِكَ مَرَّةً أُخْرَى signifie « Dis cela une autre fois » lorsqu’on parle à un homme. شُكْرًا signifie « merci ». Exercice : écrivez une demande de répétition et ajoutez un remerciement.',
    question: ('Comment dit-on « merci » ?', 'شُكْرًا', 'أَيْنَ', 'لَا'),
  ),
  (
    title: 'Lire un dialogue court',
    text:
        '— السَّلَامُ عَلَيْكُمْ. أَيْنَ الْكِتَابُ ؟ (« Bonjour. Où est le livre ? »)\n— وَعَلَيْكُمُ السَّلَامُ. الْكِتَابُ عَلَى الطَّاوِلَةِ. (« Bonjour. Le livre est sur la table. »)\nExercice : jouez les deux rôles, puis remplacez le livre par un stylo.',
    question: (
      'Où se trouve le livre dans le dialogue ?',
      'Sur la table',
      'Sous la table',
      'Dans le sac'
    ),
  ),
  (
    title: 'Présenter une scène en arabe',
    text:
        'Lisez هَذَا بَيْتٌ كَبِيرٌ. فِي الْبَيْتِ طَاوِلَةٌ. عَلَى الطَّاوِلَةِ كِتَابٌ. (« C’est une grande maison. Dans la maison, il y a une table. Sur la table, il y a un livre. ») Exercice : décrivez votre propre scène en trois phrases, puis relisez vos phrases à voix haute.',
    question: (
      'Quel objet se trouve sur la table dans la scène ?',
      'Un livre',
      'Un sac',
      'Un stylo'
    ),
  ),
];
