import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:webapp_pedido_mesa/core/atualizacao/recarregar.dart';

/// Campo no doc Filial/{filialId}: true tira o site do ar para a filial
const campoSiteBloqueado = 'siteBloqueado';

bool filialBloqueada(Map<String, dynamic> dados) =>
    dados[campoSiteBloqueado] == true;

StreamSubscription? _escuta;

/// Escuta o doc da filial: se o bloqueio mudar (bloqueou ou liberou),
/// recarrega a página na hora, até no meio de um pedido
void escutarBloqueioDaFilial(String filialId, bool bloqueadaAgora) {
  _escuta?.cancel();
  _escuta = FirebaseFirestore.instance
      .collection('Filial')
      .doc(filialId)
      .snapshots()
      .listen((doc) {
    if (filialBloqueada(doc.data() ?? {}) != bloqueadaAgora) {
      recarregarPagina();
    }
  }, onError: (_) {});
}

class SiteBloqueadoApp extends StatelessWidget {
  const SiteBloqueadoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.block_rounded, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'Cardápio indisponível no momento',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
