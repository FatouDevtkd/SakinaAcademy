import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens Classroom with the student's own Google account and permissions.
class ClassroomCard extends StatelessWidget {
  const ClassroomCard({super.key});

  static final courseUrl = Uri.parse(
    'https://classroom.google.com/w/Njk1NTQ5NTEyMjc0/t/all',
  );

  Future<void> _openClassroom(BuildContext context) async {
    try {
      final opened = await launchUrl(
        courseUrl,
        mode: LaunchMode.externalApplication,
        webOnlyWindowName: '_blank',
      );
      if (opened) return;
    } catch (_) {
      // Keep the link available when no browser can be opened.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Impossible d’ouvrir Classroom. Copiez le lien pour l’ouvrir dans votre navigateur.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(
          Icons.cast_for_education,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: const Text('Mon Classroom'),
        subtitle: const Text('Cours, supports et devoirs'),
        trailing: const Icon(Icons.open_in_new),
        onTap: () => showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Mon espace Classroom'),
            content: const SingleChildScrollView(
              child: Text(
                'Retrouvez vos cours, supports et devoirs sur Google Classroom.\n\n'
                'Connectez-vous avec le compte Google inscrit au cours. '
                'Si vous n’avez pas encore rejoint la classe, demandez une invitation à votre enseignante.\n\n'
                'Classroom s’ouvrira dans votre navigateur ou dans l’application Google Classroom. '
                'Votre accès dépend de votre compte Google dans la classe.',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Fermer'),
              ),
              TextButton(
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: courseUrl.toString()),
                  );
                  if (!dialogContext.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Lien Classroom copié.')),
                  );
                },
                child: const Text('Copier le lien'),
              ),
              FilledButton.icon(
                onPressed: () => _openClassroom(dialogContext),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Ouvrir Classroom'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
