import 'package:flutter/material.dart';
import 'package:webapp_pedido_mesa/core/model/item.dart' show textoPeso;

/// Produto por peso: atalhos (250 g, 500 g, 1 kg, 2 kg) e -/+ de 50 g
class EscolherPeso extends StatelessWidget {
  const EscolherPeso({
    super.key,
    required this.peso,
    required this.precoKg,
    required this.onChanged,
  });

  final double peso;
  final double precoKg;
  final ValueChanged<double> onChanged;

  static const _atalhos = [0.25, 0.5, 1.0, 2.0];

  void _mudar(double v) =>
      onChanged(double.parse(v.clamp(0.05, 20.0).toStringAsFixed(3)));

  @override
  Widget build(BuildContext context) {
    final laranja = Colors.orange.shade800;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'QUANTO VOCÊ QUER?',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Vendido por peso · R\$ ${precoKg.toStringAsFixed(2).replaceAll('.', ',')} o kg',
          style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final a in _atalhos)
              ChoiceChip(
                label: Text(textoPeso(a)),
                selected: (peso - a).abs() < 0.001,
                onSelected: (_) => _mudar(a),
                selectedColor: Colors.orange.shade100,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: (peso - a).abs() < 0.001 ? laranja : Colors.black87,
                ),
                side: BorderSide(
                  color:
                      (peso - a).abs() < 0.001 ? laranja : Colors.grey.shade300,
                ),
                showCheckmark: false,
              ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _BotaoPeso(
              icon: Icons.remove,
              onTap: () => _mudar(peso - 0.05),
            ),
            SizedBox(
              width: 96,
              child: Text(
                textoPeso(peso),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            _BotaoPeso(
              icon: Icons.add,
              onTap: () => _mudar(peso + 0.05),
            ),
          ],
        ),
      ],
    );
  }
}

class _BotaoPeso extends StatelessWidget {
  const _BotaoPeso({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // mesmo visual do -/+ da quantidade
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300, width: 0.8),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: Colors.black87),
      ),
    );
  }
}
