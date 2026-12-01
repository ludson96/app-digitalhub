import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_digitalhub/core/widgets/app_button.dart';
import 'package:app_digitalhub/core/widgets/app_text_field.dart';

void main() {
  testWidgets('AppButton exibe texto e responde a clique', (WidgetTester tester) async {
    bool clicked = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppButton(
            text: 'Comprar Agora',
            onPressed: () => clicked = true,
          ),
        ),
      ),
    );

    expect(find.text('Comprar Agora'), findsOneWidget);
    await tester.tap(find.byType(AppButton));
    expect(clicked, isTrue);
  });

  testWidgets('AppTextField exibe label e aceita digitação', (WidgetTester tester) async {
    final controller = TextEditingController();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppTextField(
            label: 'E-mail do Usuário',
            hint: 'email@exemplo.com',
            controller: controller,
          ),
        ),
      ),
    );

    expect(find.text('E-mail do Usuário'), findsOneWidget);
    expect(find.text('email@exemplo.com'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'teste@digitalhub.com');
    expect(controller.text, equals('teste@digitalhub.com'));
  });
}
