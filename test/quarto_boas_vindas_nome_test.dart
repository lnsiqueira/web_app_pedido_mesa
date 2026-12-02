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
    expect(tempoEsperaQuarto({'tempoEsperaQuarto': '0'}), isNull);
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

  testWidgets('sem tempo (0) e sem mínimo: não mostra nenhum dos dois',
      (tester) async {
    _tela(tester, const Size(390, 760));
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: BoasVindasQuarto(quarto: '7')),
    ));
    expect(find.text('Quarto 7'), findsOneWidget);
    expect(find.text('Tempo de espera'), findsNothing);
    expect(find.text('Pedido mínimo'), findsNothing);
  });

  testWidgets('link /quarto: pede quarto e nome e devolve os dois',
      (tester) async {
    _tela(tester, const Size(390, 760));
    (String, String)? r;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => r = await showDialog<(String, String)>(
                context: context,
                builder: (_) => const BoasVindasQuartoLink(minimo: 40)),
            child: const Text('abrir'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Bem-vindo à Dona Deola!'), findsOneWidget);
    expect(find.text('Tempo de espera'), findsNothing);
    expect(find.text('R\$ 40,00'), findsOneWidget);

    await tester.tap(find.text('Ver cardápio'));
    await tester.pump();
    expect(find.text('Informe o número do quarto'), findsOneWidget);
    expect(find.text('Informe o seu nome'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '204');
    await tester.enterText(find.byType(TextField).last, ' João ');
    await tester.tap(find.text('Ver cardápio'));
    await tester.pumpAndSettle();
    expect(r, ('204', 'João'));
  });

  testWidgets('link /quarto com o teclado aberto não quebra', (tester) async {
    _tela(tester, const Size(360, 640));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: BoasVindasQuartoLink(minutos: 20, minimo: 30)),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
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
    expect(
        tester.getRect(find.text('Enviar pedido')).bottom, lessThan(760 - 340));
  });

  // teclado descontado duas vezes (tela já menor + espaço do teclado):
  // o popup não pode sumir
  for (final (alt, teclado) in const [
    (780.0, 340.0),
    (430.0, 340.0),
    (430.0, 0.0)
  ]) {
    testWidgets('popup /quarto e nome não somem: tela $alt, teclado $teclado',
        (tester) async {
      _tela(tester, Size(390, alt));
      tester.view.viewInsets = FakeViewPadding(bottom: teclado);
      addTearDown(tester.view.resetViewInsets);
      for (final w in const <Widget>[
        BoasVindasQuartoLink(minutos: 20, minimo: 30),
        NomeClienteQuartoDialog(),
      ]) {
        await tester.pumpWidget(MaterialApp(home: Scaffold(body: w)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final campo = tester.getRect(find.byType(TextField).first);
        expect(campo.height, greaterThan(40));
        expect(campo.bottom, lessThanOrEqualTo(alt));
      }
    });
  }
}
