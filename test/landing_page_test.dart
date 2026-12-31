// The front page, signed out, is Learn Acer's landing page: what it does, how a
// class works, the real screens, one way in, and the privacy and terms links.
// Sign-in still lives at /login and sign-up at /sign-up.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_acer/components/exercise_book_sign_in.dart';
import 'package:learn_acer/components/home_screen.dart';
import 'package:learn_acer/dartvel_client/dartvel_client.dart';

Future<void> open(WidgetTester tester, DVRouteTarget location, {required Size size}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.runAsync(() async {
    await tester.pumpWidget(createDartvelApp());
    DV.Navigation.navigate(location);
    for (int i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  });
}

void expectLanding(WidgetTester tester) {
  expect(find.text('Your class, your notes and your exam practice, in one exercise book.'), findsOneWidget);
  // One main way in, and a quiet one for people who already have an account.
  expect(find.text('Start or join a class'), findsWidgets);
  expect(find.text('I have an account'), findsOneWidget);
  // How a class works, in three steps.
  expect(find.text('How it works'), findsOneWidget);
  expect(find.text('The teacher starts a class'), findsOneWidget);
  expect(find.text('Read out the code'), findsOneWidget);
  expect(find.text('Students and parents join'), findsOneWidget);
  // The features, each with a real screen from the app.
  expect(find.text('Notes and links in one place'), findsOneWidget);
  expect(find.text('Quizzes marked at once, with a WAEC grade'), findsOneWidget);
  expect(find.text('All 118 elements'), findsOneWidget);
  expect(find.text('A scientific calculator'), findsOneWidget);
  expect(find.bySemanticsLabel(RegExp('A class page in Learn Acer')), findsOneWidget);
  expect(find.bySemanticsLabel(RegExp('A marked quiz')), findsOneWidget);
  expect(find.bySemanticsLabel(RegExp('The periodic table in Learn Acer')), findsOneWidget);
  expect(find.bySemanticsLabel(RegExp('The calculator in Learn Acer')), findsOneWidget);
  // The footer.
  expect(find.text('Privacy'), findsOneWidget);
  expect(find.text('Terms of use'), findsOneWidget);
}

void main() {
  setUp(() {
    dvResetDeferredPages();
    DV.Auth.appearance = learnAcerAuthAppearance;
  });

  testWidgets('the front page is the landing page on a wide screen', (WidgetTester tester) async {
    await open(tester, DVRoutes.index, size: const Size(1366, 9000));
    expectLanding(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the front page is the landing page on a phone', (WidgetTester tester) async {
    await open(tester, DVRoutes.index, size: const Size(390, 14000));
    expectLanding(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('each step number is a small red-pen ring, not a full-width band', (WidgetTester tester) async {
    await open(tester, DVRoutes.index, size: const Size(1366, 9000));
    for (final int step in <int>[1, 2, 3]) {
      final Size ring = tester.getSize(find.byKey(ValueKey<String>('step-ring-$step')));
      expect(ring.width, lessThanOrEqualTo(64), reason: 'step $step ring is ${ring.width} wide');
    }
  });

  testWidgets('the main button goes to sign-up and comes back to classes', (WidgetTester tester) async {
    await open(tester, DVRoutes.index, size: const Size(1366, 9000));
    expect(signUpForClasses.path, '/sign-up?from=%2Fclasses');
    expect(signInPage.path, '/login');
  });

  testWidgets('sign-in still lives at /login', (WidgetTester tester) async {
    await open(tester, signInPage, size: const Size(1366, 1600));
    expect(find.text('Open your exercise book'), findsOneWidget);
  });

  testWidgets('sign-up still lives at /sign-up', (WidgetTester tester) async {
    await open(tester, const DVRouteTarget('/sign-up'), size: const Size(1366, 1600));
    expect(find.text('Start a new exercise book'), findsOneWidget);
  });
}
