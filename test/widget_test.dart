import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_ecommerces/main.dart';

void main() {
  testWidgets('storefront can search and add a product to the bag', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Find your favorites'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'headphones');
    await tester.pumpAndSettle();

    expect(find.text('Wireless headphones'), findsOneWidget);
    await tester.ensureVisible(find.text('Add to bag'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to bag'));
    await tester.pump();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 1000));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Shopping bag'));
    await tester.pumpAndSettle();

    expect(find.text('Your bag (1)'), findsOneWidget);
    expect(find.textContaining('Qty 1'), findsOneWidget);
  });
}
