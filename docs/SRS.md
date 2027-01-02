# Especificação de Requisitos de Software

## Software de Gestão de Biblioteca

| **Unidade curricular** | Computação Móvel |
| ---------------------- | ---------------- |
| **Grupo** | 1 |
| **Docente** | Carlos Alves |

**Elementos do grupo**

| Número | Nome | Work package |
| ------ | ---- | ------------ |
| 2025055 | Daniane Souza | WP#2 — Livros e exemplares · Team Leader |
| 2025057 | Daniel Souza | WP#4 — Avaliações · Design |
| 2025001 | Diogo Santos | WP#1 — Leitores · Segurança |
| 2025132 | Guilherme Gomes | WP#3 — Empréstimos e reservas · Base de Dados |
| — | Todo o grupo | WP#5 — Notificações (bónus) |

**Histórico de alterações**

| Versão | Autor | Descrição | Data |
|---|---|---|---|
| 1 | Daniane Souza | Versão inicial: reúne a análise da Parte 1 no template do docente | 29/11/2026 |
| 2 | Daniane Souza | Descrições dos casos de uso no formato dos slides *Requisitos e Modelação*; diagrama de casos de uso com «extend» e US derivadas; modelo de domínio e relacional coerentes (Reserva–Exemplar, motivo de retirada, máximo de reservas); devolução com dano numa só transação | 05/12/2026 |
| 3 | Daniane Souza | Revisões do grupo e do professor: RF dos WP#2, WP#3 e WP#5 completados; casos de uso com a US associada e sem paginação; RF sem cenários (o fluxo fica no caso de uso); RNF simplificados (47); modelo de domínio sem a classe Utilizador e Regulamento ligado ao Empréstimo; notação dos diagramas de sequência | 09/12/2026 |
| 4 | Daniane Souza | Respostas do cliente às clarificações: sem levantamento (o empréstimo começa no pedido e a reserva passa sozinha a empréstimo); multa de 0,15 €/dia, sem máximo, registada desde o 1.º dia de atraso; 3 empréstimos e 3 reservas; prolongamento até 30 dias; livro com vários géneros; exemplar em mau estado emprestável; código do exemplar automático; ISBN corrigível; avaliação a partir do empréstimo, sem filtro automático; menores sem verificação de idade. Atualizados o domínio, o modelo relacional, os casos de uso, os RF, os RNF e os diagramas de sequência | 11/12/2026 |

---

## Índice

