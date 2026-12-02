class ItemModel {
  int? id;
  String? idFilial;
  int? idCategoriaFilial;
  int? idProduto;
  String? plu;
  String? desProduto;
  String? descricaoProduto;
  String? desIpImpressora;
  bool? apiPropria;
  String? dataCriacao;
  String? dataAtualizacao;
  String? desCategoria;
  final double? preco;
  String? produtoId;
  String? detalhes;
  String? tipoProduto;
  int? quantidade;
  double? peso;
  String? imageUrl;
  List<ItemObsModel>? obs;
  double? discountpreco;
  int? codigoBarras;
  String? categoria;
  String? subCategorias;
  bool? pesavel;
  int? quantidadeDisponivel;
  bool? ativo;

  /// Acréscimos escolhidos (Dashboard): vão para a comanda como itens
  /// próprios, logo abaixo do produto
  List<AcrescimoEscolhido> acrescimos;

  /// Opções do produto como vieram da Bratter (o carrinho guarda só as
  /// escolhidas); usadas para reabrir o produto e editar
  List<ItemObsModel>? obsOriginais;

  /// Pizza meio a meio: a 2ª metade (outra MEIA). No carrinho é um item só;
  /// na comanda vira as duas MEIAS, cada uma com o seu preço.
  ItemModel? outraMetade;

  /// Nome mostrado no carrinho (ex.: "Pizza meio a meio · Atum / Calabresa")
  String? titulo;

  String get nomeExibicao {
    final nome = titulo ?? (desProduto ?? '');
    return porPeso && (peso ?? 0) > 0 ? '$nome · ${textoPeso(peso!)}' : nome;
  }

  /// Vendido por peso (ex.: "BOLO PLACA BRIGADEIRO KG"): o preço é do kg e o
  /// cliente escolhe quanto quer
  bool get porPeso =>
      pesavel == true ||
      RegExp(r'(^|\s)KG$').hasMatch((desProduto ?? '').trim().toUpperCase());

  /// Quantos kg (produto por peso com peso escolhido); senão 1
  double get kg => porPeso && (peso ?? 0) > 0 ? peso! : 1;

  /// O que vai para a comanda: o produto e, na meio a meio, a 2ª metade
  List<ItemModel> get partes => [this, if (outraMetade != null) outraMetade!];

  /// Preço do produto + acréscimos (por unidade), com a 2ª metade
  double get precoComAcrescimos =>
      (preco ?? 0) * kg +
      acrescimos.fold(0.0, (t, a) => t + a.preco) +
      (outraMetade?.precoComAcrescimos ?? 0);

  ItemModel({
    this.id,
    this.idFilial,
    this.idCategoriaFilial,
    this.idProduto,
    this.plu,
    this.desProduto,
    this.descricaoProduto,
    this.desIpImpressora,
    this.apiPropria,
    this.dataCriacao,
    this.dataAtualizacao,
    this.desCategoria,
    this.preco,
    this.produtoId,
    this.detalhes,
    this.tipoProduto,
    this.quantidade,
    this.peso,
    this.imageUrl,
    this.discountpreco,
    this.codigoBarras,
    this.categoria,
    this.subCategorias,
    this.pesavel = false,
    this.quantidadeDisponivel,
    this.ativo,
    this.obs,
    this.acrescimos = const [],
    this.obsOriginais,
    this.outraMetade,
    this.titulo,
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    return ItemModel(
      id: json['id'],
      idFilial: json['idFilial'],
      idCategoriaFilial: json['idCategoriaFilial'],
      idProduto: json['idProduto'],
      plu: json['plu'],
      desProduto: json['desProduto'],
      descricaoProduto: json['descricaoProduto'],
      desIpImpressora: json['desIpImpressora'],
      apiPropria: json['apiPropria'],
      dataCriacao: json['dataCriacao'],
      dataAtualizacao: json['dataAtualizacao'],
      desCategoria: json['desCategoria'],
      preco: null,
      produtoId: null,
      detalhes: null,
      tipoProduto: null,
      quantidade: null,
      peso: null,
      // ADICIONEI AQUI A IMAGEM VINDO DA NOSSA API
      imageUrl: json['imagemProduto'],
      discountpreco: null,
      codigoBarras: null,
      categoria: null,
      subCategorias: null,
      pesavel: null,
      quantidadeDisponivel: json['quantidadeDisponivel'],
      ativo: json['ativo'],
      obs: (json['Obs'] as List?)
              ?.map((obsJson) => ItemObsModel.fromJson(obsJson))
              .toList() ??
          [],
    );
  }
  ItemModel copyWith({
    double? preco,
    List<ItemObsModel>? obs,
    List<AcrescimoEscolhido>? acrescimos,
    List<ItemObsModel>? obsOriginais,
    ItemModel? outraMetade,
    String? titulo,
    double? peso,
  }) {
    return ItemModel(
      id: id,
      idFilial: idFilial,
      idCategoriaFilial: idCategoriaFilial,
      idProduto: idProduto,
      plu: plu,
      desProduto: desProduto,
      descricaoProduto: descricaoProduto,
      desIpImpressora: desIpImpressora,
      apiPropria: apiPropria,
      dataCriacao: dataCriacao,
      dataAtualizacao: dataAtualizacao,
      desCategoria: desCategoria,
      preco: preco ?? this.preco,
      imageUrl: imageUrl,
      quantidadeDisponivel: quantidadeDisponivel,
      ativo: ativo,
      obs: obs ?? this.obs,
      acrescimos: acrescimos ?? this.acrescimos,
      obsOriginais: obsOriginais ?? this.obsOriginais,
      outraMetade: outraMetade ?? this.outraMetade,
      titulo: titulo ?? this.titulo,
      peso: peso ?? this.peso,
      pesavel: pesavel,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'produtoId': produtoId,
      'nome': desProduto,
      'imageUrl': imageUrl,
      'detalhes': detalhes,
      'preco': preco,
      'discountpreco': discountpreco,
      'tipoProduto': tipoProduto,
      'peso': peso,
      'quantidade': quantidade,
    };
  }
}

/// "500 g" ou "1,5 kg"
String textoPeso(double kg) {
  if (kg < 1) return '${(kg * 1000).round()} g';
  final t = kg.toStringAsFixed(kg == kg.roundToDouble() ? 0 : 3);
  return '${t.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '').replaceAll('.', ',')} kg';
}

/// Acréscimo escolhido no produto (ex.: "Queijo extra"), com o preço da
/// Bratter
class AcrescimoEscolhido {
  const AcrescimoEscolhido({
    required this.plu,
    required this.nome,
    required this.preco,
    this.id,
  });

  /// id do acréscimo na Dashboard (dois acréscimos podem ter o mesmo PLU,
  /// ex.: "Leite de aveia" e "Leite zero lactose")
  final int? id;
  final String plu;
  final String nome;
  final double preco;

  /// Acréscimo sem preço (Dashboard: "só observação", PLU "OBS"): não é
  /// produto, vai como observação do próprio item na comanda
  bool get soObservacao => plu.trim().toUpperCase() == 'OBS';

  /// Identifica o acréscimo: pelo id da Dashboard (vários podem ter o mesmo
  /// PLU); sem id, pelo PLU (e nome, nos "só observação")
  String get chave =>
      id != null ? 'ID:$id' : (soObservacao ? 'OBS:$nome' : plu);

  /// Observação na comanda (a comanda guarda só 30 letras)
  String get observacao {
    final t = soObservacao ? nome.trim() : '+ $nome'.trim();
    return t.length <= 30 ? t : t.substring(0, 30);
  }
}

class ItemObsModel {
  final String tipo;
  String titulo;
  final double preco;
  int pluAdd;
  final int ordem;
  String? modificador;

  ItemObsModel(
      {required this.tipo,
      required this.titulo,
      required this.preco,
      required this.pluAdd,
      required this.ordem,
      this.modificador});
  ItemObsModel copyWith({
    String? tipo,
    String? titulo,
    double? preco,
    int? pluAdd,
    int? ordem,
    String? modificador,
    bool clearModificador = false, // ← ADICIONE ESTA LINHA
  }) {
    return ItemObsModel(
      tipo: tipo ?? this.tipo,
      titulo: titulo ?? this.titulo,
      preco: preco ?? this.preco,
      pluAdd: pluAdd ?? this.pluAdd,
      ordem: ordem ?? this.ordem,
      modificador: clearModificador
          ? null
          : (modificador ?? this.modificador), // ← MODIFIQUE ESTA LINHA
    );
  }
  // PARA O FIRESTORE

  Map<String, dynamic> toMap() {
    return {
      'tipo': tipo,
      'titulo': titulo,
      'preco': preco,
      'pluAdd': pluAdd,
      'ordem': ordem,
      if (modificador != null) 'modificador': modificador,
    };
  }

  factory ItemObsModel.fromJson(Map<String, dynamic> json) {
    return ItemObsModel(
        tipo: json['tipo'],
        titulo: json['titulo'],
        preco: json['preco'],
        pluAdd: json['pluAdd'],
        ordem: json['ordem'],
        modificador: json['Modificador']);
  }
}

//// to criando essa model so para a gente pegar as info preço e obs e concatrenar com a nossa lista de produtos do azure
class ProdutoInfo {
  final double? preco;
  final List<ItemObsModel> obs;

  ProdutoInfo({this.preco, this.obs = const []});
}
