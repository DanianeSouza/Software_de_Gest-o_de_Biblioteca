import 'package:biblioteca/features/livros/domain/entities/autor.dart';
import 'package:biblioteca/features/livros/domain/repositories/livro_repository.dart';

/// Caso de uso: autores que já existem com um nome parecido (RN-07.5), para não
/// criar o mesmo autor duas vezes ("Tolkien, J. R. R." e "J.R.R. Tolkien").
class SugerirAutores {
  const SugerirAutores(this.repository);

  final LivroRepository repository;

  /// Menos de 3 letras não chega para comparar.
  Future<List<Autor>> call(String nome) async {
    final limpo = nome.trim();
    if (limpo.length < 3) return const [];
    return repository.sugerirAutores(limpo);
  }
}
