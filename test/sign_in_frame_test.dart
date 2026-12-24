// Learn Acer's sign-in and sign-up are its exercise book, open: today's lesson
// with the class code and a red-pen grade beside the form. Not Dartvel's stock
// two-panel page.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_acer/components/exercise_book_sign_in.dart';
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

void main() {
  setUp(() {
    dvResetDeferredPages();
    // What the app's @DVBoot step does before the first page.
    DV.Auth.appearance = learnAcerAuthAppearance;
  });

  testWidgets('sign-in on a wide screen is the open exercise book', (WidgetTester tester) async {
    await open(tester, const DVRouteTarget('/login'), size: const Size(1366, 1600));
    expect(find.text('Open your exercise book'), findsOneWidget);
    expect(find.text('Sign in to your account'), findsNothing, reason: 'not the stock title');
    expect(find.text('Chemistry · SS2'), findsOneWidget);
    expect(find.text('Group 1: the alkali metals'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Class code K X 4 M 2 P')), findsOneWidget);
    expect(find.text('A1'), findsOneWidget);
    expect(find.text('Back to Learn Acer'), findsOneWidget);
    expect(find.text('Privacy'), findsOneWidget);
    expect(find.text('Terms of use'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sign-in on a phone is one page: the code and the grade over the form', (WidgetTester tester) async {
    await open(tester, const DVRouteTarget('/login'), size: const Size(390, 1600));
    expect(find.text('Open your exercise book'), findsOneWidget);
    expect(find.text('Group 1: the alkali metals'), findsNothing);
    expect(find.text('A1'), findsOneWidget);
    expect(find.text('Privacy'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sign-up says how a class works', (WidgetTester tester) async {
    await open(tester, const DVRouteTarget('/sign-up'), size: const Size(1366, 1600));
    expect(find.text('Start a new exercise book'), findsOneWidget);
    expect(find.text('How a class works'), findsOneWidget);
    expect(find.text('Terms of use'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
