// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sakina_ac/admin_access.dart';
import 'package:sakina_ac/screens/admin_screen.dart' show AdminDashboard;
import 'package:sakina_ac/screens/course_admin_screen.dart';
import 'package:sakina_ac/screens/classroom_card.dart';
import 'forum_screen.dart';
import 'account_screen.dart';
import 'student_progress_screen.dart';

// Présentation
import 'package:sakina_ac/screens/sakina_presentation_screen.dart';

// Écrans de matières
import 'package:sakina_ac/screens/theologie_aqida_screen.dart';
import 'package:sakina_ac/screens/histoires_prophetes_screen.dart';
import 'package:sakina_ac/screens/sirah_nabawiyyah_screen.dart';
import 'package:sakina_ac/screens/tafsir_screen.dart';
import 'package:sakina_ac/screens/quran_listening_screen.dart';
import 'package:sakina_ac/screens/fiqh_maliki_screen.dart';
import 'package:sakina_ac/screens/ulum_hadith_screen.dart';
import 'package:sakina_ac/screens/langue_arabe_screen.dart';

/// ------------------------------------------------------------
///                       PALETTE SAKINA
/// ------------------------------------------------------------
const sakinaGreen = Color(0xFF112623); // Vert principal (depuis ton image)
const sakinaGreenLight = Color(0xFF1E3A36); // Nuance plus claire (dégradé)
const sakinaMint = Color(0xFFE6F4F1); // Fond clair
const sakinaOutline = Color(0xFFB7CFCB); // Bordures subtiles

/// Logo réutilisable
class SakinaLogo extends StatelessWidget {
  final double size;
  const SakinaLogo({super.key, this.size = 72});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.jpg',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) =>
          Icon(Icons.school, size: size, color: Colors.grey.shade500),
    );
  }
}

/// AppBar avec dégradé et logo
PreferredSizeWidget buildSakinaAppBar(String title,
    {List<Widget>? actions, Widget? bottom}) {
  return AppBar(
    centerTitle: true,
    title: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SakinaLogo(size: 28),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    ),
    actions: actions,
    bottom: bottom as PreferredSizeWidget?,
    flexibleSpace: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [sakinaGreen, sakinaGreenLight],
        ),
      ),
    ),
  );
}

/// Élément typé pour la liste des matières
class SubjectItem {
  final String title;
  final WidgetBuilder builder;
  const SubjectItem({required this.title, required this.builder});
}

/// ------------------------------------------------------------
///                      HOME SCREEN
/// ------------------------------------------------------------
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static final List<SubjectItem> subjects = [
    SubjectItem(
        title: 'Théologie (Aqida)',
        builder: (_) => const TheologieAqidaScreen()),
    SubjectItem(
        title: 'Histoire des prophètes (Qasas Al-Anbiya)',
        builder: (_) => const HistoireProphetesScreen()),
    SubjectItem(
        title: 'Biographie du Prophète ﷺ (Sîrah Nabawiyyah)',
        builder: (_) => const SirahNabawiyyahScreen()),
    SubjectItem(
        title: TafsirScreen.tafsirTitle, builder: (_) => const TafsirScreen()),
    SubjectItem(
        title: TafsirScreen.sakinaBayanTitle,
        builder: (_) =>
            const TafsirScreen(title: TafsirScreen.sakinaBayanTitle)),
    SubjectItem(
        title: QuranListeningScreen.title,
        builder: (_) => const QuranListeningScreen()),
    SubjectItem(
        title: 'Jurisprudence Malikite (Fiqh Maliki)',
        builder: (_) => const FiqhMalikiScreen()),
    SubjectItem(
        title: 'Sciences du Hadith (Ulum al-Hadith)',
        builder: (_) => const UlumHadithScreen()),
    SubjectItem(
        title: 'Langue Arabe (pour débutants)',
        builder: (_) => const LangueArabeScreen()),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: buildSakinaAppBar(
        'Sakina Academy',
        actions: [
          if (FirebaseAuth.instance.currentUser case final user?)
            IconButton(
              icon: const Icon(Icons.manage_accounts_outlined),
              tooltip: 'Mon compte',
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => AccountScreen(user: user)),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'À propos',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const SakinaPresentationPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',
            onPressed: () async {
              try {
                await FirebaseAuth.instance.signOut();
                // Si tu utilises un AuthRouter, la redirection se fera automatiquement.
                // Sinon, tu peux pousser AuthScreen :
                // if (context.mounted) {
                //   Navigator.of(context).pushAndRemoveUntil(
                //     MaterialPageRoute(builder: (_) => const AuthScreen()),
                //     (route) => false,
                //   );
                // }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('Erreur lors de la déconnexion : $e')),
                  );
                }
              }
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 920;
          final user = FirebaseAuth.instance.currentUser;
          final progress = user == null
              ? null
              : StudentProgressCard(key: ValueKey(user.uid), userId: user.uid);
          final content = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Icon(Icons.menu_book_outlined,
                        color: colors.onPrimaryContainer, size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Explore les matières de la Sakina Academy',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colors.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const _AdminCard(),
              const ClassroomCard(),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.forum_outlined),
                  title: const Text('Forum de discussion'),
                  subtitle: const Text('Messages écrits et vocaux'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    final user = FirebaseAuth.instance.currentUser;
                    if (user == null) return;
                    Navigator.push<void>(
                      context,
                      MaterialPageRoute(
                          builder: (_) => ForumScreen(user: user)),
                    );
                  },
                ),
              ),
              ...subjects.map((subject) {
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: colors.outlineVariant),
                  ),
                  elevation: 0,
                  color: colors.surfaceContainerLow,
                  child: ListTile(
                    leading: Container(
                      decoration: BoxDecoration(
                        color: colors.secondaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.all(8),
                      child: Icon(Icons.school_outlined,
                          color: colors.onSecondaryContainer),
                    ),
                    title: Text(
                      subject.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: Icon(Icons.chevron_right,
                        color: colors.onSurfaceVariant),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: subject.builder),
                      );
                    },
                  ),
                );
              }),
              const PublishedCoursesSection(),
            ],
          );
          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: wide ? 1180 : 760),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                children: [
                  if (wide && progress != null)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: content),
                        const SizedBox(width: 20),
                        Expanded(child: progress),
                      ],
                    )
                  else ...[
                    if (progress != null) ...[
                      progress,
                      const SizedBox(height: 16),
                    ],
                    content,
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// ------------------------------------------------------------
///                   BLOC ADMIN (conditionnel)
/// ------------------------------------------------------------
class _AdminCard extends StatelessWidget {
  const _AdminCard();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (!snap.hasData) return const SizedBox.shrink();
        if (!isSakinaAdmin(snap.data)) return const SizedBox.shrink();

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: sakinaOutline),
          ),
          elevation: 1.5,
          shadowColor: sakinaGreen.withValues(alpha: 0.10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Icon(Icons.verified_user,
                    color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Espace administratrice',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AdminScreen()),
                    );
                  },
                  icon: const Icon(Icons.admin_panel_settings,
                      color: sakinaGreen),
                  label: const Text('Ouvrir'),
                  style: TextButton.styleFrom(foregroundColor: sakinaGreen),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// ------------------------------------------------------------
///              ADMIN SCREEN (placeholder simple)
/// ------------------------------------------------------------
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildSakinaAppBar('Administration'),
      body: const AdminDashboard(),
    );
  }
}
