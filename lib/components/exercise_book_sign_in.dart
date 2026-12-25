// Learn Acer's sign-in and sign-up: the exercise book, open. The left page is
// today's lesson as a student writes it (the date at the top, the class code,
// the alkali metals, a red-pen A1 in the margin); the right page holds the
// form on the same ruled paper. On a phone it is one page: the code and the
// grade over the form. At night the book is a chalkboard with yellow chalk.
import 'package:material_ui/material_ui.dart';

import '../dartvel_client/dartvel_client.dart';
import 'element_colours.dart';
import 'ui.dart';

/// The words the account pages use, and the frame they sit in.
final DVAuthAppearance learnAcerAuthAppearance = DVAuthAppearance(
  name: 'Learn Acer',
  tagline: 'Your class, your notes and your exam practice, in one exercise book.',
  signInTitle: 'Open your exercise book',
  signUpTitle: 'Start a new exercise book',
  frameBuilder: (BuildContext context, DVAuthScreen screen, Widget form) => ExerciseBookSignIn(screen: screen, form: form),
);

/// A sample class code, in the alphabet real codes use (no 0/O, 1/I/L).
const String sampleClassCode = 'KX4M2P';

@DVFunctionalWidget()
Widget _exerciseBookSignIn(BuildContext context, {required DVAuthScreen screen, required Widget form}) {
  final Palette palette = Palette.of(context);
  final double width = MediaQuery.sizeOf(context).width;
  final bool open = width >= 900;
  final bool narrow = width < 600;
  final bool signUp = screen == DVAuthScreen.signUp;

  final Widget formPage = RuledPage(
    marginLeft: narrow ? 40 : 56,
    minHeight: open ? 640 : 0,
    children: <Widget>[
      DVBox.row(<Widget>[
        DVNavLink(
          to: DVRoutes.index,
          preview: DVLinkPreview.none,
          semanticLabel: 'Learn Acer: back to the front page',
          child: DVText('Learn Acer').modifier(DVModifier().fontFamily(displayFont).fontSize(22).color(palette.ink).minimumTapTarget().tooltip('Back to the Learn Acer front page')),
        ),
        DVText(lessonDate()).modifier(DVModifier().fontFamily(textFont).fontSize(14).color(palette.muted)),
      ], align: DVAlign.spaceBetween, crossAlign: DVCrossAlign.center),
      if (!open) LessonStrip(signUp: signUp),
      form,
      DVBox.wrapLine(<Widget>[
        RouteLink(label: 'Back to Learn Acer', to: DVRoutes.index, tooltip: 'The front page', size: 15),
        RouteLink(label: 'Privacy', to: DVRoutes.privacy, tooltip: 'What Learn Acer keeps about you', size: 15),
        RouteLink(label: 'Terms of use', to: DVRoutes.terms, tooltip: 'The terms of using Learn Acer', size: 15),
      ], spacing: Space.lg, crossAlign: DVCrossAlign.center),
    ],
  );

  final Widget book = open
      ? DVBox(
          DVBox.row(<Widget>[
            // Each page is its own group, so a screen reader (and the server-rendered page) reads the lesson,
            // then the form, never a line of one and a line of the other.
            Expanded(child: Semantics(container: true, child: RuledPage(marginLeft: 56, minHeight: 640, children: <Widget>[LessonPage(signUp: signUp)]))),
            // The spine: where the two pages meet.
            Expanded(child: Semantics(container: true, child: DVBox(formPage, DVModifier().border(Border(left: BorderSide(color: palette.rule, width: 2)))))),
          ], spacing: 0, crossAlign: DVCrossAlign.start),
          DVModifier()
              .maxWidth(1080)
              .backgroundColor(palette.page)
              .backgroundImage(palette.dark ? DVAsset.ruledDark : DVAsset.ruledLight, fit: BoxFit.none, repeat: ImageRepeat.repeat)
              .rounded(8)
              .clipContent()
              .border(Border.all(color: palette.rule))
              .shadow(<BoxShadow>[BoxShadow(color: Colors.black.withValues(alpha: palette.dark ? 0.4 : 0.08), blurRadius: 32, offset: const Offset(0, 12))]),
        )
      : formPage;

  return DVBox(
    DVBox(book, DVModifier().paddingSymmetric(horizontal: open ? Space.x2 : 0, vertical: open ? Space.x3 : 0).centered()),
    DVModifier().minHeight(MediaQuery.sizeOf(context).height).backgroundColor(open ? (palette.dark ? const Color(0xFF101814) : const Color(0xFFEDEAE0)) : palette.page),
  ).scrollable();
}

