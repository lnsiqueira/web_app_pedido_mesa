import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webapp_pedido_mesa/widgets/boas_vindas_quarto.dart';

EditableText _campo(WidgetTester tester, int i) =>
    tester.widget<EditableText>(find.byType(EditableText).at(i));

void main() {
  testWidgets('iPhone: ✓ no quarto (tira o foco) já vai para o nome',
      (tester) async {
    tester.view.physicalSize = const Size(390, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: BoasVindasQuartoLink()),
    ));
    await tester.pumpAndSettle();
    expect(_campo(tester, 0).focusNode.hasFocus, isTrue);

    await tester.enterText(find.byType(TextField).first, '204');
    // ✓ do teclado do iPhone: fecha o teclado e tira o foco do quarto
    _campo(tester, 0).focusNode.unfocus();
    await tester.pumpAndSettle();
    expect(_campo(tester, 1).focusNode.hasFocus, isTrue);

    // no nome, o OK do teclado só fecha o teclado (não envia)
    await tester.enterText(find.byType(TextField).last, 'João');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(_campo(tester, 1).focusNode.hasFocus, isFalse);
    expect(find.text('Ver cardápio'), findsOneWidget);
  });

  testWidgets('Android: "próximo" do teclado no quarto vai para o nome',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: BoasVindasQuartoLink()),
    ));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '12');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(_campo(tester, 1).focusNode.hasFocus, isTrue);
  });
}
