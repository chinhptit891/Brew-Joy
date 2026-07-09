import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:homayangi/shell/home_shell.dart';

// Ad-hoc: prove the Home screen renders WITHOUT horizontal overflow at a
// narrow (360px design, and a smaller 340px) viewport. Uses explicit pump
// frames instead of pumpAndSettle (which can time out on one-shot
// AnimatedContainers).
void main() {
  testWidgets('Home: no horizontal overflow at 360 and 340 width',
      (WidgetTester tester) async {
    for (final w in [360.0, 340.0]) {
      await tester.binding.setSurfaceSize(Size(w, 800));
      await tester.pumpWidget(const MaterialApp(home: HomeShell()));
      // Pump a handful of frames so one-shot animations settle.
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      final overflow = tester.takeException();
      expect(overflow, isNull,
          reason: 'Expected no layout overflow at width $w, got $overflow');
    }
    await tester.binding.setSurfaceSize(null);
  });
}
