import 'package:equatable/equatable.dart';

import 'package:biblioteca/features/livros/domain/entities/livro.dart';

/// O botão principal do detalhe, para quem não é bibliotecário (RF-10).
enum AcaoLivro {
  /// Sem sessão: "Entrar para requisitar" (CA-10.6)
  entrarParaRequisitar,

  /// Há exemplares disponíveis (CA-10.1)
  requisitar,

  /// Todos emprestados ou fora de circulação (CA-10.2)
  reservar,
}

/// O detalhe de um livro (US10): os dados e só o nº de exemplares disponíveis.
/// Os códigos dos exemplares só o bibliotecário os vê, na gestão de exemplares (RN-10.2).
class DetalheLivro extends Equatable {
  const DetalheLivro({required this.livro, required this.disponiveis});

  final Livro livro;
  final int disponiveis;

  AcaoLivro acao({required bool comSessao}) {
    if (!comSessao) return AcaoLivro.entrarParaRequisitar;
    return disponiveis > 0 ? AcaoLivro.requisitar : AcaoLivro.reservar;
  }

  /// "1 disponível", "2 disponíveis", "Nenhum disponível".
  String get textoDisponiveis => switch (disponiveis) {
        0 => 'Nenhum disponível',
        1 => '1 disponível',
        _ => '$disponiveis disponíveis',
      };

  DetalheLivro copyWith({int? disponiveis}) =>
      DetalheLivro(livro: livro, disponiveis: disponiveis ?? this.disponiveis);

  @override
  List<Object?> get props => [livro, disponiveis];
}
