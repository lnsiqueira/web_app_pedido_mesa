import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webapp_pedido_mesa/screens/carrinho/forma_pagamento_quarto.dart';

Future<List<FormaPagamentoQuarto?>> _abrir(WidgetTester tester,
    {bool pixAtivo = pixNoQuartoAtivo}) async {
  tester.view.physicalSize = const Size(390, 760);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final escolhas = <FormaPagamentoQuarto?>[];
  await tester.pumpWidget(MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () async =>
              escolhas.add(await showModalBottomSheet<FormaPagamentoQuarto>(
            context: context,
            builder: (_) => FormaPagamentoQuartoSheet(pixAtivo: pixAtivo),
          )),
          child: const Text('abrir'),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
  return escolhas;
}

void main() {
  testWidgets('por enquanto só aparece "Na entrega" (maquininha)',
      (tester) async {
    final escolhas = await _abrir(tester);
    expect(find.text('Como você quer pagar?'), findsOneWidget);
    expect(find.text('Na entrega'), findsOneWidget);
    expect(find.text('PIX'), findsNothing);

    await tester.tap(find.text('Na entrega'));
    await tester.pumpAndSettle();
    expect(escolhas, [FormaPagamentoQuarto.maquininha]);
  });

  testWidgets('com o PIX liberado aparecem as duas opções', (tester) async {
    final escolhas = await _abrir(tester, pixAtivo: true);
    expect(find.text('PIX'), findsOneWidget);
    expect(find.text('Na entrega'), findsOneWidget);
    await tester.tap(find.text('PIX'));
    await tester.pumpAndSettle();
    expect(escolhas, [FormaPagamentoQuarto.pix]);
  });
}
