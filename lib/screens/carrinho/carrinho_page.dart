import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:webapp_pedido_mesa/screens/item/meio_a_meio.dart';
import 'package:webapp_pedido_mesa/core/constants.dart';
import 'package:webapp_pedido_mesa/screens/item/produto_popup.dart';
import 'package:webapp_pedido_mesa/screens/item/sugestoes.dart';
import 'package:webapp_pedido_mesa/screens/carrinho/forma_pagamento_quarto.dart';
import 'package:webapp_pedido_mesa/screens/carrinho/scanner_comanda_page.dart';
import 'package:webapp_pedido_mesa/services/comanda_quarto_service.dart';
import 'package:webapp_pedido_mesa/widgets/boas_vindas_quarto.dart';
import 'package:webapp_pedido_mesa/core/model/carrinho_model.dart';
import 'package:webapp_pedido_mesa/core/model/mesa_comanda_model.dart';
import 'package:webapp_pedido_mesa/orderRoom/screens/pagamento/pagamento_order_page.dart';
import 'package:webapp_pedido_mesa/screens/pagamento/pagamento_pix_page.dart';
import 'package:webapp_pedido_mesa/l10n/app_localizations.dart';
import 'package:http/http.dart' as http;

class CarrinhoPage extends StatefulWidget {
  const CarrinhoPage({super.key});

  @override
  State<CarrinhoPage> createState() => _CarrinhoPageState();
}

