# Requisitos não funcionais (FURPS+)

**Responsável:** Diogo Santos (Segurança), com contributos de todos · **Revisor:** Guilherme Gomes

Os mesmos requisitos estão também na secção 7 do SRS, com a mesma numeração.

O enunciado não lista requisitos não funcionais: o grupo extraiu-os da descrição do problema (§2), do contexto técnico (§3) e das clarificações, e tornou-os mensuráveis. A coluna **Origem** indica a frase do enunciado ou a clarificação de onde cada um saiu. Os valores marcados com **(proposta)** aguardam a confirmação do cliente.

## 7.1 Funcionalidade (Functionality)

| ID | Requisito | Como se verifica | Origem |
|---|---|---|---|
| RNF-F01 | Os dados pessoais, a fotografia e o histórico de cada leitor só são lidos pelo próprio e pelos bibliotecários. | Com 2 leitores e 1 bibliotecário: pedidos diretos à API do leitor A aos dados do leitor B devolvem 0 linhas em 100% das tabelas e buckets privados. | §2 "os dados de cada leitor, a sua fotografia e o seu histórico de leituras só podem ser vistos pelo próprio leitor e pelos bibliotecários" |
| RNF-F02 | O catálogo (livros, autores, géneros, capas, avaliações publicadas) é de leitura pública. | Pedido sem sessão ao catálogo devolve dados; a qualquer outra tabela devolve 0 linhas. | §2 "O catálogo é público" |
| RNF-F03 | As permissões são aplicadas no servidor, com RLS em todas as tabelas. | 100% das tabelas com RLS ativa; todos os testes de políticas passam. | §2 "não podem ser contornadas" |
| RNF-F04 | Funcionalidades diferentes conforme o papel, definido no servidor. | Um leitor que tente mudar o seu papel pela API é recusado; menus diferentes por papel. | §2 "com funcionalidades diferentes consoante o papel" |
| RNF-F05 | Conformidade com o RGPD: consentimento, minimização de dados, apagamento e acesso aos próprios dados. | Consentimento guardado com data; só são pedidos os dados necessários; o UC05 apaga dados pessoais e fotografia (verificável na BD). | §2 "ao abrigo do RGPD"; CL-13, CL-14 |
| RNF-F06 | Menores de 13 anos só são registados com o encarregado de educação. **(proposta)** | Registo na app recusado para idade < 13 anos. | Lei 58/2019, art. 16.º; CL-77 |
| RNF-F07 | A chave de administração (*service role*) nunca está na app nem no repositório. | Pesquisa no código e no histórico Git sem ocorrências; `.env` no `.gitignore`. | §3 contexto técnico; LAB04 |
| RNF-F08 | Comunicações cifradas. | 100% dos pedidos por HTTPS. | §2 RGPD |

## 7.2 Usabilidade (Usability)

| ID | Requisito | Como se verifica | Origem |
|---|---|---|---|
| RNF-U01 | Texto legível para quem vê mal. | Texto base ≥ 16 sp; com a letra do sistema a 200% não há texto cortado nos ecrãs principais. | §2 "mais de 65 anos, alguns com dificuldades de visão" |
| RNF-U02 | Contraste suficiente. | Contraste ≥ 4,5:1 (texto normal) e ≥ 3:1 (texto grande e ícones), WCAG 2.1 AA. | idem |
| RNF-U03 | Elementos fáceis de tocar. | Áreas de toque ≥ 48 × 48 dp. | idem |
| RNF-U04 | Compatível com leitor de ecrã. | TalkBack/VoiceOver lê todos os elementos interativos dos ecrãs principais. | idem |
| RNF-U05 | Ícones com texto e mensagens claras. | 0 botões só com ícone nos fluxos principais; cada mensagem de erro diz o que fazer. | idem |
| RNF-U06 | Ações principais em poucos passos. | Requisitar a partir do catálogo em ≤ 3 toques; registar um livro só com o ISBN em ≤ 4 passos. | §2 "Registar um livro à mão é demorado" |
| RNF-U07 | Confirmação antes de ações irreversíveis. | Eliminar conta, cancelar reserva e remover comentário pedem confirmação. | §2 RGPD |
| RNF-U08 | Interface em português de Portugal. **(proposta)** | 100% dos textos em pt-PT. | CL-05 |

## 7.3 Fiabilidade (Reliability)

| ID | Requisito | Como se verifica | Origem |
|---|---|---|---|
| RNF-R01 | Um exemplar nunca fica emprestado ou requisitado a duas pessoas. | Teste com 10 pedidos simultâneos ao último exemplar: exatamente 1 aceite; restrição única na BD. | §2 "já aconteceu o mesmo exemplar ficar registado como emprestado a duas pessoas" |
| RNF-R02 | Prazos e multas calculados só no servidor. | O cálculo existe só em funções do servidor; um pedido à API com datas ou valores alterados é ignorado. | §2 "não quer que o cálculo de prazos e multas dependa da versão da app" |
| RNF-R03 | As regras de negócio não podem ser contornadas pelo cliente. | Cada regra de RF-12, RF-15, RF-16 e RF-18 tem um teste no servidor que a tenta violar pela API. | §2 "não podem ser contornadas" |
| RNF-R04 | Operações compostas são atómicas. | Requisição, devolução com multa e registo de dano correm numa transação; uma falha a meio não deixa dados parciais. | §2 |
| RNF-R05 | A falha de uma fonte bibliográfica não impede o registo do livro. | Com uma fonte desligada, o preenchimento usa as outras em ≤ 5 s. | §2 "por vezes só uma conhece o ISBN" |
| RNF-R06 | Sem rede, a app não perde dados nem bloqueia. | Ações que precisam de rede mostram uma mensagem; os formulários mantêm o que foi escrito. | §2 "A cobertura de rede é fraca" |

