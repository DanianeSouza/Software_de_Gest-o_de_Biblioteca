# Análise das regras de negócio em falta

> 📌 **Documento histórico (11/12/2026).** O cliente já respondeu às perguntas. As regras em vigor são as das [respostas do cliente](clarificacoes.md), que em vários pontos são diferentes das propostas abaixo (por exemplo: não há levantamento, a multa é de 0,15 €/dia sem valor máximo, um exemplar em mau estado pode ser emprestado, um livro pode ter vários géneros e não há filtro automático de comentários). Este documento fica como registo da análise feita antes das respostas.

> O enunciado deixa **propositadamente** regras de negócio por definir (secção 4.2). Este documento faz o levantamento dessas lacunas, ao estilo da engenharia de requisitos dos slides de MSS (leitura de documentos → análise → negociação → validação). Para cada lacuna indica:
> - **o problema:** o que o enunciado não diz e porque é importante;
> - **as opções** possíveis;
> - **a proposta do grupo**, a apresentar ao cliente para validação;
> - **o impacto:** que WP, RF ou modelo muda conforme a resposta.
>
> ⚠️ **Nenhuma proposta é uma regra até o cliente a confirmar.** As respostas ficam registadas em [clarificacoes.md](clarificacoes.md), e é essa a origem citada nos RF e RNF.

**Legenda de prioridade:** 🔴 bloqueia o modelo de domínio ou vários RF · 🟠 muda um RF · 🟢 detalhe de ecrã ou de implementação

---

## Índice

