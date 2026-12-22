import 'package:campuspulse_frontend/core/widgets/widgets.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// A screen reader does not touch the screen: it sends "tap" to the control
/// it has announced. These send exactly that.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> show(WidgetTester t, Widget child) => t.pumpWidget(
    MaterialApp(
      home: Scaffold(body: Center(child: child)),
    ),
  );

  void activate(WidgetTester t, String label) =>
      t.semantics.tap(find.semantics.byLabel(label));

  testWidgets('every kind of button can be pressed', (t) async {
    final pressed = <String>[];
    await show(
      t,
      Column(
        children: [
          PrimaryButton(label: 'One', onPressed: () => pressed.add('One')),
          SecondaryButton(label: 'Two', onPressed: () => pressed.add('Two')),
          GhostButton(label: 'Three', onPressed: () => pressed.add('Three')),
          const PrimaryButton(label: 'Off', onPressed: null),
          PrimaryButton(
            label: 'Busy',
            loading: true,
            onPressed: () => pressed.add('Busy'),
          ),
        ],
      ),
    );
    for (final l in ['One', 'Two', 'Three']) {
      activate(t, l);
    }
    expect(pressed, ['One', 'Two', 'Three']);
    for (final l in ['Off', 'Busy']) {
      final node = t.getSemantics(find.bySemanticsLabel(l));
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.tap),
        isFalse,
        reason: '$l is not available',
      );
    }
  });

  testWidgets('an answer can be chosen', (t) async {
    var chosen = 0;
    await show(
      t,
      PollOptionCard(
        index: 0,
        label: 'Mumbai',
        selected: false,
        onTap: () => chosen++,
      ),
    );
    activate(t, 'Option A: Mumbai');
    expect(chosen, 1);
  });
}
