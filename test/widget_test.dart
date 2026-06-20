import 'package:flutter_test/flutter_test.dart';
import 'package:valentine/main.dart';

void main() {
  testWidgets('La app arranca y muestra el splash de Valentine',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ValentineApp());
    expect(find.text('Valentine'), findsWidgets);
  });
}
