import 'package:contact_manager/presentation/screen/contact_list_screen.dart';
import 'package:go_router/go_router.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const ContactsListScreen()),
  ],
);