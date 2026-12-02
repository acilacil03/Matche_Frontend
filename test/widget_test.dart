import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matche_umkm/widgets/common_widgets.dart';

void main() {
  testWidgets('CategoryCard renders properly', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CategoryCard(
            label: 'Matcha',
            isSelected: true,
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('Matcha'), findsOneWidget);
  });
}
