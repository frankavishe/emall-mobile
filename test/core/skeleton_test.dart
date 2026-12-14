import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/core/widgets/skeleton.dart';

Widget _host({bool disableAnimations = false}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: const Center(child: SkeletonBox(width: 100, height: 20)),
      ),
    );

Finder _inside(Type type) =>
    find.descendant(of: find.byType(SkeletonBox), matching: find.byType(type));

double _opacity(WidgetTester tester) =>
    tester.widget<FadeTransition>(_inside(FadeTransition)).opacity.value;

void main() {
  testWidgets('a rounded box in surfaceContainerHighest', (tester) async {
    await tester.pumpWidget(_host());
    final box = tester.widget<Container>(_inside(Container));
    final deco = box.decoration! as BoxDecoration;
    final scheme = Theme.of(tester.element(_inside(Container))).colorScheme;
    expect(deco.color, scheme.surfaceContainerHighest);
    expect(deco.borderRadius, BorderRadius.circular(12));
  });

  testWidgets('pulses', (tester) async {
    await tester.pumpWidget(_host());
    final a = _opacity(tester);
    await tester.pump(const Duration(milliseconds: 300));
    expect(_opacity(tester), isNot(a));
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('is static with reduced motion', (tester) async {
    await tester.pumpWidget(_host(disableAnimations: true));
    expect(_opacity(tester), 1);
    await tester.pump(const Duration(milliseconds: 300));
    expect(_opacity(tester), 1);
  });

  testWidgets('is excluded from semantics', (tester) async {
    await tester.pumpWidget(_host());
    expect(
      find.ancestor(
        of: _inside(Container),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );
  });
}
