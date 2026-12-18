# Guia visual acessível

Regras visuais da app da biblioteca. Muitos leitores têm **mais de 65 anos** e alguns veem mal, por isso a acessibilidade vem primeiro (RNF-U01 a U05, SRS §5.1). Todos os WP usam estas regras e os componentes de `lib/core/widgets/` (card 24).

## 1. Cores

Contraste medido com a fórmula da WCAG 2.1. Mínimo exigido: **4,5:1** no texto normal (RNF-U02).

### Modo claro

| Papel | Cor | Uso | Contraste |
|---|---|---|---|
| Primária | `#1D4E89` (azul) | botões principais, ligações, item ativo | 8,1:1 sobre o fundo · 8,4:1 com texto branco |
| Secundária | `#6B4E16` (castanho) | destaques secundários | 7,7:1 com texto branco |
| Fundo | `#FFFBF5` (branco quente) | fundo dos ecrãs | — |
| Fundo de cartão | `#F3EDE4` | cartões de livros, caixas | 14,7:1 com o texto |
| Texto | `#1C1B1F` | texto principal | 16,6:1 |
| Texto secundário | `#49454F` | autores, datas, ajudas | 9,1:1 |
| Contorno | `#6F6A73` | bordas dos campos | 5,1:1 |
| Erro | `#B3261E` | mensagens de erro | 6,3:1 |
| Sucesso | `#1E6B34` | "disponível", confirmações | 6,4:1 |

### Modo escuro

| Papel | Cor | Contraste sobre o fundo `#141218` |
|---|---|---|
| Primária | `#A9C7FF` | 10,9:1 (7,8:1 com texto `#00305F`) |
| Secundária | `#E8C27A` | 7,8:1 com texto `#3F2D00` |
| Texto | `#E7E1E8` | 14,5:1 |
| Texto secundário | `#CAC4CF` | 10,9:1 |
| Contorno | `#948F99` | 5,9:1 |
| Erro | `#FFB4AB` | 11,0:1 |
| Sucesso | `#8FD8A0` | 11,1:1 |

**Regra:** a cor **nunca** é a única forma de dar uma informação. "Disponível" tem ícone ✓ e texto; um erro tem ícone e texto.

## 2. Letra

- Letra do sistema (Roboto no Android, SF no iPhone), sem letras decorativas.
- **Texto base: 16** (corpo) e **18** nos campos e textos importantes (RNF-U01).
- A letra **aumenta com o tamanho escolhido no telemóvel**, até 200%. Nunca se fixa o tamanho da letra; os ecrãs testam-se com letra grande (sem texto cortado).
- Títulos a negrito (600), nunca só com maiúsculas.

| Estilo | Tamanho | Uso |
|---|---|---|
| `titleLarge` | 22 | título do ecrã |
| `titleMedium` | 18 | título de cartão (nome do livro) |
| `bodyLarge` | 18 | texto dos campos, mensagens |
| `bodyMedium` | 16 | texto normal |
| `labelLarge` | 16 | texto dos botões |
| `bodySmall` | 14 | só notas secundárias (nunca informação essencial) |

## 3. Toque e espaço

- Botões, campos e itens de lista com **pelo menos 48 × 48** (RNF-U03).
- Espaço entre elementos: múltiplos de 8 (8, 16, 24, 32).
- Margem dos ecrãs: 16 no telemóvel, 24 em tablet/computador; formulários com largura máxima de 480.
- Requisitar um livro a partir do catálogo em **até 3 toques** (RNF-U06).

## 4. Ícones e texto

- **Todos os botões têm texto**; o ícone é só um reforço (RNF-U05).
- Os ícones da barra de navegação têm sempre o nome por baixo.
- As imagens têm descrição para o leitor de ecrã (TalkBack/VoiceOver, RNF-U04); as decorativas são ignoradas.

## 5. Mensagens

- Dizem **o que aconteceu e o que fazer**: "Tem uma multa por pagar. Fale com o bibliotecário." — nunca erros técnicos.
- Ações que não se podem desfazer (eliminar conta, cancelar reserva, remover comentário) pedem confirmação (RNF-U07).
- Português de Portugal, tratamento formal ("Tem", "Escolha").

## 6. Componentes base

| Componente | Quando usar | Regras |
|---|---|---|
| **Botão principal** | a ação mais importante do ecrã (1 por ecrã) | fundo primário, texto branco, altura ≥ 48, largura total nos formulários; ao carregar mostra um indicador **e** mantém o texto |
| **Botão secundário** | outras ações (Cancelar, Criar conta) | contorno, sem fundo |
| **Campo de texto** | formulários | rótulo sempre visível (nunca só *placeholder*), ajuda por baixo, erro a vermelho com ícone; palavra-passe com botão "Mostrar" |
| **Cartão de livro** | catálogo, pesquisa, sugestões | capa (64 × 96, em cache), título, autores, disponibilidade com ícone e texto; o cartão todo é tocável |
| **Lista** | empréstimos, reservas, leitores | um item por linha, altura ≥ 56, separador fino |
| **Mensagem de erro** | falhas de rede ou regras | caixa vermelha clara, ícone, texto, botão "Tentar de novo" quando faz sentido |
| **Ecrã vazio** | listas sem resultados | ícone grande, frase que explica, ação sugerida (ex.: "Ver o catálogo") |
| **A carregar** | enquanto chegam os dados | indicador circular + "A carregar…" |
| **Sem rede** | sem ligação | aviso no topo com a hora da última atualização; os dados ficam visíveis só para leitura (RNF-R06) |

## 7. Imagens

- Capas nas listas até **30 KB**; fotografias enviadas comprimidas até **500 KB** (RNF-P01).
- Imagens guardadas em cache no dispositivo (RNF-P02).
- Sem capa: ícone de livro sobre o fundo de cartão.

## Aprovação

| Elemento | Aprovado |
|---|---|
| Daniane (WP#2) | ☐ |
| Diogo (WP#1) | ☐ |
| Guilherme (WP#3) | ☐ |
| Daniel (WP#4) | ☐ |
