# Requisitos não funcionais (FURPS+)

**Responsável:** Diogo Santos (Segurança), com contributos de todos · **Revisor:** Guilherme Gomes

Os mesmos requisitos estão também na secção 7 do SRS, com a mesma numeração.

O enunciado não lista requisitos não funcionais: o grupo extraiu-os da descrição do problema (§2), do contexto técnico (§3) e das clarificações. Cada requisito tem uma frase e, quando faz sentido, um valor que se pode medir. A coluna **Origem** indica de onde saiu. Os valores marcados com **(decisão do grupo)** não foram perguntados ao cliente: são escolhas do grupo.

> **v4 (11/12/2026)** — atualizados com as [respostas do cliente](../05_clarificacoes_cliente/clarificacoes.md): o RNF-F05 passa a dizer que não há verificação de idade (CL-77), o RNF-R06 foi confirmado (CL-03) e o RNF-R01 deixa de falar em requisição, porque o empréstimo começa logo no pedido (CL-32).

> **v3 (08/12/2026)** — simplificados depois da revisão do professor: saiu a coluna "Como se verifica" (eram casos de teste); foram juntados os requisitos repetidos e o antigo RNF-P05 (consulta sem rede) passou para Fiabilidade (RNF-R06). A tabela de correspondência com a numeração anterior está no fim.

## 7.1 Funcionalidade (Functionality)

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

## 7.2 Usabilidade (Usability)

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

## 7.3 Fiabilidade (Reliability)

| ID | Requisito | Origem |
|---|---|---|
| RNF-R01 | Um exemplar nunca fica emprestado a duas pessoas, mesmo com pedidos ao mesmo tempo (incluindo a passagem automática de uma reserva a empréstimo). | §2 "já aconteceu o mesmo exemplar ficar registado como emprestado a duas pessoas" |
| RNF-R02 | Prazos, multas e regras de negócio são calculados e validados só no servidor, na hora de Portugal (Europe/Lisbon), incluindo a atualização diária das multas. | §2 "não quer que o cálculo de prazos e multas dependa da versão da app" |
| RNF-R03 | Requisição, devolução com multa, passagem de reserva a empréstimo e registo de dano são feitos numa só transação: ou fica tudo registado, ou nada. | §2 |
| RNF-R04 | Se uma fonte bibliográfica falhar, o livro pode ser registado com a outra ou à mão. | §2 "por vezes só uma conhece o ISBN" |
| RNF-R05 | Sem rede, a app não fecha nem perde o que o utilizador escreveu. | §2 "A cobertura de rede é fraca" |
| RNF-R06 | Sem rede, os últimos dados consultados (catálogo, empréstimos, reservas) podem ser vistos em modo de leitura. *(CL-03)* | idem |
| RNF-R07 | Cópia de segurança semanal da base de dados. **(decisão do grupo)** | §2 RGPD |

## 7.4 Desempenho (Performance)

| ID | Requisito | Origem |
|---|---|---|
| RNF-P01 | Imagens comprimidas: capas nas listas até 30 KB, fotografias enviadas até 500 KB. | §2 "tarifários com poucos dados móveis" |
| RNF-P02 | As imagens ficam em cache no dispositivo e não são descarregadas de novo. | idem |
| RNF-P03 | A pesquisa no catálogo responde em até 2 s. **(decisão do grupo)** | §2 |
| RNF-P04 | O preenchimento por ISBN responde em até 5 s. | §2 "ver a app preencher automaticamente" |
| RNF-P05 | Nas horas de maior afluência, a requisição responde em até 3 s. **(decisão do grupo)** | §2 "Nas horas de maior afluência" |

## 7.5 Suportabilidade (Supportability)

| ID | Requisito | Origem |
|---|---|---|
| RNF-S01 | Testes automáticos com cobertura de pelo menos 60% do código da app. | §2 "cobertura de pelo menos 60% do código da aplicação móvel" |
| RNF-S02 | Código organizado em Clean Architecture (domain / data / presentation). | §2 "código organizado"; LAB02 |
| RNF-S03 | Código documentado e README com as instruções para correr a app e os testes. | §2 "documentado" |
| RNF-S04 | Uma nova fonte bibliográfica acrescenta-se sem alterar o código existente. | §2 "admite acrescentar outras fontes no futuro" |
| RNF-S05 | Prazos, valores e limites mudam-se no Regulamento, sem nova versão da app. | §2 "as regras têm de ser iguais para todos" |
| RNF-S06 | A base de dados é recriada a partir das migrações SQL do repositório. | §3 "a estrutura da base de dados … fica num repositório Git" |

## 7.6 Restrições (+)

### Design

| ID | Requisito | Origem |
|---|---|---|
| RNF-D01 | App multiplataforma em Flutter, com um único código-fonte. | §1, §3 |
| RNF-D02 | Gestão de estado com Bloc e/ou Cubit. | §1, §3 |
| RNF-D03 | Injeção de dependências num único ponto (`get_it`). | LAB02 |

### Implementação

| ID | Requisito | Origem |
|---|---|---|
| RNF-I01 | Backend em Supabase: PostgreSQL, Auth, Storage e Edge Functions. | §3 "O backend é a Supabase" |
| RNF-I02 | Código, estrutura da base de dados e Edge Functions num repositório Git. | §3 |
| RNF-I03 | Imagens no Supabase Storage: capas públicas; fotografias de leitores e de danos privadas. | §2; §8 |
| RNF-I04 | Supabase Realtime em duas tabelas: o nº de exemplares disponíveis de um livro (WP#2) e o estado das reservas do leitor (WP#3) atualizam-se sozinhos no ecrã. | CL-85 |

### Interface

| ID | Requisito | Origem |
|---|---|---|
| RNF-IF01 | Integração com o Google Books e a Open Library, pelo ISBN. | §2 "como o Google Books e a Open Library" |
| RNF-IF02 | Notificações através do Firebase Cloud Messaging *(bónus)*. | §3 |
| RNF-IF03 | O código do exemplar pode ser escrito à mão ou lido com a câmara. **(decisão do grupo)** | §2 |

### Físicas

| ID | Requisito | Origem |
|---|---|---|
| RNF-FI01 | Funciona em telemóveis e tablets Android e iPhone. A versão para computador não é avaliada. | §2 "Android e iPhone, como tablets e computadores"; CL-80, CL-84 |
| RNF-FI02 | O layout adapta-se ao tamanho do ecrã. | idem |
| RNF-FI03 | Versões mínimas: Android 8.0 e iOS 13. **(decisão do grupo)** | §2 |

**Total:** 47 requisitos não funcionais (F 9 · U 8 · R 7 · P 5 · S 6 · Design 3 · Implementação 3 · Interface 3 · Físicas 3).

## Correspondência com a numeração anterior (v2)

| v2 | v3 | | v2 | v3 |
|---|---|---|---|---|
| F01, F02, F03 | F01, F02, F03 | | R04 | R03 |
| F04 | F03 (junto) | | R05, R06 | R04, R05 |
| F05 a F10 | F04 a F09 | | P05 | R06 |
| R01 | R01 | | R08 | R07 |
| R02, R03, R07 | R02 (juntos) | | P06 | P05 |
| I03 | R02 (junto) | | I04 | I03 |

Os restantes (U01–U08, P01–P04, S01–S06, D01–D03, I01, I02, IF01–IF03, FI01–FI03) mantêm o número.
