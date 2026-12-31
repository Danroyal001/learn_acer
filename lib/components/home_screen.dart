import 'package:flutter/widgets.dart';

import 'exercise_book_sign_in.dart';
import 'ui.dart';
import '../dartvel_client/dartvel_client.dart';

/// The front page for a visitor: what Learn Acer does, how a class works, the
/// real screens of the app, and one way in. Someone already signed in goes on
/// to their classes.

/// Sign-in and sign-up, as `dartvel.auth.pages` in pubspec.yaml places them.
/// The framework owns these pages, so they have no generated DVRoutes entry;
/// the landing test opens both, so a move fails a test.
const DVRouteTarget signInPage = DVRouteTarget('/login');
const DVRouteTarget signUpPage = DVRouteTarget('/sign-up');

/// The main button: make an account, then land on the classes page.
final DVRouteTarget signUpForClasses = signUpPage.withQuery(<String, String>{'from': DVRoutes.classes.path});

/// A screen of the app, taken from the app with a demo class in it, in both themes.
class const LandingShot(final String name, final double width, final double height, final String alt);

/// The features, each with its screen: title, what it gives you, the screen,
/// where it lives.
const List<(String, String, LandingShot, String)> landingFeatures = <(String, String, LandingShot, String)>[
  (
    'Notes and links in one place',
    'The teacher posts notes, worked examples and links in the class. Students read them at school or at home, on a phone or a computer. Nothing gets lost in a group chat.',
    LandingShot('class', 900, 640, 'A class page in Learn Acer: SS2 Chemistry with its class code 47W68J and the teacher’s notes, newest first.'),
    'classes',
  ),
  (
    'Quizzes marked at once, with a WAEC grade',
    'The teacher sets multiple-choice questions. Each student gets a score, a WAEC grade and the right answers with a short reason. The teacher sees every score, and a parent sees their own child’s.',
    LandingShot('quiz', 740, 640, 'A marked quiz in Learn Acer: grade A1, 4 out of 5 (80%), with each answer and why it is right.'),
    'classes',
  ),
  (
    'All 118 elements',
    'Search the periodic table by name, symbol or number. Open any element for its mass, electron configuration, melting point and who discovered it.',
    LandingShot('periodic-table', 1160, 700, 'The periodic table in Learn Acer: every element in its family’s colour, with a search box above.'),
    'table',
  ),
  (
    'A scientific calculator',
    'Brackets, powers, roots, logs and trigonometry, in degrees or radians. Type a sum or tap the keys, and your last answers stay on the page.',
    LandingShot('calculator', 540, 340, 'The calculator in Learn Acer: sin(30) + √(16) typed in degrees, with the answer 4.5 under it.'),
    'calculator',
  ),
];

/// The three steps of a class.
const List<(String, String)> landingSteps = <(String, String)>[
  ('The teacher starts a class', 'Give it a name and a subject. Learn Acer makes a six-letter code for it.'),
  ('Read out the code', 'Say it in class or write it on the board, like this one:'),
  ('Students and parents join', 'Students type the code to read the notes and take quizzes. A parent types it with their child’s email to see that child’s scores.'),
];

DVRouteTarget homeRoute(String place) => switch (place) {
      'classes' => DVRoutes.classes,
      'exam' => DVRoutes.examprep,
      'table' => DVRoutes.periodictable,
      _ => DVRoutes.calculator,
    };

DVAsset shotAsset(String name, bool dark) => switch ((name, dark)) {
      ('class', false) => DVAsset.classLight,
      ('class', true) => DVAsset.classDark,
      ('quiz', false) => DVAsset.quizLight,
      ('quiz', true) => DVAsset.quizDark,
      ('periodic-table', false) => DVAsset.periodicTableLight,
      ('periodic-table', true) => DVAsset.periodicTableDark,
      (_, false) => DVAsset.calculatorLight,
      (_, true) => DVAsset.calculatorDark,
    };

