import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webapp_pedido_mesa/screens/carrinho/forma_pagamento_quarto.dart';
import 'package:webapp_pedido_mesa/widgets/boas_vindas_quarto.dart';

void _tela(WidgetTester tester, Size tamanho) {
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  test('tempo de espera e pedido mínimo: padrão e configurado', () {
    expect(tempoEsperaQuarto({}), 20);
    expect(tempoEsperaQuarto({'tempoEsperaQuarto': ''}), 20);
    expect(tempoEsperaQuarto({'tempoEsperaQuarto': '35'}), 35);
    expect(pedidoMinimoQuarto({}), isNull);
    expect(pedidoMinimoQuarto({'pedidoMinimoQuarto': '0'}), isNull);
    expect(pedidoMinimoQuarto({'pedidoMinimoQuarto': '30.00'}), 30);
    expect(pedidoMinimoQuarto({'pedidoMinimoQuarto': '25,5'}), 25.5);
  });

  for (final tamanho in const [Size(320, 560), Size(390, 760)]) {
    testWidgets('popup do quarto em $tamanho', (tester) async {
      _tela(tester, tamanho);
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: BoasVindasQuarto(quarto: '100', minutos: 20, minimo: 30),
        ),
      ));
      expect(find.text('Quarto 100'), findsOneWidget);
      expect(find.text('Cerca de 20 minutos'), findsOneWidget);
      expect(find.text('R\$ 30,00'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('popup do quarto sem pedido mínimo', (tester) async {
    _tela(tester, const Size(390, 760));
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: BoasVindasQuarto(quarto: '7', minutos: 20)),
    ));
    expect(find.text('Sem pedido mínimo'), findsOneWidget);
  });

  testWidgets('nome do cliente: exige nome e devolve sem espaços extras',
      (tester) async {
    _tela(tester, const Size(390, 760));
    String? nome = 'nada';
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => nome = await pedirNomeClienteQuarto(context),
            child: const Text('abrir'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enviar pedido'));
    await tester.pump();
    expect(find.text('Informe o seu nome'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '  Maria   Silva ');
    await tester.tap(find.text('Enviar pedido'));
    await tester.pumpAndSettle();
    expect(nome, 'Maria Silva');
  });

  testWidgets('nome do cliente fica visível com o teclado aberto',
      (tester) async {
    _tela(tester, const Size(390, 760));
    tester.view.viewInsets = const FakeViewPadding(bottom: 340);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: NomeClienteQuartoDialog()),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.text('Enviar pedido')).bottom,
        lessThan(760 - 340));
  });
}
