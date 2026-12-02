import 'package:flutter/material.dart';
import 'package:webapp_pedido_mesa/core/model/item.dart';
import 'package:webapp_pedido_mesa/core/model/item_carrinho.dart';
import 'package:webapp_pedido_mesa/services/storage/carrinho_storage.dart';

class CarrinhoModel extends ChangeNotifier {
  final List<ItemCarrinho> _itens = [];

  List<ItemCarrinho> get itens => _itens;

  void adicionar(ItemModel produto) {
    // mesmo produto com acréscimos diferentes fica em linha separada
    // (e meia de pizza com outra metade diferente também: observação)
    String chave(ItemModel p) => '${p.partes.map((x) => x.plu).join('+')}|'
        '${p.acrescimos.map((a) => a.chave).join(',')}|'
        '${(p.obs ?? const []).where((o) => o.tipo == 'texto').map((o) => o.titulo).join(',')}|'
        '${p.porPeso ? p.kg : ''}';
    final index =
        _itens.indexWhere((item) => chave(item.produto) == chave(produto));

    if (index >= 0) {
      _itens[index].quantidade++;
    } else {
      _itens.add(ItemCarrinho(produto: produto));
    }
    CarrinhoStorage.salvarCarrinho(itens); // salva automaticamente

    notifyListeners();
  }

  void remover(ItemModel produto) {
    _itens.removeWhere((item) => identical(item.produto, produto));
    notifyListeners();
    CarrinhoStorage.salvarCarrinho(itens); // salva automaticamente
  }

  /// Item editado pelo cliente (reaberto no carrinho): fica na mesma posição
  void substituir(ItemCarrinho antigo, ItemModel novo, int quantidade) {
    final index = _itens.indexOf(antigo);
    final item = ItemCarrinho(produto: novo, quantidade: quantidade);
    if (index >= 0) {
      _itens[index] = item;
    } else {
      _itens.add(item);
    }
    CarrinhoStorage.salvarCarrinho(itens);
    notifyListeners();
  }

  void limpar() {
    _itens.clear();
    notifyListeners();
  }

  int get totalItens =>
      _itens.fold(0, (total, item) => total + item.quantidade);

  double get totalGeral {
    return _itens.fold(
      0.0,
      (total, item) =>
          total + (item.produto.precoComAcrescimos * item.quantidade),
    );
  }
}
