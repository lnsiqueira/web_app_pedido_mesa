import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:webapp_pedido_mesa/core/constants.dart';

/// Pedido pelo quarto (URL &quarto=): o cliente não informa comanda. O site
/// lança numa comanda de um intervalo definido no Firebase, no documento
/// Filial/{filial}.
///
/// Faixa "comanda QR code" (configurada na Dashboard, botão Comandas). Os campos
/// têm nome genérico para servir também a outros usos além do quarto. Sem eles,
/// [comandaDoQuarto] devolve null e o site avisa que o envio pelo quarto
/// ainda não está disponível.
const campoComandaQrCodeInicio = 'comandaInicioQrCode';
const campoComandaQrCodeFim = 'comandaFimQrCode';

/// Em qual comanda do intervalo está (a última usada)
const campoComandaQrCodeAtual = 'comandaAtualQrCode';

int? _numero(Object? v) => int.tryParse('${v ?? ''}'.trim());

/// Próxima comanda livre do intervalo (volta ao início depois do fim) e já
/// grava no Firebase em qual está. Null se o intervalo não estiver
/// configurado ou se nenhuma comanda do intervalo estiver livre.
Future<String?> comandaDoQuarto() async {
  final filialRef =
      FirebaseFirestore.instance.collection('Filial').doc(codFilial);
  try {
    final dados = (await filialRef.get()).data() ?? const {};
    final inicio = _numero(dados[campoComandaQrCodeInicio]);
    final fim = _numero(dados[campoComandaQrCodeFim]);
    if (inicio == null || fim == null || inicio <= 0 || fim < inicio) {
      return null; // intervalo ainda não configurado
    }

    // no máximo uma volta pelo intervalo procurando uma livre
    final tamanho = fim - inicio + 1;
    for (var tentativa = 0;
        tentativa < tamanho && tentativa < 50;
        tentativa++) {
      final comanda =
          await FirebaseFirestore.instance.runTransaction((t) async {
        final snap = await t.get(filialRef);
        final atual = _numero(snap.data()?[campoComandaQrCodeAtual]);
        final proxima = (atual == null || atual < inicio || atual >= fim)
            ? inicio
            : atual + 1;
        t.update(filialRef, {campoComandaQrCodeAtual: proxima.toString()});
        return proxima.toString();
      });
      if (await _comandaLivre(comanda)) return comanda;
    }
    return null;
  } catch (e) {
    debugPrint('Comanda do quarto: $e');
    return null;
  }
}

/// Comanda cadastrada na Bratter, livre (00/01) e sem nada lançado.
Future<bool> _comandaLivre(String comanda) async {
  try {
    final r = await http
        .get(Uri.parse('${Urls.urlApiAzure}Proxy/ConsultaComanda/'
            '?urlBratter=${Uri.encodeComponent(Urls.urlApiBratter)}'
            '&tokenBratter=${GlobalKeys.tokenBratter}&idComanda=$comanda'))
        .timeout(const Duration(seconds: 20));
    if (r.statusCode != 200) return false;
    final j = jsonDecode(r.body);
    final status = j['Status']?.toString();
    final valor = (j['VlrComanda'] as num?)?.toDouble() ?? 0;
    return valor == 0 && (status == '00' || status == '01');
  } catch (_) {
    return false;
  }
}
