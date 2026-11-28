import 'package:dotmind/dotmind.dart';
import 'package:dotmind/src/widgets/dot_matrix.dart';
import 'package:dotmind/src/widgets/shimmer_label.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Widget child, {Color? text, Brightness brightness = Brightness.light}) => MediaQuery(
  data: MediaQueryData(platformBrightness: brightness),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: DefaultTextStyle(
      style: TextStyle(color: text),
      child: Center(child: child),
    ),
  ),
);

const thinking = DotMind(activity: Activity(Phase.thinking), reducedMotion: true);

void main() {
  testWidgets('bare is the default and draws no pill or well', (tester) async {
    await tester.pumpWidget(host(thinking));
    expect(const DotMind().variant, DotMindVariant.bare);
    final boxes = tester.widgetList<DecoratedBox>(find.byType(DecoratedBox));
    expect(boxes.where((b) => (b.decoration as BoxDecoration).color != null), isEmpty);
    expect(tester.widget<DotMatrix>(find.byType(DotMatrix)).well, const Color(0x00000000));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the bare label takes the host text colour', (tester) async {
    await tester.pumpWidget(host(thinking, text: const Color(0xFF112233)));
    final label = tester.widget<ShimmerLabel>(find.byType(ShimmerLabel));
    expect(label.peak, const Color(0xFF112233));
    expect(label.ink, const Color(0xFF112233).withValues(alpha: 0.6));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('with no host colour the bare label follows platform brightness', (tester) async {
    await tester.pumpWidget(host(thinking, brightness: Brightness.dark));
    expect(tester.widget<ShimmerLabel>(find.byType(ShimmerLabel)).peak, const Color(0xFFFFFFFF));
    await tester.pumpWidget(host(thinking));
    expect(tester.widget<ShimmerLabel>(find.byType(ShimmerLabel)).peak, const Color(0xFF000000));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a caller ink is kept in bare', (tester) async {
    await tester.pumpWidget(
      host(
        const DotMind(
          activity: Activity(Phase.thinking),
          reducedMotion: true,
          style: DotMindStyle(ink: Color(0xFFAA0000), peak: Color(0xFF00AA00), well: Color(0xFF0000AA)),
        ),
        text: const Color(0xFF112233),
      ),
    );
    final label = tester.widget<ShimmerLabel>(find.byType(ShimmerLabel));
    expect(label.ink, const Color(0xFFAA0000));
    expect(label.peak, const Color(0xFF00AA00));
    expect(tester.widget<DotMatrix>(find.byType(DotMatrix)).well, const Color(0xFF0000AA));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the pill keeps its colours', (tester) async {
    await tester.pumpWidget(
      host(
        const DotMind(activity: Activity(Phase.thinking), variant: DotMindVariant.pill, reducedMotion: true),
        text: const Color(0xFF112233),
      ),
    );
    final label = tester.widget<ShimmerLabel>(find.byType(ShimmerLabel));
    expect(label.ink, const Color(0xFF8A8A92));
    expect(label.peak, const Color(0xFFFFFFFF));
    expect(tester.widget<DotMatrix>(find.byType(DotMatrix)).well, const Color(0xFF050506));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the bare shimmer glow is the peak and a translucent host keeps ink below peak', (tester) async {
    await tester.pumpWidget(host(thinking, text: const Color(0x80112233)));
    final label = tester.widget<ShimmerLabel>(find.byType(ShimmerLabel));
    expect(label.glow, label.peak);
    expect(label.ink.a, closeTo(label.peak.a * 0.6, 0.01));
    await tester.pumpWidget(const SizedBox());
  });
}
