import 'package:flutter_test/flutter_test.dart';
import 'package:guia_turismo/main.dart';

void main() {
  testWidgets('shows tourism places and navigation', (tester) async {
    await tester.pumpWidget(const TourismApp());

    expect(find.text('Guia de Pernambuco'), findsOneWidget);
    expect(find.text('Bem-vindo a Pernambuco'), findsOneWidget);
    expect(find.text('Continuar com Google'), findsOneWidget);
  });
}
