# Modelo Conceptual de Domínio

**Responsável:** Guilherme Gomes (Base de Dados), com Daniel Souza (Design) · **Revisora:** Daniane Souza

Diagrama de classes **conceptual** em UML: conceitos, atributos, associações e multiplicidades, **sem detalhes de implementação** (sem chaves, sem tipos de dados, sem tecnologia) (Enunciado, secção 4.1).

> **v5 (11/12/2026)** — respostas do cliente: não há levantamento (o empréstimo começa no pedido e a reserva origina o empréstimo); um livro pode ter vários géneros (1..*); só há multa por atraso, sem valor máximo; o Regulamento perde o prazo de levantamento e o valor máximo da multa e ganha os dias de prolongamento.
> **v4 (08/12/2026)** — revisão do professor: sem a classe abstrata Utilizador; o Regulamento passa a estar ligado ao Empréstimo.
> **v3 (29/11/2026)** — segue os slides *Requisitos e Modelação* do professor Carlos Alves: sem cores, atributos só com o nome, associações com nome, **sentido de leitura (▸)** e multiplicidades. Layout reorganizado para nenhuma linha se cruzar.
> **v2 (24/11/2026)** — refeito no formato pedido pelo professor Carlos Alves (CL-81). Baseado nas propostas do grupo em [análise das regras em falta](../05_clarificacoes_cliente/analise_regras_em_falta.md); pode mudar com as respostas do cliente.

![Modelo conceptual de domínio](modelo_dominio.png)

**Ficheiros:** `modelo_dominio.drawio` (editável) · `modelo_dominio.png` (exportado)

## Como foi construído (passos indicados pelo professor)

Como dizem os slides: o modelo mostra os **conceitos do negócio**, não o software. Ainda não há ids, chaves estrangeiras, tipos de dados, métodos, ecrãs, classes Bloc nem tabelas.


1. **Identificar as classes** — a partir dos substantivos do enunciado: Leitor, Bibliotecário, Livro, Exemplar, Autor, Género, Empréstimo, Multa, Dano, Reserva, Avaliação, Denúncia, MarcaçãoÚtil, Notificação, FonteBibliográfica, OrigemDoDado, Regulamento.
2. **Identificar os atributos** — com a notação:
   - `atributo` atributo simples (só o nome, sem tipo)
   - `atributo [0..1]` atributo opcional
   - `atributo [1..5]` / `[0..*]` atributo multivalor
   - `/ atributo` atributo **derivado** (calculado, não é guardado)
3. **Definir as relações** — associações com nome e sentido de leitura (ex.: *Leitor requisita ▸ Empréstimo*) e composições (◆).
4. **Definir as multiplicidades** — em todas as associações (ex.: `1`, `0..1`, `0..*`, `1..*`).

## Enumerações

Conjuntos fixos de valores, ligados à classe que os usa por uma **seta a tracejado**:

| Enumeração | Valores | Usada por |
|---|---|---|
| EstadoCirculação | Disponível, Emprestado, ForaDeCirculação | Exemplar |
| EstadoConservação | Novo, Bom, Razoável, Mau | Exemplar |
| EstadoEmpréstimo | Emprestado, Devolvido | Empréstimo |
| EstadoReserva | EmEspera, Concluída, Cancelada | Reserva |
| TipoMulta | Atraso (nesta versão; preparado para outros tipos, CL-38) | Multa |
| EstadoPagamento | PorPagar, Paga | Multa |
| EstadoComentário | Publicado, Removido | Avaliação |
| EstadoDenúncia | Pendente, Resolvida | Denúncia |
| TipoNotificação | Empréstimo, Lembrete, Reserva | Notificação, Leitor (bónus) |

## Atributos derivados

| Classe | Atributo derivado | Como se calcula |
|---|---|---|
| Leitor | / idade | a partir da dataNascimento (informativa: não há restrições de idade, CL-77) |
| Livro | / classificaçãoMédia, / nºAvaliações | a partir das avaliações do livro |
| Livro | / exemplaresDisponíveis | exemplares com estadoCirculação = Disponível |
| Empréstimo | / diasAtraso | hoje (ou dataDevolução) − dataPrevistaDevolução |
| Reserva | / posiçãoNaFila | reservas EmEspera do mesmo livro criadas antes + 1 |
| Avaliação | / nºÚtil | nº de marcações útil |

## Decisões

| # | Decisão | Justificação | Origem |
|---|---|---|---|
| D1 | **Leitor** e **Bibliotecário** como conceitos separados, cada um com nome e email; sem a classe abstrata Utilizador | O modelo de domínio só tem conceitos do negócio; "utilizador" é um conceito de software (contas e papéis), que fica para o desenho | Revisão do professor (08/12/2026); Enunciado §3 |
| D2 | **Exemplar** separado de **Livro** (composição: o livro tem 0..* exemplares) | O exemplar tem código próprio e estado próprio; é o alvo da requisição | Enunciado §2 |
| D3 | O Exemplar tem dois estados: **conservação** e **circulação** | Onde está o exemplar é diferente de como está fisicamente | Análise 1.1 (CL-25, CL-70) |
| D4 | **OrigemDoDado** compõe o Livro e liga à **FonteBibliográfica** | "indicar de onde veio cada dado"; novas fontes no futuro | Enunciado §2; CL-21, CL-22 |
| D5 | **Multa** (0..*, no máximo uma de cada tipo) e **Dano** (0..1) em composição com o **Empréstimo** | Só existem no contexto de um empréstimo. Nesta versão só há multa por **atraso**, que é registada no 1.º dia de atraso e cresce todos os dias até à devolução; o tipo fica preparado para outros tipos de multa | US13, US14; CL-38, CL-72 |
| D6 | **Regulamento** com prazos, valores e limites, em vigor a partir de uma data (`dataInício`); cada **Empréstimo** *segue ▸* 1 Regulamento | Regras iguais para todos e configuráveis. Se o bibliotecário mudar uma regra, os empréstimos já feitos continuam com as regras em vigor quando foram requisitados | Enunciado §2; análise 3.1; revisão do professor (08/12/2026) |
| D7 | **Denúncia** e **MarcaçãoÚtil** em composição com a **Avaliação** | Só fazem sentido associadas a uma avaliação | Enunciado §2; US21 |
| D8 | Uma avaliação por leitor e por livro | Não inflacionar a média; a US19 permite alterar | CL-50 |
| D9 | Bibliotecário 0..1 → Empréstimo ("regista devolução") | Só o bibliotecário regista a devolução; não há levantamento | CL-33, CL-32 |
| D10 | Interesses do Leitor = associação a Género (0..*); um Livro é *classificado em* 1..* Géneros | As sugestões (US4) são por género; um livro pode ter vários géneros | CL-11, CL-24 |
| D11 | Preferências de notificação como atributo multivalor do Leitor (`notificaçõesAtivas [0..*]`, tipo TipoNotificação) | Evita uma classe só com uma lista; bónus (WP#5) | US24 |
| D12 | Reserva 0..1 —*origina*→ 0..1 **Empréstimo** | Não há levantamento: quando um exemplar fica disponível, a reserva do 1.º da fila passa automaticamente a empréstimo | US16; CL-37 |
| D13 | Exemplar com `motivoRetirada [0..1]` | Ao retirar um exemplar de circulação regista-se o motivo (dano, perda, abate…) | RF-09, UC13 |
