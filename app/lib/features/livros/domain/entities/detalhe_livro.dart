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
  const DetalheLivro({required this.livro, required this.disponiveis, this.copiaDe});

  final Livro livro;
  final int disponiveis;

  /// Sem rede: a hora da cópia local que está a ser mostrada (null = dados do servidor).
  final DateTime? copiaDe;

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

  /// Um nº novo vem do servidor (Realtime): deixa de ser uma cópia local.
  DetalheLivro copyWith({int? disponiveis}) => DetalheLivro(
        livro: livro,
        disponiveis: disponiveis ?? this.disponiveis,
        copiaDe: disponiveis == null ? copiaDe : null,
      );

  @override
  List<Object?> get props => [livro, disponiveis, copiaDe];
}