1. [Introdução](#1-introdução)
   1. [Âmbito](#11-âmbito)
   2. [Problema](#12-problema)
   3. [Referências](#13-referências)
2. [Atores](#2-atores)
3. [Casos de Uso e Funcionalidades do Sistema](#3-casos-de-uso-e-funcionalidades-do-sistema)
4. [Modelo Conceptual de Domínio](#4-modelo-conceptual-de-domínio)
5. [Interfaces](#5-interfaces)
6. [Modelo Relacional de Dados](#6-modelo-relacional-de-dados)
7. [Atributos de Qualidade (FURPS+)](#7-atributos-de-qualidade-furps)
8. [Outros Requisitos](#8-outros-requisitos)
9. [Arquitetura da Aplicação](#9-arquitetura-da-aplicação)
10. [Utilização de Inteligência Artificial](#10-utilização-de-inteligência-artificial)
11. [Apêndice](#11-apêndice)

---

## 1. Introdução

Este documento especifica os requisitos da aplicação móvel **Software de Gestão de Biblioteca**, desenvolvida para a Biblioteca Municipal no âmbito da UC de Computação Móvel (2026/2027). Destina-se ao docente (no papel de cliente e avaliador) e aos elementos do grupo, que o usam como referência para o desenho, a implementação e os testes.

O documento segue a ordem do template do docente: primeiro o contexto (âmbito, problema, atores), depois o comportamento do sistema (casos de uso e requisitos funcionais), a estrutura da informação (modelo de domínio e modelo relacional), as qualidades (FURPS+) e, por fim, a arquitetura.

**Convenções**

| Prefixo | Significado | Exemplo |
|---|---|---|
| `US` | User story do enunciado (US1–US27) ou derivada do texto (US-E1–US-E6) | US12 |
| `UC` | Caso de uso | UC14 — Requisitar livro |
| `RF-xx` | Requisito funcional (o número coincide com a US: RF-12 ↔ US12) | RF-12 |
| `RN-xx.n` | Regra de negócio do requisito funcional `RF-xx` | RN-12.3 |
| `CA-xx.n` | Critério de aceitação do requisito funcional `RF-xx` | CA-12.1 |
| `RNF-<cat><nn>` | Requisito não funcional (F, U, R, P, S, D, I, IF, FI) | RNF-R01 |
| `CL-xx` | Pergunta de clarificação ao cliente | CL-31 |
| **(decisão do grupo)** | Ponto que o cliente deixou ao critério do grupo, ou que não lhe foi perguntado | — |

Os nomes dos estados aparecem em `código` (ex.: `Emprestado`). Os documentos de detalhe (requisitos funcionais completos, user stories, clarificações) estão no repositório e são referidos ao longo do texto.

### 1.1 Âmbito

A aplicação substitui o sistema em papel da Biblioteca Municipal. Permite:

- aos **leitores**: pesquisar o catálogo, requisitar livros na app e ir buscá-los à biblioteca, prolongar empréstimos, reservar livros sem exemplares disponíveis, avaliar e comentar os livros que leram e receber sugestões pelos seus interesses;
- aos **bibliotecários**: registar livros a partir do ISBN, com os dados preenchidos automaticamente a partir de vários catálogos públicos, gerir exemplares, registar devoluções, registar danos com fotografias, marcar multas como pagas, consultar leitores e moderar comentários denunciados.

Os principais benefícios são: menos erros e menos tempo no registo de livros, regras de empréstimo e multas iguais para todos e impossíveis de contornar, fim dos empréstimos duplicados do mesmo exemplar e mais proximidade com os leitores (avaliações e, no bónus, notificações no telemóvel).

**Fora do âmbito** (enunciado §2):

- pagamento das multas: é feito por um componente de terceiros; o bibliotecário só marca a multa como paga;
- backoffice web separado: leitores e bibliotecários usam a mesma app, com funcionalidades diferentes consoante o papel;
- carregamento dos dados iniciais (bibliotecários, géneros, autores, livros, exemplares, leitores e empréstimos): fornecido pelos docentes (enunciado §5).

**Relação com os work packages**

| WP | Âmbito | Responsável |
|---|---|---|
| WP#1 — Leitores | Perfil, interesses, sugestões, eliminação de conta, consulta e pesquisa de leitores; registo e início de sessão | Diogo Santos |
| WP#2 — Livros e exemplares | Registo de livros por ISBN com várias fontes, atualização, exemplares, detalhe e pesquisa | Daniane Souza |
| WP#3 — Empréstimos e reservas | Requisição, devolução, multas, danos, prolongamento, reservas e lista de espera | Guilherme Gomes |
| WP#4 — Avaliações | Avaliar, alterar, consultar, marcar como útil, Top 5, denúncia e moderação | Daniel Souza |
| WP#5 — Notificações (bónus) | Notificações no telemóvel através do FCM | Todo o grupo |

### 1.2 Problema

Hoje a biblioteca regista tudo em papel. O registo de cada livro é feito à mão, o que é lento e provoca erros nos títulos, autores e descrições, apesar de a informação já existir em catálogos públicos na internet. Esses catálogos não são iguais entre si: um tem melhor capa, outro melhor descrição e, às vezes, só um conhece o livro.

Nos empréstimos, a biblioteca já teve o mesmo exemplar registado como emprestado a duas pessoas, sobretudo nas horas de maior movimento. Os prazos e as multas são calculados à mão e nem sempre da mesma forma. A biblioteca quer que as regras sejam iguais para todos e que não dependam da versão da app que cada leitor tem instalada.

Os leitores também não têm forma de saber o que os outros acharam de um livro, nem de serem avisados quando um livro reservado fica disponível ou quando o prazo de devolução está a terminar.

Por fim, o público é diverso: muitos leitores têm mais de 65 anos e alguns veem mal, muitos têm tarifários com poucos dados móveis e há zonas do concelho com pouca rede. A biblioteca é responsável pelos dados pessoais dos leitores perante o RGPD, e a app vai ser mantida no futuro pelo departamento de informática da Câmara Municipal.

**Objetivos de negócio**

1. Registar um livro só com o ISBN, sabendo de onde veio cada dado.
2. Nunca emprestar o mesmo exemplar a duas pessoas.
3. Calcular prazos e multas sempre no servidor, da mesma forma para todos.
4. Gerir a lista de espera das reservas sem intervenção manual.
5. Dar voz aos leitores com avaliações moderadas.
6. Cumprir o RGPD e servir bem leitores idosos, com pouca visão, poucos dados ou pouca rede.
7. Entregar código organizado, documentado e testado (cobertura ≥ 60%), fácil de manter pela Câmara.

### 1.3 Referências

| # | Referência |
|---|---|
| [1] | Enunciado do Projeto — Computação Móvel 2026/2027, ISTEC (`docs/enunciado/`) |
| [2] | C. Alves, *Requisitos e Modelação — Exemplo: a Loja Online das fichas práticas*, PDMIII · Computação Móvel, 2026/2027 |
| [3] | C. Alves, *Template de Especificação de Requisitos*, 2026/2027 |
| [4] | C. Larman, *Applying UML and Patterns*, 3.ª ed., Prentice Hall, 2004 — cap. 6 *Use Cases* (referência complementar) |
| [5] | Fichas práticas LAB01–LAB05 de Computação Móvel (Flutter, Bloc/Cubit, Clean Architecture, Supabase) |
| [6] | Documentação Supabase — Auth, Row Level Security, Storage, Edge Functions (supabase.com/docs) |
| [7] | Regulamento (UE) 2016/679 (RGPD) e Lei n.º 58/2019, art. 16.º (consentimento de menores) |
| [8] | WCAG 2.1, nível AA (contraste, tamanho de toque, leitor de ecrã) |
| [9] | Google Books API e Open Library API (documentação pública) |

---

## 2. Atores

| Ator | Tipo | Principal? | Frequência de utilização | Conhecimentos técnicos | Nível de acesso | Restrições e características |
|---|---|---|---|---|---|---|
| **Leitor** | Pessoa | Sim | Semanal a mensal; picos nas horas de maior afluência | Variáveis; muitos com mais de 65 anos, pouco à vontade com tecnologia | Os seus dados, empréstimos, reservas e avaliações; catálogo público | Dificuldades de visão (letra grande, contraste, leitor de ecrã); tarifários com poucos dados; rede fraca; pode haver menores (CL-77) |
| **Bibliotecário** | Pessoa | Sim | Diária, ao balcão, durante todo o horário | Médios; usa a app como ferramenta de trabalho | Catálogo, exemplares, todos os leitores, empréstimos, multas, danos e moderação | Precisa de rapidez ao balcão (ler o código do exemplar, poucos passos); as contas são fornecidas pelos docentes |
| **Visitante** | Pessoa | Não | Ocasional | Variáveis | Só o catálogo público e o registo | Torna-se Leitor ao registar-se (UC01) |
| **Catálogos bibliográficos** (Google Books, Open Library, futuras fontes) | Sistema externo | Não | Em cada registo ou atualização de livro | — | Só recebem o ISBN | Podem falhar ou não conhecer o ISBN; dados de qualidade diferente |
| **Tempo** | Processo automático | Não | Periódico (ex.: de hora a hora e diariamente) | — | Executa tarefas no servidor | Expira requisições e reservas; dispara lembretes e avisos (bónus) |
| **Serviço de notificações (FCM)** | Sistema externo (bónus) | Não | Em cada notificação | — | Recebe o token do dispositivo e a mensagem | Só no WP#5; depende de o utilizador autorizar notificações |

Os **atores principais** são o **Leitor** e o **Bibliotecário**: são eles que iniciam os casos de uso para atingir os seus objetivos. Os outros são atores de suporte.

---

## 3. Casos de Uso e Funcionalidades do Sistema

![Diagrama de casos de uso](parte1/02_casos_de_uso/casos_de_uso.png)

*Ficheiro editável: [`casos_de_uso.drawio`](parte1/02_casos_de_uso/casos_de_uso.drawio).* Os atores Leitor e Bibliotecário repetem-se em cada faixa (WP) só para o diagrama ser mais legível. Os casos a tracejado são do bónus (WP#5).

**Resumo dos casos de uso**

| ID | Caso de uso | Ator principal | Work package | Responsável |
| ---- | ----------- | -------------- | ------------ | ----------- |
| UC01 | Registar-se | Visitante / Leitor | Acesso (WP#1) | Diogo Santos |
| UC02 | Iniciar sessão | Leitor, Bibliotecário | Acesso | Daniane Souza |
| UC03 | Gerir dados pessoais, fotografia e interesses | Leitor | WP#1 | Diogo Santos |
| UC04 | Consultar sugestões de livros | Leitor | WP#1 | Diogo Santos |
| UC05 | Eliminar conta | Leitor | WP#1 | Diogo Santos |
| UC06 | Consultar leitor por número | Bibliotecário | WP#1 | Diogo Santos |
| UC07 | Pesquisar leitores | Bibliotecário | WP#1 | Diogo Santos |
| UC08 | Pesquisar livros | Leitor | WP#2 | Daniane Souza |
| UC09 | Ver detalhe de livro | Leitor, Bibliotecário | WP#2 | Daniane Souza |
| UC10 | Registar livro | Bibliotecário | WP#2 | Daniane Souza |
| UC11 | Obter dados por ISBN | Bibliotecário (suporte: Catálogos) | WP#2 | Daniane Souza |
| UC12 | Atualizar livro | Bibliotecário | WP#2 | Daniane Souza |
| UC13 | Gerir exemplares e retirar de circulação | Bibliotecário | WP#2 | Daniane Souza |
| UC14 | Requisitar livro | Leitor | WP#3 | Guilherme Gomes |
| UC15 | Reservar livro | Leitor | WP#3 | Guilherme Gomes |
| UC16 | Consultar empréstimos e histórico | Leitor | WP#3 | Guilherme Gomes |
| UC17 | Prolongar empréstimo | Leitor | WP#3 | Guilherme Gomes |
| UC18 | Consultar e cancelar reservas | Leitor | WP#3 | Guilherme Gomes |
| UC19 | Atribuir livro ao 1.º da lista de espera | — (sistema) | WP#3 | Guilherme Gomes |
| UC20 | Devolver livro | Bibliotecário | WP#3 | Guilherme Gomes |
| UC21 | Calcular multa | — (incluído) | WP#3 | Guilherme Gomes |
| UC22 | Registar dano com fotografias | Bibliotecário | WP#3 | Guilherme Gomes |
| UC23 | Marcar multa como paga | Bibliotecário | WP#3 | Guilherme Gomes |
| UC24 | Atualizar multas de empréstimos em atraso | Tempo | WP#3 | Guilherme Gomes |
| UC25 | Avaliar livro | Leitor | WP#4 | Daniel Souza |
| UC26 | Alterar ou eliminar avaliação | Leitor | WP#4 | Daniel Souza |
| UC27 | Marcar avaliação como útil | Leitor | WP#4 | Daniel Souza |
| UC28 | Consultar avaliações do livro | Leitor | WP#4 | Daniel Souza |
| UC29 | Consultar Top 5 | Leitor, Bibliotecário | WP#4 | Daniel Souza |
| UC30 | Denunciar comentário | Leitor | WP#4 | Daniel Souza |
| UC31 | Moderar comentários denunciados | Bibliotecário | WP#4 | Daniel Souza |
| UC32 | Receber notificações e abrir o ecrã | Leitor, Bibliotecário | WP#5 (bónus) | Todo o grupo |
| UC33 | Escolher tipos de notificação | Leitor | WP#5 (bónus) | Todo o grupo |
| UC34 | Notificar empréstimo e devolução | — (sistema) | WP#5 (bónus) | Todo o grupo |
| UC35 | Enviar lembrete e aviso de atraso | Tempo | WP#5 (bónus) | Todo o grupo |
| UC36 | Notificar disponibilidade da reserva | — (sistema) | WP#5 (bónus) | Todo o grupo |

**Requisitos funcionais**

Cada requisito funcional tem identificador, ator, descrição, pré-condições, regras de negócio e critérios de aceitação verificáveis (enunciado §4.1). A tabela resume-os; o detalhe completo (RN e CA) está nos ficheiros de cada WP em [`parte1/03_requisitos_funcionais/`](parte1/03_requisitos_funcionais/README.md).

| RF | Ator | Descrição | US | UC |
|---|---|---|---|---|
| RF-01 | Leitor | Consultar e atualizar os dados pessoais, a fotografia e os interesses | US1 | UC03 |
| RF-02 | Bibliotecário | Consultar o detalhe de um leitor dado o número de leitor | US2 | UC06 |
| RF-03 | Bibliotecário | Pesquisar leitores por nome, telemóvel ou email | US3 | UC07 |
| RF-04 | Leitor | Receber sugestões de livros com base nos interesses | US4 | UC04 |
| RF-05 | Leitor | Eliminar a conta (RGPD) | US5 | UC05 |
| RF-06 | Bibliotecário | Registar um livro com ISBN válido e único, título, um ou mais géneros, descrição, autor(es) e capa | US6 | UC10 |
| RF-07 | Bibliotecário | Ver título, autores, descrição e capa de várias fontes, escolher o valor de cada campo e guardar a origem de cada dado | US7 | UC11 |
| RF-08 | Bibliotecário | Atualizar os dados de um livro, incluindo a capa | US8 | UC12 |
| RF-09 | Bibliotecário | Registar exemplares (código, estado de conservação) e retirar um exemplar de circulação | US9 | UC13 |
| RF-10 | Leitor, Bibliotecário | Ver o detalhe de um livro dado o ISBN | US10 | UC09 |
| RF-11 | Leitor | Pesquisar livros por género, título ou autor | US11 | UC08 |
| RF-12 | Leitor | Requisitar um livro na app (o empréstimo começa logo), com as condições do enunciado, vendo a data de devolução | US12 | UC14 |
| RF-13 | Bibliotecário, Tempo | Devolver um livro; multa de 0,15 € por dia de atraso, atualizada todos os dias | US13 | UC20, UC21, UC24 |
| RF-14 | Bibliotecário | Registar um dano com fotografias, retirando o exemplar de circulação | US14 | UC22 |
| RF-15 | Leitor | Ver empréstimos ativos e histórico; prolongar uma vez por mais 15 dias | US15 | UC16, UC17 |
| RF-16 | Leitor | Reservar um livro sem exemplares disponíveis (lista de espera) | US16 | UC15 |
| RF-17 | Leitor | Consultar e cancelar reservas, vendo a posição na fila | US17 | UC18 |
| RF-18 | Leitor | Avaliar um livro emprestado (1 a 5 estrelas e comentário opcional) | US18 | UC25 |
| RF-19 | Leitor | Alterar ou eliminar uma avaliação | US19 | UC26 |
| RF-20 | Leitor | Ver média, nº de avaliações e comentários (recentes ou mais úteis) | US20 | UC28 |
| RF-21 | Leitor | Marcar uma avaliação de outro leitor como útil | US21 | UC27 |
| RF-22 | Leitor, Bibliotecário | Consultar o Top 5 por período e, opcionalmente, por género | US22 | UC29 |
| RF-23 | Leitor | Receber notificações com a app fechada e abrir o ecrã respetivo *(bónus)* | US23 | UC32 |
| RF-24 | Leitor | Escolher os tipos de notificação *(bónus)* | US24 | UC33 |
| RF-25 | Leitor | Ser notificado do empréstimo e da devolução *(bónus)* | US25 | UC34 |
| RF-26 | Leitor | Lembrete na véspera e aviso no 1.º dia de atraso *(bónus)* | US26 | UC35 |
| RF-27 | Leitor | Aviso de que a reserva passou a empréstimo *(bónus)* | US27 | UC36 |
| RF-28 | Leitor, Bibliotecário | Denunciar comentários e moderá-los | US-E6 | UC30, UC31 |
| RF-29 | — (sistema) | Emprestar automaticamente ao 1.º da lista de espera | US-E3 | UC19 |
| RF-30 | Bibliotecário | Marcar uma multa como paga | US-E4 | UC23 |
| RF-31 | Visitante | Registar-se como leitor | US-E1 | UC01 |
| RF-32 | Leitor, Bibliotecário | Iniciar sessão e ver as funcionalidades do seu papel | US-E2 | UC02 |

**Formato.** As descrições seguem o formato dos slides *Requisitos e Modelação* do docente (exemplo *UC05 Comprar Produto*): **ator principal, user story de origem, pré-condições, pós-condição e requisitos**; **fluxo principal** numerado; e **fluxos alternativos** identificados pelo passo onde começam. Do Larman (*Applying UML and Patterns*, cap. 6) aproveitámos quatro regras:

- **Numeração dos alternativos:** `3a` é uma alternativa ao passo 3 e `*a` pode acontecer em qualquer passo. Cada alternativo diz primeiro a condição, de forma que o sistema a consiga detetar, e depois a resposta.
- **Estilo curto e centrado na intenção:** os fluxos dizem *o que* o ator e o sistema fazem, não *como* (sem botões, ecrãs ou SQL).
- **Ator secundário:** sistemas externos que prestam um serviço (catálogos bibliográficos, FCM); o **Tempo** é ator dos casos iniciados pelo próprio sistema.
- **Clarificações:** cada caso indica as perguntas ao cliente (CL-xx) em que se baseia. As respostas do cliente chegaram a 11/12/2026; o que ficou ao nosso critério está marcado como *decisão do grupo*.

Os **requisitos** de cada caso juntam o RF e os RNF que o afetam diretamente (o equivalente aos "requisitos especiais" do Larman).

### Acesso

### 3.1 UC01 — Registar-se

#### 3.1.1 Descrição

**Responsável:** Diogo Santos (WP#1)

| Ator e condições | |
|---|---|
| **Ator principal** | Visitante (passa a Leitor) |
| **User Story** | US-E1 |
| **Pré-condições** | O visitante não tem sessão iniciada. |
| **Pós-condição** | Conta criada com o papel Leitor, número de leitor único e consentimento registado com a data; sessão iniciada. |
| **Requisitos** | RF-31 · RNF-F04, RNF-U01 |

**Fluxo principal**
1. O visitante pede para criar conta.
2. O sistema mostra os dados pedidos e a política de privacidade.
3. O visitante indica nome, email, telemóvel, data de nascimento e palavra-passe, e aceita o tratamento de dados.
4. O sistema valida os dados no servidor, cria a conta com o papel Leitor e gera o número de leitor.
5. O sistema inicia a sessão e mostra o menu do Leitor.

**Fluxos alternativos**
- *3a.* O visitante não aceita o tratamento de dados: o sistema não deixa avançar.
- *4a.* O email já está registado: o sistema informa e sugere recuperar a palavra-passe.
- *4b.* Há dados inválidos: o sistema assinala os campos e não cria a conta.

Não há verificação de idade: os menores também podem criar conta (CL-77).

**Clarificações:** CL-01, CL-02, CL-10, CL-77

### 3.2 UC02 — Iniciar sessão

#### 3.2.1 Descrição

**Responsável:** Daniane Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor, Bibliotecário |
| **User Story** | US-E2 |
| **Pré-condições** | O utilizador tem conta. |
| **Pós-condição** | Sessão iniciada; o menu mostrado corresponde ao papel do utilizador. |
| **Requisitos** | RF-32 · RNF-F03 |

**Fluxo principal**
1. O utilizador indica o email e a palavra-passe.
2. O sistema valida as credenciais e obtém o papel do utilizador.
3. O sistema mostra o menu do papel (Leitor ou Bibliotecário).

**Fluxos alternativos**
- *2a.* As credenciais estão erradas: o sistema mostra uma mensagem genérica, sem dizer qual dos campos falhou.
- *2b.* Sem rede: o sistema informa e mantém o que foi escrito.

---

### WP#1 — Leitores

### 3.3 UC03 — Gerir dados pessoais, fotografia e interesses

#### 3.3.1 Descrição

**Responsável:** Diogo Santos

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US1 |
| **Pré-condições** | O leitor tem sessão iniciada. |
| **Pós-condição** | Dados, fotografia e géneros de interesse atualizados. |
| **Requisitos** | RF-01 · RNF-F01, RNF-P01 |

**Fluxo principal**
1. O leitor abre o seu perfil.
2. O sistema mostra os dados pessoais, a fotografia e os géneros de interesse.
3. O leitor altera os dados, a fotografia e/ou os interesses.
4. O sistema valida os dados, comprime a fotografia (≤ 500 KB), guarda-a no armazenamento privado e confirma.

**Fluxos alternativos**
- *3a.* O leitor tenta alterar o número de leitor ou o papel: o sistema não permite.
- *4a.* Há dados inválidos: o sistema assinala os campos e não guarda.
- *4b.* O envio da fotografia falha: o sistema guarda os restantes dados e avisa.

**Clarificações:** CL-10, CL-11, CL-15

### 3.4 UC04 — Consultar sugestões de livros

#### 3.4.1 Descrição

**Responsável:** Diogo Santos

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US4 |
| **Pré-condições** | O leitor tem sessão iniciada. |
| **Pós-condição** | O leitor vê sugestões de livros dos seus géneros de interesse. |
| **Requisitos** | RF-04 |

**Fluxo principal**
1. O leitor pede sugestões.
2. O sistema seleciona até 10 livros dos seus géneros de interesse que ainda não requisitou, ordenados pela classificação média.
3. O sistema mostra as sugestões.

**Fluxos alternativos**
- *2a.* O leitor não tem interesses: o sistema mostra o Top 5 geral e convida-o a escolher interesses (UC03).

**Clarificações:** CL-12

### 3.5 UC05 — Eliminar conta

#### 3.5.1 Descrição

**Responsável:** Diogo Santos

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US5 |
| **Pré-condições** | O leitor tem sessão iniciada. |
| **Pós-condição** | Conta eliminada; dados pessoais e fotografia apagados; histórico e avaliações anonimizados; reservas canceladas; sessão terminada. |
| **Requisitos** | RF-05 · RNF-F04, RNF-F05, RNF-U07, RNF-R03 |

**Fluxo principal**
1. O leitor pede para eliminar a conta.
2. O sistema verifica que o leitor não tem livros por devolver nem multas por pagar.
3. O sistema explica o que é apagado e o que fica anónimo, e pede a palavra-passe.
4. O leitor confirma com a palavra-passe.
5. O sistema cancela as reservas, apaga os dados pessoais e a fotografia, anonimiza o histórico e as avaliações e elimina a conta, numa só operação.
6. O sistema termina a sessão e confirma.

**Fluxos alternativos**
- *2a.* O leitor tem livros por devolver ou multas por pagar: o sistema recusa e lista as pendências (ex.: "Tem 1 livro por devolver").
- *4a.* A palavra-passe está errada: o sistema não elimina e permite tentar de novo.
- *4b.* O leitor desiste: nada muda.

**Clarificações:** CL-13, CL-14

### 3.6 UC06 — Consultar leitor por número

#### 3.6.1 Descrição

**Responsável:** Diogo Santos

| Ator e condições | |
|---|---|
| **Ator principal** | Bibliotecário |
| **User Story** | US2 |
| **Pré-condições** | O bibliotecário tem sessão iniciada. |
| **Pós-condição** | O bibliotecário vê o detalhe do leitor. |
| **Requisitos** | RF-02 · RNF-F01 |

**Fluxo principal**
1. O bibliotecário indica o número de leitor.
2. O sistema mostra os dados e a fotografia do leitor, os empréstimos ativos, as reservas e as multas.

**Fluxos alternativos**
- *2a.* O número não existe: o sistema mostra "Leitor não encontrado".

### 3.7 UC07 — Pesquisar leitores

#### 3.7.1 Descrição

**Responsável:** Diogo Santos

| Ator e condições | |
|---|---|
| **Ator principal** | Bibliotecário |
| **User Story** | US3 |
| **Pré-condições** | O bibliotecário tem sessão iniciada. |
| **Pós-condição** | O bibliotecário encontra o leitor pretendido. |
| **Requisitos** | RF-03 · RNF-P01 |

**Fluxo principal**
1. O bibliotecário indica parte do nome, do telemóvel ou do email.
2. O sistema mostra os leitores correspondentes.
3. O bibliotecário escolhe um leitor e o sistema mostra o seu detalhe (UC06).

**Fluxos alternativos**
- *2a.* Não há resultados: o sistema mostra "Nenhum leitor encontrado".

---

### WP#2 — Livros e exemplares

### 3.8 UC08 — Pesquisar livros

#### 3.8.1 Descrição

**Responsável:** Daniane Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US11 |
| **Pré-condições** | Nenhuma (o catálogo é público). |
| **Pós-condição** | O leitor vê os livros que correspondem à pesquisa. |
| **Requisitos** | RF-11 · RNF-F02, RNF-P01, RNF-P03, RNF-R06 |

**Fluxo principal**
1. O leitor indica parte do título ou do nome de um autor e/ou escolhe um género.
2. O sistema mostra os livros correspondentes, com capa em miniatura, título, autores e disponibilidade. A pesquisa ignora maiúsculas e acentos.
3. O leitor escolhe um livro e o sistema mostra o seu detalhe (UC09).

**Fluxos alternativos**
- *1a.* O texto é um ISBN válido: o sistema abre logo o detalhe desse livro (UC09).
- *2a.* Não há resultados: o sistema mostra "Nenhum livro encontrado".
- *2b.* Sem rede: o sistema mostra os últimos resultados guardados e a hora em que foram obtidos.
- *\*b.* O utilizador não tem sessão: a pesquisa funciona na mesma (o catálogo é público).

### 3.9 UC09 — Ver detalhe de livro

#### 3.9.1 Descrição

**Responsável:** Daniane Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor, Bibliotecário |
| **User Story** | US10 |
| **Pré-condições** | Nenhuma (o catálogo é público). |
| **Pós-condição** | O utilizador vê o detalhe do livro. |
| **Requisitos** | RF-10 · RNF-F02 |

**Fluxo principal**
1. O utilizador indica o ISBN (10 ou 13 dígitos, com ou sem hífens) ou escolhe um livro na pesquisa.
2. O sistema mostra capa, título, autores, género, descrição, exemplares disponíveis e classificação média.
3. O sistema mostra ao leitor a opção "Requisitar", se houver exemplares, ou "Reservar", se não houver.

**Fluxos alternativos**
- *1a.* O ISBN é inválido ou não existe: o sistema mostra a mensagem correspondente.
- *3a.* O utilizador é bibliotecário: o sistema mostra também a lista de exemplares e as ações de gestão. Um leitor nunca vê os códigos dos exemplares nem quem os tem.
- *3b.* O utilizador não tem sessão: o sistema mostra o detalhe com o botão "Entrar para requisitar".

### 3.10 UC10 — Registar livro

#### 3.10.1 Descrição

**Responsável:** Daniane Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Bibliotecário |
| **User Story** | US6 |
| **Pré-condições** | O bibliotecário tem sessão iniciada. |
| **Pós-condição** | Livro registado no catálogo com ISBN-13 único, título, pelo menos um género, pelo menos um autor e a origem de cada dado; ainda sem exemplares. |
| **Requisitos** | RF-06 · RNF-U06, RNF-R04 |

**Fluxo principal**
1. O bibliotecário indica o ISBN.
2. O sistema valida o dígito de controlo e converte um ISBN-10 em ISBN-13.
3. O sistema verifica que o ISBN ainda não está registado.
4. O sistema obtém os dados nas duas fontes bibliográficas (**«include» UC11**).
5. O sistema mostra, em cada campo, os valores de cada fonte.
6. O bibliotecário escolhe o valor de cada campo (ou escreve outro), escolhe um ou mais géneros e confirma os autores e a capa.
7. O sistema guarda o livro, com a origem de cada campo, e mostra o seu detalhe (UC09).

**Fluxos alternativos**
- *2a.* O ISBN é inválido: o sistema indica o erro e não avança.
- *3a.* O ISBN já está registado: o sistema oferece abrir o livro existente.
- *5a.* Nenhuma fonte conhece o ISBN: o bibliotecário preenche os dados à mão.
- *6a.* O bibliotecário escreve um valor seu: a origem desse campo passa a "Bibliotecário".
- *7a.* Faltam campos obrigatórios (título, género ou autor): o sistema assinala-os.
- *7b.* Outro bibliotecário registou o mesmo ISBN entretanto: o sistema recusa e mostra o livro existente.

**Clarificações:** CL-20, CL-21, CL-22, CL-23, CL-24

**Diagrama de sequência:** US6/US7 (Parte 2)

### 3.11 UC11 — Obter dados por ISBN

#### 3.11.1 Descrição

**Responsável:** Daniane Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Bibliotecário (através de UC10 ou UC12) · **ator secundário:** Catálogos bibliográficos |
| **User Story** | US7 |
| **Pré-condições** | Existe um ISBN válido. |
| **Pós-condição** | Para cada campo, ficam disponíveis os valores de cada fonte, com a fonte e a data de obtenção. |
| **Requisitos** | RF-07 · RNF-R04, RNF-P04, RNF-S04, RNF-IF01 |

**Fluxo principal**
1. O sistema envia o ISBN ao servidor.
2. O servidor consulta todas as fontes ativas em paralelo.
3. O servidor devolve, campo a campo, o valor de cada fonte (título, autores, descrição e capa).
4. O sistema mostra os valores ao bibliotecário, com a fonte de cada um, para ele escolher.

**Fluxos alternativos**
- *2a.* Uma fonte não responde em 5 s ou dá erro: o servidor continua com as restantes e indica qual falhou.
- *2b.* Nenhuma fonte conhece o ISBN: os campos ficam vazios.
- *3a.* As duas fontes dão o mesmo valor: o sistema mostra-o uma só vez, com as duas fontes.
- *3b.* Um autor devolvido é parecido com um que já existe: o sistema sugere o existente.

**Clarificações:** CL-21, CL-22

**Relações:** incluído por UC10 e UC12

### 3.12 UC12 — Atualizar livro

#### 3.12.1 Descrição

**Responsável:** Daniane Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Bibliotecário |
| **User Story** | US8 |
| **Pré-condições** | O livro existe; o bibliotecário tem sessão iniciada. |
| **Pós-condição** | Dados e/ou capa do livro atualizados, com a origem de cada campo. |
| **Requisitos** | RF-08 · RNF-P01 |

**Fluxo principal**
1. O bibliotecário pede para editar um livro.
2. O sistema mostra os dados atuais e a origem de cada campo.
3. O bibliotecário altera os campos, os géneros e/ou a capa.
4. O sistema valida as mesmas regras do registo, comprime a nova capa e guarda.

**Fluxos alternativos**
- *2a.* O bibliotecário pede para atualizar a partir das fontes: o sistema obtém os dados (UC11) e mostra as diferenças para ele escolher.
- *3a.* O bibliotecário corrige o ISBN: o sistema valida o novo ISBN (dígito de controlo e unicidade) antes de guardar.
- *4a.* A imagem não tem um formato suportado: o sistema recusa-a.

**Clarificações:** CL-28

### 3.13 UC13 — Gerir exemplares e retirar de circulação

#### 3.13.1 Descrição

**Responsável:** Daniane Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Bibliotecário |
| **User Story** | US9 |
| **Pré-condições** | O livro existe; o bibliotecário tem sessão iniciada. |
| **Pós-condição** | Exemplar registado como `Disponível`, retirado de circulação com o motivo registado, ou de novo em circulação. |
| **Requisitos** | RF-09 |

**Fluxo principal**
1. O bibliotecário pede para adicionar um exemplar a um livro.
2. O bibliotecário indica o estado de conservação.
3. O sistema gera o código único do exemplar.
4. O sistema guarda o exemplar como `Disponível` e atualiza o número de exemplares disponíveis.

**Fluxos alternativos**
- *1a.* O bibliotecário retira um exemplar `Disponível` de circulação e indica o motivo: o sistema muda-o para `Fora de circulação`.
  - *1a1.* O exemplar está emprestado: o sistema não permite e indica porquê.
- *1b.* O bibliotecário volta a pôr um exemplar em circulação: o exemplar volta a `Disponível`; se houver reservas em espera, passa logo a empréstimo do 1.º da fila (UC19).
- *4a.* O livro tinha reservas em espera: o novo exemplar passa logo a empréstimo do 1.º da fila (UC19).

Um exemplar nunca é apagado, para manter o histórico de empréstimos. Exemplares em qualquer estado de conservação podem ser emprestados (CL-25).

**Clarificações:** CL-25, CL-26, CL-27, CL-70

---

### WP#3 — Empréstimos e reservas

### 3.14 UC14 — Requisitar livro

#### 3.14.1 Descrição

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US12 |
| **Pré-condições** | O leitor tem sessão iniciada; o livro tem exemplares disponíveis. |
| **Pós-condição** | Empréstimo registado para um único exemplar, que passa a `Emprestado`; a data de devolução é o dia do pedido + 15 dias. |
| **Requisitos** | RF-12 · RNF-R01, RNF-R02, RNF-R03, RNF-P05, RNF-U06 |

**Fluxo principal**
1. O leitor escolhe um livro e pede para o requisitar.
2. O sistema pede confirmação e mostra a data de devolução.
3. O leitor confirma.
4. O sistema valida no servidor que o leitor não tem multas por pagar, tem menos de 3 empréstimos ativos e ainda não tem este livro.
5. O sistema escolhe um exemplar disponível e regista o empréstimo, numa só operação.
6. O sistema mostra a confirmação com a data de devolução.

**Fluxos alternativos**
- *4a.* O leitor não cumpre uma condição: o sistema recusa e indica o motivo (ex.: "Tem uma multa por pagar").
- *5a.* Já não há exemplares disponíveis (outro leitor ficou com o último): o sistema informa e oferece reservar (**«extend» UC15**).
- *\*a.* Sem rede: o sistema informa e não regista o empréstimo.

Não há levantamento: o empréstimo começa no pedido e assume-se que o leitor vai buscar o livro (CL-32).

**Clarificações:** CL-31, CL-32, CL-35, CL-40, CL-71, CL-79

**Diagrama de sequência:** US12 (Parte 2)

### 3.15 UC15 — Reservar livro

#### 3.15.1 Descrição

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US16 |
| **Pré-condições** | O leitor tem sessão iniciada; o livro não tem exemplares disponíveis. |
| **Pós-condição** | Reserva `Em espera` registada com a data e hora do pedido; o leitor vê a sua posição na fila. |
| **Requisitos** | RF-16 · RNF-R02 |

**Fluxo principal**
1. O leitor pede para reservar o livro.
2. O sistema valida no servidor que o leitor não tem multas por pagar, tem menos de 3 reservas ativas e ainda não tem este livro emprestado ou reservado.
3. O sistema regista a reserva `Em espera`.
4. O sistema mostra a posição do leitor na fila.

**Fluxos alternativos**
- *2a.* O leitor tem multas por pagar, atingiu o limite de reservas ou já tem o livro: o sistema recusa e indica o motivo.
- *2b.* Entretanto ficou um exemplar disponível: o sistema sugere requisitar (UC14).

Quando chega a vez do leitor, a reserva passa automaticamente a empréstimo (UC19).

**Clarificações:** CL-35, CL-36, CL-37, CL-75

**Relações:** «extend» UC14 (quando não há exemplares disponíveis)

### 3.16 UC16 — Consultar empréstimos e histórico

#### 3.16.1 Descrição

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US15 |
| **Pré-condições** | O leitor tem sessão iniciada. |
| **Pós-condição** | O leitor vê os seus empréstimos ativos e o histórico. |
| **Requisitos** | RF-15 · RNF-F01, RNF-R06 |

**Fluxo principal**
1. O leitor pede para ver os seus empréstimos.
2. O sistema mostra os empréstimos ativos (data de devolução, dias que faltam ou dias de atraso, multa acumulada) e o histórico dos devolvidos.

**Fluxos alternativos**
- *2a.* O leitor não tem empréstimos: o sistema mostra uma lista vazia com ligação ao catálogo.
- *2b.* Sem rede: o sistema mostra a última versão guardada.
- *2c.* O leitor quer mais tempo com um livro: **«extend» UC17**.
- *2d.* O leitor quer avaliar um livro que tem ou já teve emprestado: **«extend» UC25**.

### 3.17 UC17 — Prolongar empréstimo

#### 3.17.1 Descrição

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US15 |
| **Pré-condições** | O leitor tem um empréstimo `Emprestado`. |
| **Pós-condição** | Data prevista de devolução = data anterior + 15 dias (30 dias no total); número de prolongamentos atualizado. |
| **Requisitos** | RF-15 · RNF-R02 |

**Fluxo principal**
1. O leitor pede para prolongar um empréstimo ativo, antes da data de devolução.
2. O sistema valida no servidor que o empréstimo não está em atraso, que não há reservas para o livro e que ainda não foi prolongado.
3. O sistema soma 15 dias à data de devolução.
4. O sistema mostra a nova data.

**Fluxos alternativos**
- *2a.* O empréstimo está em atraso, há reservas ou já foi prolongado: o sistema recusa e indica o motivo.

**Clarificações:** CL-34, CL-74

**Relações:** «extend» UC16

### 3.18 UC18 — Consultar e cancelar reservas

#### 3.18.1 Descrição

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US17 |
| **Pré-condições** | O leitor tem sessão iniciada. |
| **Pós-condição** | O leitor vê as suas reservas; a reserva cancelada sai da fila. |
| **Requisitos** | RF-17 · RNF-U07 |

**Fluxo principal**
1. O leitor pede para ver as suas reservas.
2. O sistema mostra cada reserva `Em espera` com a posição na fila.
3. O leitor cancela uma reserva e confirma.
4. O sistema cancela a reserva e as posições dos outros leitores atualizam-se.

**Fluxos alternativos**
- *3a.* O leitor desiste na confirmação: nada muda.

### 3.19 UC19 — Atribuir livro ao 1.º da lista de espera

#### 3.19.1 Descrição

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | — (sistema, quando um exemplar fica disponível) |
| **User Story** | US-E3 |
| **Pré-condições** | Um exemplar ficou disponível (devolução, novo exemplar ou exemplar de novo em circulação) e o livro tem reservas `Em espera`. |
| **Pós-condição** | A reserva do 1.º da fila fica `Concluída` e dá origem a um empréstimo `Emprestado`, com data de devolução = hoje + 15 dias. |
| **Requisitos** | RF-29 · RNF-R01, RNF-R02, RNF-R03 |

**Fluxo principal**
1. O sistema encontra a reserva mais antiga `Em espera` desse livro.
2. O sistema cria o empréstimo do exemplar para esse leitor e marca a reserva como `Concluída`, numa só operação.
3. As posições dos outros leitores na fila atualizam-se.

**Fluxos alternativos**
- *1a.* O 1.º da fila já tem 3 empréstimos ativos ou multas por pagar: a reserva continua na fila e o sistema passa à seguinte.
- *3a.* Bónus: o leitor é notificado do novo empréstimo (UC36).

Não há levantamento: o empréstimo começa logo (CL-37).

**Clarificações:** CL-37

**Relações:** «extend» UC20 (quando há reservas em espera)

### 3.20 UC20 — Devolver livro

#### 3.20.1 Descrição

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | Bibliotecário (o leitor entrega o livro ao balcão) |
| **User Story** | US13 |
| **Pré-condições** | Existe um empréstimo `Emprestado` do exemplar. |
| **Pós-condição** | Empréstimo `Devolvido` com a data; multa fechada com o valor final, se houve atraso; exemplar `Disponível`, emprestado ao 1.º da fila de reservas ou fora de circulação. |
| **Requisitos** | RF-13 · RNF-R02, RNF-R03 |

**Fluxo principal**
1. O bibliotecário indica o código do exemplar.
2. O sistema mostra o empréstimo: leitor, datas, dias de atraso e multa acumulada.
3. O bibliotecário confirma a devolução.
4. O sistema calcula o valor final da multa (**«include» UC21**).
5. O sistema regista a devolução e liberta o exemplar.
6. O sistema mostra o resumo: data, dias de atraso e multa.

**Fluxos alternativos**
- *2a.* Não há empréstimo ativo para o exemplar: o sistema informa e nada é registado.
- *3a.* O exemplar está danificado: **«extend» UC22**.
- *5a.* Há reservas em espera para o livro: o exemplar passa logo a empréstimo do 1.º da fila (**«extend» UC19**). Se o exemplar tiver dano, fica fora de circulação e as reservas continuam à espera de outro exemplar.

**Clarificações:** CL-33, CL-39, CL-72

**Diagrama de sequência:** US13/US14 (Parte 2)

### 3.21 UC21 — Calcular multa

#### 3.21.1 Descrição

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | — (passo do UC20 e do UC24) |
| **User Story** | US13 |
| **Pré-condições** | Um empréstimo passou a data de devolução. |
| **Pós-condição** | Multa `Por pagar` do tipo `Atraso` associada ao empréstimo, com o valor atualizado. |
| **Requisitos** | RF-13 · RNF-R02, RNF-S05 |

**Fluxo principal**
1. O servidor conta os dias de atraso: todos os dias de calendário (incluindo fins de semana e dias de fecho) desde o dia seguinte à data prevista até hoje ou até à devolução.
2. O servidor calcula o valor: dias × valor por dia do Regulamento (0,15 €), sem valor máximo.
3. O servidor regista a multa `Por pagar`, ou atualiza o valor se já existir.

**Fluxos alternativos**
- *1a.* Não há atraso: não é registada multa.

**Clarificações:** CL-30, CL-39, CL-72, CL-73

**Relações:** incluído por UC20 e UC24

### 3.22 UC22 — Registar dano com fotografias

#### 3.22.1 Descrição

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | Bibliotecário |
| **User Story** | US14 |
| **Pré-condições** | Uma devolução está a ser registada (UC20). |
| **Pós-condição** | Dano registado com descrição e 1 a 5 fotografias privadas; exemplar `Fora de circulação`. |
| **Requisitos** | RF-14 · RNF-F01, RNF-P01, RNF-R03 |

**Fluxo principal**
1. O bibliotecário indica que o exemplar está danificado.
2. O bibliotecário descreve o dano e junta 1 a 5 fotografias.
3. O sistema comprime as fotografias e guarda-as no armazenamento privado.
4. O sistema regista o dano e retira o exemplar de circulação.
5. A devolução continua (UC20, passo 4).

**Fluxos alternativos**
- *2a.* Não há fotografias, ou há mais de 5: o sistema não avança.
- *3a.* O envio falha: o sistema permite repetir sem perder a descrição nem as fotografias.

**Clarificações:** CL-38

**Relações:** «extend» UC20 (quando o exemplar está danificado)

### 3.23 UC23 — Marcar multa como paga

#### 3.23.1 Descrição

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | Bibliotecário |
| **User Story** | US-E4 |
| **Pré-condições** | O leitor tem uma multa `Por pagar`; o pagamento foi feito no componente de terceiros. |
| **Pós-condição** | Multa `Paga`, com a data e o bibliotecário registados; o leitor deixa de estar bloqueado por multas. |
| **Requisitos** | RF-30 |

**Fluxo principal**
1. O bibliotecário abre o detalhe do leitor (UC06).
2. O bibliotecário escolhe uma multa por pagar e marca-a como paga.
3. O sistema regista a data e o bibliotecário e muda a multa para `Paga`.

**Fluxos alternativos**
- *2a.* A multa já está paga: o sistema não a deixa voltar a `Por pagar`.

**Clarificações:** CL-73

### 3.24 UC24 — Atualizar multas de empréstimos em atraso

#### 3.24.1 Descrição

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | Tempo |
| **User Story** | US-E5 |
| **Pré-condições** | Há empréstimos `Emprestado` com a data de devolução ultrapassada. |
| **Pós-condição** | Cada empréstimo em atraso tem a sua multa `Por pagar` com o valor do dia. |
| **Requisitos** | RF-13 · RNF-R02, RNF-R03 |

**Fluxo principal**
1. Todos os dias, logo depois da meia-noite (hora de Portugal), o sistema procura os empréstimos em atraso.
2. Para cada um, o sistema calcula a multa (**«include» UC21**).

**Fluxos alternativos**
- *2a.* O empréstimo foi devolvido entretanto: a multa já tem o valor final e não muda.

**Clarificações:** CL-72

---

### WP#4 — Avaliações

### 3.25 UC25 — Avaliar livro

#### 3.25.1 Descrição

**Responsável:** Daniel Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US18 |
| **Pré-condições** | O leitor tem sessão iniciada e tem ou já teve este livro emprestado. |
| **Pós-condição** | Avaliação publicada (uma por leitor e por livro); média e número de avaliações do livro atualizados. |
| **Requisitos** | RF-18 · RNF-R02 |

**Fluxo principal**
1. O leitor pede para avaliar o livro, a partir dos seus empréstimos ou do histórico.
2. O leitor dá de 1 a 5 estrelas e, se quiser, escreve um comentário.
3. O sistema valida no servidor que o leitor teve o livro emprestado.
4. O sistema publica a avaliação e mostra a nova média.

**Fluxos alternativos**
- *3a.* O leitor nunca teve o livro emprestado: o sistema recusa.
- *3b.* O leitor já avaliou o livro: o sistema abre a avaliação existente para a alterar (UC26).

Não há filtro automático de comentários: os comentários inadequados são tratados pelo bibliotecário depois de denunciados (UC31).

**Clarificações:** CL-50, CL-51, CL-52

**Relações:** «extend» UC16

### 3.26 UC26 — Alterar ou eliminar avaliação

#### 3.26.1 Descrição

**Responsável:** Daniel Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US19 |
| **Pré-condições** | O leitor tem uma avaliação do livro. |
| **Pós-condição** | Avaliação alterada ou eliminada; média do livro recalculada. |
| **Requisitos** | RF-19 |

**Fluxo principal**
1. O leitor abre a sua avaliação e altera as estrelas e/ou o comentário (pode fazê-lo sempre que quiser).
2. O sistema guarda e recalcula a média do livro.

**Fluxos alternativos**
- *1a.* O leitor elimina a avaliação e confirma: o sistema elimina-a e recalcula a média.
- *1b.* O comentário foi removido pelo bibliotecário: o sistema não deixa reeditá-lo.

Só o autor pode alterar ou eliminar a sua avaliação.

**Clarificações:** CL-50

### 3.27 UC27 — Marcar avaliação como útil

#### 3.27.1 Descrição

**Responsável:** Daniel Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US21 |
| **Pré-condições** | O leitor tem sessão iniciada; a avaliação é de outro leitor. |
| **Pós-condição** | Marcação registada (uma por leitor e por avaliação); contador "útil" atualizado. |
| **Requisitos** | RF-21 |

**Fluxo principal**
1. O leitor marca uma avaliação como útil.
2. O sistema regista a marcação e atualiza o contador.

**Fluxos alternativos**
- *1a.* O leitor já tinha marcado essa avaliação: a marcação é retirada (decisão do grupo).
- *1b.* A avaliação é do próprio leitor: o sistema não permite.

**Clarificações:** CL-55

### 3.28 UC28 — Consultar avaliações do livro

#### 3.28.1 Descrição

**Responsável:** Daniel Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US20 |
| **Pré-condições** | Nenhuma (as avaliações publicadas são públicas). |
| **Pós-condição** | O leitor vê a média, o número de avaliações e os comentários publicados. |
| **Requisitos** | RF-20 · RNF-F02, RNF-P01 |

**Fluxo principal**
1. No detalhe do livro (UC09), o leitor pede para ver as avaliações.
2. O sistema mostra a média, o número de avaliações e os comentários publicados.
3. O leitor ordena por "Mais recentes" ou "Mais úteis".

**Fluxos alternativos**
- *2a.* Não há avaliações: o sistema mostra "Ainda sem avaliações".

Comentários removidos pelo bibliotecário não aparecem.

### 3.29 UC29 — Consultar Top 5

#### 3.29.1 Descrição

**Responsável:** Daniel Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor, Bibliotecário |
| **User Story** | US22 |
| **Pré-condições** | Nenhuma. |
| **Pós-condição** | O utilizador vê os 5 livros mais bem avaliados no período (e género) escolhido. |
| **Requisitos** | RF-22 |

**Fluxo principal**
1. O utilizador escolhe o período e, se quiser, um género.
2. O sistema junta as avaliações feitas nesse período, por livro.
3. O sistema mostra os 5 livros com mais avaliações e notas mais altas (primeiro a média e, em caso de empate, o número de avaliações).

**Fluxos alternativos**
- *3a.* Há menos de 5 livros avaliados no período: o sistema mostra os que houver, ou uma mensagem se não houver nenhum.

**Clarificações:** CL-56, CL-57

### 3.30 UC30 — Denunciar comentário

#### 3.30.1 Descrição

**Responsável:** Daniel Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US-E6 |
| **Pré-condições** | O comentário está publicado e não é do próprio leitor. |
| **Pós-condição** | Denúncia `Pendente` registada, à espera do bibliotecário. |
| **Requisitos** | RF-28 |

**Fluxo principal**
1. O leitor denuncia um comentário e escolhe o motivo (ofensivo, spam, fora do tema).
2. O sistema regista a denúncia.
3. O sistema agradece ao leitor.

**Fluxos alternativos**
- *2a.* O leitor já denunciou este comentário: o sistema recusa.

O comentário continua visível até o bibliotecário decidir (UC31).

**Clarificações:** CL-52, CL-54

### 3.31 UC31 — Moderar comentários denunciados

#### 3.31.1 Descrição

**Responsável:** Daniel Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Bibliotecário |
| **User Story** | US-E6 |
| **Pré-condições** | Há denúncias pendentes. |
| **Pós-condição** | Comentário mantido (`Publicado`) ou `Removido`; denúncias `Resolvida`. |
| **Requisitos** | RF-28 · RNF-F03 |

**Fluxo principal**
1. O bibliotecário pede a lista de comentários denunciados.
2. O sistema mostra cada comentário, o autor, o livro e os motivos, primeiro os que têm mais denúncias.
3. O bibliotecário decide manter ou remover.
4. O sistema aplica a decisão e fecha as denúncias.

**Fluxos alternativos**
- *2a.* Não há denúncias pendentes: o sistema mostra uma lista vazia.

A estrela da avaliação continua a contar para a média mesmo que o comentário seja removido (decisão do grupo).

**Clarificações:** CL-53

---

### WP#5 — Notificações (bónus)

### 3.32 UC32 — Receber notificações e abrir o ecrã

#### 3.32.1 Descrição

**Responsável:** Todo o grupo

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor, Bibliotecário · **ator secundário:** Serviço de notificações (FCM) |
| **User Story** | US23 |
| **Pré-condições** | O utilizador autorizou notificações no dispositivo. |
| **Pós-condição** | O utilizador recebe a notificação e consegue abrir o ecrã a que se refere. |
| **Requisitos** | RF-23 · RNF-IF02 |

**Fluxo principal**
1. O sistema envia a notificação, através do FCM, para os dispositivos do utilizador.
2. O dispositivo mostra a notificação, mesmo com a app fechada.
3. O utilizador toca na notificação e a app abre o ecrã respetivo (ex.: empréstimo ou reserva).

**Fluxos alternativos**
- *1a.* O utilizador não autorizou notificações: a notificação fica só na lista de notificações da app.

**Relações:** incluído por UC34, UC35 e UC36

### 3.33 UC33 — Escolher tipos de notificação

#### 3.33.1 Descrição

**Responsável:** Todo o grupo

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US24 |
| **Pré-condições** | O leitor tem sessão iniciada. |
| **Pós-condição** | Preferências guardadas; os envios seguintes respeitam-nas. |
| **Requisitos** | RF-24 |

**Fluxo principal**
1. O leitor abre as definições de notificações.
2. O leitor ativa ou desativa os tipos Empréstimos, Lembretes e Reservas.
3. O sistema guarda as preferências.

### 3.34 UC34 — Notificar empréstimo e devolução

#### 3.34.1 Descrição

**Responsável:** Todo o grupo

| Ator e condições | |
|---|---|
| **Ator principal** | — (sistema, após UC14, UC19 e UC20) |
| **User Story** | US25 |
| **Pré-condições** | O leitor tem o tipo Empréstimos ativo. |
| **Pós-condição** | O leitor é notificado do empréstimo (com a data de devolução) ou da devolução (com a multa, se existir). |
| **Requisitos** | RF-25 |

**Fluxo principal**
1. Um empréstimo é registado ou uma devolução é registada.
2. O sistema prepara a mensagem com a data de devolução ou com o resumo e a multa.
3. O sistema envia a notificação (**«include» UC32**).

### 3.35 UC35 — Enviar lembrete e aviso de atraso

#### 3.35.1 Descrição

**Responsável:** Todo o grupo

| Ator e condições | |
|---|---|
| **Ator principal** | Tempo |
| **User Story** | US26 |
| **Pré-condições** | O leitor tem o tipo Lembretes ativo. |
| **Pós-condição** | Cada aviso é enviado uma vez por empréstimo e por data de devolução (depois de um prolongamento, há novo lembrete). |
| **Requisitos** | RF-26 |

**Fluxo principal**
1. Todos os dias às 10h00, hora de Portugal (decisão do grupo), o sistema procura empréstimos com devolução no dia seguinte e empréstimos no 1.º dia de atraso.
2. Para cada um, o sistema envia o lembrete ou o aviso (**«include» UC32**).

**Clarificações:** CL-60

### 3.36 UC36 — Notificar disponibilidade da reserva

#### 3.36.1 Descrição

**Responsável:** Todo o grupo

| Ator e condições | |
|---|---|
| **Ator principal** | — (sistema, após UC19) |
| **User Story** | US27 |
| **Pré-condições** | O leitor tem o tipo Reservas ativo. |
| **Pós-condição** | O leitor sabe que a sua reserva passou a empréstimo e até quando o deve devolver. |
| **Requisitos** | RF-27 |

**Fluxo principal**
1. Uma reserva do leitor passa a empréstimo (UC19).
2. O sistema envia o aviso, com a data de devolução (**«include» UC32**).

Como não há levantamento, deixa de haver o aviso de "12 horas antes de a reserva expirar" da US27 (CL-37).

---

## 4. Modelo Conceptual de Domínio

![Modelo conceptual de domínio](parte1/01_modelo_dominio/modelo_dominio.png)

*Ficheiro editável: [`modelo_dominio.drawio`](parte1/01_modelo_dominio/modelo_dominio.drawio).*

O modelo mostra os **conceitos do negócio** e como se relacionam, não o software: ainda não há ids, chaves estrangeiras, tipos de dados, métodos, ecrãs, classes Bloc nem tabelas [2]. Foi construído em quatro passos: 1) conceitos (substantivos do enunciado), 2) atributos, 3) associações com nome e sentido de leitura, 4) multiplicidades.

**Notação:** `atributo` simples · `atributo [0..1]` opcional · `atributo [1..5]` ou `[0..*]` multivalor · `/ atributo` derivado (calculado, não guardado) · `nome ▸` sentido de leitura da associação · ◆ composição · `«enumeration»` ligada por seta a tracejado à classe que a usa.

**Decisões de modelação**

| # | Decisão | Justificação | Alternativa considerada |
|---|---|---|---|
| D1 | **Leitor** e **Bibliotecário** como conceitos separados, cada um com nome e email | O modelo de domínio só tem conceitos do negócio; "utilizador" (conta e papel) é um conceito de software, que só aparece no modelo relacional (tabela `perfis`, BD1) | Classe abstrata Utilizador: rejeitada na revisão do professor, porque não é um conceito do negócio |
| D2 | **Exemplar** separado de **Livro**, em composição (1 → 0..*) | O exemplar tem código e estado próprios e é o que se empresta; o livro é o título no catálogo | Contar exemplares num atributo do Livro: não permitia saber qual exemplar está com quem |
| D3 | O Exemplar tem dois estados: **conservação** e **circulação** | "Como está" fisicamente é diferente de "onde está" (CL-25, CL-70) | Um só estado: misturava `Mau` com `Emprestado` |
| D4 | **OrigemDoDado** em composição com o Livro, ligada à **FonteBibliográfica** | O enunciado pede para "indicar de onde veio cada dado" e admite novas fontes | Um atributo `fonte` no Livro: não indicava a origem de cada campo |
| D5 | **Multa** (0..*, no máximo uma de cada tipo) e **Dano** (0..1) em composição com o **Empréstimo** | Só existem no contexto de um empréstimo. Nesta versão só há multa por atraso (CL-38): é registada no 1.º dia de atraso e cresce todos os dias até à devolução (CL-72) | Multa ligada ao Leitor: perdia-se o empréstimo que a originou |
| D6 | **Regulamento** com prazos, valores e limites, em vigor a partir de uma data; cada **Empréstimo** *segue ▸* 1 Regulamento | As regras têm de ser iguais para todos e configuráveis; quando uma regra muda, os empréstimos já feitos mantêm as regras com que foram requisitados | Regulamento solto, sem ligações: não mostrava a que se aplicava (revisão do professor); valores fixos no código: obrigava a nova versão da app |
| D7 | **Denúncia** e **MarcaçãoÚtil** em composição com a **Avaliação** | Só fazem sentido associadas a uma avaliação | Contadores na Avaliação: não impedia que o mesmo leitor denunciasse ou marcasse duas vezes |
| D8 | Uma avaliação por leitor e por livro | Não inflacionar a média; a US19 permite alterar (CL-50) | Uma por empréstimo: o mesmo leitor podia pesar várias vezes |
| D9 | Bibliotecário 0..1 —*regista devolução*→ Empréstimo | A devolução só fica registada pelo bibliotecário (CL-33); não há levantamento (CL-32) | O leitor registar a devolução na app: não garantia que o livro voltou de facto |
| D10 | Interesses do Leitor = associação a **Género** (0..*) | As sugestões (US4) são por género (CL-11) | Interesses também por autor: deixado para depois da resposta do cliente |
| D11 | Preferências de notificação como atributo multivalor do Leitor (`notificaçõesAtivas [0..*]`) | Evita uma classe só com uma lista; bónus (WP#5) | Classe Preferência: não acrescentava informação |
| D12 | Reserva 0..1 —*origina*→ 0..1 **Empréstimo** | Não há levantamento: quando um exemplar fica disponível, a reserva do 1.º da fila passa automaticamente a empréstimo (CL-37) | Guardar o exemplar à espera de levantamento: o cliente não considera o levantamento |
| D13 | Exemplar com `motivoRetirada [0..1]` | O RF-09 pede o motivo ao retirar de circulação (dano, perda, abate…) | Motivo só no Dano: não cobria perda nem abate |

**Dicionário de conceitos**

| Conceito | Definição | Atributos principais |
|---|---|---|
| Leitor | Pessoa registada que requisita, reserva e avalia livros | nome, email, númeroLeitor, telemóvel, dataNascimento, fotografia [0..1], notificaçõesAtivas [0..*], / idade |
| Bibliotecário | Funcionário que gere o catálogo, os exemplares, os empréstimos e a moderação | nome, email |
| Livro | Obra do catálogo, identificada pelo ISBN | isbn, título, descrição [0..1], capa [0..1], / classificaçãoMédia, / nºAvaliações, / exemplaresDisponíveis |
| Autor | Pessoa que escreveu um ou mais livros | nome |
| Género | Categoria do livro (Ficção científica, Policial, Romance, …) | nome |
| Exemplar | Cópia física de um livro | código, estadoConservação, estadoCirculação, motivoRetirada [0..1] |
| FonteBibliográfica | Catálogo público consultado pelo ISBN (Google Books, Open Library, …) | nome, prioridade |
| OrigemDoDado | Indica de que fonte (ou do bibliotecário) veio cada campo de um livro | campo, dataObtenção |
| Empréstimo | Cedência de um exemplar a um leitor, desde o pedido na app até à devolução | dataEmpréstimo, dataPrevistaDevolução, dataDevolução [0..1], nºProlongamentos, estado, / diasAtraso |
| Multa | Valor a pagar por atraso (cresce todos os dias até à devolução) | dataInício, / valor, dataPagamento [0..1], tipo, estadoPagamento |
| Dano | Estrago registado na devolução de um exemplar | descrição, data, fotografias [1..5] |
| Reserva | Lugar de um leitor na lista de espera de um livro sem exemplares disponíveis; quando chega a vez, origina um empréstimo | dataReserva, estado, / posiçãoNaFila |
| Avaliação | Classificação de 1 a 5 e comentário opcional de um leitor sobre um livro | classificação, comentário [0..1], data, estadoComentário, / nºÚtil |
| Denúncia | Sinalização de um comentário inadequado por um leitor | motivo, data, estado |
| MarcaçãoÚtil | Indicação de um leitor de que uma avaliação foi útil | data |
| Notificação | Mensagem enviada a um leitor *(bónus)* | mensagem, dataEnvio, lida, tipo |
| Regulamento | Regras da biblioteca em vigor a partir de uma data; cada empréstimo segue uma versão | dataInício, prazoEmpréstimo, valorMultaDia, máxLivros, máxProlongamentos, diasProlongamento, máxReservas |

**Enumerações**

| Enumeração | Valores | Usada por |
|---|---|---|
| EstadoCirculação | Disponível, Emprestado, ForaDeCirculação | Exemplar |
| EstadoConservação | Novo, Bom, Razoável, Mau | Exemplar |
| EstadoEmpréstimo | Emprestado, Devolvido | Empréstimo |
| EstadoReserva | EmEspera, Concluída, Cancelada | Reserva |
| TipoMulta | Atraso (preparado para outros tipos) | Multa |
| EstadoPagamento | PorPagar, Paga | Multa |
| EstadoComentário | Publicado, Removido | Avaliação |
| EstadoDenúncia | Pendente, Resolvida | Denúncia |
| TipoNotificação | Empréstimo, Lembrete, Reserva | Notificação, Leitor |

**Atributos derivados**

| Conceito | Atributo | Como se calcula |
|---|---|---|
| Leitor | / idade | a partir da dataNascimento (informativa: não há restrições de idade, CL-77) |
| Livro | / classificaçãoMédia, / nºAvaliações | a partir das avaliações publicadas |
| Livro | / exemplaresDisponíveis | exemplares com estadoCirculação = Disponível |
| Empréstimo | / diasAtraso | data de devolução (ou hoje) − dataPrevistaDevolução |
| Reserva | / posiçãoNaFila | reservas EmEspera do mesmo livro criadas antes + 1 |
| Avaliação | / nºÚtil | número de marcações útil |

---

## 5. Interfaces

### 5.1 Interfaces com o utilizador

- **Plataformas:** uma só app Flutter para telemóveis e tablets Android e iOS, com layout adaptável do telemóvel (360 dp) ao tablet (RNF-FI01, RNF-FI02). A versão para computador (web, Windows, Mac ou Linux) não é avaliada (CL-80, CL-84).
- **Estilo:** Material 3; texto base ≥ 16 sp e compatível com a letra do sistema a 200%; contraste ≥ 4,5:1; áreas de toque ≥ 48 × 48 dp; ícones sempre com texto; descrições semânticas para leitor de ecrã (RNF-U01 a RNF-U05). A interface é em português de Portugal (RNF-U08).
- **Navegação:** depois do início de sessão, o menu depende do papel (RNF-F03):
  - *Leitor:* Catálogo · Os meus empréstimos · As minhas reservas · Sugestões · Perfil;
  - *Bibliotecário:* Balcão (devoluções e multas) · Catálogo e exemplares · Leitores · Moderação.
  O catálogo e o detalhe dos livros abrem sem sessão (RNF-F02).
- **Mensagens de erro:** dizem o que aconteceu e o que fazer (ex.: "Tem uma multa por pagar. Fale com o bibliotecário."); nunca mostram erros técnicos. As ações irreversíveis pedem confirmação (RNF-U07).
- **Estados de carregamento, vazio e sem rede:** cada lista tem um indicador de carregamento, uma mensagem para quando está vazia e, sem rede, mostra a última versão guardada e a hora (RNF-R06, RNF-R05).
- **Wireframes / mockups:** a cargo de Daniel Souza (Design), na pasta [`design/`](design/README.md). Ecrãs principais: Catálogo, Detalhe do livro, Requisitar, Os meus empréstimos, Registar livro por ISBN, Balcão, Moderação. *(em elaboração)*

### 5.2 Interfaces com outros sistemas

| Sistema | Objetivo | Dados trocados | Quem comunica |
|---|---|---|---|
| **Supabase Auth** | Registo, início de sessão e sessão | email, palavra-passe, token JWT | App |
| **Supabase Database (PostgREST + RPC)** | Ler e escrever os dados; executar as regras de negócio (requisitar, devolver, prolongar, reservar, avaliar) | JSON; parâmetros das funções e resultados | App |
| **Supabase Storage** | Guardar capas (público), fotografias de leitores e fotografias de danos (privados) | imagens comprimidas | App |
| **Supabase Edge Functions** | Consultar as fontes bibliográficas e enviar notificações | ISBN → valor de cada fonte, campo a campo, com a origem | App → servidor |
| **Google Books API** | Dados do livro pelo ISBN | ISBN → título, autores, descrição, capa | Edge Function |
| **Open Library API** | Dados do livro pelo ISBN | ISBN → título, autores, descrição, capa | Edge Function |
| **Firebase Cloud Messaging** *(bónus)* | Entregar notificações no telemóvel | token do dispositivo, título, texto e ecrã a abrir | Servidor |

### 5.3 Interfaces com o hardware

| Componente | Uso | Permissão |
|---|---|---|
| Câmara | Fotografia do leitor, fotografias de danos, leitura do ISBN e do código do exemplar **(decisão do grupo)** | Câmara (pedida só quando é usada) |
| Galeria / armazenamento | Escolher fotografias e capas já existentes | Fotografias / ficheiros |
| Rede | Comunicação com o Supabase | Internet |
| Notificações *(bónus)* | Mostrar notificações com a app fechada | Notificações (Android 13+ e iOS pedem autorização) |
| Armazenamento local | Cache de imagens e dos últimos dados consultados | — |

### 5.4 Interfaces de comunicação

- **Protocolos e formatos:** HTTPS com TLS em todas as comunicações (RNF-F07); dados em JSON; imagens em JPEG/PNG/WebP.
- **Autenticação:** cada pedido leva o token JWT da sessão; a app só tem a chave pública (*anon key*); a chave de administração (*service role*) só existe no servidor (RNF-F06).
- **Autorização:** políticas RLS em todas as tabelas e buckets (RNF-F03).
- **Sincronização:** os dados vêm sempre do servidor; os prazos, os estados e as multas nunca são calculados na app (RNF-R02).
- **Sem rede:** a app mostra a última versão guardada do catálogo, dos empréstimos e das reservas, em modo de leitura, com a hora da última sincronização. Estas cópias ficam numa base de dados local (sqflite). As ações que alteram dados (requisitar, reservar, avaliar…) precisam de rede: a app informa o utilizador e mantém o que foi escrito; não há escritas locais para sincronizar mais tarde (RNF-R06, RNF-R05, CL-82, CL-83).
- **Atualização ao vivo:** o nº de exemplares disponíveis de um livro chega pelo Supabase Realtime, a partir da tabela `disponibilidade_livros`, que não tem códigos de exemplares. O estado das reservas do leitor (posição na fila, livro disponível para levantar) chega da mesma forma, a partir da tabela `reservas` (RNF-I04, CL-85).
- **Consumo de dados:** listas paginadas (20 itens), capas em miniatura (≤ 30 KB), imagens em cache e fotografias comprimidas (≤ 500 KB) (RNF-P01, RNF-P02).

---

## 6. Modelo Relacional de Dados

![Modelo relacional](base_de_dados/modelo_relacional.png)

*Ficheiro editável: [`modelo_relacional.drawio`](base_de_dados/modelo_relacional.drawio).* Notação pé de galinha: ┼┼ exatamente um · ○┼ zero ou um · ○< zero ou muitos.

**Decisões**

| # | Decisão | Justificação |
|---|---|---|
| BD1 | Leitores e bibliotecários na mesma tabela `perfis`, com a coluna `papel` | Ligação 1:1 a `auth.users` do Supabase (como no LAB04); as políticas RLS usam o papel |
| BD2 | `livros.isbn` (ISBN-13) é a chave primária | Chave natural, única por regra de negócio (RN-06.3) |
| BD3 | `exemplares.codigo` é a chave primária | O enunciado diz que cada exemplar tem um código próprio |
| BD4 | Tabelas intermédias `livro_autores`, `livro_generos`, `interesses`, `marcacoes_util` | Resolvem as relações muitos-para-muitos |
| BD5 | `danos.emprestimo_id` único; `multas` com único (`emprestimo_id`, `tipo`) | No máximo um dano e uma multa de cada tipo por empréstimo |
| BD6 | Imagens guardadas só como caminho (`*_path`) | Os ficheiros ficam no Supabase Storage |
| BD7 | Tabela `regulamento` com uma linha por versão das regras (`data_inicio`); cada empréstimo guarda a versão que segue (`emprestimos.regulamento_id`) | Prazos e multas iguais para todos e alteráveis sem nova versão da app; uma mudança de regra não altera os empréstimos já feitos |
| BD8 | Índice único parcial: um só empréstimo ativo (`Emprestado`) por exemplar | Impede o duplo empréstimo, mesmo com pedidos simultâneos (RNF-R01) |

**Diferenças em relação ao modelo de domínio**

| No modelo de domínio | No modelo relacional |
|---|---|
| Sem identificadores | Chave primária em todas as tabelas; chaves estrangeiras do lado "muitos" |
| Leitor e Bibliotecário (conceitos separados) | Uma só tabela `perfis` com a coluna `papel` (BD1), por causa da ligação ao Supabase Auth |
| Associações muitos-para-muitos (Livro–Autor, Leitor–Género) e a MarcaçãoÚtil (Leitor–Avaliação) | Tabelas de associação `livro_autores`, `interesses`, `marcacoes_util` |
| Enumerações | Colunas `text` com restrição `CHECK` (ou tipos `enum` do PostgreSQL) |
| Atributo multivalor `fotografias [1..5]` do Dano | Tabela `fotografias_dano` |
| Atributo multivalor `notificaçõesAtivas` do Leitor | Tabela `preferencias_notificacao` (uma coluna por tipo) |
| Atributos derivados (`/ classificaçãoMédia`, `/ posiçãoNaFila`, `/ diasAtraso`…) | Não são guardados: calculados em vistas ou funções SQL |
| Fotografia, capa | Coluna `*_path` + ficheiro no Storage |
| — | Tabela `dispositivos` (tokens FCM), que só existe por causa da tecnologia *(bónus)* |

Todas as tabelas estão na 3.ª Forma Normal. O detalhe está em [`base_de_dados/README.md`](base_de_dados/README.md).

---

## 7. Atributos de Qualidade (FURPS+)

O enunciado não lista requisitos não funcionais: o grupo extraiu-os da descrição do problema (§2), do contexto técnico (§3) e das clarificações. Cada requisito tem uma frase e, quando faz sentido, um valor que se pode medir. A coluna **Origem** indica de onde saiu. Os valores marcados com **(decisão do grupo)** não foram perguntados ao cliente: são escolhas do grupo.

### 7.1 Funcionalidade (Functionality)

| ID | Requisito | Origem |
|---|---|---|
| RNF-F01 | Os dados pessoais, a fotografia e o histórico de cada leitor só são vistos pelo próprio e pelos bibliotecários. | §2 "os dados de cada leitor […] só podem ser vistos pelo próprio leitor e pelos bibliotecários" |
| RNF-F02 | O catálogo (livros, capas e avaliações publicadas) pode ser consultado sem sessão. | §2 "O catálogo é público" |
| RNF-F03 | As permissões de cada papel (Leitor, Bibliotecário) são aplicadas no servidor e não dependem da app. | §2 "com funcionalidades diferentes consoante o papel"; "não podem ser contornadas" |
| RNF-F04 | Cumpre o RGPD: consentimento no registo, só os dados necessários, e o leitor pode consultar e apagar os seus dados. | §2 "ao abrigo do RGPD"; CL-13, CL-14 |
| RNF-F05 | Não há verificação de idade: os menores podem criar conta como qualquer leitor. | CL-77 |
| RNF-F06 | A chave de administração do Supabase (*service role*) nunca está na app nem no repositório. | §3; LAB04 |
| RNF-F07 | Todas as comunicações usam HTTPS. | §2 RGPD |
| RNF-F08 | Os acessos dos bibliotecários aos dados pessoais dos leitores ficam registados. **(decisão do grupo)** | §2 RGPD |
| RNF-F09 | Palavra-passe com pelo menos 8 caracteres. **(decisão do grupo)** | §2 RGPD |

No FURPS+, a Funcionalidade inclui a segurança e o cumprimento da lei: por isso as permissões e o RGPD ficam aqui.

### 7.2 Usabilidade (Usability)

| ID | Requisito | Origem |
|---|---|---|
| RNF-U01 | Texto base com pelo menos 16 sp, que aumenta com o tamanho de letra do sistema. | §2 "mais de 65 anos, alguns com dificuldades de visão" |
| RNF-U02 | Contraste de acordo com a WCAG 2.1 AA (≥ 4,5:1 no texto normal). | idem |
| RNF-U03 | Áreas de toque com pelo menos 48 × 48 dp. | idem |
| RNF-U04 | Os ecrãs principais funcionam com o leitor de ecrã (TalkBack/VoiceOver). | idem |
| RNF-U05 | Botões com texto (não só ícone) e mensagens de erro que dizem o que fazer. | idem |
| RNF-U06 | Requisitar um livro a partir do catálogo em até 3 toques. | §2 |
| RNF-U07 | Ações irreversíveis (eliminar conta, cancelar reserva, remover comentário) pedem confirmação. | §2 RGPD |
| RNF-U08 | Interface em português de Portugal. **(decisão do grupo)** | CL-05 |

### 7.3 Fiabilidade (Reliability)

| ID | Requisito | Origem |
|---|---|---|
| RNF-R01 | Um exemplar nunca fica emprestado a duas pessoas, mesmo com pedidos ao mesmo tempo (incluindo a passagem automática de uma reserva a empréstimo). | §2 "já aconteceu o mesmo exemplar ficar registado como emprestado a duas pessoas" |
| RNF-R02 | Prazos, multas e regras de negócio são calculados e validados só no servidor, na hora de Portugal (Europe/Lisbon), incluindo a atualização diária das multas. | §2 "não quer que o cálculo de prazos e multas dependa da versão da app" |
| RNF-R03 | Requisição, devolução com multa, passagem de reserva a empréstimo e registo de dano são feitos numa só transação: ou fica tudo registado, ou nada. | §2 |
| RNF-R04 | Se uma fonte bibliográfica falhar, o livro pode ser registado com a outra ou à mão. | §2 "por vezes só uma conhece o ISBN" |
| RNF-R05 | Sem rede, a app não fecha nem perde o que o utilizador escreveu. | §2 "A cobertura de rede é fraca" |
| RNF-R06 | Sem rede, os últimos dados consultados (catálogo, empréstimos, reservas) podem ser vistos em modo de leitura. *(CL-03)* | idem |
| RNF-R07 | Cópia de segurança semanal da base de dados. **(decisão do grupo)** | §2 RGPD |

### 7.4 Desempenho (Performance)

| ID | Requisito | Origem |
|---|---|---|
| RNF-P01 | Imagens comprimidas: capas nas listas até 30 KB, fotografias enviadas até 500 KB. | §2 "tarifários com poucos dados móveis" |
| RNF-P02 | As imagens ficam em cache no dispositivo e não são descarregadas de novo. | idem |
| RNF-P03 | A pesquisa no catálogo responde em até 2 s. **(decisão do grupo)** | §2 |
| RNF-P04 | O preenchimento por ISBN responde em até 5 s. | §2 "ver a app preencher automaticamente" |
| RNF-P05 | Nas horas de maior afluência, a requisição responde em até 3 s. **(decisão do grupo)** | §2 "Nas horas de maior afluência" |

### 7.5 Suportabilidade (Supportability)

| ID | Requisito | Origem |
|---|---|---|
| RNF-S01 | Testes automáticos com cobertura de pelo menos 60% do código da app. | §2 "cobertura de pelo menos 60% do código da aplicação móvel" |
| RNF-S02 | Código organizado em Clean Architecture (domain / data / presentation). | §2 "código organizado"; LAB02 |
| RNF-S03 | Código documentado e README com as instruções para correr a app e os testes. | §2 "documentado" |
| RNF-S04 | Uma nova fonte bibliográfica acrescenta-se sem alterar o código existente. | §2 "admite acrescentar outras fontes no futuro" |
| RNF-S05 | Prazos, valores e limites mudam-se no Regulamento, sem nova versão da app. | §2 "as regras têm de ser iguais para todos" |
| RNF-S06 | A base de dados é recriada a partir das migrações SQL do repositório. | §3 "a estrutura da base de dados … fica num repositório Git" |

### 7.6 Restrições (+)

#### Design

| ID | Requisito | Origem |
|---|---|---|
| RNF-D01 | App multiplataforma em Flutter, com um único código-fonte. | §1, §3 |
| RNF-D02 | Gestão de estado com Bloc e/ou Cubit. | §1, §3 |
| RNF-D03 | Injeção de dependências num único ponto (`get_it`). | LAB02 |

#### Implementação

| ID | Requisito | Origem |
|---|---|---|
| RNF-I01 | Backend em Supabase: PostgreSQL, Auth, Storage e Edge Functions. | §3 "O backend é a Supabase" |
| RNF-I02 | Código, estrutura da base de dados e Edge Functions num repositório Git. | §3 |
| RNF-I03 | Imagens no Supabase Storage: capas públicas; fotografias de leitores e de danos privadas. | §2; §8 |
| RNF-I04 | Supabase Realtime em duas tabelas: o nº de exemplares disponíveis de um livro (WP#2) e o estado das reservas do leitor (WP#3) atualizam-se sozinhos no ecrã. | CL-85 |

#### Interface

| ID | Requisito | Origem |
|---|---|---|
| RNF-IF01 | Integração com o Google Books e a Open Library, pelo ISBN. | §2 "como o Google Books e a Open Library" |
| RNF-IF02 | Notificações através do Firebase Cloud Messaging *(bónus)*. | §3 |
| RNF-IF03 | O código do exemplar pode ser escrito à mão ou lido com a câmara. **(decisão do grupo)** | §2 |

#### Físicas

| ID | Requisito | Origem |
|---|---|---|
| RNF-FI01 | Funciona em telemóveis e tablets Android e iPhone. A versão para computador não é avaliada. | §2 "Android e iPhone, como tablets e computadores"; CL-80, CL-84 |
| RNF-FI02 | O layout adapta-se ao tamanho do ecrã. | idem |
| RNF-FI03 | Versões mínimas: Android 8.0 e iOS 13. **(decisão do grupo)** | §2 |

**Total:** 47 requisitos não funcionais (F 9 · U 8 · R 7 · P 5 · S 6 · Design 3 · Implementação 3 · Interface 3 · Físicas 3).

## 8. Outros Requisitos

- **Legais:** a biblioteca é responsável pelo tratamento dos dados ao abrigo do RGPD. A app mostra a política de privacidade no registo, regista o consentimento, permite consultar e apagar os dados (UC03, UC05) e não pede dados desnecessários (RNF-F04, RNF-F05).
- **Dados iniciais:** as credenciais dos bibliotecários, os géneros e um conjunto de autores, livros, exemplares, leitores e empréstimos são fornecidos pelos docentes (enunciado §5). A base de dados tem de os aceitar sem alterações ao modelo.
- **Contas de bibliotecário:** não há registo de bibliotecários na app; as contas vêm dos dados iniciais (CL-06).
- **Entrega e acompanhamento:** toda a documentação e o código ficam no repositório Git; o trabalho é acompanhado no GitHub Projects.
- **Clarificações:** as perguntas ao cliente e as respostas (recebidas a 11/12/2026) estão em [`clarificacoes.md`](parte1/05_clarificacoes_cliente/clarificacoes.md). O que ficou ao critério do grupo está marcado como **(decisão do grupo)**.

---

## 9. Arquitetura da Aplicação

### 9.1 Visão geral

```
┌──────────────────────────────┐        HTTPS / JSON        ┌───────────────────────────────────────┐
│  App Flutter (Android e iOS: │ ─────────────────────────▶ │  Supabase                             │
│  telemóveis e tablets)       │                            │  · Auth (sessão, papel)               │
│  presentation → domain →     │ ◀───────────────────────── │  · PostgreSQL + RLS + funções SQL     │
│  data                        │                            │  · Realtime (disponibilidade)         │
│                              │                            │  · Storage (capas, fotos)             │
└──────────────────────────────┘                            │  · Edge Functions ──▶ Google Books    │
                ▲                                           │                   ──▶ Open Library    │
                │ notificação (bónus)                       │  · tarefas agendadas (pg_cron)        │
         Firebase Cloud Messaging ◀──────────────────────── │                   ──▶ FCM (bónus)     │
                                                            └───────────────────────────────────────┘
```

A app trata da interface e da gestão de estado. **Tudo o que é regra de negócio crítica corre no servidor**: requisitar, devolver, calcular multas, prolongar, reservar, validar avaliações e consultar as fontes bibliográficas. Assim, as regras são iguais para todos, independentemente da versão da app (RNF-R02).

### 9.2 Arquitetura da aplicação móvel

Clean Architecture por feature, como nos labs (LAB02–LAB05):

```
lib/
├── core/                  # injeção de dependências (get_it), tema, navegação, erros, cliente Supabase
└── features/
    ├── auth/              # UC01, UC02
    ├── leitores/          # WP#1
    ├── livros/            # WP#2
    ├── emprestimos/       # WP#3 (inclui reservas)
    ├── avaliacoes/        # WP#4
    └── notificacoes/      # WP#5 (bónus)
        ├── domain/        # entidades, contratos dos repositórios, use cases
        ├── data/          # models (JSON), datasources (Supabase), implementação dos repositórios
        └── presentation/  # Blocs/Cubits, páginas, widgets
```

- **domain:** entidades (ex.: `Livro`, `Emprestimo`) e use cases (ex.: `RequisitarLivro`), sem dependências de Flutter nem do Supabase.
- **data:** *models* com `fromJson`/`toJson`, *datasources* que falam com o Supabase e repositórios que implementam os contratos do domain.
- **presentation:** um Bloc ou Cubit por ecrã/fluxo; os widgets só reagem aos estados (`Loading`, `Loaded`, `Failure`…).
- **Testes:** `bloc_test` e `mocktail` para Blocs/Cubits e use cases; objetivo ≥ 60% de cobertura (RNF-S01).

### 9.3 Arquitetura do backend

| Componente | Conteúdo |
|---|---|
| **PostgreSQL** | Tabelas do [modelo relacional](#6-modelo-relacional-de-dados), restrições (`UNIQUE`, `CHECK`, índice parcial do empréstimo ativo) e vistas para os atributos derivados |
| **RLS** | Políticas em todas as tabelas: catálogo público; dados do leitor só para o próprio e para bibliotecários; escrita no catálogo só por bibliotecários |
| **Funções SQL (RPC)** | `requisitar_livro`, `devolver_livro` (que chama `atribuir_reserva_seguinte`), `marcar_multa_paga`, `prolongar_emprestimo`, `reservar_livro`, `avaliar_livro`… com transações e `SELECT … FOR UPDATE SKIP LOCKED` |
| **Edge Functions** | `obter-dados-isbn` (consulta as fontes em paralelo e devolve o valor de cada fonte, campo a campo); `enviar-notificacao` *(bónus)* |
| **Tarefas agendadas** | Atualizar as multas dos empréstimos em atraso, todos os dias depois da meia-noite (UC24); lembretes e avisos de atraso às 10h00 (UC35, bónus) |
| **Storage** | Buckets `capas` (público), `fotos-leitores` e `fotos-danos` (privados, com políticas) |
| **Repositório** | `supabase/migrations/` (SQL versionado) e `supabase/functions/` (RNF-S06) |

### 9.4 Decisões de arquitetura

| # | Decisão | Justificação | Requisitos |
|---|---|---|---|
| AD1 | Regras críticas em funções SQL chamadas por RPC | Correm numa transação, perto dos dados, e não dependem da app | RNF-R02, RNF-R03 |
| AD2 | Bloqueio do exemplar com `FOR UPDATE SKIP LOCKED` + índice único parcial | Dois pedidos simultâneos nunca ficam com o mesmo exemplar | RNF-R01, RNF-P05 |
| AD3 | Consulta às fontes numa Edge Function, com uma interface comum por fonte | Chaves das APIs fora da app; nova fonte sem alterar os ecrãs | RNF-S04, RNF-R04, RNF-F06 |
| AD4 | RLS em todas as tabelas e buckets | A segurança não depende da interface | RNF-F01, RNF-F03 |
| AD5 | Regulamento numa tabela | Mudar um prazo ou um valor não exige nova versão da app | RNF-S05 |
| AD6 | Clean Architecture + Bloc/Cubit + `get_it` | Código testável e organizado por feature, como nos labs | RNF-S01, RNF-S02, RNF-D02, RNF-D03 |
| AD7 | Cópias locais (sqflite) dos últimos dados consultados e cache de imagens; sem escritas locais | Menos dados móveis e consulta sem rede; o offline-first completo não é pedido (CL-82, CL-83) | RNF-P01, RNF-P02, RNF-R06 |
| AD8 | Supabase Realtime numa tabela só com o ISBN e o nº de disponíveis (`disponibilidade_livros`), mantida por trigger | Atualização ao vivo sem enviar os códigos dos exemplares aos leitores (RN-10.2) | RNF-I04 |

---

## 10. Utilização de Inteligência Artificial

*Secção a preencher na entrega final.*

---

## 11. Apêndice

| Documento | Conteúdo |
|---|---|
| [User stories](parte1/00_user_stories/user_stories.md) | US1–US27 do enunciado e US-E1–US-E6 derivadas, com prioridade e estimativa |
| [Requisitos funcionais](parte1/03_requisitos_funcionais/README.md) | RF-01 a RF-32 completos, com regras de negócio (RN) e critérios de aceitação (CA) |
| [Clarificações com o cliente](parte1/05_clarificacoes_cliente/clarificacoes.md) | Perguntas CL-xx e respostas |
| [Análise das regras em falta](parte1/05_clarificacoes_cliente/analise_regras_em_falta.md) | Opções consideradas para cada ponto em aberto antes das respostas do cliente (histórico) |
| [Rastreabilidade](parte1/rastreabilidade.md) | Matriz US ↔ UC ↔ RF ↔ RNF ↔ CL |
| [Diagramas de sequência](parte2/README.md) | US6/US7 registar livro por ISBN · US12 requisitar · US13/US14 devolver com dano |
| [Base de dados](base_de_dados/README.md) | Modelo relacional, decisões e normalização |
| [Backlog](BACKLOG.md) | Fases do projeto e cards do GitHub Projects |

**Glossário**

| Termo | Significado |
|---|---|
| Requisição | Pedido de um livro na app; cria logo o empréstimo (não há registo de levantamento) |
| Empréstimo | Período em que o leitor tem o exemplar, do pedido na app à devolução |
| Levantamento | Entrega do exemplar ao leitor, ao balcão |
| Reserva | Lugar na lista de espera de um livro sem exemplares disponíveis |
| Exemplar | Cópia física de um livro, com código próprio |
| ISBN | International Standard Book Number (10 ou 13 dígitos) |
| RLS | Row Level Security — políticas do PostgreSQL que limitam as linhas que cada utilizador vê ou altera |
| RPC | Chamada a uma função SQL do Supabase a partir da app |
| Edge Function | Função que corre no servidor do Supabase |
| FCM | Firebase Cloud Messaging — serviço de envio de notificações |