## 7.4 Desempenho (Performance)

| ID | Requisito | Como se verifica | Origem |
|---|---|---|---|
| RNF-P01 | Baixo consumo de dados móveis. | Listas de 20 itens; capas em miniatura ≤ 30 KB; fotografias enviadas ≤ 500 KB. | §2 "tarifários com poucos dados móveis" |
| RNF-P02 | Imagens em cache no dispositivo. | Abrir o mesmo ecrã uma 2.ª vez não volta a descarregar as capas. | idem |
| RNF-P03 | Pesquisa no catálogo rápida. | Resposta em ≤ 2 s em 4G com 10 000 livros na BD. **(proposta)** | §2 |
| RNF-P04 | Preenchimento por ISBN rápido. | Resultado combinado em ≤ 5 s (fontes em paralelo). | §2 "ver a app preencher automaticamente" |
| RNF-P05 | Consulta com rede fraca ou sem rede. | O último catálogo, empréstimos e reservas consultados abrem sem rede, em modo de leitura. **(proposta, CL-03)** | §2 "A cobertura de rede é fraca" |
| RNF-P06 | Horas de maior afluência. | A requisição continua correta e responde em ≤ 3 s com 50 pedidos simultâneos. **(proposta)** | §2 "Nas horas de maior afluência" |

## 7.5 Suportabilidade (Supportability)

| ID | Requisito | Como se verifica | Origem |
|---|---|---|---|
| RNF-S01 | Testes automáticos. | Cobertura ≥ 60% do código da app (`flutter test --coverage`), verificada em cada Pull Request. | §2 "cobertura de pelo menos 60% do código da aplicação móvel" |
| RNF-S02 | Código organizado. | Clean Architecture por feature (domain / data / presentation); `flutter analyze` sem erros. | §2 "código organizado"; LAB02 |
| RNF-S03 | Código documentado. | Classes públicas com comentário de documentação; README com instruções para correr a app, as migrações e os testes. | §2 "documentado" |
| RNF-S04 | Novas fontes bibliográficas sem alterar o código existente. | Uma fonte nova = 1 classe que implementa a interface comum + 1 registo de configuração; 0 alterações à lógica de combinação. | §2 "admite acrescentar outras fontes no futuro" |
| RNF-S05 | Regras configuráveis sem nova versão da app. | Prazos, valores de multa e limites lidos da tabela `regulamento`. | §2 "as regras têm de ser iguais para todos" |
| RNF-S06 | Base de dados reproduzível. | Correr as migrações SQL do repositório num projeto vazio recria a BD completa. | §3 "a estrutura da base de dados … fica num repositório Git" |

## 7.6 Restrições (+)

### Design

| ID | Requisito | Como se verifica | Origem |
|---|---|---|---|
| RNF-D01 | App multiplataforma em Flutter. | Um único código-fonte para Android, iOS e web. | §1, §3 |
| RNF-D02 | Gestão de estado com Bloc e/ou Cubit. | Lógica de apresentação toda em Blocs/Cubits; nenhuma chamada ao Supabase nos widgets. | §1, §3 |
| RNF-D03 | Injeção de dependências. | Dependências registadas num único ponto (`get_it`), como no LAB02. | LAB02 |

### Implementação

| ID | Requisito | Como se verifica | Origem |
|---|---|---|---|
| RNF-I01 | Backend em Supabase (PostgreSQL, Auth, Storage, Edge Functions). | Nenhum outro backend no projeto. | §3 "O backend é a Supabase" |
| RNF-I02 | Código, estrutura da BD e Edge Functions num repositório Git. | Pastas `app/` e `supabase/` (migrations, functions) no repositório. | §3 |
| RNF-I03 | Regras de negócio críticas no servidor. | Requisição, devolução e multa, prolongamento, reservas, validação de avaliações e consulta às fontes em funções SQL ou Edge Functions. | §2; RNF-R02 |
| RNF-I04 | Ficheiros no Supabase Storage. | 3 buckets: capas (público), fotografias de leitores e de danos (privados). | §2; enunciado §8 "Supabase Storage" |

### Interface

| ID | Requisito | Como se verifica | Origem |
|---|---|---|---|
| RNF-IF01 | Integração com catálogos bibliográficos públicos. | Google Books API e Open Library API consultadas pelo ISBN. | §2 "como o Google Books e a Open Library" |
| RNF-IF02 | Notificações através do FCM *(bónus)*. | Envio pelo Firebase Cloud Messaging a partir do servidor. | §3 |
| RNF-IF03 | Leitura do código do exemplar ao balcão. **(proposta)** | O código pode ser escrito à mão ou lido com a câmara. | §2 (levantamento e devolução na biblioteca) |

### Físicas

| ID | Requisito | Como se verifica | Origem |
|---|---|---|---|
| RNF-FI01 | Funciona em telemóveis Android e iPhone, tablets e computadores. | Testado em Android (telemóvel e tablet), iOS (se houver dispositivo) e web. | §2 "Android e iPhone, como tablets e computadores" |
| RNF-FI02 | Layout adaptável ao ecrã. | Sem elementos cortados de 360 dp a 1440 px. | idem |
| RNF-FI03 | Versões mínimas. **(proposta)** | Android 8.0+ e iOS 13+. | §2 |

**Total:** 47 requisitos não funcionais (F 8 · U 8 · R 6 · P 6 · S 6 · Design 3 · Implementação 4 · Interface 3 · Físicas 3).
