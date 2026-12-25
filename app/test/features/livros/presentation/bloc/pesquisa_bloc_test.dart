import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/entities/livro_resumo.dart';
import 'package:biblioteca/features/livros/domain/entities/resultado_pesquisa.dart';
import 'package:biblioteca/features/livros/domain/usecases/obter_generos.dart';
import 'package:biblioteca/features/livros/domain/usecases/pesquisar_livros.dart';
import 'package:biblioteca/features/livros/presentation/bloc/pesquisa_bloc.dart';

class MockPesquisarLivros extends Mock implements PesquisarLivros {}

class MockObterGeneros extends Mock implements ObterGeneros {}

void main() {
  late MockPesquisarLivros pesquisar;
  late MockObterGeneros obterGeneros;

  const generos = [Genero(id: 12, nome: 'Policial')];
  const lusiadas = LivroResumo(isbn: '9789722525756', titulo: 'Os Lusíadas');
  const maias = LivroResumo(isbn: '9789720049575', titulo: 'Os Maias');
  const crime = LivroResumo(isbn: '9780007119318', titulo: 'Um Crime no Expresso do Oriente');

  void responde(ResultadoPesquisa Function(Invocation) resposta) {
    when(() => pesquisar(
          texto: any(named: 'texto'),
          generoId: any(named: 'generoId'),
          pagina: any(named: 'pagina'),
        )).thenAnswer((i) async => resposta(i));
  }

  setUp(() {
    pesquisar = MockPesquisarLivros();
    obterGeneros = MockObterGeneros();
  });

  PesquisaBloc criar() => PesquisaBloc(pesquisarLivros: pesquisar, obterGeneros: obterGeneros);

  blocTest<PesquisaBloc, PesquisaState>(
    'ao abrir: carrega os géneros e mostra o catálogo',
    setUp: () {
      when(() => obterGeneros()).thenAnswer((_) async => generos);
      responde((_) => const PaginaLivros(livros: [lusiadas, maias], temMais: false));
    },
    build: criar,
    act: (bloc) => bloc.add(const PesquisaIniciada()),
    expect: () => const [
      PesquisaState(generos: generos),
      PesquisaState(estado: PesquisaEstado.aPesquisar, generos: generos),
      PesquisaState(estado: PesquisaEstado.resultados, generos: generos, livros: [lusiadas, maias]),
    ],
  );

  blocTest<PesquisaBloc, PesquisaState>(
    'CA-11.4: texto + género',
    setUp: () => responde((_) => const PaginaLivros(livros: [crime], temMais: false)),
    build: criar,
    act: (bloc) => bloc.add(const PesquisaPedida(texto: 'Christie', generoId: 12)),
    expect: () => const [
      PesquisaState(estado: PesquisaEstado.aPesquisar, texto: 'Christie', generoId: 12),
      PesquisaState(
        estado: PesquisaEstado.resultados,
        texto: 'Christie',
        generoId: 12,
        livros: [crime],
      ),
    ],
    verify: (_) => verify(() => pesquisar(texto: 'Christie', generoId: 12, pagina: 0)).called(1),
  );

  blocTest<PesquisaBloc, PesquisaState>(
    'sem rede: mostra a cópia local e a hora',
    setUp: () => responde(
      (_) => PaginaLivros(livros: const [lusiadas], temMais: false, copiaDe: DateTime(2026, 12, 25)),
    ),
    build: criar,
    act: (bloc) => bloc.add(const PesquisaPedida(texto: 'lusiadas')),
    expect: () => [
      const PesquisaState(estado: PesquisaEstado.aPesquisar, texto: 'lusiadas'),
      PesquisaState(
        estado: PesquisaEstado.resultados,
        texto: 'lusiadas',
        livros: const [lusiadas],
        copiaDe: DateTime(2026, 12, 25),
      ),
    ],
  );

  blocTest<PesquisaBloc, PesquisaState>(
    'CA-11.6: sem resultados',
    setUp: () => responde((_) => const PaginaLivros(livros: [], temMais: false)),
    build: criar,
    act: (bloc) => bloc.add(const PesquisaPedida(texto: 'xyzzy')),
    expect: () => const [
      PesquisaState(estado: PesquisaEstado.aPesquisar, texto: 'xyzzy'),
      PesquisaState(estado: PesquisaEstado.semResultados, texto: 'xyzzy'),
    ],
  );

  blocTest<PesquisaBloc, PesquisaState>(
    'CA-11.7: um ISBN abre o detalhe',
    setUp: () => responde((_) => const IsbnPesquisado('9780306406157')),
    build: criar,
    act: (bloc) => bloc.add(const PesquisaPedida(texto: '0-306-40615-2')),
    expect: () => const [
      PesquisaState(estado: PesquisaEstado.aPesquisar, texto: '0-306-40615-2'),
      PesquisaState(
        estado: PesquisaEstado.abrirDetalhe,
        texto: '0-306-40615-2',
        isbnDetalhe: '9780306406157',
      ),
    ],
  );

  blocTest<PesquisaBloc, PesquisaState>(
    'CA-11.5: ao descer, junta a página seguinte',
    setUp: () => responde((_) => const PaginaLivros(livros: [crime], temMais: false)),
    build: criar,
    seed: () => const PesquisaState(
      estado: PesquisaEstado.resultados,
      livros: [lusiadas, maias],
      temMais: true,
    ),
    act: (bloc) => bloc.add(const PesquisaMaisPedida()),
    expect: () => const [
      PesquisaState(estado: PesquisaEstado.aCarregarMais, livros: [lusiadas, maias], temMais: true),
      PesquisaState(
        estado: PesquisaEstado.resultados,
        livros: [lusiadas, maias, crime],
        pagina: 1,
      ),
    ],
    verify: (_) => verify(() => pesquisar(texto: '', generoId: null, pagina: 1)).called(1),
  );

  blocTest<PesquisaBloc, PesquisaState>(
    'sem mais páginas: não volta a pedir',
    build: criar,
    seed: () => const PesquisaState(estado: PesquisaEstado.resultados, livros: [lusiadas]),
    act: (bloc) => bloc.add(const PesquisaMaisPedida()),
    expect: () => const <PesquisaState>[],
  );

  blocTest<PesquisaBloc, PesquisaState>(
    'sem rede: mostra a mensagem',
    setUp: () => when(() => pesquisar(
          texto: any(named: 'texto'),
          generoId: any(named: 'generoId'),
          pagina: any(named: 'pagina'),
        )).thenThrow(Failure.semRede),
    build: criar,
    act: (bloc) => bloc.add(const PesquisaPedida(texto: 'lusiadas')),
    expect: () => [
      const PesquisaState(estado: PesquisaEstado.aPesquisar, texto: 'lusiadas'),
      PesquisaState(
        estado: PesquisaEstado.falhou,
        texto: 'lusiadas',
        mensagemErro: Failure.semRede.mensagem,
      ),
    ],
  );

  blocTest<PesquisaBloc, PesquisaState>(
    'falha ao carregar mais: os resultados ficam',
    setUp: () => when(() => pesquisar(
          texto: any(named: 'texto'),
          generoId: any(named: 'generoId'),
          pagina: any(named: 'pagina'),
        )).thenThrow(Failure.semRede),
    build: criar,
    seed: () => const PesquisaState(
      estado: PesquisaEstado.resultados,
      livros: [lusiadas],
      temMais: true,
    ),
    act: (bloc) => bloc.add(const PesquisaMaisPedida()),
    expect: () => [
      const PesquisaState(estado: PesquisaEstado.aCarregarMais, livros: [lusiadas], temMais: true),
      PesquisaState(
        estado: PesquisaEstado.resultados,
        livros: const [lusiadas],
        temMais: true,
        mensagemErro: Failure.semRede.mensagem,
      ),
    ],
  );
}