@DVFunctionalWidget()
Widget _homeScreen(BuildContext context) {
  final Palette palette = Palette.of(context);
  final double screen = MediaQuery.sizeOf(context).width;
  final bool wide = screen >= 900;
  final bool narrow = screen < 600;
  // The page's column inside its margins.
  final double column = (screen < 1120 ? screen : 1120) - (narrow ? 2 * Space.lg : 2 * Space.x2);

  final Widget pitch = DVBox.list(<Widget>[
    DVText('LEARN WITH EASE').modifier(DVModifier().fontFamily(textFont).fontSize(13).fontWeight(FontWeight.w700).letterSpacing(1.6).color(palette.margin)),
    const PageTitle(
      title: 'Your class, your notes and your exam practice, in one exercise book.',
      lead: 'Teachers start a class and read out a six-letter code. Students join, read the notes and take quizzes. Parents join the same class to see how their child is doing.',
    ),
    DVBox.wrapLine(<Widget>[
      PrimaryButton(label: 'Start or join a class', tooltip: 'Make your account, then start a class or join one with its code', onTap: () => context.navigateToPage(signUpForClasses)),
      QuietButton(label: 'I have an account', tooltip: 'Sign in to Learn Acer', onTap: () => context.navigateToPage(signInPage)),
    ], spacing: Space.md, crossAlign: DVCrossAlign.center),
    const BodyText(text: 'The periodic table, the calculator and exam practice work without an account.', size: 15, muted: true),
  ], spacing: Space.md);

  return PageColumn(
    maxWidth: 1120,
    children: <Widget>[
      const SignedInRedirect(),
      if (wide)
        DVBox.row(<Widget>[
          Expanded(flex: 6, child: pitch),
          DVBox(null, const DVModifier().width(Space.x3)),
          Expanded(flex: 5, child: Semantics(container: true, child: const LessonCard())),
        ], crossAlign: DVCrossAlign.center)
      else
        pitch,
      DVBox(const HowItWorks(), const DVModifier().paddingOnly(top: Space.x4)),
      for (int index = 0; index < landingFeatures.length; index++)
        DVBox(
          LandingFeature(
            title: landingFeatures[index].$1,
            description: landingFeatures[index].$2,
            shot: landingFeatures[index].$3,
            place: landingFeatures[index].$4,
            imageFirst: index.isOdd,
            column: column,
          ),
          const DVModifier().paddingOnly(top: Space.x4),
        ),
      DVBox(const ClosingCall(), const DVModifier().paddingOnly(top: Space.x4)),
    ],
  );
}

/// The hero's picture: a page of the exercise book with today's lesson, the
/// class code and the teacher's red-pen grade, as the sign-in page shows it.
@DVFunctionalWidget()
Widget _lessonCard(BuildContext context) {
  final Palette palette = Palette.of(context);
  return DVBox(
    const RuledPage(marginLeft: 40, children: <Widget>[LessonPage(signUp: false)]),
    DVModifier()
        .rounded(8)
        .clipContent()
        .border(Border.all(color: palette.rule))
        .shadow(<BoxShadow>[BoxShadow(color: const Color(0xFF000000).withValues(alpha: palette.dark ? 0.4 : 0.08), blurRadius: 32, offset: const Offset(0, 12))]),
  );
}

/// How a class works, on a ruled page: three numbered steps.
@DVFunctionalWidget()
Widget _howItWorks(BuildContext context) {
  final bool wide = MediaQuery.sizeOf(context).width >= 900;
  return DVBox.list(<Widget>[
    const SectionTitle(title: 'How it works', size: 30),
    DVBox.grid(<Widget>[
      for (int index = 0; index < landingSteps.length; index++)
        HowStep(number: index + 1, title: landingSteps[index].$1, description: landingSteps[index].$2, showCode: index == 1),
    ], columns: wide ? 3 : 1, spacing: Space.lg, responsive: false),
  ], spacing: 0);
}

