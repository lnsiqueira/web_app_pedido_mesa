import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webapp_pedido_mesa/core/model/carrinho_model.dart';
import 'package:webapp_pedido_mesa/core/model/item.dart';
import 'package:webapp_pedido_mesa/widgets/escolher_peso.dart';

ItemModel _bolo({double? peso}) => ItemModel(
      plu: '1822',
      desProduto: 'BOLO PLACA BRIGADEIRO KG',
      preco: 99.90,
      peso: peso,
    );

void main() {
  test('produto com KG no fim do nome é por peso', () {
    expect(_bolo().porPeso, isTrue);
    expect(ItemModel(desProduto: 'CAFE EXPRESSO', preco: 9.9).porPeso, isFalse);
    expect(ItemModel(desProduto: 'KGB LANCHE', preco: 9.9).porPeso, isFalse);
    expect(ItemModel(desProduto: 'PAO', preco: 1, pesavel: true).porPeso,
        isTrue);
  });

  test('preço = preço do kg × peso; nome mostra o peso', () {
    final b = _bolo(peso: 1.5);
    expect(b.kg, 1.5);
    expect(b.precoComAcrescimos, closeTo(149.85, 0.001));
    expect(b.nomeExibicao, 'BOLO PLACA BRIGADEIRO KG · 1,5 kg');
    expect(_bolo(peso: 0.5).nomeExibicao, 'BOLO PLACA BRIGADEIRO KG · 500 g');
    // copyWith mantém o peso
    expect(b.copyWith(titulo: null).peso, 1.5);
  });

  test('textoPeso', () {
    expect(textoPeso(0.25), '250 g');
    expect(textoPeso(1), '1 kg');
    expect(textoPeso(1.25), '1,25 kg');
    expect(textoPeso(2.1), '2,1 kg');
  });

  test('carrinho: pesos diferentes ficam em linhas separadas', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final c = CarrinhoModel();
    c.adicionar(_bolo(peso: 1));
    c.adicionar(_bolo(peso: 0.5));
    c.adicionar(_bolo(peso: 1));
    expect(c.itens.length, 2);
    expect(c.totalGeral, closeTo(99.90 * 2 + 49.95, 0.001));
    await Future<void>.delayed(Duration.zero); // deixa o salvar terminar
  });

  testWidgets('escolher peso: atalhos e -/+ de 100 g', (tester) async {
    var peso = 1.0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => EscolherPeso(
            peso: peso,
            precoKg: 99.90,
            onChanged: (v) => setState(() => peso = v),
          ),
        ),
      ),
    ));
    expect(find.text('Vendido por peso · R\$ 99,90 o kg'), findsOneWidget);
    await tester.tap(find.text('500 g'));
    await tester.pump();
    expect(peso, 0.5);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(peso, closeTo(0.55, 0.0001));
    expect(find.text('550 g'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
