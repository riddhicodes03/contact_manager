import 'package:contact_manager/core/di/providers.dart';
import 'package:flutter/foundation.dart';

import 'contact_state.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class ContatctNotifier extends Notifier<ContactState> {
  @override
  ContactState build() => const ContactState();

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;
    try {
      final (fetched, total) = await ref.read(loadContactsProvider)(state.skip);
      final newSkip = state.skip + fetched;
      state = state.copyWith(
        skip: newSkip,
        hasMore: fetched > 0 && newSkip < total,
      );
    } catch (e, st) {
      debugPrint('loadMore failed: $e\n$st');
      state = state.copyWith(error: 'Could not load contacts.');
    }

    final contacts = await ref.read(getContactsProvider)();
    state = state.copyWith(contacts: contacts, isLoading: false); 
  }

  Future<void> refresh() async {
    state = state.copyWith(skip: 0, hasMore: true);
    await loadMore();
  }
}

final contactsProvider = NotifierProvider<ContatctNotifier, ContactState>(
  ContatctNotifier.new,
);
