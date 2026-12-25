/// Cópias locais da informação relevante, para consultar sem rede (CL-83, RNF-R06, AD7).
///
/// Não há escritas locais nem sincronização posterior: a app só guarda o que já
/// recebeu do servidor e mostra-o, com a hora, quando não há ligação.
abstract class CacheLocal {
  /// Guarda (ou substitui) o JSON desta chave, com a hora atual.
  Future<void> guardar(String chave, Object? json);

  /// A cópia guardada desta chave, ou null se não houver.
  Future<EntradaCache?> ler(String chave);
}

/// Uma cópia guardada e a hora em que foi guardada.
class EntradaCache {
  const EntradaCache({required this.json, required this.guardadoEm});

  final Object? json;
  final DateTime guardadoEm;
}

/// "Sem ligação. A mostrar os dados guardados às 20:10 de 25/12."
String avisoCopiaLocal(DateTime guardadoEm) {
  String dois(int n) => n.toString().padLeft(2, '0');
  final h = guardadoEm.toLocal();
  return 'Sem ligação. A mostrar os dados guardados às '
      '${dois(h.hour)}:${dois(h.minute)} de ${dois(h.day)}/${dois(h.month)}.';
}
