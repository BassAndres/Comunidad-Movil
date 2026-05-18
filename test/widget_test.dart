import 'package:flutter_test/flutter_test.dart';
import 'package:comunidad_movil/main.dart';

void main() {
  testWidgets('App arranca sin errores', (WidgetTester tester) async {
    await tester.pumpWidget(const ComunidadMovilApp());
    expect(find.text('Comunidad Móvil'), findsWidgets);
  });
}
