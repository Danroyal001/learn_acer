import 'package:material_ui/material_ui.dart';

import 'components/exercise_book_sign_in.dart';
import 'components/ui.dart';
import 'dartvel_client/dartvel_client.dart';

/// Sign-in and sign-up are the exercise book, open (components/exercise_book_sign_in.dart),
/// not Dartvel's stock two-panel page.
@DVBoot()
Future<void> _configure(DVBoot boot) async {
  DV.Auth.appearance = learnAcerAuthAppearance;
}

/// The app's root: the framework's router in Learn Acer's exercise-book
/// (light) and chalkboard (dark) themes, following the device's setting.
@DVAppRoot()
Widget _learnAcerRoot(BuildContext context, DVAppParts parts) => MaterialApp.router(
      title: 'Learn Acer',
      debugShowCheckedModeBanner: false,
      themeMode: .system,
      theme: learnAcerTheme(.light),
      darkTheme: learnAcerTheme(.dark),
      routerConfig: parts.router,
    );