/// Today's date as written at the top of a page, in Lagos time.
String lessonDate() {
  const List<String> days = <String>['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  const List<String> months = <String>['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  final DateTime lagos = DateTime.now().toUtc().add(const Duration(hours: 1));
  return '${days[lagos.weekday - 1]}, ${lagos.day} ${months[lagos.month - 1]}';
}

/// A page of the book: paper ruled every 32 px with the margin line, or a
/// patch of chalkboard.
@DVFunctionalWidget()
Widget _ruledPage(BuildContext context, {required List<Widget> children, double marginLeft = 56, double minHeight = 0}) {
  final Palette palette = Palette.of(context);
  return DVBox(
    DVBox(
      DVBox.list(children, spacing: Space.xl),
      DVModifier()
          .minHeight(minHeight)
          .paddingOnly(left: Space.lg, right: Space.xl, top: Space.xl, bottom: Space.x2)
          .border(Border(left: BorderSide(color: palette.margin.withValues(alpha: 0.7), width: 2))),
    ),
    DVModifier()
        .paddingOnly(left: marginLeft)
        .backgroundColor(palette.page)
        .backgroundImage(palette.dark ? DVAsset.ruledDark : DVAsset.ruledLight, fit: BoxFit.none, repeat: ImageRepeat.repeat),
  );
}

/// The left page: today's lesson as it is written down.
@DVFunctionalWidget()
Widget _lessonPage(BuildContext context, {required bool signUp}) {
  final Palette palette = Palette.of(context);
  DVText line(String text, {double size = 17, bool bold = false, Color? color}) => DVText(text).modifier(
      DVModifier().fontFamily(textFont).fontSize(size).lineHeight(1.5).fontWeight(bold ? FontWeight.w700 : FontWeight.w400).color(color ?? palette.ink));
  return DVBox.list(<Widget>[
    DVText(signUp ? 'How a class works' : 'Chemistry · SS2').modifier(DVModifier().fontFamily(displayFont).fontSize(30).lineHeight(1.2).color(palette.ink)),
    if (signUp) ...<Widget>[
      line('1. The teacher starts a class and reads out its code.'),
      const CodeBoxes(code: sampleClassCode),
      line('2. Students join with the code, read the notes and take quizzes.'),
      line('3. Parents join the same class to see how their child is doing.'),
      DVBox.row(<Widget>[
        line('Every quiz is marked at once, with a WAEC grade.', color: palette.muted, size: 16),
      ]),
    ] else ...<Widget>[
      DVBox.list(<Widget>[
        line('Class code', size: 14, color: palette.muted),
        const CodeBoxes(code: sampleClassCode),
      ], spacing: Space.xs),
      line('Group 1: the alkali metals', bold: true),
      DVBox.row(const <Widget>[
        ElementTile(number: 3, symbol: 'Li', name: 'Lithium'),
        ElementTile(number: 11, symbol: 'Na', name: 'Sodium'),
        ElementTile(number: 19, symbol: 'K', name: 'Potassium'),
      ], spacing: Space.md),
      line('One electron in the outer shell, so they react fast with water: faster as you go down the group.', color: palette.muted, size: 16),
    ],
    const GradeMark(score: 'Quiz 4 · 8 out of 10'),
  ], spacing: Space.lg);
}

/// On a phone, the left page shrinks to one line: the code and the grade.
@DVFunctionalWidget()
Widget _lessonStrip(BuildContext context, {required bool signUp}) {
  final Palette palette = Palette.of(context);
  return DVBox.list(<Widget>[
    DVText(signUp ? 'Your teacher reads out a class code like this one:' : 'Chemistry · SS2 · class code').modifier(DVModifier().fontFamily(textFont).fontSize(15).color(palette.muted)),
    DVBox.wrapLine(const <Widget>[CodeBoxes(code: sampleClassCode), GradeMark(score: 'Quiz 4 · 8/10')], spacing: Space.lg, crossAlign: DVCrossAlign.center),
  ], spacing: Space.sm);
}

/// A class code written one character to a box, as on the board.
@DVFunctionalWidget()
Widget _codeBoxes(BuildContext context, {required String code}) {
  final Palette palette = Palette.of(context);
  return Semantics(
    label: 'Class code ${code.split('').join(' ')}',
    child: ExcludeSemantics(
      child: DVBox.row(<Widget>[
        for (final String character in code.split(''))
          DVText(character).modifier(DVModifier()
              .fontFamily(displayFont)
              .fontSize(20)
              .color(palette.accent)
              .width(32)
              .height(40)
              .align(Alignment.center)
              .backgroundColor(palette.surface)
              .border(Border.all(color: palette.accent.withValues(alpha: 0.6)))
              .rounded(4)),
      ], spacing: Space.xs),
    ),
  );
}

/// An element as the periodic table shows it, in its family's colour.
@DVFunctionalWidget()
Widget _elementTile(BuildContext context, {required int number, required String symbol, required String name}) {
  final Palette palette = Palette.of(context);
  return Semantics(
    label: '$name, atomic number $number',
    child: ExcludeSemantics(
      child: DVBox(
        DVBox.list(<Widget>[
          DVText('$number').modifier(DVModifier().fontFamily(textFont).fontSize(12).color(palette.ink)),
          DVText(symbol).modifier(DVModifier().fontFamily(displayFont).fontSize(24).color(palette.ink)),
          DVText(name).modifier(DVModifier().fontFamily(textFont).fontSize(11).color(palette.ink)),
        ], spacing: 0),
        DVModifier().width(88).padding(Space.sm).backgroundColor(familyColour(context, 'Alkali metal')).rounded(6),
      ),
    ),
  );
}

/// The teacher's mark in red pen (yellow chalk at night): the WAEC grade,
/// ringed, beside the score.
@DVFunctionalWidget()
Widget _gradeMark(BuildContext context, {required String score}) {
  final Palette palette = Palette.of(context);
  return Semantics(
    label: '$score, grade A1',
    child: ExcludeSemantics(
      child: DVBox.row(<Widget>[
        DVText('A1').modifier(DVModifier()
            .fontFamily(displayFont)
            .fontSize(22)
            .color(palette.margin)
            .width(52)
            .height(52)
            .align(Alignment.center)
            .border(Border.all(color: palette.margin, width: 2))
            .rounded(26)
            .rotate(-8)),
        DVText(score).modifier(DVModifier().fontFamily(textFont).fontSize(15).fontWeight(FontWeight.w700).color(palette.margin)),
      ], spacing: Space.md, crossAlign: DVCrossAlign.center),
    ),
  );
}