class _CarrinhoPageState extends State<CarrinhoPage> {
  void _aviso(String texto) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(texto)));

  /// Pedido pelo quarto: sugestões, forma de pagamento (por enquanto só "Na
  /// entrega", com a maquininha) e a comanda do intervalo do Firebase.
  Future<void> _enviarPedidoDoQuarto(MesaComandaModel mc) async {
    // pedido mínimo do quarto (Dashboard), se tiver
    final minimo = pedidoMinimoQuarto();
    final total =
        Provider.of<CarrinhoModel>(context, listen: false).totalGeral;
    if (minimo != null && total < minimo) {
      _aviso('O pedido mínimo para o quarto é ${reaisQuarto(minimo)}. '
          'Faltam ${reaisQuarto(minimo - total)}.');
      return;
    }
    await oferecerSugestoesAntesDeEnviar(context);
    if (!mounted) return;
    final forma = await escolherFormaPagamentoQuarto(context);
    if (forma == null || !mounted) return;
    if (forma == FormaPagamentoQuarto.pix) {
      // TODO: PIX no quarto (opção escondida por pixNoQuartoAtivo); quando
      // o PIX for concluído, pagamentoQuarto = 'CONCLUIDO PIX'
      _aviso('O pagamento por PIX ainda não está disponível.');
      return;
    }
    // nome do cliente (vai na comanda); pelo link /quarto já veio no popup
    if (!(quartoPeloLink && nomeClienteQuarto.isNotEmpty)) {
      final nome =
          await pedirNomeClienteQuarto(context, inicial: nomeClienteQuarto);
      if (nome == null || !mounted) return;
      nomeClienteQuarto = nome;
    }
    pagamentoQuarto = 'POS';

    if (mc.comanda.isEmpty) {
      // escolhe a comanda (Firebase + Bratter): mostra que está carregando
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );
      final comanda = await comandaDoQuarto();
      if (!mounted) return;
      Navigator.of(context).pop(); // fecha o carregando
      if (comanda == null) {
        // intervalo ainda não configurado no Firebase (ou sem comanda livre)
        _aviso('O envio de pedidos pelo quarto ainda não está disponível.');
        return;
      }
      numeroComanda = comanda;
      mc.setComanda(comanda);
    }
    if (!mounted) return;
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: Duration.zero,
        pageBuilder: (_, __, ___) =>
            const PagamentoOrderPage(enviarAoAbrir: true),
      ),
    );
  }

  Future<void> _pedirMesaEComanda() async {
    final mesaController = TextEditingController();
    final comandaController = TextEditingController();
    final _formKey = GlobalKey<FormState>();
    String? _mesa;
    String? _comanda;

    final result = await showDialog<Map<String, String>?>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    const SizedBox(width: 12),
                    Text(
                      'Mesa e Comanda',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Campo Mesa
                Text(
                  AppLocalizations.of(context)!.table,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: mesaController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly, // Apenas números
                  ],
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.enterTableNumber,
                    prefixIcon:
                        Icon(Icons.numbers, color: Colors.grey.shade500),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppLocalizations.of(context)!.enterTableNumber;
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // Campo Comanda
                Text(
                  AppLocalizations.of(context)!.order,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: comandaController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly, // Apenas números
                  ],
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.enterOrderNumber,
                    prefixIcon:
                        Icon(Icons.receipt_long, color: Colors.grey.shade500),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppLocalizations.of(context)!
                          .pleaseEnterOrderNumber;
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 32),

                // Botões
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.grey.shade600,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                      ),
                      child: Text(AppLocalizations.of(context)!.cancel),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          final comanda = comandaController.text;

                          var urlBratter = Urls.urlApiBratter;
                          final encodedUrl = Uri.encodeComponent(urlBratter);
                          final url =
                              '${Urls.urlApiAzure}Proxy/ConsultaComanda/?urlBratter=$encodedUrl&tokenBratter=${GlobalKeys.tokenBratter}&idComanda=$comanda';

                          try {
                            final response = await http.get(
                              Uri.parse(url),
                              headers: {
                                'Content-Type': 'application/json',
                                'Accept': 'application/json',
                              },
                            );

                            if (response.statusCode == 200) {
                              final data = jsonDecode(response.body);

                              // verifica se a comanda existe
                              if (data['Id'] != 0 && data['Status'] != null) {
                                // ✅ existe, pode prosseguir
                                Navigator.pop(context, {
                                  'mesa': mesaController.text,
                                  'comanda': comanda,
                                });
                              } else {
                                // ❌ não existe
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        "Comanda não encontrada. Digite todos os dígitos da comanda."),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            } else {
                              // erro de comunicação
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      "Erro ao consultar comanda: ${response.statusCode}"),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Erro: $e"),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(AppLocalizations.of(context)!.confirm),
                    )
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (result != null) {
      setState(() {
        _mesa = result['mesa'];
        _comanda = result['comanda'];
      });

      final mesaComanda = Provider.of<MesaComandaModel>(
        context,
        listen: false,
      );

      mesaComanda.setMesa(_mesa!);
      mesaComanda.setComanda(_comanda!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final carrinho = Provider.of<CarrinhoModel>(context);

    return Scaffold(
        appBar: AppBar(
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 20,
              ),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            title: const Text('')),
        body: carrinho.itens.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Colors.orangeAccent.withOpacity(0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Opacity(
                        opacity: 0.8,
                        child: Image.asset(
                          'images/empty_cart.png',
                          width: 140,
                          height: 140,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      AppLocalizations.of(context)!.cartEmpty,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      AppLocalizations.of(context)!.addItem,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.black54,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  /// Lista de itens
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.only(top: 8, bottom: 8),
                      itemCount: carrinho.itens.length,
                      itemBuilder: (context, index) {
                        final item = carrinho.itens[index];
                        final totalItem =
                            item.quantidade * item.produto.precoComAcrescimos;
                        // meio a meio: a observação é interna (só da comanda)
                        final observacoesSelecionadas =
                            item.produto.outraMetade != null
                                ? null
                                : item.produto.obs?.where((obs) {
                                    if (obs.tipo == 'escolha') {
                                      return obs.modificador == 'C' ||
                                          obs.modificador == 'S';
                                    } else if (obs.tipo == 'texto') {
                                      return obs.modificador == 'COM';
                                    }
                                    return false;
                                  }).toList();

                        // tocar no item reabre o produto para editar
                        return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            // meio a meio reabre a escolha dos sabores
                            onTap: item.produto.outraMetade != null
                                ? () => abrirUmaVez(
                                    () => editarMeioAMeio(context, item))
                                : () => abrirUmaVez(() => abrirProdutoPopup(
                                    context, item.produto,
                                    editando: item)),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.06),
                                      blurRadius: 12,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    /// Nome + total do item
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            item.produto.nomeExibicao,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          'R\$ ${totalItem.toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),

                                    for (final a in item.produto.acrescimos)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 2),
                                        child: Text(
                                          '+ ${a.nome}',
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.orange.shade800,
                                          ),
                                        ),
                                      ),

                                    const SizedBox(height: 6),

                                    /// Observações
                                    if (observacoesSelecionadas != null &&
                                        observacoesSelecionadas.isNotEmpty)
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children:
                                            observacoesSelecionadas.map((obs) {
                                          return Padding(
                                            padding:
                                                const EdgeInsets.only(top: 2),
                                            child: Text(
                                              obs.tipo == 'escolha'
                                                  ? '• ${obs.titulo} (${obs.modificador == 'C' ? 'Com' : 'Sem'})'
                                                  : '• ${obs.titulo}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey.shade600,
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),

                                    // const SizedBox(height: 12),
                                    // Text(
                                    //     'qtd disponivel: ${item.produto.quantidadeDisponivel.toString()}'),
                                    // Text('id : ${item.produto.id.toString()}'),

                                    /// Quantidade
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        // Text(
                                        //   'Qtd: ${item.quantidade}',
                                        //   style: TextStyle(
                                        //     fontSize: 14,
                                        //     color: Colors.grey.shade700,
                                        //   ),
                                        // ),
                                        Text(
                                          '',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                            color: Colors.grey.shade100,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Row(
                                            children: [
                                              IconButton(
                                                icon: const Icon(Icons.remove,
                                                    size: 18),
                                                onPressed: () {
                                                  if (item.quantidade > 1) {
                                                    item.quantidade--;
                                                  } else {
                                                    carrinho
                                                        .remover(item.produto);
                                                  }
                                                  carrinho.notifyListeners();
                                                },
                                              ),
                                              Text(
                                                item.quantidade.toString(),
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                              IconButton(
                                                icon: const Icon(Icons.add,
                                                    size: 18),
                                                onPressed: () {
                                                  carrinho
                                                      .adicionar(item.produto);
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ));
                      },
                    ),
                  ),

                  /// Bottom fixo: total + pagar
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(22), // 🔥 padrão iFood/Uber
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 24,
                          offset: const Offset(0, -8), // sombra só pra cima
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    child: SafeArea(
                      top: false,
                      child: Row(
                        children: [
                          /// Total geral
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Total',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'R\$ ${carrinho.totalGeral.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          /// Botão pagar
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () async {
                                if (isQuartoENome) {
                                  final mc = Provider.of<MesaComandaModel>(
                                      context,
                                      listen: false);
                                  // quarto (URL &quarto=): no lugar da
                                  // comanda, escolhe como paga; a comanda sai
                                  // do intervalo do Firebase
                                  if (ehQuarto) {
                                    await _enviarPedidoDoQuarto(mc);
                                    return;
                                  }
                                  // sugestões (bebida / sobremesa), se
                                  // ainda não ofereceu
                                  await oferecerSugestoesAntesDeEnviar(context);
                                  if (!context.mounted) return;
                                  if (mc.comanda.isEmpty) {
                                    // comanda só pelo código de barras (a
                                    // tela já confere na Bratter)
                                    final comanda =
                                        await Navigator.push<String>(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const ScannerComandaPage(),
                                              ),
                                            ) ??
                                            '';
                                    if (comanda.isEmpty || !context.mounted) {
                                      return;
                                    }
                                    mc.setComanda(comanda);
                                  }
                                  // comanda válida: envia direto
                                  Navigator.push(
                                    context,
                                    PageRouteBuilder(
                                      transitionDuration: Duration.zero,
                                      pageBuilder: (_, __, ___) =>
                                          const PagamentoOrderPage(
                                              enviarAoAbrir: true),
                                    ),
                                  );
                                  return;
                                }

                                final mesaComanda =
                                    Provider.of<MesaComandaModel>(context,
                                        listen: false);

                                if (mesaComanda.mesa.isEmpty ||
                                    mesaComanda.comanda.isEmpty) {
                                  await _pedirMesaEComanda();
                                  if (mesaComanda.mesa.isEmpty ||
                                      mesaComanda.comanda.isEmpty) return;
                                }

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const PagamentoPixPage(),
                                  ),
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      Colors.black.withOpacity(0.9),
                                      Colors.black.withOpacity(0.7),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.35),
                                      blurRadius: 18,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 36,
                                  vertical: 16,
                                ),
                                child: Text(
                                  isQuartoENome ? 'Enviar pedido' : 'Pagar',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ));
  }
}
