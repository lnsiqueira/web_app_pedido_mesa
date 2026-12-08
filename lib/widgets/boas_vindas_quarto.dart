import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

/// Tempo de espera em minutos: vazio = 20; 0 = não mostra (null)
int? tempoEsperaQuarto([Map<String, dynamic>? dados]) {
  final bruto =
      '${(dados ?? dadosFilialFirestore)[campoTempoEsperaQuarto] ?? ''}'.trim();
  if (bruto.isEmpty) return tempoEsperaQuartoPadrao;
  final n = _numero(bruto);
  if (n == null) return tempoEsperaQuartoPadrao;
  return n <= 0 ? null : n.round();
}

/// Pedido mínimo em reais; null quando não tem
double? pedidoMinimoQuarto([Map<String, dynamic>? dados]) {
  final n = _numero((dados ?? dadosFilialFirestore)[campoPedidoMinimoQuarto]);
  return (n == null || n <= 0) ? null : n;
}

/// Teclado do celular: o Dialog encolhe pelo espaço do teclado. Se o
/// navegador descontar o teclado duas vezes (já aconteceu no iPhone), o popup
/// sumiria; aqui ele sempre fica com pelo menos [alturaMinima] e rola.
Widget naoEncolherDemaisComTeclado(BuildContext context, Widget child,
    {double alturaMinima = 340}) {
  final mq = MediaQuery.of(context);
  final limite = mq.size.height - alturaMinima;
  final teclado = mq.viewInsets.bottom;
  if (teclado <= limite || teclado <= 0) return child;
  return MediaQuery(
    data: mq.copyWith(
        viewInsets: mq.viewInsets.copyWith(bottom: limite < 0 ? 0 : limite)),
    child: child,
  );
}

String reaisQuarto(double v) =>
    'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',')}';

bool _boasVindasMostrada = false;

/// Ao abrir o site do quarto (uma vez):
/// - link só da unidade (/quarto): boas-vindas pedindo quarto e nome
/// - QR do quarto (&quarto=12): quarto, tempo de espera e pedido mínimo
Future<void> mostrarBoasVindasQuarto(BuildContext context) async {
  if (!ehQuarto || _boasVindasMostrada) return;
  _boasVindasMostrada = true;
  if (numeroQuarto.isEmpty) {
    final r = await showDialog<(String, String)>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (_) => BoasVindasQuartoLink(
        minutos: tempoEsperaQuarto(),
        minimo: pedidoMinimoQuarto(),
      ),
    );
    if (r != null) {
      numeroQuarto = r.$1;
      nomeClienteQuarto = r.$2;
    }
    return;
  }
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

/// Tempo de espera e pedido mínimo (cada um só se tiver)
List<Widget> _infos(int? minutos, double? minimo) => [
      if (minutos != null)
        _Info(
          icone: Icons.schedule_rounded,
          titulo: 'Tempo de espera',
          valor: 'Cerca de $minutos minutos',
        ),
      if (minutos != null && minimo != null) const SizedBox(height: 12),
      if (minimo != null)
        _Info(
          icone: Icons.shopping_bag_outlined,
          titulo: 'Pedido mínimo',
          valor: reaisQuarto(minimo),
        ),
    ];

