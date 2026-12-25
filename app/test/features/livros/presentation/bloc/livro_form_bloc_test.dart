import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/autor.dart';
import 'package:biblioteca/features/livros/domain/entities/dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';
import 'package:biblioteca/features/livros/domain/usecases/obter_dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/usecases/obter_generos.dart';
import 'package:biblioteca/features/livros/domain/entities/livro_ja_existe.dart';
import 'package:biblioteca/features/livros/domain/usecases/registar_livro.dart';
import 'package:biblioteca/features/livros/domain/usecases/sugerir_autores.dart';
import 'package:biblioteca/features/livros/presentation/bloc/livro_form_bloc.dart';

class MockObterGeneros extends Mock implements ObterGeneros {}

class MockRegistarLivro extends Mock implements RegistarLivro {}

class MockObterDadosIsbn extends Mock implements ObterDadosIsbn {}

class MockSugerirAutores extends Mock implements SugerirAutores {}

void main() {
  late MockObterGeneros obterGeneros;
  late MockRegistarLivro registarLivro;
  late MockObterDadosIsbn obterDadosIsbn;
  late MockSugerirAutores sugerirAutores;

  const generos = [Genero(id: 1, nome: 'Romance'), Genero(id: 2, nome: 'Policial')];
  const livro = Livro(
    isbn: '9789720046710',
    titulo: 'Ensaio sobre a Cegueira',
    autores: [Autor(nome: 'José Saramago')],
    generos: [Genero(id: 1, nome: 'Romance')],
  );
  const pronto = LivroFormState(estado: LivroFormEstado.pronto, generos: generos);

  setUpAll(() => registerFallbackValue(livro));
  setUp(() {
    obterGeneros = MockObterGeneros();
    registarLivro = MockRegistarLivro();
    obterDadosIsbn = MockObterDadosIsbn();
    sugerirAutores = MockSugerirAutores();
  });

  LivroFormBloc criar() => LivroFormBloc(
        obterGeneros: obterGeneros,
        obterDadosIsbn: obterDadosIsbn,
        registarLivro: registarLivro,
        sugerirAutores: sugerirAutores,
      );

  test('começa no estado inicial, sem géneros', () {
    expect(criar().state, const LivroFormState());
  });

  group('LivroFormIniciado', () {
    blocTest<LivroFormBloc, LivroFormState>(
      'carrega os géneros e fica pronto',
      setUp: () => when(() => obterGeneros()).thenAnswer((_) async => generos),
      build: criar,
      act: (bloc) => bloc.add(const LivroFormIniciado()),
      expect: () => const [
        LivroFormState(estado: LivroFormEstado.aCarregarGeneros),
        pronto,
      ],
    );

    blocTest<LivroFormBloc, LivroFormState>(
      'sem rede: mostra a mensagem do Failure',
      setUp: () => when(() => obterGeneros()).thenThrow(Failure.semRede),
      build: criar,
      act: (bloc) => bloc.add(const LivroFormIniciado()),
      expect: () => [
        const LivroFormState(estado: LivroFormEstado.aCarregarGeneros),
        LivroFormState(estado: LivroFormEstado.falhou, mensagemErro: Failure.semRede.mensagem),
      ],
    );
  });

  group('LivroFormIsbnSubmetido', () {
    const consultar = LivroFormState(estado: LivroFormEstado.aConsultarIsbn, generos: generos);
    DadosIsbn dados({bool encontrado = true, List<String> indisponiveis = const []}) => DadosIsbn(
          isbn: '9789720046710',
          encontrado: encontrado,
          titulos: encontrado
              ? const [OpcaoCampo(valor: 'Ensaio sobre a Cegueira', fontes: ['Open Library'])]
              : const [],
          indisponiveis: indisponiveis,
          obtidoEm: DateTime(2026),
        );

    blocTest<LivroFormBloc, LivroFormState>(
      'CA-07.1: mostra os valores das fontes, sem aviso',
      setUp: () => when(() => obterDadosIsbn(any())).thenAnswer((_) async => dados()),
      build: criar,
      seed: () => pronto,
      act: (bloc) => bloc.add(const LivroFormIsbnSubmetido('9789720046710')),
      expect: () => [
        consultar,
        LivroFormState(estado: LivroFormEstado.pronto, generos: generos, dadosIsbn: dados()),
      ],
    );

    blocTest<LivroFormBloc, LivroFormState>(
      'CA-07.4: "Google Books indisponível"',
      setUp: () => when(() => obterDadosIsbn(any()))
          .thenAnswer((_) async => dados(indisponiveis: ['Google Books'])),
      build: criar,
      seed: () => pronto,
      act: (bloc) => bloc.add(const LivroFormIsbnSubmetido('9789720046710')),
      expect: () => [
        consultar,
        LivroFormState(
          estado: LivroFormEstado.pronto,
          generos: generos,
          dadosIsbn: dados(indisponiveis: ['Google Books']),
          aviso: 'Google Books indisponível',
        ),
      ],
    );

    blocTest<LivroFormBloc, LivroFormState>(
      'CA-07.5: nenhuma fonte conhece o ISBN',
      setUp: () =>
          when(() => obterDadosIsbn(any())).thenAnswer((_) async => dados(encontrado: false)),
      build: criar,
      seed: () => pronto,
      act: (bloc) => bloc.add(const LivroFormIsbnSubmetido('9789720046710')),
      expect: () => [
        consultar,
        LivroFormState(
          estado: LivroFormEstado.pronto,
          generos: generos,
          dadosIsbn: dados(encontrado: false),
          aviso: LivroFormBloc.naoEncontrado,
        ),
      ],
    );

    blocTest<LivroFormBloc, LivroFormState>(
      'falha a consulta: fica pronto para preencher à mão',
      setUp: () => when(() => obterDadosIsbn(any())).thenThrow(Failure.semRede),
      build: criar,
      seed: () => pronto,
      act: (bloc) => bloc.add(const LivroFormIsbnSubmetido('9789720046710')),
      expect: () => [
        consultar,
        LivroFormState(
          estado: LivroFormEstado.pronto,
          generos: generos,
          aviso: Failure.semRede.mensagem,
        ),
      ],
    );
  });

  group('extras do WP#2', () {
    blocTest<LivroFormBloc, LivroFormState>(
      'RN-07.5: mostra os autores parecidos que já existem',
      setUp: () => when(() => sugerirAutores(any()))
          .thenAnswer((_) async => const [Autor(id: 3, nome: 'J.R.R. Tolkien')]),
      build: criar,
      seed: () => pronto,
      act: (bloc) => bloc.add(const LivroFormAutorEscrito('Tolkien, J. R. R.')),
      expect: () => const [
        LivroFormState(
          estado: LivroFormEstado.pronto,
          generos: generos,
          sugestoesAutores: [Autor(id: 3, nome: 'J.R.R. Tolkien')],
        ),
      ],
    );

    blocTest<LivroFormBloc, LivroFormState>(
      'CA-06.4: ISBN repetido indica o livro que já existe',
      setUp: () => when(() => registarLivro(any()))
          .thenThrow(LivroJaExiste(isbn: '9789720046710', titulo: 'Ensaio sobre a Cegueira')),
      build: criar,
      seed: () => pronto,
      act: (bloc) => bloc.add(const LivroFormSubmetido(livro)),
      expect: () => const [
        LivroFormState(estado: LivroFormEstado.aEnviar, generos: generos),
        LivroFormState(
          estado: LivroFormEstado.falhou,
          generos: generos,
          mensagemErro: 'Já existe um livro com este ISBN: "Ensaio sobre a Cegueira".',
          isbnExistente: '9789720046710',
        ),
      ],
    );
  });

  group('LivroFormSubmetido', () {
    blocTest<LivroFormBloc, LivroFormState>(
      'regista o livro e guarda o resultado',
      setUp: () => when(() => registarLivro(any())).thenAnswer((_) async => livro),
      build: criar,
      seed: () => pronto,
      act: (bloc) => bloc.add(const LivroFormSubmetido(livro)),
      expect: () => const [
        LivroFormState(estado: LivroFormEstado.aEnviar, generos: generos),
        LivroFormState(estado: LivroFormEstado.registado, generos: generos, livroRegistado: livro),
      ],
      verify: (_) => verify(() => registarLivro(livro)).called(1),
    );

    blocTest<LivroFormBloc, LivroFormState>(
      'ISBN repetido: mostra a mensagem e mantém os géneros',
      setUp: () => when(() => registarLivro(any()))
          .thenThrow(const Failure('Já existe um livro com este ISBN.')),
      build: criar,
      seed: () => pronto,
      act: (bloc) => bloc.add(const LivroFormSubmetido(livro)),
      expect: () => const [
        LivroFormState(estado: LivroFormEstado.aEnviar, generos: generos),
        LivroFormState(
          estado: LivroFormEstado.falhou,
          generos: generos,
          mensagemErro: 'Já existe um livro com este ISBN.',
        ),
      ],
    );

    blocTest<LivroFormBloc, LivroFormState>(
      'erro inesperado: nunca mostra o erro técnico',
      setUp: () => when(() => registarLivro(any())).thenThrow(StateError('bug')),
      build: criar,
      seed: () => pronto,
      act: (bloc) => bloc.add(const LivroFormSubmetido(livro)),
      expect: () => [
        const LivroFormState(estado: LivroFormEstado.aEnviar, generos: generos),
        LivroFormState(
          estado: LivroFormEstado.falhou,
          generos: generos,
          mensagemErro: Failure.inesperado.mensagem,
        ),
      ],
    );

    blocTest<LivroFormBloc, LivroFormState>(
      'depois de um erro, tentar de novo limpa a mensagem',
      setUp: () => when(() => registarLivro(any())).thenAnswer((_) async => livro),
      build: criar,
      seed: () => const LivroFormState(
        estado: LivroFormEstado.falhou,
        generos: generos,
        mensagemErro: 'Escreva o título do livro.',
      ),
      act: (bloc) => bloc.add(const LivroFormSubmetido(livro)),
      expect: () => const [
        LivroFormState(estado: LivroFormEstado.aEnviar, generos: generos),
        LivroFormState(estado: LivroFormEstado.registado, generos: generos, livroRegistado: livro),
      ],
    );

    blocTest<LivroFormBloc, LivroFormState>(
      'enquanto envia, ignora um segundo Guardar',
      setUp: () => when(() => registarLivro(any())).thenAnswer((_) async => livro),
      build: criar,
      seed: () => const LivroFormState(estado: LivroFormEstado.aEnviar, generos: generos),
      act: (bloc) => bloc.add(const LivroFormSubmetido(livro)),
      expect: () => const <LivroFormState>[],
      verify: (_) => verifyNever(() => registarLivro(any())),
    );
  });
}
