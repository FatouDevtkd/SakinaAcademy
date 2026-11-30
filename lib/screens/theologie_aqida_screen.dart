import 'package:flutter/material.dart';

import 'episode_course_screen.dart';
import 'teacher_introduction_card.dart';

class TheologieAqidaScreen extends StatelessWidget {
  const TheologieAqidaScreen({super.key});

  static const episodes = [
    {
      'title': 'Épisode 1 : Introduction à l’Aqida',
      'type': 'audio',
      'id': 'aqida-1',
      'url': 'assets/audios_clean/aqida-episode-01.m4a',
      'text': '''
L’Aqida (العقيدة) désigne les croyances fondamentales de l’islam. Ce cours présente les bases de la foi et le sens de l’unicité d’Allah.

Dans le hadith de Jibril, le Prophète répond séparément à des questions sur l’islam, l’iman et l’ihsan. L’iman désigne ici la foi et les croyances qui la composent. Les pratiques comme la prière et le jeûne relèvent de l’islam dans cette même explication. L’ihsan concerne la manière d’adorer Allah avec présence et sincérité.

Pour retenir la distinction, posez-vous deux questions. En quoi crois-je ? Comment cette foi se traduit-elle dans mes actes ? Les épisodes suivants approfondissent la première question et donnent un exemple de lien avec la seconde.

Le hadith de Jibril présente six fondements de la foi. Ils permettent de structurer ce que l’on étudie en Aqida.

1. Allah. Croire en Lui et reconnaître Son unicité.
2. Les anges. Croire à leur existence et aux missions qui leur sont confiées.
3. Les Livres révélés. Croire qu’Allah a transmis une révélation à Ses messagers.
4. Les messagers. Croire qu’Allah les a envoyés pour transmettre Son message.
5. Le Jour dernier. Croire à la résurrection et au jugement.
6. Le décret divin (qadar). Croire au décret d’Allah, dans ce qui nous apparaît favorable comme dans l’épreuve.

Pour réviser, récitez les six fondements sans regarder la liste. Expliquez ensuite en une phrase ce que signifie la foi au Jour dernier.

Référence — Hadith de Jibril, Sahih Muslim, 8a.
''',
    },
    {
      'title': 'Épisode 2 : Tawhid et Shirk (partie 1)',
      'type': 'audio',
      'id': 'aqida-2',
      'url': 'assets/audios_clean/aqida-episode-02.m4a',
      'text': '''
Le tawhid désigne l’affirmation de l’unicité d’Allah. Dans l’adoration, cela signifie que le croyant voue sa prière et ses actes de dévotion à Allah seul.

Le shirk désigne le fait de donner un associé à Allah. Dans le Coran, Luqman met en garde son fils contre le fait d’associer quoi que ce soit à Allah dans l’adoration.

Pour réviser, définissez les deux termes avec vos propres mots et expliquez en quoi ils s’opposent.

Références — Coran, Al-Ikhlas (112) et Luqman (31:13).
''',
    },
    {
      'title': 'Épisode 3 : Tawhid et Shirk (partie 2)',
      'type': 'audio',
      'id': 'aqida-3',
      'url': 'assets/audios_clean/aqida-episode-03.m4a',
      'text': '''
Le tawhid (التوحيد) consiste à affirmer l’unicité d’Allah. La sourate Al-Ikhlas (112) exprime cette croyance en quatre versets. Elle affirme l’unicité d’Allah et rappelle que rien ne Lui est comparable.

Dans la pratique, le croyant réserve son adoration à Allah. Lorsqu’il prie ou invoque Allah, il s’adresse à Lui. La sincérité concerne l’intention qui accompagne son acte. Par exemple, lorsqu’une personne donne en aumône, elle peut examiner son intention et chercher à faire le bien pour Allah, même si personne ne voit son geste.

Pour réviser, expliquez le mot tawhid avec vos propres mots. Donnez ensuite un exemple qui montre comment cette croyance peut orienter l’intention dans un acte quotidien.

Référence — Coran, sourate Al-Ikhlas (112), versets 1 à 4.
''',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return EpisodeCourseScreen(
      title: 'Théologie (Aqida)',
      courseId: 'theologie_aqida',
      summaryAudio: 'assets/audios_clean/aqida-synthese.m4a',
      summaryTitle: 'Synthèse d’Aqida',
      episodes: episodes,
      introduction: const TeacherIntroductionCard(
        name: 'Ustaz Tafsîr Khayar Diop',
        portrait: 'assets/images/aqida-khayar-diop.jpg',
        recording: 'assets/audios_clean/aqida-presentation-khayar-diop.m4a',
      ),
    );
  }
}