Widget _botao(String texto, VoidCallback onPressed) => SizedBox(
      height: 54,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: _laranja,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: onPressed,
        child: Text(texto,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
    );

class BoasVindasQuarto extends StatelessWidget {
  const BoasVindasQuarto({
    super.key,
    required this.quarto,
    this.minutos,
    this.minimo,
  });

  final String quarto;
  final int? minutos;
  final double? minimo;

  @override
  Widget build(BuildContext context) {
    final infos = _infos(minutos, minimo);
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
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: EntregaNoQuarto(),
              ),
              if (infos.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Column(children: infos),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: _botao('Ver cardápio', () => Navigator.pop(context)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Link só da unidade (/quarto): boas-vindas com o logo, pede o quarto e o
/// nome. Devolve (quarto, nome). Fica no alto para o teclado não cobrir.
class BoasVindasQuartoLink extends StatefulWidget {
  const BoasVindasQuartoLink({
    super.key,
    this.minutos,
    this.minimo,
    this.editar = false,
    this.quartoInicial = '',
    this.nomeInicial = '',
  });

  final int? minutos;
  final double? minimo;

  /// Alterar pelo topo da tela: só os campos, com X e "Salvar"
  final bool editar;
  final String quartoInicial;
  final String nomeInicial;

  @override
  State<BoasVindasQuartoLink> createState() => _BoasVindasQuartoLinkState();
}

class _BoasVindasQuartoLinkState extends State<BoasVindasQuartoLink> {
  late final _quarto = TextEditingController(text: widget.quartoInicial);
  late final _nome = TextEditingController(text: widget.nomeInicial);
  final _focoNome = FocusNode();
  final _focoQuarto = FocusNode();

  @override
  void initState() {
    super.initState();
    // iPhone: o teclado numérico não tem "próximo"; o ✓ fecha o teclado e
    // tira o foco do quarto. Aí já vai para o nome, se ainda estiver vazio.
    _focoQuarto.addListener(() {
      if (!_focoQuarto.hasFocus &&
          !_focoNome.hasFocus &&
          _quarto.text.trim().isNotEmpty &&
          _nome.text.trim().isEmpty &&
          mounted) {
        Future.microtask(() {
          if (mounted && !_focoQuarto.hasFocus) _focoNome.requestFocus();
        });
      }
    });
  }
  String? _erroQuarto;
  String? _erroNome;

  @override
  void dispose() {
    _quarto.dispose();
    _nome.dispose();
    _focoNome.dispose();
    _focoQuarto.dispose();
    super.dispose();
  }

  void _confirmar() {
    final quarto = _quarto.text.trim();
    final nome = _nome.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    setState(() {
      _erroQuarto = quarto.isEmpty ? 'Informe o número do quarto' : null;
      _erroNome = nome.length < 2 ? 'Informe o seu nome' : null;
    });
    if (_erroQuarto != null || _erroNome != null) return;
    Navigator.pop(context, (quarto, nome));
  }

  InputDecoration _decoracao(String dica, IconData icone, String? erro) =>
      InputDecoration(
        hintText: dica,
        counterText: '',
        errorText: erro,
        prefixIcon: Icon(icone),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _laranja, width: 2),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final infos = _infos(widget.minutos, widget.minimo);
    return naoEncolherDemaisComTeclado(
        context,
        Dialog(
          alignment: Alignment.topCenter,
          insetPadding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.editar) ...[
                    Row(
                      children: [
                        const Expanded(
                          child: Text('Seu quarto e nome',
                              style: TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                  color: _marrom)),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          tooltip: 'Fechar',
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ] else ...[
                    Center(
                      child: Image.asset('images/logodd_clean.png',
                          height: 64,
                          errorBuilder: (_, __, ___) =>
                              const SizedBox(height: 8)),
                    ),
                    const SizedBox(height: 12),
                    const Text('Bem-vindo à Dona Deola!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            color: _marrom)),
                    const SizedBox(height: 4),
                    Text('Informe o seu quarto e o seu nome para pedir.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 14, color: Colors.grey.shade700)),
                    const SizedBox(height: 14),
                    const EntregaNoQuarto(),
                    const SizedBox(height: 16),
                  ],
                  TextField(
                    controller: _quarto,
                    focusNode: _focoQuarto,
                    autofocus: !widget.editar,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.next,
                    maxLength: 6,
                    onChanged: (_) {
                      if (_erroQuarto != null)
                        setState(() => _erroQuarto = null);
                    },
                    onSubmitted: (_) => _focoNome.requestFocus(),
                    style: const TextStyle(fontSize: 18),
                    decoration: _decoracao(
                        'Número do quarto', Icons.bed_outlined, _erroQuarto),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nome,
                    focusNode: _focoNome,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    maxLength: 40,
                    onChanged: (_) {
                      if (_erroNome != null) setState(() => _erroNome = null);
                    },
                    onSubmitted: (_) => _focoNome.unfocus(),
                    style: const TextStyle(fontSize: 18),
                    decoration: _decoracao(
                        'Nome do paciente', Icons.person_outline_rounded, _erroNome),
                  ),
                  if (infos.isNotEmpty && !widget.editar) ...[
                    const SizedBox(height: 16),
                    ...infos,
                  ],
                  const SizedBox(height: 18),
                  _botao(widget.editar ? 'Salvar' : 'Ver cardápio', _confirmar),
                ],
              ),
            ),
          ),
        ));
  }
}

/// Topo da tela (link /quarto): quarto e nome do cliente; toque para alterar
class PilulaQuarto extends StatelessWidget {
  const PilulaQuarto({super.key, required this.onAlterado});

  final VoidCallback onAlterado;

  Future<void> _alterar(BuildContext context) async {
    final r = await showDialog<(String, String)>(
      context: context,
      builder: (_) => BoasVindasQuartoLink(
        editar: true,
        quartoInicial: numeroQuarto,
        nomeInicial: nomeClienteQuarto,
      ),
    );
    if (r == null) return;
    numeroQuarto = r.$1;
    nomeClienteQuarto = r.$2;
    onAlterado();
  }

  @override
  Widget build(BuildContext context) {
    final primeiroNome = nomeClienteQuarto.split(' ').first;
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFF08A2C), _laranja],
          ),
          borderRadius: BorderRadius.circular(99),
          boxShadow: [
            BoxShadow(
              color: _laranja.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(99),
          onTap: () => _alterar(context),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 5, 12, 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.bed_rounded,
                      color: Colors.white, size: 17),
                ),
                const SizedBox(width: 8),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Quarto $numeroQuarto',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            height: 1.1)),
                    if (primeiroNome.isNotEmpty)
                      Text(primeiroNome,
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.88),
                              fontSize: 11.5,
                              height: 1.2)),
                  ],
                ),
                const SizedBox(width: 8),
                Icon(Icons.edit_rounded,
                    size: 15, color: Colors.white.withValues(alpha: 0.9)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Destaque: o pedido é levado até o quarto
class EntregaNoQuarto extends StatelessWidget {
  const EntregaNoQuarto({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF1E3), Color(0xFFFFE4CC)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFFD2A8)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: _laranja,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.room_service_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text.rich(
              TextSpan(
                style: TextStyle(fontSize: 14.5, color: _marrom, height: 1.3),
                children: [
                  TextSpan(text: 'Faça o seu pedido e nós '),
                  TextSpan(
                      text: 'levamos até o seu quarto',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                  TextSpan(text: '. É só aguardar!'),
                ],
              ),
            ),
          ),
        ],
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
