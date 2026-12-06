# Requisitos funcionais — WP#1 — Leitores

**Responsável:** Diogo Santos · **Revisor:** Daniel Souza

> Regras marcadas com **(proposta)** dependem de uma clarificação ainda sem resposta do cliente (ver [clarificações](../05_clarificacoes_cliente/clarificacoes.md) e [análise das regras em falta](../05_clarificacoes_cliente/analise_regras_em_falta.md)).

**Conceitos usados** (ver [modelo de domínio](../01_modelo_dominio/README.md)): Utilizador, Leitor, Bibliotecário, Género (interesses).

**Regra transversal (RGPD)** — **RN-T1.1** Os dados pessoais, a fotografia e o histórico de um leitor só podem ser vistos pelo próprio e pelos bibliotecários; esta regra é garantida no servidor (políticas RLS), e não apenas escondendo ecrãs. *(Enunciado §2)*

---

### RF-31 — Registar-se como leitor

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-31 |
| **User Story** | US-E1 — Como visitante quero criar uma conta de leitor, para poder requisitar livros. |
| **Ator** | Leitor (visitante) |
| **Descrição** | Um visitante cria uma conta de leitor com os seus dados e consentimento para o tratamento de dados pessoais. |
| **Pré-condições** | O visitante não tem sessão iniciada. |
| **Pós-condições** | Existe uma conta com o papel Leitor e um número de leitor único; o consentimento fica registado com data. |
| **Origem** | Enunciado §2 (RGPD); CL-01, CL-02, CL-10, CL-77 |

**Cenário principal**
1. O visitante escolhe "Criar conta".
2. O sistema pede nome, email, telemóvel, data de nascimento e palavra-passe, e mostra a política de privacidade.
3. O visitante preenche e aceita o tratamento de dados.
4. O sistema cria a conta, gera o número de leitor e inicia a sessão.

**Cenários secundários**
- **3.1** Email já registado: o sistema informa e sugere recuperar a palavra-passe.
- **3.2** O visitante não aceita o tratamento de dados: a conta não é criada.
- **3.3** O visitante tem menos de 13 anos: o sistema informa que o registo tem de ser feito na biblioteca com o encarregado de educação. **(proposta, CL-77)**

**Regras de negócio**
- **RN-31.1** O leitor regista-se sozinho na app. **(proposta, CL-01)**
- **RN-31.2** O número de leitor é gerado automaticamente, sequencial e único (ex.: `L000123`). **(proposta, CL-02)**
- **RN-31.3** Dados obrigatórios: nome, email, telemóvel, data de nascimento; fotografia opcional. **(proposta, CL-10, CL-15)**
- **RN-31.4** O consentimento é explícito e fica guardado com a data.
- **RN-31.5** O registo cria sempre o papel Leitor; um utilizador nunca escolhe ser bibliotecário.

**Critérios de aceitação**
- **CA-31.1** Dado um visitante com dados válidos que aceita a política, quando cria a conta, então fica com sessão iniciada e um número de leitor único.
- **CA-31.2** Dado um email já usado, quando tenta criar conta, então o sistema mostra "Email já registado".
- **CA-31.3** Dado um pedido à API com `papel = bibliotecário`, quando a conta é criada, então o papel guardado é Leitor.
- **CA-31.4** Dada uma data de nascimento com menos de 13 anos, quando tenta criar conta, então o registo não é feito e é mostrada a indicação para ir à biblioteca.

---

### RF-32 — Iniciar e terminar sessão

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-32 |
| **User Story** | US-E2 — Como leitor ou bibliotecário quero iniciar sessão, para ver as funcionalidades do meu papel. |
| **Ator** | Leitor, Bibliotecário |
| **Descrição** | O utilizador entra com email e palavra-passe; a app mostra as funcionalidades do seu papel. |
| **Pré-condições** | O utilizador tem conta. |
| **Pós-condições** | Sessão iniciada; menus de acordo com o papel. |
| **Origem** | Enunciado §3 |

**Regras de negócio**
- **RN-32.1** O papel vem do servidor (perfil), nunca de uma escolha na app.
- **RN-32.2** A sessão mantém-se ao fechar a app, até o utilizador terminar sessão.

**Critérios de aceitação**
- **CA-32.1** Dado um leitor, quando inicia sessão, então vê o catálogo, os empréstimos e as reservas, e não vê a gestão de livros nem de leitores.
- **CA-32.2** Dado um bibliotecário, quando inicia sessão, então vê também a gestão de livros, exemplares, leitores, devoluções e moderação.
- **CA-32.3** Dada uma palavra-passe errada, quando tenta entrar, então o sistema mostra "Email ou palavra-passe incorretos" (sem dizer qual).

