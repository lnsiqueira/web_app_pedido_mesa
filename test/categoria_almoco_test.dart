import 'package:flutter_test/flutter_test.dart';
import 'package:webapp_pedido_mesa/services/cardapio_service.dart';

void main() {
  test('categoria "Hora almoço" (11:30 às 15:30) fica de fora', () {
    bool almoco(String? i, String? f) =>
        CardapioService.ehCategoriaAlmoco({'horaInicio': i, 'horaFim': f});
    expect(almoco('11:30:00', '15:30:00'), isTrue);
    expect(almoco('11:30', '15:30'), isTrue);
    // dia todo, sem horário ou outro horário: aparece
    expect(almoco('00:00:00', '23:59:59'), isFalse);
    expect(almoco(null, null), isFalse);
    expect(almoco('18:00:00', '23:59:00'), isFalse);
    expect(almoco('11:30:00', '23:59:00'), isFalse);
  });
}
