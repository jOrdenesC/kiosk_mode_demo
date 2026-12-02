import 'package:flutter_test/flutter_test.dart';
import 'package:kiosk_demo/main.dart';

void main() {
  testWidgets('muestra la demo de kiosco', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Demo de kiosco'), findsOneWidget);
    expect(find.text('Activar kiosco'), findsOneWidget);
    expect(find.text('Salir del kiosco'), findsOneWidget);
  });
}
