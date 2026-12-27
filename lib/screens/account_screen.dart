import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key, required this.user});

  final User user;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  bool _sending = false;

  Future<void> _deleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer définitivement mon compte ?'),
        content: const Text(
          'Ton accès, ta progression, tes messages et tes exercices seront supprimés. Cette action est définitive.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmer la suppression'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _sending = true);
    final uid = widget.user.uid;
    final request = FirebaseFirestore.instance.doc('accountDeletions/$uid');
    try {
      if (!(await request.get(const GetOptions(source: Source.server)))
          .exists) {
        await request.set({'requestedAt': FieldValue.serverTimestamp()});
      }
    } on FirebaseException {
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
            'Impossible de transmettre la demande. Réessaie avec une connexion Internet.'),
      ));
      return;
    }

    final prefixes = [
      'episode-progress.$uid.',
      'published-course-reading.$uid.',
      'tafsir-episode-completed.$uid.',
    ];
    try {
      final legacy = await SharedPreferences.getInstance();
      await legacy.reload();
      for (final key in legacy.getKeys().where(
            (key) => prefixes.any(key.startsWith),
          )) {
        await legacy.remove(key);
      }
      final preferences = SharedPreferencesAsync();
      final keys = await preferences.getKeys();
      await preferences.clear(
          allowList: keys
              .where(
                (key) => prefixes.any(key.startsWith),
              )
              .toSet());
    } catch (_) {
      // Local storage failures do not cancel the accepted server request.
    }
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Demande reçue. La suppression du compte est en cours.'),
      ));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Mon compte')),
        body: ListView(
          children: [
            if (_sending) const LinearProgressIndicator(),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(widget.user.email ??
                  widget.user.phoneNumber ??
                  'Compte Sakina Academy'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_forever_outlined),
              title: const Text('Supprimer mon compte'),
              enabled: !_sending,
              onTap: _sending ? null : _deleteAccount,
            ),
          ],
        ),
      );
}
