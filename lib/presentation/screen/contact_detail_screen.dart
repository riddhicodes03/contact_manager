import 'package:contact_manager/domain/entity/contact.dart';
import 'package:contact_manager/presentation/providers/contatct_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ContactDetailScreen extends ConsumerWidget {
  final String localId;
  const ContactDetailScreen({super.key, required this.localId});

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete contact?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => ctx.pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => ctx.pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      final notifier = ref.read(contactsProvider.notifier);
      context.pop(); // leave the screen first
      await notifier.removeContact(localId); // then delete
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contact = ref
        .watch(contactsProvider)
        .contacts
        .where((c) => c.localId == localId)
        .firstOrNull;

    if (contact == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Contact not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/form', extra: contact),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 48,
              backgroundImage: contact.avatarUrl != null
                  ? NetworkImage(contact.avatarUrl!)
                  : null,
              child: contact.avatarUrl == null
                  ? Text(
                      contact.name.isNotEmpty ? contact.name[0] : '?',
                      style: const TextStyle(fontSize: 32),
                    )
                  : null,
            ),
            const SizedBox(height: 16),
            Text(
              contact.name,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Chip(label: Text(contact.syncStatus.name)),
            if (contact.syncStatus == SyncStatus.failed)
              TextButton.icon(
                onPressed: () =>
                    ref.read(contactsProvider.notifier).retrySync(localId),
                icon: const Icon(Icons.refresh),
                label: const Text('Sync failed. Retry'),
              ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.email),
              title: Text(contact.email ?? 'No email'),
            ),
            ListTile(
              leading: const Icon(Icons.phone),
              title: Text(contact.phoneNo),
            ),
          ],
        ),
      ),
    );
  }
}
