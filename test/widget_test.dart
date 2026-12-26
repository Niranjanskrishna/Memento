import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:memento/main.dart';

void main() {
  testWidgets('Memento app launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const MementoApp());

    expect(find.byType(MementoApp), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}