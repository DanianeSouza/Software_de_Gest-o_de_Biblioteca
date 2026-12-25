import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/exemplar.dart';
import 'package:biblioteca/features/livros/domain/repositories/exemplar_repository.dart';

/// Casos de uso dos exemplares (US9, RF-09). As regras ficam no servidor (0008);
/// aqui só se evita enviar pedidos que já se sabe que vão falhar.

class ObterExemplares {
  const ObterExemplares(this.repository);
  final ExemplarRepository repository;

  Future<List<Exemplar>> call(String isbn) => repository.obterExemplares(isbn);
}

class RegistarExemplar {
  const RegistarExemplar(this.repository);
  final ExemplarRepository repository;

  /// Devolve o código gerado (RN-09.1).
  Future<String> call(String isbn, EstadoConservacao conservacao) =>
      repository.registar(isbn, conservacao);
}

class RetirarExemplar {
  const RetirarExemplar(this.repository);
  final ExemplarRepository repository;

  static const semMotivo = Failure('Indique o motivo.');

  /// Devolve o nº de reservas em espera que ficam sem exemplares (CA-09.9).
  Future<int> call(String codigo, String motivo) async {
    final limpo = motivo.trim();
    if (limpo.isEmpty) throw semMotivo;
    return repository.retirar(codigo, limpo);
  }
}

class ReporExemplar {
  const ReporExemplar(this.repository);
  final ExemplarRepository repository;

  Future<void> call(String codigo, EstadoConservacao conservacao) =>
      repository.repor(codigo, conservacao);
}
