import 'dart:async';

import 'package:contact_manager/core/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:contact_manager/core/di/providers.dart';
import 'package:contact_manager/presentation/providers/contatct_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});
  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  StreamSubscription? _sub;

  @override
  void initState() {
    super.initState();
    final sync = ref.read(syncServiceProvider);
    _sub = sync.changes.listen(
      (_) => ref.read(contactsProvider.notifier).reload(),
    );
    sync.start();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Contacts Manager',
      routerConfig: appRouter,
    );
  }
}