/// One step: its number ringed in red pen, a title and a line or two.
@DVFunctionalWidget()
Widget _howStep(BuildContext context, {required int number, required String title, required String description, bool showCode = false}) {
  final Palette palette = Palette.of(context);
  return Panel(
    spacing: Space.md,
    children: <Widget>[
      // In a row, so the list does not stretch the ring across the panel.
      DVBox.row(<Widget>[
      KeyedSubtree(key: ValueKey<String>('step-ring-$number'), child: Semantics(
        label: 'Step $number',
        child: ExcludeSemantics(
          child: DVText('$number').modifier(DVModifier()
              .fontFamily(displayFont)
              .fontSize(22)
              .color(palette.margin)
              .width(48)
              .height(48)
              .align(Alignment.center)
              .border(Border.all(color: palette.margin, width: 2))
              .rounded(24)
              .rotate(-8)),
        ),
      )),
      ]),
      SectionTitle(title: title, level: 3, size: 20),
      BodyText(text: description, size: 16, muted: true),
      if (showCode) const CodeBoxes(code: sampleClassCode),
    ],
  );
}

/// A feature: what it gives you, beside the real screen. On a wide screen the
/// picture changes sides from one feature to the next; on a phone it comes
/// under the words.
@DVFunctionalWidget()
Widget _landingFeature(
  BuildContext context, {
  required String title,
  required String description,
  required LandingShot shot,
  required String place,
  required bool imageFirst,
  required double column,
}) {
  final Palette palette = Palette.of(context);
  final bool wide = MediaQuery.sizeOf(context).width >= 900;
  // On a wide screen the words take 5 parts of 12 and the picture 7.
  final double room = wide ? (column - Space.x3) * 7 / 12 : column;
  final double width = room < shot.width ? room : shot.width;
  final double height = width * shot.height / shot.width;
  final Widget words = DVBox.list(<Widget>[
    SectionTitle(title: title, size: 26),
    BodyText(text: description, size: 17),
    RouteLink(label: switch (place) { 'table' => 'Open the periodic table', 'calculator' => 'Open the calculator', _ => 'Go to your classes' }, to: homeRoute(place), tooltip: title),
  ], spacing: Space.xs);
  final Widget picture = DVBox(
    DVBox.image(shotAsset(shot.name, palette.dark), alt: shot.alt, width: width, height: height, fit: BoxFit.contain),
    DVModifier().rounded(10).clipContent().border(Border.all(color: palette.rule)).backgroundColor(palette.page),
  );
  if (!wide) return DVBox.list(<Widget>[words, picture], spacing: Space.lg);
  return DVBox.row(<Widget>[
    if (imageFirst) ...<Widget>[picture, DVBox(null, const DVModifier().width(Space.x3))],
    Expanded(child: words),
    if (!imageFirst) ...<Widget>[DVBox(null, const DVModifier().width(Space.x3)), picture],
  ], crossAlign: DVCrossAlign.center);
}

/// The last word: the same one way in, on the book's blue.
@DVFunctionalWidget()
Widget _closingCall(BuildContext context) {
  final Palette palette = Palette.of(context);
  return DVBox.list(<Widget>[
    DVText('Bring your next class to Learn Acer').modifier(DVModifier().semanticHeading(2).fontFamily(displayFont).fontSize(30).lineHeight(1.2).color(palette.ink)),
    const BodyText(text: 'Make your account, then start a class or type the code your teacher gave you.', size: 17, muted: true),
    DVBox.wrapLine(<Widget>[
      PrimaryButton(label: 'Start or join a class', tooltip: 'Make your account, then start a class or join one with its code', onTap: () => context.navigateToPage(signUpForClasses)),
      RouteLink(label: 'Practise for exams first', to: DVRoutes.examprep, tooltip: 'Quick practice sets with a WAEC grade at the end'),
    ], spacing: Space.xl, crossAlign: DVCrossAlign.center),
  ], spacing: Space.md, modifier: DVModifier().backgroundColor(palette.accentSoft).rounded(12).padding(Space.x2));
}

/// Someone already signed in goes on to their classes; visitors and search
/// engines get the landing page, rendered on the server.
@DVFunctionalWidget()
Widget _signedInRedirect(BuildContext context) {
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    if (const DVAuth().restoring) await const DVAuth().restored;
    if (const DVAuth().currentUser != null && context.mounted) context.navigateToPage(DVRoutes.classes);
  });
  return const DVBox();
}
