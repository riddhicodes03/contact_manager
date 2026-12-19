import 'package:contact_manager/domain/entity/contact.dart';
import 'package:contact_manager/presentation/providers/contatct_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ContactsListScreen extends ConsumerStatefulWidget {
  const ContactsListScreen({super.key});

  @override
  ConsumerState<ContactsListScreen> createState() => _ContactsListScreenState();
}

class _ContactsListScreenState extends ConsumerState<ContactsListScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    Future.microtask(() => ref.read(contactsProvider.notifier).loadMore());
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      ref.read(contactsProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(contactsProvider);
    final notifier = ref.read(contactsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Contacts')),
      body: _buildBody(state, notifier),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/form'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(dynamic state, ContatctNotifier notifier) {
    if (state.contacts.isEmpty) {
      if (state.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      if (state.error != null) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 48),
              const SizedBox(height: 12),
              Text(state.error!),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: notifier.refresh,
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      }
      return const Center(child: Text('No contacts yet'));
    }

    return RefreshIndicator(
      onRefresh: notifier.refresh,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: state.contacts.length + (state.isLoading ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == state.contacts.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final c = state.contacts[index];
          return ListTile(
            onTap: () => context.push('/contact/${c.localId}'),
            trailing: switch (c.syncStatus) {
              SyncStatus.pending => const Icon(Icons.sync, size: 18),
              SyncStatus.failed => const Icon(
                Icons.error_outline,
                size: 18,
                color: Colors.red,
              ),
              SyncStatus.synced => null,
              _ => null,
            },
            leading: CircleAvatar(
              backgroundImage: c.avatarUrl != null
                  ? NetworkImage(c.avatarUrl!)
                  : null,
              child: c.avatarUrl == null
                  ? Text(c.name.isNotEmpty ? c.name[0] : '?')
                  : null,
            ),
            title: Text(
              c.name.isEmpty ? 'No name' : c.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              [c.email, c.phoneNo].whereType<String>().join('\n'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          );
        },
      ),
    );
  }
}
