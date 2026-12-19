import 'package:contact_manager/domain/entity/contact.dart';
import 'package:contact_manager/presentation/screen/contact_detail_screen.dart';
import 'package:contact_manager/presentation/screen/contact_form_screen.dart';
import 'package:contact_manager/presentation/screen/contact_list_screen.dart';
import 'package:go_router/go_router.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (c, s) => const ContactsListScreen()),
    GoRoute(
      path: '/contact/:id',
      builder: (c, s) => ContactDetailScreen(localId: s.pathParameters['id']!),
    ),
    GoRoute(
      path: '/form',
      builder: (c, s) => ContactFormScreen(contact: s.extra as Contact?),
    ),
  ],
);
