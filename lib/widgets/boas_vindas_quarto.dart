import 'package:flutter/material.dart';
import 'package:webapp_pedido_mesa/core/constants.dart';

const _laranja = Color(0xFFE8710A);
const _marrom = Color(0xFF3B1A08);

/// Pedido pelo quarto: tempo de espera e pedido mínimo, configurados na
/// Dashboard (botão QR codes → Quarto), no documento Filial/{filial}.
const campoTempoEsperaQuarto = 'tempoEsperaQuarto';
const campoPedidoMinimoQuarto = 'pedidoMinimoQuarto';

/// Sem nada configurado: 20 minutos
const tempoEsperaQuartoPadrao = 20;

double? _numero(Object? v) =>
    double.tryParse('${v ?? ''}'.trim().replaceAll(',', '.'));

/// Tempo de espera em minutos (padrão 20)
int tempoEsperaQuarto([Map<String, dynamic>? dados]) {
  final n = _numero((dados ?? dadosFilialFirestore)[campoTempoEsperaQuarto]);
  return (n == null || n <= 0) ? tempoEsperaQuartoPadrao : n.round();
}

/// Pedido mínimo em reais; null quando não tem
double? pedidoMinimoQuarto([Map<String, dynamic>? dados]) {
  final n = _numero((dados ?? dadosFilialFirestore)[campoPedidoMinimoQuarto]);
  return (n == null || n <= 0) ? null : n;
}

String reaisQuarto(double v) =>
    'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',')}';

bool _boasVindasMostrada = false;

/// Ao abrir o site pelo QR do quarto: mostra uma vez o quarto, o tempo de
/// espera e o pedido mínimo.
Future<void> mostrarBoasVindasQuarto(BuildContext context) async {
  if (!ehQuarto || _boasVindasMostrada) return;
  _boasVindasMostrada = true;
  await showDialog<void>(
    context: context,
    barrierColor: Colors.black54,
    builder: (_) => BoasVindasQuarto(
      quarto: numeroQuarto,
      minutos: tempoEsperaQuarto(),
      minimo: pedidoMinimoQuarto(),
    ),
  );
}

class BoasVindasQuarto extends StatelessWidget {
  const BoasVindasQuarto({
    super.key,
    required this.quarto,
    required this.minutos,
    this.minimo,
  });

  final String quarto;
  final int minutos;
  final double? minimo;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // topo com o número do quarto
              Container(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFF08A2C), _laranja],
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.bed_rounded,
                          color: Colors.white, size: 32),
                    ),
                    const SizedBox(height: 12),
                    const Text('Bem-vindo! Seu pedido vai para o',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text('Quarto $quarto',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Column(
                  children: [
                    _Info(
                      icone: Icons.schedule_rounded,
                      titulo: 'Tempo de espera',
                      valor: 'Cerca de $minutos minutos',
                    ),
                    const SizedBox(height: 12),
                    _Info(
                      icone: Icons.shopping_bag_outlined,
                      titulo: 'Pedido mínimo',
                      valor: minimo == null
                          ? 'Sem pedido mínimo'
                          : reaisQuarto(minimo!),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: SizedBox(
                  height: 54,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _laranja,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Ver cardápio',
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icone, required this.titulo, required this.valor});

  final IconData icone;
  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5EC),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icone, color: _laranja, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo,
                    style:
                        TextStyle(fontSize: 13, color: Colors.grey.shade700)),
                const SizedBox(height: 2),
                Text(valor,
                    style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: _marrom)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
