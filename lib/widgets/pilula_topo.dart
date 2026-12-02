import 'package:flutter/material.dart';

/// Botão em pílula do topo da tela inicial ("Chamar garçom", "Meus pedidos"):
/// branco com borda suave, no mesmo estilo da barra de busca.
/// Carrinho do topo: quadrado arredondado branco (como as pílulas), sacola
/// laranja e contador de itens.
class BotaoCarrinhoTopo extends StatelessWidget {
  const BotaoCarrinhoTopo({super.key, required this.itens, this.onTap});

  final int itens;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const laranja = Color(0xFFE8710A);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Colors.grey.shade300),
          ),
          shadowColor: Colors.black.withValues(alpha: 0.25),
          elevation: 1.5,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: const SizedBox(
              width: 40,
              height: 38,
              child:
                  Icon(Icons.shopping_bag_outlined, color: laranja, size: 21),
            ),
          ),
        ),
        if (itens > 0)
          Positioned(
            right: -5,
            top: -5,
            child: Container(
              constraints: const BoxConstraints(minWidth: 19),
              height: 19,
              padding: const EdgeInsets.symmetric(horizontal: 5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: laranja,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Text(
                '$itens',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    height: 1),
              ),
            ),
          ),
      ],
    );
  }
}

class PilulaTopo extends StatelessWidget {
  const PilulaTopo({
    super.key,
    required this.icone,
    required this.texto,
    this.onTap,
    this.cor,
    this.fundo,
    this.borda,
    this.carregando = false,
    this.soIcone = false,
  });

  /// Tela estreita: só o ícone (o texto vira dica ao segurar)
  final bool soIcone;

  final IconData icone;
  final String texto;
  final VoidCallback? onTap;

  /// Cor do ícone e do texto (padrão: cinza escuro, ícone laranja)
  final Color? cor;
  final Color? fundo;
  final Color? borda;
  final bool carregando;

  @override
  Widget build(BuildContext context) {
    final corIcone = cor ?? const Color(0xFFE8710A);
    final corTexto = cor ?? Colors.grey.shade900;
    return Material(
      color: fundo ?? Colors.white,
      shape: StadiumBorder(
        side: BorderSide(color: borda ?? Colors.grey.shade300),
      ),
      shadowColor: Colors.black.withOpacity(0.25),
      elevation: 1.5,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: soIcone
            ? Tooltip(
                message: texto,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Icon(icone, size: 18, color: corIcone),
                ),
              )
            : Padding(
                padding: const EdgeInsets.fromLTRB(12, 9, 14, 9),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: carregando
                          ? Padding(
                              padding: const EdgeInsets.all(2),
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: corIcone),
                            )
                          : Icon(icone, size: 18, color: corIcone),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      texto,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: corTexto,
                        letterSpacing: -0.1,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