1. [Ciclo de vida do exemplar](#1-ciclo-de-vida-do-exemplar)
2. [Requisição, levantamento e prazo](#2-requisição-levantamento-e-prazo)
3. [Devolução e multas](#3-devolução-e-multas)
4. [Prolongamento](#4-prolongamento)
5. [Reservas e lista de espera](#5-reservas-e-lista-de-espera)
6. [Danos](#6-danos)
7. [Leitores, contas e RGPD](#7-leitores-contas-e-rgpd)
8. [Livros, ISBN e fontes bibliográficas](#8-livros-isbn-e-fontes-bibliográficas)
9. [Avaliações e moderação](#9-avaliações-e-moderação)
10. [Notificações (bónus)](#10-notificações-bónus)
11. [Contradições e ambiguidades no próprio enunciado](#11-contradições-e-ambiguidades-no-próprio-enunciado)
12. [Resumo das propostas](#12-resumo-das-propostas)

---

## 1. Ciclo de vida do exemplar

### 1.1 🔴 Que estados pode ter um exemplar? (CL-25, CL-27, CL-70)

**O problema:** o enunciado fala de "exemplar disponível", "emprestado", "retirado de circulação" e de um "estado de conservação". Mas o leitor requisita na app e só **depois** levanta na biblioteca. Então, entre a requisição e o levantamento, o exemplar está em que estado? Se continuar "disponível", outro leitor pode requisitá-lo, e é exatamente o problema do duplo empréstimo que o cliente quer evitar.

Há também dois conceitos que não se devem misturar:
- **Estado de circulação** (onde está o exemplar): disponível, emprestado...
- **Estado de conservação** (como está fisicamente): novo, bom...

**Proposta do grupo:** dois atributos separados.

| Estado de circulação | Significado | Pode ser requisitado? |
|---|---|---|
| `Disponível` | Na estante | ✅ |
| `Requisitado` | Pedido na app, à espera de ser levantado | ❌ |
| `Emprestado` | Com o leitor | ❌ |
| `Guardado para reserva` | Devolvido e guardado para o 1º da lista de espera | ❌ (só para esse leitor) |
| `Fora de circulação` | Danificado, perdido ou abatido | ❌ |

| Estado de conservação | Exemplos |
|---|---|
| `Novo` · `Bom` · `Razoável` · `Mau` | Escolhido pelo bibliotecário ao registar/devolver |

```
Disponível ──requisitar──► Requisitado ──levantar──► Emprestado ──devolver──► Disponível
     ▲                         │                          │                      │
     │                   prazo de levantamento        devolver com dano      há lista de espera?
     │                      expirou                       │                      ▼
     └─────────────────────────┘                          ▼            Guardado para reserva
                                                  Fora de circulação
```

**Impacto:** modelo de domínio (Exemplar), RF-09, RF-12, RF-13, RF-14, RF-16. **Pergunta nova CL-70:** _"Concordam com estes estados de circulação?"_

### 1.2 🟠 Um exemplar fora de circulação pode voltar? (CL-27)

| Opção | Consequência |
|---|---|
| A. Nunca volta (abate) | Mais simples; o histórico mantém-se |
| B. Pode voltar depois de reparado | Precisa de um caso de uso extra "Repor em circulação" |

**Proposta:** **B**, porque um livro reparado continua a ser útil. O bibliotecário repõe-no e atualiza o estado de conservação.

---

## 2. Requisição, levantamento e prazo

### 2.1 🔴 Os 15 dias contam desde quando? (CL-31)

**O problema:** *"pedem livros emprestados, levam-nos para casa e devolvem-nos ao fim de 15 dias"*, mas também *"requisitam os livros diretamente na app e levantam-nos depois na biblioteca"*. Se os 15 dias contarem desde a requisição, quem levanta 3 dias depois perde 3 dias.

| Opção | Prós | Contras |
|---|---|---|
| A. Desde a requisição na app | Simples; a data aparece logo na requisição (US12 pede *"A data de devolução é-me apresentada"*) | Injusto para quem levanta mais tarde |
| B. Desde o levantamento | Justo | A data definitiva só se sabe no levantamento |

**Proposta:** **B**. Na requisição, a app mostra a data **prevista** ("se levantar hoje, devolve até…"), e a data definitiva é fixada no levantamento. Assim cumpre-se a US12 e é justo para o leitor.

### 2.2 🔴 Quanto tempo há para levantar? E se não levantar? (CL-32)

**O problema:** sem prazo, um leitor pode "prender" um exemplar para sempre sem o levar.

**Proposta:** **48 horas** (ou o que o cliente decidir) para levantar. Passado o prazo, a requisição é **cancelada automaticamente** (ator *Tempo*) e o exemplar volta a `Disponível`, ou passa a `Guardado para reserva` se houver lista de espera.
**Pergunta CL-79:** faltar ao levantamento tem penalização (ex.: 3 faltas → bloqueio temporário)?

### 2.3 🔴 Quem regista o levantamento e a devolução? (CL-33)

**O problema:** a US13 diz *"Como **Leitor** quero devolver um livro"*. Mas o livro é físico: se for o leitor a marcar a devolução na app, pode marcá-la sem entregar o livro, o que contorna as multas (o cliente diz que as regras *"não podem ser contornadas"*). Além disso, o dano (US14) é registado pelo bibliotecário **no momento da devolução**.

| Opção | Consequência |
|---|---|
| A. Leitor marca na app | Fácil de contornar; o bibliotecário não vê o estado do livro |
| B. Bibliotecário regista ao balcão | Fiável; liga-se naturalmente ao registo de dano e à avaliação |
| C. Leitor inicia na app ("vou devolver") e o bibliotecário confirma | Cumpre a US13 à letra e é fiável |

**Proposta:** **C**. O leitor pode iniciar a devolução na app, mas ela só fica efetiva (e a multa só é calculada) quando o bibliotecário confirma a receção, e é aí que pode registar um dano. Para o levantamento, o mesmo: **o bibliotecário confirma**.
**Impacto:** casos de uso (*Confirmar levantamento*, *Confirmar devolução* do Bibliotecário), RF-12, RF-13, RF-14.

### 2.4 🟠 O "máximo 3 livros" conta o quê? (CL-35)

**Proposta:** contam os exemplares `Requisitados` + `Emprestados`. As reservas **não** contam (têm limite próprio, ver 5.2).
**Atenção à redação da US12:** *"tiver no máximo 3 livros requisitados"* pode ler-se como "posso ter 3 **e** pedir o 4º". **Proposta:** a requisição só é aceite se o leitor tiver **menos de 3**, ou seja, fica com no máximo 3 depois desta. Confirmar com o cliente (**CL-71**).

### 2.5 🟢 Pode requisitar dois exemplares do mesmo livro? (CL-40)

**Proposta:** **não**. Um leitor só pode ter um exemplar de cada livro de cada vez.

### 2.6 🟠 Concorrência: o que vê o leitor que "perde" a corrida?

**O problema:** o enunciado diz que vários leitores tentam requisitar o mesmo exemplar ao mesmo tempo. A regra no servidor garante que só um ganha, mas o que acontece ao outro?
**Proposta:** o servidor tenta atribuir **outro exemplar disponível do mesmo livro**. Se não houver, devolve "Sem exemplares disponíveis" e oferece **reservar** (liga a US12 à US16). O leitor requisita o **livro** e é o sistema que escolhe o exemplar.
**Impacto:** RF-12; justifica o diagrama de sequência da US12.

---

## 3. Devolução e multas

### 3.1 🔴 Quanto é a multa? (CL-30)

| Parâmetro | Proposta | Porquê |
|---|---|---|
| Valor por dia | 0,50 € (ou o que o cliente decidir) | Parametrizável na BD, não no código |
| Valor máximo | Ex.: 20 € ou o preço do livro | Evita multas absurdas |
| Primeiro dia de atraso | O dia seguinte à data de devolução | A data de devolução ainda é dentro do prazo |

**Decisão de desenho importante:** o valor deve estar numa **tabela de configuração** no servidor, e não no código da app. Assim *"as regras têm de ser iguais para todos"* (RNF de Fiabilidade) e o cliente pode mudar o valor sem publicar uma nova versão da app.

### 3.2 🟠 Fins de semana e dias de encerramento (CL-39)

| Opção | Consequência |
|---|---|
| A. Dias de calendário | Simples |
| B. Não contar dias em que a biblioteca está fechada | Justo, mas obriga a ter um calendário de encerramentos |

**Proposta:** **A** (dias de calendário). Se a data de devolução calhar num dia em que a biblioteca está fechada, passa para o dia útil seguinte. Confirmar.

### 3.3 🔴 Quando é que a multa "nasce"? (**CL-72**)

**O problema:** a US13 diz que a multa é calculada **na devolução**. Mas a US12 bloqueia quem tem *"livros em atraso"* ou *"multas por pagar"*. Um leitor com um livro 30 dias atrasado, e ainda não devolvido, tem multa?
**Proposta:** a multa só é **criada** na devolução (como diz a US13), mas a app mostra a **multa acumulada estimada** no empréstimo em atraso. O bloqueio já é garantido pela regra "sem livros em atraso".

### 3.4 🟢 Pagamento

Fora do âmbito: *"o bibliotecário apenas marca a multa como paga"*. **Proposta:** a multa tem os estados `Por pagar` → `Paga`, com a data e o bibliotecário que a marcou. **Pergunta CL-73:** o bibliotecário pode **perdoar** ou anular uma multa?

---

## 4. Prolongamento

### 4.1 🟠 Quantas vezes? (CL-34)

**Proposta:** **1 vez** por empréstimo (máximo de 30 dias no total).

### 4.2 🟠 Os +15 dias contam desde quando? (**CL-74**)

| Opção | Exemplo (devolução a 10, prolonga no dia 5) |
|---|---|
| A. +15 sobre a data de devolução atual | Nova data: dia 25 |
| B. +15 a partir do dia do pedido | Nova data: dia 20 (perde 5 dias) |

**Proposta:** **A**. É o que se espera de um "prolongamento".

### 4.3 🟠 "Não haja reservas para esse livro"

**Ambiguidade:** reservas do **livro** (qualquer exemplar) ou do **exemplar**? No enunciado, as reservas são feitas ao livro (*"Quando todos os exemplares de um livro estão emprestados, os leitores podem reservá-lo"*). **Proposta:** basta haver **uma reserva ativa para o livro** para bloquear o prolongamento. Até ao último dia? **Proposta:** pode prolongar-se até ao último dia do prazo, inclusive.

---

## 5. Reservas e lista de espera

### 5.1 🔴 Só se reserva quando não há exemplares disponíveis?

A US16 diz *"reservar um livro **sem** exemplares disponíveis"*. **Proposta:** a opção "Reservar" só aparece quando não há exemplares `Disponíveis`. Quando há, aparece "Requisitar". Esta regra é validada no servidor.

### 5.2 🟠 Limites (CL-36)

**Proposta:** máximo de **3 reservas ativas** por leitor; não se pode reservar um livro que já se tem requisitado ou emprestado; não se pode reservar duas vezes o mesmo livro.
**Pergunta CL-75:** um leitor bloqueado (com atraso ou multa) pode reservar?

### 5.3 🔴 O que acontece quando um exemplar é devolvido e há fila? (CL-37)

**O problema:** a US27 fala em *"disponível para levantamento"* e em *"12 horas antes de a reserva expirar"*, o que implica que uma reserva **expira**. Mas o enunciado nunca diz quanto tempo dura.

**Proposta:**
1. Na devolução, o exemplar passa a `Guardado para reserva` para o **1º da fila** (FIFO pela data da reserva).
2. O leitor tem **48 h** para o levantar (por isso o aviso às 36 h = "12 h antes de expirar").
3. Se não levantar, a reserva **expira** e o exemplar passa ao seguinte da fila, ou fica `Disponível` se já não houver fila.

**Estados da reserva:** `Em espera` → `Disponível para levantamento` → `Concluída` (levantou) | `Expirada` | `Cancelada`.

**Impacto:** modelo de domínio (Reserva), RF-16, RF-17, RF-27, e o ator *Tempo* nos casos de uso.

### 5.4 🟢 Posição na fila (US17)

**Proposta:** a posição é calculada (não guardada): nº de reservas `Em espera` do mesmo livro com data anterior + 1. Ao cancelar, as posições dos seguintes descem automaticamente.

---

## 6. Danos

### 6.1 🟠 O dano gera custo para o leitor? (CL-38)

| Opção | Consequência |
|---|---|
| A. Não, só retira o exemplar | Como diz o enunciado, à letra |
| B. Sim, o leitor paga o valor do livro | Precisa de uma nova multa do tipo "dano" |

**Proposta:** **A** (o enunciado não fala em custo), mas a Multa fica com um **tipo** (`Atraso` / `Dano`), para o caso de o cliente o querer.

### 6.2 🟢 Fotografias

**Proposta:** mínimo 1 e máximo 5 fotografias por dano, comprimidas antes do envio (poucos dados móveis), guardadas no bucket privado `danos`.

### 6.3 🟢 Livro perdido (**CL-76**)

O enunciado não fala de livros **perdidos** (nunca devolvidos). **Pergunta:** o bibliotecário pode marcar um exemplar como perdido? O leitor paga?

---

## 7. Leitores, contas e RGPD

### 7.1 🔴 Quem cria a conta do leitor? (CL-01)

| Opção | Consequência |
|---|---|
| A. O leitor regista-se sozinho na app | Mais prático; o bibliotecário pode validar a identidade no 1º levantamento |
| B. Só o bibliotecário cria contas | Controlo total, mas é preciso ir à biblioteca primeiro |

**Proposta:** **A**, com o **número de leitor gerado automaticamente** (sequencial, ex.: `L000123`) (CL-02).

### 7.2 🔴 Leitores menores de idade (**CL-77**)

**Regra implícita importante:** a coleção tem o género **Infantil**, logo há leitores crianças. Pelo RGPD, em Portugal, uma criança com **menos de 13 anos** precisa de **consentimento dos pais** para os serviços online (Lei 58/2019, art. 16.º).
**Pergunta:** há leitores menores? Se sim, o registo de menores de 13 anos é feito pelo bibliotecário, com o consentimento do encarregado de educação?
**Impacto:** a data de nascimento passa a ser um dado obrigatório (RF-01) e entra um RNF de RGPD.
**Nota:** a Assembleia da República aprovou na generalidade uma proposta para subir este limite para os 16 anos. Confirmar a lei em vigor na altura da entrega.

### 7.3 🔴 Eliminar a conta (CL-13, CL-14)

| Situação | Proposta |
|---|---|
| Tem empréstimos ativos, requisições ou multas por pagar | **Não pode** eliminar; a app diz o que falta resolver |
| Tem reservas | As reservas são canceladas automaticamente |
| Dados pessoais e fotografia | **Apagados** (direito ao esquecimento, art. 17.º RGPD) |
| Histórico de empréstimos | **Anonimizado** (a biblioteca precisa das estatísticas e o histórico deixa de identificar a pessoa) |
| Avaliações e comentários | Ficam como "Leitor anónimo" (ou são apagadas: o cliente decide) |

### 7.4 🟠 Dados mínimos e consentimento (CL-10)

**Princípio do RGPD de minimização de dados:** só pedir o necessário. **Proposta:** obrigatórios nome, email, telemóvel e data de nascimento; fotografia opcional (CL-15); morada opcional. Consentimento explícito no registo e política de privacidade visível.

### 7.5 🟢 Sugestões (CL-11, CL-12)

**Proposta:** interesses = géneros (escolha múltipla). Sugestões = livros desses géneros, **excluindo os já requisitados** pelo leitor, ordenados pela média de avaliações (liga ao WP#4), até 10 livros. Sem interesses definidos, mostra o Top 5 geral.

### 7.6 🟠 O bibliotecário também pode ser leitor? (**CL-78**)

Um funcionário pode querer requisitar livros. **Proposta:** uma conta tem um único papel; se o bibliotecário quiser ser leitor, cria uma conta de leitor separada. Assim evita-se que um bibliotecário aprove os próprios empréstimos.

---

## 8. Livros, ISBN e fontes bibliográficas

### 8.1 🟠 ISBN-10 e ISBN-13 (CL-20)

**Proposta:** aceitar os dois, validar o **dígito de controlo** e guardar sempre em **ISBN-13** (o ISBN-10 converte-se). Assim, "único" é verificado sobre um só formato. Ex.: `0-306-40615-2` e `978-0-306-40615-7` são o mesmo livro.

### 8.2 🔴 Fontes com dados diferentes (CL-21, CL-22, CL-23)

O enunciado exige: **combinar** as fontes, **indicar a origem de cada dado** e **permitir correção**.

**Proposta:**
1. A app consulta todas as fontes em paralelo (Edge Function).
2. Para cada campo, preenche automaticamente com a fonte prioritária e mostra uma **etiqueta da origem** (ex.: "Capa · Open Library"). Ao tocar, pode escolher-se a versão de outra fonte.
3. Prioridade por campo (a validar): **capa** → a de maior resolução; **descrição** → a mais longa; **título/autores** → Google Books, e depois Open Library.
4. Qualquer campo pode ser editado à mão, e fica com a origem "Bibliotecário".
5. Se nenhuma fonte conhecer o ISBN, preenche-se tudo à mão.
6. A origem de cada campo **fica guardada** (o enunciado diz *"indicar de onde veio cada dado"*, e não só no momento do registo).

**Impacto:** modelo de domínio (Proveniência / Fonte), RF-07, RNF de Suportabilidade (novas fontes).

### 8.3 🟢 Autores repetidos

As fontes devolvem nomes de autores escritos de formas diferentes ("J.R.R. Tolkien" / "Tolkien, J. R. R."). **Proposta:** antes de criar um autor novo, a app sugere autores existentes com nome parecido.

### 8.4 🟢 Géneros por livro (CL-24)

O enunciado diz *"organizados por género"* e *"tem título, descrição, **género**"* (singular). **Proposta:** **um** género por livro (lista fixa fornecida pelos docentes).

### 8.5 🟢 Apagar livros (CL-28)

**Proposta:** um livro com histórico de empréstimos **não se apaga** (o histórico dos leitores perderia a referência). Só se podem apagar livros sem exemplares nem empréstimos. Os outros retiram-se de circulação exemplar a exemplar.

### 8.6 🟢 Livro sem exemplares disponíveis no catálogo

**Proposta:** aparece no catálogo com o estado "Indisponível — reservar", para que se possa reservar (US16).

---

## 9. Avaliações e moderação

### 9.1 🔴 Uma avaliação por livro ou por empréstimo? (CL-50)

| Opção | Consequência |
|---|---|
| A. Uma por leitor e por livro | A média não é inflacionada por quem requisita muitas vezes; a US19 (alterar) faz sentido |
| B. Uma por empréstimo | Um leitor pode pesar várias vezes na média |

**Proposta:** **A**. Se voltar a requisitar o livro, pode **alterar** a avaliação que já fez.

### 9.2 🟠 Quando se pode avaliar? (CL-51)

A US18 diz *"ao devolvê-lo"*. **Proposta:** a app pede a avaliação logo após a devolução, mas o leitor pode avaliar **mais tarde** qualquer livro que já tenha devolvido. A regra que protege o cliente é *"não quer avaliações de quem nunca requisitou o livro"*: só pode avaliar quem tem pelo menos um empréstimo **concluído** do livro.

### 9.3 🔴 Comentários ofensivos (CL-52, CL-53, CL-54)

O enunciado pede **duas** coisas: *"não quer comentários ofensivos"* e *"intervir quando um comentário é denunciado"*.

**Proposta (duas camadas):**
1. **Prevenção:** filtro de palavras proibidas no servidor ao publicar. Se o texto tiver palavras da lista, o comentário é recusado com uma mensagem.
2. **Moderação:** qualquer leitor pode **denunciar** um comentário (uma vez por comentário, indicando o motivo). Com **3 denúncias**, o comentário fica **oculto automaticamente** até ser revisto. O bibliotecário vê a lista de denúncias e decide entre **manter** (as denúncias são arquivadas) ou **remover** (a estrela mantém-se e o comentário desaparece).

**Estados do comentário:** `Publicado` → `Oculto (em revisão)` → `Publicado` | `Removido`.

### 9.4 🟢 "Útil" (CL-55)

**Proposta:** uma marcação por leitor e por avaliação; pode retirar-se; não se pode marcar a própria avaliação.

### 9.5 🟠 Top 5 (CL-56, CL-57)

**O problema:** um livro com uma única avaliação de 5★ ficava à frente de um com 200 avaliações de média 4,8.
**Proposta:** mínimo de **3 avaliações** no período para entrar no Top 5. O período é dado pela **data da avaliação** (último mês, último ano ou intervalo de datas). Desempate: mais avaliações, e depois a avaliação mais recente.

### 9.6 🟢 Avaliações de comentários removidos e de contas eliminadas

Ver 7.3. A classificação (estrelas) conta para a média mesmo se o comentário for removido? **Proposta:** sim, porque o que se remove é o texto ofensivo, e não a classificação.

---

## 10. Notificações (bónus)

| Lacuna | Proposta |
|---|---|
| Hora dos lembretes (CL-60) | Lembretes às 10h00 (não incomodar de madrugada) |
| "Um dia antes" | No dia anterior à data de devolução, às 10h00 |
| "Primeiro dia de atraso" | No dia a seguir à data de devolução, às 10h00 |
| Bibliotecário (CL-61) | Recebe aviso de novos comentários denunciados e de novas requisições para preparar |
| Leitor desativa tudo (US24) | As notificações continuam visíveis numa lista dentro da app |
| Web (CL-62) | Só Android/iOS; na web aparece a lista dentro da app |

---

## 11. Contradições e ambiguidades no próprio enunciado

São pontos a levar ao cliente, porque o texto pode ser lido de duas formas.

| # | Onde | Ambiguidade | Proposta |
|---|---|---|---|
| A1 | US12 | *"no máximo 3 livros requisitados"*: com 3 pode pedir o 4º? | Só requisita se tiver **menos de 3** (secção 2.4) |
| A2 | US13 vs US14 | O leitor devolve (US13), mas o bibliotecário regista o dano "num exemplar devolvido" (US14) | Devolução confirmada pelo bibliotecário (secção 2.3) |
| A3 | US12 vs texto | "A data de devolução é-me apresentada" na requisição, mas o livro só é levantado depois | Data prevista na requisição, definitiva no levantamento (secção 2.1) |
| A4 | US15 | "não haja reservas para esse livro": do livro ou do exemplar? | Do livro (secção 4.3) |
| A5 | US27 | "12 horas antes de a reserva expirar", mas nunca se diz quando expira | 48 h para levantar (secção 5.3) |
| A6 | US18 | "ao devolvê-lo": só nesse momento? | Pode avaliar mais tarde (secção 9.2) |
| A7 | Texto | "comentários ofensivos": filtrar antes, ou só moderar depois? | As duas coisas (secção 9.3) |
| A8 | Secção 3 | "Backoffice web: leitores e bibliotecários usam a mesma app": a app Flutter também corre na web? | Sim: Flutter Web para os computadores (CL-80) |
| A9 | Secção 4.2 | A lista "Exemplos de perguntas" está vazia | Confirmar se falta conteúdo (CL-00) |

---

## 12. Resumo das propostas

| Tema | Proposta resumida | Prioridade | CL |
|---|---|---|---|
| Estados do exemplar | Circulação (5 estados) separada de conservação (4 níveis) | 🔴 | CL-25, CL-70 |
| Início dos 15 dias | No levantamento; data prevista mostrada na requisição | 🔴 | CL-31 |
| Prazo de levantamento | 48 h, depois cancela automaticamente | 🔴 | CL-32 |
| Quem confirma levantamento/devolução | Bibliotecário (o leitor pode iniciar a devolução na app) | 🔴 | CL-33 |
| Limite de livros | Requisitados + emprestados < 3 para pedir outro | 🟠 | CL-35, CL-71 |
| Multa | Valor/dia e máximo configuráveis no servidor; dias de calendário | 🔴 | CL-30, CL-39 |
| Prolongamento | 1 vez, +15 sobre a data atual, bloqueado se houver reserva do livro | 🟠 | CL-34, CL-74 |
| Reservas | Máx. 3, FIFO, 48 h para levantar | 🔴 | CL-36, CL-37 |
| Dano | Sem custo; Multa com tipo para o futuro; 1–5 fotos | 🟠 | CL-38 |
| Registo de leitor | Autorregisto, número gerado automaticamente | 🔴 | CL-01, CL-02 |
| Menores | Consentimento parental < 13 anos (RGPD/Lei 58/2019) | 🔴 | CL-77 |
| Eliminar conta | Bloqueado com pendências; apagar dados pessoais, anonimizar histórico | 🔴 | CL-13, CL-14 |
| ISBN | Aceita 10 e 13, guarda 13, valida o dígito de controlo | 🟠 | CL-20 |
| Fontes | Prioridade por campo, origem guardada, sempre editável | 🔴 | CL-21–23 |
| Avaliações | 1 por leitor/livro; quem tem empréstimo concluído | 🔴 | CL-50, CL-51 |
| Moderação | Filtro de palavras + 3 denúncias ocultam + bibliotecário decide | 🔴 | CL-52–54 |
| Top 5 | Mínimo 3 avaliações no período | 🟠 | CL-56, CL-57 |