---

### RF-01 — Consultar e atualizar os meus dados pessoais, fotografia e interesses

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-01 |
| **User Story** | US1 — Como Leitor quero consultar e atualizar os meus dados pessoais, a minha fotografia e os meus interesses, para a biblioteca ter os meus dados certos e eu receber sugestões a meu gosto. |
| **Ator** | Leitor |
| **Descrição** | O leitor vê e altera os seus dados, a sua fotografia e os géneros que lhe interessam. |
| **Pré-condições** | O leitor tem sessão iniciada. |
| **Pós-condições** | Os dados ficam atualizados; a fotografia fica guardada no armazenamento privado. |
| **Origem** | Enunciado §2 e §5 (US1); CL-10, CL-11, CL-15 |

**Cenário principal**
1. O leitor abre "O meu perfil".
2. O sistema mostra os dados, a fotografia, o número de leitor e os interesses.
3. O leitor altera dados, escolhe uma nova fotografia (galeria ou câmara) e/ou marca os géneros de interesse.
4. O leitor guarda.
5. O sistema valida, comprime a fotografia, guarda e confirma.

**Cenários secundários**
- **4.1** Campo obrigatório vazio ou email inválido: o sistema assinala e não guarda.
- **5.1** Falha no envio da fotografia: os outros dados são guardados e o sistema avisa que a fotografia não foi atualizada.

**Regras de negócio**
- **RN-01.1** O leitor não pode alterar o seu número de leitor nem o seu papel.
- **RN-01.2** Interesses = géneros do catálogo, escolha múltipla. **(proposta, CL-11)**
- **RN-01.3** A fotografia é comprimida antes do envio e só é visível pelo próprio e pelos bibliotecários.
- **RN-01.4** Formatos de fotografia: JPG, PNG ou WebP.

**Critérios de aceitação**
- **CA-01.1** Dado um leitor, quando altera o telemóvel e guarda, então o novo telemóvel aparece no perfil.
- **CA-01.2** Dado um leitor, quando marca os interesses "Policial" e "Romance", então as sugestões (RF-04) passam a usar esses géneros.
- **CA-01.3** Dado um leitor com nova fotografia, quando guarda, então a fotografia aparece no perfil e o ficheiro enviado tem menos de 500 KB.
- **CA-01.4** Dado o leitor A, quando tenta ler o endereço da fotografia do leitor B, então o acesso é recusado.
- **CA-01.5** Dado um pedido à API para alterar o próprio papel, quando é processado, então é recusado.

---

### RF-02 — Consultar o detalhe de um leitor pelo número de leitor

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-02 |
| **User Story** | US2 — Como Bibliotecário quero consultar o detalhe de um leitor dado o seu número de leitor, para o atender ao balcão sabendo o que tem emprestado, reservado e por pagar. |
| **Ator** | Bibliotecário |
| **Descrição** | O bibliotecário introduz um número de leitor e vê os dados, a fotografia, os empréstimos, as reservas e as multas desse leitor. |
| **Pré-condições** | O bibliotecário tem sessão iniciada. |
| **Pós-condições** | Nenhuma (consulta). |
| **Origem** | Enunciado §5 (US2); CL-02 |

**Cenário principal**
1. O bibliotecário introduz o número de leitor.
2. O sistema mostra os dados pessoais, a fotografia, os empréstimos ativos, as requisições por levantar, as reservas e as multas por pagar.

**Cenários secundários**
- **2.1** Número inexistente: o sistema mostra "Leitor não encontrado".

**Regras de negócio**
- **RN-02.1** Só bibliotecários acedem ao detalhe de outros leitores (RN-T1.1).

**Critérios de aceitação**
- **CA-02.1** Dado o leitor `L000123` com 2 empréstimos, quando o bibliotecário pesquisa `L000123`, então vê os dados e os 2 empréstimos.
- **CA-02.2** Dado um número inexistente, quando é pesquisado, então aparece "Leitor não encontrado".
- **CA-02.3** Dado um leitor com sessão iniciada, quando pede à API o detalhe de outro leitor, então não obtém dados.

---

### RF-03 — Pesquisar leitores por nome, telemóvel ou email

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-03 |
| **User Story** | US3 — Como Bibliotecário quero pesquisar leitores por nome, telemóvel ou email, para encontrar um leitor que não sabe o seu número. |
| **Ator** | Bibliotecário |
| **Descrição** | O bibliotecário procura leitores por texto parcial e abre o detalhe (RF-02). |
| **Pré-condições** | O bibliotecário tem sessão iniciada. |
| **Pós-condições** | Nenhuma (consulta). |
| **Origem** | Enunciado §5 (US3) |

