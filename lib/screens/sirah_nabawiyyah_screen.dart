import 'package:flutter/material.dart';

import 'episode_course_screen.dart';
import 'teacher_introduction_card.dart';

class SirahNabawiyyahScreen extends StatelessWidget {
  const SirahNabawiyyahScreen({super.key});

  static const episodes = [
    {
      'title': 'Épisode 1 : La naissance du Prophète',
      'type': 'text',
      'id': 'https://example.com/naissance.mp4',
      'text':
          'Muhammad ﷺ est né à La Mecque, au sein de la tribu des Quraysh. Il est issu du clan des Banû Hâshim. Son père, Abdallah, est mort avant sa naissance. Sa mère s’appelait Amina. Ces repères situent sa naissance dans la société mecquoise, bien avant le début de sa mission prophétique.',
    },
    {
      'title': 'Épisode 2 : La révélation',
      'type': 'text',
      'id': 'https://example.com/revelation.mp3',
      'text':
          'Le Prophète ﷺ se retirait dans la grotte de Hirâ, près de La Mecque. C’est là que l’ange Jibril lui transmit les premiers versets de la sourate Al-‘Alaq. De retour chez lui, il trouva du réconfort auprès de son épouse Khadija. Cet événement marque le début de sa mission prophétique.',
    },
    {
      'title': 'Épisode 3 : L’Hégire',
      'type': 'text',
      'id': 'https://example.com/hegire.mp4',
      'text':
          'L’Hégire désigne l’émigration du Prophète ﷺ et des musulmans de La Mecque vers Médine, alors appelée Yathrib. Abû Bakr l’accompagna pendant le voyage. L’Hégire marque le passage de la période mecquoise à la période médinoise. L’année de cette émigration sert de repère de départ au calendrier musulman.',
    },
    {
      'title': 'Épisode 4 : L’arrivée à Qoubâ',
      'type': 'text',
      'id': 'quba',
      'text':
          'Au terme de l’Hégire, le Prophète ﷺ fit halte à Qoubâ, près de Médine, avant de rejoindre la ville. Une mosquée y fut établie. Qoubâ constitue ainsi une étape distincte entre le voyage depuis La Mecque et l’installation de la communauté à Médine.',
    },
    {
      'title': 'Épisode 5 : La mosquée du Prophète',
      'type': 'text',
      'id': 'mosquee-medine',
      'text':
          'Après son arrivée à Médine, le Prophète ﷺ établit une mosquée qui devint un lieu de prière, de rencontre et d’enseignement. Les fidèles s’y retrouvaient pour apprendre et échanger. Cette mosquée est connue sous le nom de Masjid an-Nabawi, la mosquée du Prophète.',
    },
    {
      'title': 'Épisode 6 : La fraternité à Médine',
      'type': 'text',
      'id': 'fraternite-medine',
      'text':
          'Les musulmans qui avaient émigré de La Mecque étaient appelés les Mouhâjiroun. Les musulmans de Médine qui les accueillirent étaient appelés les Ansâr, les soutiens. Le Prophète ﷺ établit des liens de fraternité entre les deux groupes pour faciliter l’accueil et l’entraide.',
    },
    {
      'title': 'Épisode 7 : Badr',
      'type': 'text',
      'id': 'badr',
      'text':
          'L’affrontement de Badr eut lieu durant la période médinoise. Il opposa les musulmans de Médine à des forces de Quraysh venues de La Mecque. Le Coran cite Badr dans la sourate Âl ‘Imrân, au verset 123. Cet épisode aide à replacer les premiers conflits de la communauté dans la période qui suit l’Hégire.',
    },
    {
      'title': 'Épisode 8 : Ouhoud',
      'type': 'text',
      'id': 'ouhoud',
      'text':
          'L’affrontement d’Ouhoud se déroula après Badr, près de Médine. Ce fut une épreuve pour la communauté et le Prophète ﷺ y fut blessé. Le mont Ouhoud donne son nom à cet épisode. Pour situer les événements, retenez que Badr précède Ouhoud.',
    },
    {
      'title': 'Épisode 9 : Le siège de Médine',
      'type': 'text',
      'id': 'siege-medine',
      'text':
          'Des groupes coalisés assiégèrent Médine durant la période médinoise. Cet événement est connu comme l’épisode du Fossé ou des Coalisés. La sourate Al-Ahzâb évoque l’épreuve traversée par les croyants lors de ce siège. Al-Ahzâb signifie « les coalisés ».',
    },
    {
      'title': 'Épisode 10 : Le traité d’Al-Houdaybiya',
      'type': 'text',
      'id': 'houdaybiya',
      'text':
          'Le Prophète ﷺ et ses compagnons se rendirent vers La Mecque pour accomplir la ‘omra. Arrêtés à Al-Houdaybiya, ils conclurent une trêve avec les Quraysh. Ils retournèrent à Médine cette année-là, puis accomplirent la ‘omra l’année suivante. Le traité constitue une étape entre les conflits précédents et le retour à La Mecque.',
    },
    {
      'title': 'Épisode 11 : Le retour à La Mecque',
      'type': 'text',
      'id': 'retour-mecque',
      'text':
          'Après la rupture de la trêve, le Prophète ﷺ revint à La Mecque. La ville passa sous l’autorité de la communauté musulmane et les idoles furent retirées de la Kaaba. Cet épisode est appelé la conquête ou l’ouverture de La Mecque et se distingue du pèlerinage d’adieu, qui eut lieu plus tard.',
    },
    {
      'title': 'Épisode 12 : Le pèlerinage d’adieu',
      'type': 'text',
      'id': 'pelerinage-adieu',
      'text':
          'Le Prophète ﷺ accomplit son dernier grand pèlerinage à La Mecque. Le rassemblement à ‘Arafat en est une étape marquante. Les paroles rapportées à propos de ce pèlerinage rappellent notamment le respect de la vie et des biens d’autrui. Cet événement est connu sous le nom de pèlerinage d’adieu.',
    },
    {
      'title': 'Épisode 13 : Les derniers jours à Médine',
      'type': 'text',
      'id': 'derniers-jours',
      'text':
          'Après le pèlerinage d’adieu, le Prophète ﷺ retourna à Médine. Il y tomba malade puis y mourut. Il fut enterré dans la chambre de son épouse Aïcha. Son décès clôt la période médinoise de sa biographie. Les enseignements qu’il a transmis continuent d’être étudiés à travers le Coran et la Sunna.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return EpisodeCourseScreen(
      title: 'Biographie du Prophète ﷺ (Sîrah Nabawiyyah)',
      courseId: 'sirah_nabawiyyah',
      episodes: episodes,
      introduction: const TeacherIntroductionCard(),
    );
  }
}