**Regras de negócio**
- **RN-03.1** A pesquisa aceita parte do nome (sem distinguir maiúsculas nem acentos), o telemóvel completo ou parcial e o email.
- **RN-03.2** Resultados paginados (20 por página).
- **RN-03.3** Só bibliotecários pesquisam leitores.

**Critérios de aceitação**
- **CA-03.1** Dado o leitor "José Gonçalves", quando o bibliotecário pesquisa "goncalves", então o leitor aparece.
- **CA-03.2** Dado o telemóvel 912345678, quando o bibliotecário pesquisa "912345", então o leitor aparece.
- **CA-03.3** Dada uma pesquisa sem resultados, então o sistema mostra "Nenhum leitor encontrado".

---

### RF-04 — Receber sugestões de livros com base nos interesses

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-04 |
| **User Story** | US4 — Como Leitor quero receber sugestões de livros com base nos meus interesses, para descobrir livros de que vou gostar. |
| **Ator** | Leitor |
| **Descrição** | O sistema sugere livros dos géneros de interesse do leitor que ele ainda não leu. |
| **Pré-condições** | O leitor tem sessão iniciada. |
| **Pós-condições** | Nenhuma (consulta). |
| **Origem** | Enunciado §5 (US4); CL-11, CL-12 |

**Regras de negócio**
- **RN-04.1** Sugestões = livros dos géneros de interesse, excluindo os que o leitor já requisitou. **(proposta, CL-12)**
- **RN-04.2** Ordenadas pela classificação média (WP#4) e depois pelo número de avaliações; máximo 10. **(proposta)**
- **RN-04.3** Sem interesses definidos, o sistema mostra o Top 5 geral e convida a escolher interesses.

**Critérios de aceitação**
- **CA-04.1** Dado um leitor com o interesse "Policial", quando abre as sugestões, então só vê livros policiais.
- **CA-04.2** Dado que o leitor já requisitou "Livro X" (policial), quando abre as sugestões, então "Livro X" não aparece.
- **CA-04.3** Dado um leitor sem interesses, quando abre as sugestões, então vê o Top 5 geral e a ligação para escolher interesses.

---

### RF-05 — Eliminar a minha conta

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-05 |
| **User Story** | US5 — Como Leitor quero eliminar a minha conta, para os meus dados pessoais deixarem de ser guardados pela biblioteca (RGPD). |
| **Ator** | Leitor |
| **Descrição** | O leitor elimina a conta; o sistema apaga os dados pessoais e a fotografia e anonimiza o histórico (direito ao apagamento, RGPD). |
| **Pré-condições** | O leitor tem sessão iniciada e não tem pendências (RN-05.1). |
| **Pós-condições** | A conta deixa de existir; os dados pessoais e a fotografia são apagados; o histórico de empréstimos e as avaliações ficam anónimos; as reservas são canceladas. |
| **Origem** | Enunciado §2 (RGPD) e §5 (US5); CL-13, CL-14 |

**Cenário principal**
1. O leitor escolhe "Eliminar conta".
2. O sistema verifica se há pendências.
3. O sistema explica o que vai ser apagado e o que fica anónimo, e pede confirmação (palavra-passe).
4. O leitor confirma.
5. O sistema cancela as reservas, apaga os dados pessoais e a fotografia, anonimiza o histórico e as avaliações, e termina a sessão.

**Cenários secundários**
- **2.1** Tem empréstimos ativos, requisições ou multas por pagar: o sistema não permite e lista o que falta resolver.
- **4.1** O leitor cancela: nada muda.

**Regras de negócio**
- **RN-05.1** Não pode eliminar a conta com empréstimos ativos, requisições por levantar ou multas por pagar. **(proposta, CL-13)**
- **RN-05.2** Dados pessoais e fotografia são apagados; histórico de empréstimos e avaliações ficam associados a "Leitor anónimo". **(proposta, CL-14)**
- **RN-05.3** A eliminação é feita no servidor (inclui apagar a conta de autenticação) e não pode ser desfeita.

**Critérios de aceitação**
- **CA-05.1** Dado um leitor sem pendências, quando confirma a eliminação, então deixa de conseguir iniciar sessão e o seu nome, email, telemóvel e fotografia deixam de existir na base de dados.
- **CA-05.2** Dado um leitor com um empréstimo ativo, quando tenta eliminar a conta, então o sistema recusa e mostra o empréstimo pendente.
- **CA-05.3** Dado um leitor eliminado que tinha avaliado um livro, quando outro leitor vê as avaliações, então a avaliação aparece como "Leitor anónimo".
- **CA-05.4** Dado um leitor eliminado com uma reserva, quando a conta é eliminada, então a reserva fica `Cancelada` e a fila é atualizada.
