## 5.4 Nível 4: modelos de código {#sec-nivel-4}

<!-- Autor: Gabriel Tessarolo. Revisor: a definir. -->

O nível de código apresenta o detalhamento necessário para a implementação. Ele parte dos modelos do Nível 3 ([Seção 5.3](#sec-nivel-3)) e os leva até o ponto em que um desenvolvedor consegue criar o banco, as classes e as operações sem tomar decisões de projeto por conta própria. O público principal é a **equipe de desenvolvimento**, que implementa e mantém o sistema. A **docente avaliadora** usa os modelos para verificar a consistência com os níveis anteriores. Os modelos descrevem a **solução**: o vocabulário é o da implementação (tabelas, tipos, classes, operações), sem perder os nomes do domínio.

**Decisões de produto tomadas nesta seção.** A Seção 3.2 (pendência 6) deixou a escolha de produtos para as Seções 4 e 5.1, e o DIMP-01 fixou Java no back-end e TypeScript no front-end, com o framework Java e o SGBD ainda "a definir". O nível de código precisa de um SGBD para indicar tipos e tamanhos físicos. Por isso esta seção adota:

- **SGBD: PostgreSQL 16** (POSTGRESQL GLOBAL DEVELOPMENT GROUP, 2024). Atende o MEC10 (transações ACID, `CHECK`, chaves estrangeiras compostas), o MEC08 (permissões por tabela com `GRANT`), o MEC13 (índices parciais) e o DDC (instantes com fuso em `TIMESTAMPTZ`, metadados em `JSONB`). É coerente com a notação já usada pela Seção 4.2.4 e pelo dicionário de dados da Parte I, que escreviam `UUID`, `VARCHAR(n)` e `TIMESTAMPTZ`.
- **Framework Java: não fixado.** Os diagramas de classes usam estereótipos neutros («controlador», «serviço de aplicação», «entidade», «repositório SQL») e tipos da biblioteca padrão do Java (`UUID`, `OffsetDateTime`, `LocalDate`, `Optional`). Qualquer framework que ofereça roteamento HTTP, injeção de dependência e controle de transação implementa os modelos sem mudá-los.

A Tabela [-@tbl:n4-modelos] lista os modelos desta seção e seus identificadores.

| ID | Modelo | Tipo | Subseção |
|---|---|---|---|
| EOBD-01 a EOBD-04 | Esquema operacional do BD Feedback, em quatro recortes (um por ECBD) | Especificação textual (tabelas) e script SQL | [5.4.1](#sec-eobd) |
| DCLA-B01 a DCLA-B11 | Classes de cada componente do Back-end (CMP-B01 a CMP-B11) | Diagrama UML de classes | [5.4.2](#sec-dcla) |
| DCLA-F01 a DCLA-F03 | Classes dos componentes do Front-end (CMP-F01 a CMP-F09), em três grupos | Diagrama UML de classes | [5.4.2](#sec-dcla) |
| DSEQ-O01 a DSEQ-O03 | Sequência de três operações de classe | Diagrama UML de sequência | [5.4.3](#sec-dseq-operacoes) |
| CO-01 a CO-03 | Contratos das três operações | Especificação textual (LARMAN, 2007, cap. 11) | [5.4.4](#sec-contratos) |

: Modelos do Nível 4 e seus identificadores {#tbl:n4-modelos}

**Notação.** Os diagramas de classes e de sequência seguem a UML 2.5.1 (OMG, 2017), e cada um tem legenda própria. Os contratos seguem o formato de Larman (2007, cap. 11), com as seções do modelo do enunciado. As fontes dos diagramas estão em `figuras/fontes/`, em PlantUML (PLANTUML, 2026), com o mesmo estilo das figuras da Seção 5.3. O EOBD tem uma fonte executável, `sql/eobd-bd-feedback.sql`, que cria o esquema completo e foi executada sem erro num PostgreSQL 16. A primeira versão dos modelos desta seção foi elaborada com apoio de um assistente de IA (ANTHROPIC, 2026), a partir dos artefatos do repositório. O prompt e as decisões tomadas pelo autor estão no Apêndice I, Seção I.6. Os prefixos novos são **EOBD** (recorte do esquema operacional), **DCLA** (diagrama de classes), **DSEQ-O** (sequência de operação de classe) e **CO** (contrato de operação).

### 5.4.1 Esquema operacional de banco de dados (EOBD) {#sec-eobd}

O EOBD transforma cada entidade do ECBD em uma tabela do PostgreSQL, com tipo e tamanho de cada coluna, e transforma as restrições RI01 a RI10 em chaves, `CHECK`, gatilhos e permissões. Há um recorte de EOBD para cada recorte de ECBD: o EOBD-01 detalha o ECBD-01, e assim por diante. As 22 entidades do ECBD geram 22 tabelas, com os mesmos nomes em minúsculas.

**Convenções.** Todas as tabelas ficam no esquema `feedback`. Os nomes são os do DDC, em minúsculas e no singular. As restrições têm prefixo pelo tipo: `pk_` (chave primária), `fk_` (chave estrangeira), `uq_` (unicidade), `ck_` (verificação) e `ix_` (índice). As enumerações do DDC são gravadas como `VARCHAR` com `CHECK` que lista os valores aceitos, e não como tipo `ENUM` do PostgreSQL. Assim, a lista de valores fica visível na própria tabela e pode ser trocada sem recriar um tipo.

**Conversão de domínios.** A Tabela [-@tbl:eobd-dominios] mostra o tipo físico de cada domínio conceitual do DDC (Seção 5.3.3) e o espaço que ele ocupa (POSTGRESQL GLOBAL DEVELOPMENT GROUP, 2024).

| Domínio do DDC | Tipo no PostgreSQL | Tamanho | Observação |
|---|---|---|---|
| identificador | `UUID` | 16 bytes | Gerado por `gen_random_uuid()` (versão 4, aleatório) |
| identificador da sessão | `VARCHAR(128)` | até 128 caracteres | Valor aleatório levado no cookie (MEC06) |
| texto (n) | `VARCHAR(n)` | até n caracteres | O limite é o do DDC |
| inteiro (nota, ordem, tentativas) | `SMALLINT` | 2 bytes | Faixa de −32.768 a 32.767, suficiente para esses valores |
| data | `DATE` | 4 bytes | Prazo da rodada, data final do plano, data do check-in |
| data-hora | `TIMESTAMPTZ` | 8 bytes | Gravado em UTC e exibido no fuso da organização |
| lógico | `BOOLEAN` | 1 byte | — |
| enumeração | `VARCHAR(n)` + `CHECK (... IN (...))` | n = maior valor da lista | — |
| estrutura chave-valor | `JSONB` | variável | Só em `evento_auditoria.metadados` |

: Conversão dos domínios conceituais para tipos do PostgreSQL {#tbl:eobd-dominios}

**Campos comuns.** Como diz o DDC, toda tabela, exceto `evento_auditoria` e `sessao`, tem `criado_em` e `atualizado_em`, ambos `TIMESTAMPTZ NOT NULL DEFAULT now()`, preenchidos pela aplicação com o relógio do servidor. Para não repetir, as tabelas abaixo não listam esses dois campos. Na `notificacao`, o atributo `criada_em` do DDC é o próprio `criado_em`, e por isso não há coluna separada.

Nas tabelas a seguir, a coluna "Nulo" indica se a coluna aceita valor ausente, e "Restrições" lista as chaves e verificações (o nome completo de cada restrição está no script).

#### EOBD-01 — Organização e catálogo de competências

| Coluna | Tipo | Nulo | Padrão | Restrições |
|---|---|---|---|---|
| **usuario** | | | | |
| id | UUID | não | gen_random_uuid() | PK |
| nome | VARCHAR(150) | não | — | — |
| email | VARCHAR(254) | não | — | UNIQUE; `email = lower(email)` |
| perfil | VARCHAR(12) | não | — | COLABORADOR, GESTOR, RH |
| id_cargo | UUID | não | — | FK → cargo |
| id_time | UUID | sim | — | FK → time |
| ativo | BOOLEAN | não | TRUE | `ativo OR desativado_em IS NOT NULL` |
| desativado_em | TIMESTAMPTZ | sim | — | — |
| anonimizado_em | TIMESTAMPTZ | sim | — | — |
| ciencia_finalidade_em | TIMESTAMPTZ | sim | — | — |
| **credencial** | | | | |
| id_usuario | UUID | não | — | PK; FK → usuario |
| verificador_senha | VARCHAR(255) | não | — | Saída do Argon2id (MEC05) |
| parametros_derivacao | VARCHAR(100) | não | — | — |
| tentativas_falhas | SMALLINT | não | 0 | `>= 0` |
| bloqueada_ate | TIMESTAMPTZ | sim | — | — |
| alterada_em | TIMESTAMPTZ | não | now() | — |
| **time** | | | | |
| id | UUID | não | gen_random_uuid() | PK |
| nome | VARCHAR(100) | não | — | UNIQUE |
| id_gestor | UUID | sim | — | FK → usuario (RI04) |
| ativo | BOOLEAN | não | TRUE | — |
| **cargo** | | | | |
| id | UUID | não | gen_random_uuid() | PK |
| nome | VARCHAR(100) | não | — | UNIQUE |
| ativo | BOOLEAN | não | TRUE | — |
| **competencia** | | | | |
| id | UUID | não | gen_random_uuid() | PK |
| nome | VARCHAR(100) | não | — | UNIQUE |
| descricao | VARCHAR(500) | sim | — | — |
| indicador_sugerido | VARCHAR(300) | sim | — | — |
| ativo | BOOLEAN | não | TRUE | — |
| **competencia_cargo** | | | | |
| id_competencia | UUID | não | — | PK composta; FK → competencia |
| id_cargo | UUID | não | — | PK composta; FK → cargo |
| ativo | BOOLEAN | não | TRUE | — |
| **competencia_especifica** | | | | |
| id | UUID | não | gen_random_uuid() | PK |
| id_colaborador | UUID | não | — | FK → usuario; UNIQUE com id_competencia entre as linhas ativas (índice parcial) |
| id_competencia | UUID | não | — | FK → competencia |
| id_gestor | UUID | não | — | FK → usuario |
| ativo | BOOLEAN | não | TRUE | — |

: EOBD-01 — Tabelas de organização e catálogo de competências {#tbl:eobd-01}

#### EOBD-02 — Feedback, conversa agendada e plano de ação

| Coluna | Tipo | Nulo | Padrão | Restrições |
|---|---|---|---|---|
| **feedback** | | | | |
| id | UUID | não | gen_random_uuid() | PK |
| id_emissor | UUID | não | — | FK → usuario; `id_emissor <> id_receptor` (RI03) |
| id_receptor | UUID | não | — | FK → usuario |
| tipo | VARCHAR(11) | não | — | POSITIVO, CONSTRUTIVO |
| fato | VARCHAR(2000) | não | — | `btrim(fato) <> ''` (RI03, RN01) |
| texto | VARCHAR(4000) | sim | — | — |
| id_competencia | UUID | sim | — | FK → competencia |
| id_rodada_origem | UUID | sim | — | FK → rodada |
| **comentario** | | | | |
| id | UUID | não | gen_random_uuid() | PK |
| id_feedback | UUID | não | — | FK → feedback |
| id_autor | UUID | não | — | FK → usuario |
| texto | VARCHAR(2000) | não | — | `btrim(texto) <> ''` |
| **conversa_agendada** | | | | |
| id | UUID | não | gen_random_uuid() | PK |
| id_gestor | UUID | não | — | FK → usuario |
| id_participante | UUID | não | — | FK → usuario |
| id_feedback | UUID | sim | — | FK → feedback |
| data_hora | TIMESTAMPTZ | não | — | — |
| assunto | VARCHAR(150) | sim | — | — |
| **plano_acao** | | | | |
| id | UUID | não | gen_random_uuid() | PK |
| id_colaborador | UUID | não | — | FK → usuario |
| id_gestor | UUID | não | — | FK → usuario |
| objetivo | VARCHAR(300) | não | — | — |
| indicador | VARCHAR(300) | sim | — | — |
| data_final | DATE | não | — | — |
| status | VARCHAR(12) | não | 'EM_ANDAMENTO' | EM_ANDAMENTO, ENCERRADO |
| resultado | VARCHAR(12) | sim | — | MELHOROU, NAO_MELHOROU; RI08 |
| encerrado_em | TIMESTAMPTZ | sim | — | RI08 |
| id_feedback_origem | UUID | sim | — | FK → feedback |
| id_rodada_origem | UUID | sim | — | FK → rodada |
| **acao_plano** | | | | |
| id | UUID | não | gen_random_uuid() | PK |
| id_plano | UUID | não | — | FK → plano_acao |
| descricao | VARCHAR(300) | não | — | — |
| id_responsavel | UUID | sim | — | FK → usuario |
| concluida | BOOLEAN | não | FALSE | — |
| ativo | BOOLEAN | não | TRUE | — |
| **checkin_previsto** | | | | |
| id | UUID | não | gen_random_uuid() | PK |
| id_plano | UUID | não | — | FK → plano_acao; UNIQUE com data_prevista (RI09) |
| data_prevista | DATE | não | — | — |
| **registro_checkin** | | | | |
| id | UUID | não | gen_random_uuid() | PK |
| id_checkin_previsto | UUID | não | — | FK → checkin_previsto |
| id_autor | UUID | não | — | FK → usuario |
| comentario | VARCHAR(1000) | não | — | `btrim(comentario) <> ''` |

: EOBD-02 — Tabelas de feedback, conversa agendada e plano de ação {#tbl:eobd-02}

A restrição RI08 é uma única verificação em `plano_acao`: ou o status é ENCERRADO e `resultado` e `encerrado_em` estão preenchidos, ou o status é EM_ANDAMENTO e os dois estão vazios.

#### EOBD-03 — Rodada de avaliação

| Coluna | Tipo | Nulo | Padrão | Restrições |
|---|---|---|---|---|
| **rodada** | | | | |
| id | UUID | não | gen_random_uuid() | PK |
| id_gestor | UUID | não | — | FK → usuario |
| id_time | UUID | não | — | FK → time |
| nome | VARCHAR(150) | não | — | — |
| prazo | DATE | não | — | — |
| anonima_entre_pares | BOOLEAN | não | — | — |
| status | VARCHAR(10) | não | 'ABERTA' | ABERTA, ENCERRADA, CANCELADA |
| aberta_em | TIMESTAMPTZ | não | now() | — |
| encerrada_em | TIMESTAMPTZ | sim | — | Obrigatório se ENCERRADA |
| **rodada_participante** | | | | |
| id_rodada | UUID | não | — | PK composta; FK → rodada |
| id_usuario | UUID | não | — | PK composta; FK → usuario |
| **rodada_competencia** | | | | |
| id | UUID | não | gen_random_uuid() | PK |
| id_rodada | UUID | não | — | FK → rodada; UNIQUE com id_competencia_origem; UNIQUE com ordem |
| id_competencia_origem | UUID | não | — | FK → competencia |
| nome_copia | VARCHAR(100) | não | — | — |
| descricao_copia | VARCHAR(500) | sim | — | — |
| nota_minima | SMALLINT | não | 1 | `nota_minima >= 1 AND nota_maxima <= 5 AND nota_minima < nota_maxima` |
| nota_maxima | SMALLINT | não | 5 | (mesma verificação) |
| ordem | SMALLINT | não | — | `> 0` |
| **avaliacao** | | | | |
| id | UUID | não | gen_random_uuid() | PK |
| id_rodada | UUID | não | — | UNIQUE (id_rodada, id_avaliador, id_avaliado) (RI05) |
| id_avaliador | UUID | não | — | FK (id_rodada, id_avaliador) → rodada_participante (RI05) |
| id_avaliado | UUID | não | — | FK (id_rodada, id_avaliado) → rodada_participante (RI05) |
| relacao | VARCHAR(6) | não | — | AUTO, PAR, GESTOR; AUTO se e somente se avaliador = avaliado |
| status | VARCHAR(8) | não | 'PENDENTE' | PENDENTE, RASCUNHO, ENVIADA |
| comentario_fatos | VARCHAR(2000) | sim | — | Obrigatório e não vazio se ENVIADA (RI07) |
| enviada_em | TIMESTAMPTZ | sim | — | Obrigatório se ENVIADA |
| **resposta_avaliacao** | | | | |
| id | UUID | não | gen_random_uuid() | PK |
| id_avaliacao | UUID | não | — | FK → avaliacao; UNIQUE com id_rodada_competencia (RI05) |
| id_rodada_competencia | UUID | não | — | FK → rodada_competencia |
| nota | SMALLINT | não | — | `BETWEEN 1 AND 5` (RI05) |

: EOBD-03 — Tabelas da rodada de avaliação {#tbl:eobd-03}

As duas chaves estrangeiras compostas de `avaliacao` garantem no próprio banco que avaliador e avaliado são participantes da rodada (RI05). O volume previsto é o maior do esquema: uma rodada com 200 participantes gera 40.000 linhas em `avaliacao` (MEC10).

#### EOBD-04 — Notificação, auditoria e sessão

| Coluna | Tipo | Nulo | Padrão | Restrições |
|---|---|---|---|---|
| **notificacao** | | | | |
| id | UUID | não | gen_random_uuid() | PK |
| id_destinatario | UUID | não | — | FK → usuario |
| tipo | VARCHAR(20) | não | — | Os dez tipos do DDC |
| mensagem | VARCHAR(300) | não | — | — |
| entidade_ref | VARCHAR(50) | não | — | Referência lógica, sem FK |
| id_ref | UUID | não | — | Referência lógica, sem FK |
| chave_envio | VARCHAR(150) | não | — | UNIQUE (RI10) |
| lida_em | TIMESTAMPTZ | sim | — | — |
| **evento_auditoria** | | | | |
| id | UUID | não | gen_random_uuid() | PK |
| id_ator | UUID | sim | — | FK → usuario; vazio em evento do Agendador |
| operacao | VARCHAR(30) | não | — | Os dez valores do DDC |
| entidade | VARCHAR(50) | não | — | — |
| id_alvo | UUID | não | — | Referência lógica, sem FK |
| id_requisicao | VARCHAR(64) | sim | — | — |
| ocorrido_em | TIMESTAMPTZ | não | now() | — |
| metadados | JSONB | sim | — | — |
| **sessao** | | | | |
| id | VARCHAR(128) | não | — | PK |
| id_usuario | UUID | não | — | FK → usuario |
| token_csrf | VARCHAR(128) | não | — | — |
| criada_em | TIMESTAMPTZ | não | now() | — |
| ultimo_acesso_em | TIMESTAMPTZ | não | now() | — |
| expira_em | TIMESTAMPTZ | não | — | `expira_em > criada_em` |

: EOBD-04 — Tabelas de notificação, auditoria e sessão {#tbl:eobd-04}

#### Índices

As chaves primárias e únicas já criam um índice cada. A Tabela [-@tbl:eobd-indices] lista os índices adicionais, que atendem às consultas de painel, histórico e Agendador sem varrer a tabela inteira (MEC13, RNF31). Os índices parciais (com `WHERE`) guardam só as linhas que a consulta procura e, por isso, ficam pequenos.

| Tabela | Índice (colunas) | Atende |
|---|---|---|
| usuario | `ix_usuario_time` (id_time) | Membros do time (`ICadastros.listarMembrosAtivos`) |
| usuario | `ix_usuario_retencao` (desativado_em) onde inativo e não anonimizado | Retenção mensal (DSEQ-C15) |
| time | `ix_time_gestor` (id_gestor) | Times de um gestor; escopo RN04 |
| competencia_cargo | `ix_compcargo_cargo` (id_cargo) onde ativo | Competências fixas do cargo (RF04) |
| feedback | `ix_feedback_receptor_data` (id_receptor, criado_em desc) | "Meu desenvolvimento", histórico (UC05, UC11) |
| feedback | `ix_feedback_emissor_data` (id_emissor, criado_em desc) | Feedbacks dados; "sem feedback há 6 meses" (UC10) |
| feedback | `ix_feedback_competencia`, `ix_feedback_rodada` | Filtro por competência; origem na rodada |
| comentario | `ix_comentario_feedback` (id_feedback, criado_em) | Comentários de um feedback (DSEQ-C04) |
| conversa_agendada | `ix_conversa_participante`, `ix_conversa_gestor`, `ix_conversa_data` | Agenda de cada lado; janela de lembretes (DSEQ-C13) |
| plano_acao | `ix_plano_colaborador`, `ix_plano_gestor` (pessoa, status) | Planos ativos de cada lado |
| plano_acao | `ix_plano_atrasado` (data_final) onde EM_ANDAMENTO | Planos atrasados no "Meu time" (UC10) |
| acao_plano, checkin_previsto, registro_checkin | `ix_acao_plano`, `ix_checkin_data`, `ix_regcheckin_previsto` | Montagem do plano; lembrete de check-in do dia |
| rodada | `ix_rodada_time` (id_time, aberta_em desc) | Rodadas do time; série de evolução (RF22) |
| rodada | `ix_rodada_aberta_prazo` (prazo) onde ABERTA | Prazo e encerramento automático (DSEQ-C13) |
| rodada_participante | `ix_rodpart_usuario` (id_usuario) | Rodadas de que a pessoa participa |
| rodada_competencia | `ix_rodcomp_origem` (id_competencia_origem) | Série de evolução por competência (MEC11) |
| avaliacao | `ix_avaliacao_avaliador` (id_avaliador, status); `ix_avaliacao_avaliado` (id_rodada, id_avaliado) | Pendências do avaliador; resultado por avaliado |
| resposta_avaliacao | `ix_resposta_competencia` (id_rodada_competencia) | Médias por competência (RF19) |
| notificacao | `ix_notificacao_nao_lida` (id_destinatario, criado_em desc) onde não lida | Consulta a cada 60 s (DSEQ-C14) |
| evento_auditoria | `ix_auditoria_alvo`, `ix_auditoria_ator_data`, `ix_auditoria_data` | Consulta pelo RH (MEC09) |
| sessao | `ix_sessao_usuario`, `ix_sessao_expiracao` | Encerrar sessões do usuário; limpeza de expiradas |

: Índices adicionais do EOBD {#tbl:eobd-indices}

#### Permissões por tabela

O MEC08 exige que o EOBD registre a política de permissões. O banco tem dois papéis. **sf_dono** é o dono do esquema e só é usado nas migrações. **sf_aplicacao** é o usuário com que o servidor de aplicação se conecta, e sua senha vem de variável de ambiente (MEC15). A Tabela [-@tbl:eobd-permissoes] mostra o que sf_aplicacao pode fazer. Nenhuma tabela de negócio recebe `DELETE` (RI02).

| Permissão de sf_aplicacao | Tabelas | Motivo |
|---|---|---|
| SELECT, INSERT, UPDATE | usuario, credencial, time, cargo, competencia, competencia_cargo, competencia_especifica, rodada, avaliacao, resposta_avaliacao, conversa_agendada, plano_acao, acao_plano, notificacao | Dados com estado ou desativação lógica (RI02) |
| SELECT, INSERT | feedback, comentario, registro_checkin, evento_auditoria | Somente inclusão (RI01, MEC08) |
| SELECT, INSERT | rodada_participante, rodada_competencia, checkin_previsto | Composição fixada na criação (RI06, RI09) |
| SELECT, INSERT, UPDATE, DELETE | sessao | Única exclusão física (RI02) |

: Permissões do papel da aplicação {#tbl:eobd-permissoes}

`avaliacao` e `resposta_avaliacao` precisam de `UPDATE` enquanto estão em rascunho, mas deixam de ser alteráveis depois do envio (RI01). Como a permissão vale para a tabela inteira, e não para uma linha, um gatilho (`tg_avaliacao_imutavel` e `tg_resposta_imutavel`) recusa a alteração quando a avaliação já está ENVIADA. Essa é a segunda barreira do MEC08: a regra está no domínio (`Avaliacao.enviar`, DCLA-B04) e também no banco.

#### Restrições de integridade no EOBD

A Tabela [-@tbl:eobd-ri] mostra onde cada restrição da Seção 5.3.2 é garantida. Quando a regra depende de outra tabela ou do relógio, ela fica na camada de domínio, e os contratos de operação ([Seção 5.4.4](#sec-contratos)) a tratam como exceção.

| RI | Garantia no banco | Garantia na aplicação |
|---|---|---|
| RI01 | Sem `UPDATE`/`DELETE` em feedback, comentario, registro_checkin e evento_auditoria; gatilho em avaliacao e resposta_avaliacao | Entidades sem método de alteração (DCLA-B02, B03, B10); `Avaliacao.enviar` |
| RI02 | Sem `DELETE`, exceto em sessao | Métodos `desativar` (DCLA-B01) |
| RI03 | `ck_feedback_partes`, `ck_feedback_fato` | `Feedback.criar` (DCLA-B02) |
| RI04 | FK `fk_time_gestor` | `Time.definirGestor` confere perfil GESTOR e ativo; `desativarUsuario` recusa gestor de time ativo |
| RI05 | `uq_avaliacao_par`, FKs compostas para rodada_participante, `uq_resposta_competencia`, `ck_resposta_nota` | Resposta da mesma rodada da avaliação: `Avaliacao.registrarRascunho` |
| RI06 | Sem `UPDATE`/`DELETE` em rodada_participante e rodada_competencia | Transação única em `RodadaService.abrirRodada` (CO-02) |
| RI07 | `ck_avaliacao_envio` (comentário e instante) | Completude e prazo: `Avaliacao.estaCompleta`, `Rodada.aceitaRespostas` (CO-03) |
| RI08 | `ck_plano_encerramento` | `PlanoAcao.encerrar`, `registrarCheckin` (DCLA-B03) |
| RI09 | `uq_checkin_data` | Data entre a criação e a data final: `PlanoAcao.criar` |
| RI10 | `uq_notificacao_chave` com `ON CONFLICT DO NOTHING` | Chave montada por `NotificacaoService` (DCLA-B08) |

: Restrições de integridade e onde são garantidas {#tbl:eobd-ri}

O script `sql/eobd-bd-feedback.sql` cria os papéis, o esquema, as 22 tabelas, o gatilho, os índices e as permissões, nessa ordem. Ele foi executado num PostgreSQL 16, seguido de um teste das restrições como sf_aplicacao: alterar um feedback, excluir um usuário, gravar nota 6, enviar avaliação sem comentário, alterar resposta enviada e encerrar plano sem resultado foram todos recusados pelo banco.

### 5.4.2 Diagramas de classes (DCla) {#sec-dcla}

Há um diagrama de classes para cada componente do Back-end (DCLA-B01 a DCLA-B11). Os nove componentes do Front-end são menores e foram agrupados em três diagramas (DCLA-F01 a DCLA-F03), com cada componente numa moldura própria, para que toda classe continue ligada a um único CMP. Os identificadores CMP são os do catálogo da Seção 5.3.1.

**Organização interna.** Cada componente do Back-end segue as quatro camadas do MEC02, uma moldura por camada:

- **Apresentação**: um «controlador», que recebe a requisição HTTP, converte o JSON, pede autorização (`IAutorizacao`) e chama o serviço;
- **Aplicação**: um «serviço de aplicação», que coordena o caso de uso, abre a transação (MEC10) e implementa as interfaces que o componente fornece (`ICadastros`, `ILembrete` etc.);
- **Domínio**: as «entidades», com as regras de negócio, as «enumerações» e as «interfaces de repositório», que o domínio define e não implementa;
- **Persistência**: o «repositório SQL», que implementa a interface de repositório com SQL sobre o EOBD.

As interfaces de outros componentes aparecem na moldura "Outros componentes", com o CMP que as fornece. Os parâmetros longos foram abreviados para manter a figura legível em 100% de zoom: `ctx` é sempre o `ContextoAutorizado` devolvido por `IAutorizacao` (DCLA-B07), e os tipos completos estão nos DSEQ-O e nos contratos. Classes de comando e de resposta (sufixos `Cmd` e `DTO`) são objetos de transferência sem regra, citados só nas assinaturas.

#### DCLA-B01 a DCLA-B05 — módulos de negócio

A @fig:dcla-b01 mostra Cadastros. O serviço implementa `ICadastros`, usado por Feedback, Plano de Ação e Rodada, e `IRetencao`, usado pelo Agendador. `Usuario.anonimizar` aplica o MEC18, e `Time.definirGestor` aplica o RI04.

![DCLA-B01 — Classes do componente Cadastros](figuras/dcla-b01-cadastros.png){#fig:dcla-b01 width=100%}

A @fig:dcla-b02 mostra Feedback. `Feedback` e `Comentario` não têm método de alteração: o único jeito de ajustar um feedback é criar um comentário (RF08, RN02).

![DCLA-B02 — Classes do componente Feedback](figuras/dcla-b02-feedback.png){#fig:dcla-b02 width=100%}

A @fig:dcla-b03 mostra Plano de Ação. O plano é o agregado: ações, datas de check-in e registros de check-in só são alterados por métodos de `PlanoAcao`, que conferem o status antes (RI08).

![DCLA-B03 — Classes do componente Plano de Ação](figuras/dcla-b03-plano-acao.png){#fig:dcla-b03 width=100%}

A @fig:dcla-b04 mostra Rodada de Avaliação, o componente de duas das três operações detalhadas. `Rodada.abrir` valida a seleção e copia as competências (MEC11); `gerarAvaliacoes` cria as `n × n` avaliações; `Avaliacao.estaCompleta` e `enviar` aplicam o RI07. `CalculadoraResultado` monta o resultado sem autor em rodada anônima e só com pelo menos dois pares (RNF24).

![DCLA-B04 — Classes do componente Rodada de Avaliação](figuras/dcla-b04-rodada.png){#fig:dcla-b04 width=100%}

A @fig:dcla-b05 mostra Acompanhamento. Ele só lê, por isso não tem entidade: o domínio tem modelos de leitura («valor») preenchidos por consultas agregadas e paginadas (MEC13).

![DCLA-B05 — Classes do componente Acompanhamento](figuras/dcla-b05-acompanhamento.png){#fig:dcla-b05 width=90%}

#### DCLA-B06 a DCLA-B11 — serviços transversais

A @fig:dcla-b06 mostra Autenticação e Sessão. A verificação de senha e a geração de valores aleatórios ficam atrás de interfaces do domínio («porta»), implementadas por adaptadores (Argon2id e gerador criptográfico). Assim, as regras de bloqueio e de expiração podem ser testadas sem a biblioteca de criptografia (RNF27).

![DCLA-B06 — Classes do componente Autenticação e Sessão](figuras/dcla-b06-autenticacao.png){#fig:dcla-b06 width=100%}

A @fig:dcla-b07 mostra Autorização. Não há controlador, porque o componente não tem rota: ele é chamado no início de toda operação (DSEQ-C02). `PoliticaAcesso` aplica o perfil e o escopo do RN04, nessa ordem.

![DCLA-B07 — Classes do componente Autorização](figuras/dcla-b07-autorizacao.png){#fig:dcla-b07 width=80%}

A @fig:dcla-b08 mostra Notificação. A inclusão ignora chave repetida (RI10), o que torna seguro o Agendador repetir uma janela.

![DCLA-B08 — Classes do componente Notificação](figuras/dcla-b08-notificacao.png){#fig:dcla-b08 width=90%}

A @fig:dcla-b09 mostra o Agendador, que não tem apresentação nem persistência: duas tarefas, acionadas pelo tempo, chamam as interfaces `ILembrete` e `IRetencao` dos módulos (MEC12, MEC18).

![DCLA-B09 — Classes do componente Agendador](figuras/dcla-b09-agendador.png){#fig:dcla-b09 width=75%}

A @fig:dcla-b10 mostra Auditoria. O repositório só tem `inserir`, e os metadados passam por um filtro que retira senha, token e texto de feedback (MEC09).

![DCLA-B10 — Classes do componente Auditoria](figuras/dcla-b10-auditoria.png){#fig:dcla-b10 width=100%}

A @fig:dcla-b11 mostra Registro técnico. A linha de log só tem os campos do MEC16, de modo que não há onde gravar o corpo da requisição.

![DCLA-B11 — Classes do componente Registro técnico](figuras/dcla-b11-registro-tecnico.png){#fig:dcla-b11 width=50%}

#### DCLA-F01 a DCLA-F03 — Front-end

No Front-end, escrito em TypeScript, cada grupo de telas tem classes «tela», que tratam a interação, e uma classe «serviço de API», que monta as chamadas a `/api/*`. Todas as classes «serviço de API» usam o `ClienteApi` (CMP-F09), o único que faz HTTP. A @fig:dcla-f01 mostra a infraestrutura: Shell, Central de Notificações e Cliente de API. A @fig:dcla-f02 e a @fig:dcla-f03 mostram as telas, agrupadas pelos casos de uso.

![DCLA-F01 — Classes do Shell da SPA, da Central de Notificações e do Cliente de API](figuras/dcla-f01-infraestrutura.png){#fig:dcla-f01 width=85%}

![DCLA-F02 — Classes das Telas de Autenticação, de Feedback e de Plano de Ação](figuras/dcla-f02-telas-feedback.png){#fig:dcla-f02 width=100%}

![DCLA-F03 — Classes das Telas de Rodada, de Acompanhamento e de Cadastro](figuras/dcla-f03-telas-rodada-acompanhamento.png){#fig:dcla-f03 width=100%}

#### Catálogo dos diagramas de classes

A Tabela [-@tbl:dcla] liga cada diagrama ao componente, às tabelas do EOBD que ele usa e às interações do Nível 3 em que suas classes atuam.

| DCLA | CMP | Classes principais | Tabelas (EOBD) | DSEQ |
|---|---|---|---|---|
| B01 | CMP-B01 Cadastros | CadastrosService, Usuario, Time, Competencia | EOBD-01 | C03, C05, C06, C08, C12, C15 |
| B02 | CMP-B02 Feedback | FeedbackService, Feedback, Comentario, ConversaAgendada | EOBD-02 | C03 a C06, C13 |
| B03 | CMP-B03 Plano de Ação | PlanoAcaoService, PlanoAcao, AcaoPlano, RegistroCheckin | EOBD-02 | C06, C07, C13 |
| B04 | CMP-B04 Rodada de Avaliação | RodadaService, Rodada, Avaliacao, RodadaCompetencia | EOBD-03 | C08 a C10, C13; **O02, O03** |
| B05 | CMP-B05 Acompanhamento | AcompanhamentoService, ConsultasPainelRepository | Leitura de EOBD-02 e 03 | C04, C11 |
| B06 | CMP-B06 Autenticação e Sessão | AutenticacaoService, ContaLogin, Credencial, Sessao | usuario, credencial, sessao | C01, C02, C12; **O01** |
| B07 | CMP-B07 Autorização | AutorizacaoService, PoliticaAcesso | Leitura de vínculos | C02; O02, O03 |
| B08 | CMP-B08 Notificação | NotificacaoService, Notificacao | notificacao | C03 a C08, C13, C14; O02 |
| B09 | CMP-B09 Agendador | Agendador, TarefaLembretes, TarefaRetencao | — | C13, C15 |
| B10 | CMP-B10 Auditoria | AuditoriaService, EventoAuditoria | evento_auditoria | C01, C03 a C09, C12, C13, C15; O01 a O03 |
| B11 | CMP-B11 Registro técnico | FiltroRegistroRequisicao, RegistroTecnico | — (log técnico) | C02 |
| F01 | CMP-F01, F08, F09 | ShellApp, CentralNotificacoes, ClienteApi | — | C01 a C12, C14; O01 a O03 |
| F02 | CMP-F02, F03, F04 | TelaLogin, TelaDarFeedback, TelaPlanoAcao e serviços de API | — | C01, C03 a C07 |
| F03 | CMP-F05, F06, F07 | TelaNovaRodada, TelaResponderRodada, TelaHistorico e serviços de API | — | C08 a C12 |

: Diagramas de classes, componentes, tabelas e interações {#tbl:dcla}

### 5.4.3 Diagramas de sequência de operações (DSeq) {#sec-dseq-operacoes}

O enunciado pede três exemplos de operação de classe, com as classes do próprio componente e as mensagens a componentes externos. Cada DSEQ-O refina um DSEQ-C da Seção 5.3: o DSEQ-C mostra os componentes conversando, e o DSEQ-O abre o componente principal e mostra suas classes. Os componentes externos continuam como uma linha de vida só, chamados pelas interfaces da Tabela [-@tbl:interfaces]. As mensagens ao banco agora são SQL, sobre as tabelas do EOBD.

As três operações foram escolhidas por cobrirem as partes mais críticas da solução:

- `AutenticacaoService.autenticar` (DSEQ-O01): a autenticação de usuário, que os critérios de avaliação do enunciado destacam, com Argon2id, bloqueio e sessão (MEC05, MEC06);
- `RodadaService.abrirRodada` (DSEQ-O02): a operação de maior volume, que grava até 40.000 linhas numa única transação (RNF12, RNF19);
- `RodadaService.enviarRespostas` (DSEQ-O03): a operação que torna as respostas imutáveis e precisa resistir a duplo clique e ao encerramento simultâneo da rodada (RI01, RI07).

#### DSEQ-O01 — Autenticar

A @fig:dseq-o01 detalha o DSEQ-C01. A linha da conta é lida com `FOR UPDATE`, para que duas tentativas simultâneas não percam uma contagem de falha. Quando o e-mail não existe, a senha é conferida contra um verificador fictício, para que o tempo de resposta não revele quais e-mails estão cadastrados (MEC05). No sucesso, a sessão anterior que o navegador ainda tinha é apagada antes de a nova ser criada, o que evita a fixação de sessão (Seção 4.5.2).

![DSEQ-O01 — Operação AutenticacaoService.autenticar](figuras/dseq-o01-autenticar.png){#fig:dseq-o01 width=100%}

#### DSEQ-O02 — Abrir rodada

A @fig:dseq-o02 detalha o DSEQ-C08. As validações ficam em `Rodada.abrir`, no domínio, e não no serviço. Todos os INSERT, inclusive os das notificações e da auditoria, estão na mesma transação: uma falha em qualquer um desfaz a rodada inteira (UC08, extensão 5a).

![DSEQ-O02 — Operação RodadaService.abrirRodada](figuras/dseq-o02-abrir-rodada.png){#fig:dseq-o02 width=100%}

#### DSEQ-O03 — Enviar respostas

A @fig:dseq-o03 detalha o envio do DSEQ-C09. A rodada é lida com `FOR SHARE`, que impede o Agendador de encerrá-la no meio do envio, e as avaliações com `FOR UPDATE`, que faz um segundo clique esperar e depois encontrar tudo já enviado (409). Ou todas as avaliações do participante passam a ENVIADA, ou nenhuma passa (UC09, garantia mínima).

![DSEQ-O03 — Operação RodadaService.enviarRespostas](figuras/dseq-o03-enviar-respostas.png){#fig:dseq-o03 width=100%}

### 5.4.4 Contratos de operação {#sec-contratos}

Os contratos descrevem a semântica das três operações dos DSEQ-O, no formato de Larman (2007, cap. 11): o que deve valer antes (pré-condições) e o que passa a valer depois (pós-condições), sem dizer como. As pós-condições usam as categorias de Larman: **instância criada ou excluída**, **atributo modificado** e **associação formada ou desfeita**. Os nomes de tabela e coluna são os do EOBD. As exceções vêm das restrições de integridade (MEC10) e das extensões dos casos de uso da Seção 5.2.

#### CO-01 — autenticar

**1. Operação.** `AutenticacaoService.autenticar(email: String, senha: String, idSessaoAnterior: Optional<String>): SessaoCriada`

**2. Responsabilidades.**

- Localizar a conta pelo e-mail normalizado (sem espaços nas pontas, em minúsculas).
- Recusar conta inexistente, inativa ou bloqueada com a mesma resposta, sem revelar o motivo (MEC05).
- Conferir a senha com Argon2id, usando os parâmetros gravados na credencial.
- Contar as falhas seguidas e bloquear a conta por 15 minutos na quinta (RNF23).
- Trocar o identificador de sessão a cada login, encerrando a sessão anterior do mesmo navegador (MEC06, Seção 4.5.2).
- Criar a sessão com identificador e token anti-CSRF aleatórios e com os limites de tempo do RNF34.
- Registrar o login, a falha ou o bloqueio na auditoria (MEC09).
- Devolver só o necessário para o cookie e para a interface, nunca a senha ou o verificador.

**3. Referências cruzadas.**

- Caso de uso: UC01 — Fazer login (Seção 5.2). Requisitos: RF01, RNF03, RNF23, RNF34.
- Mecanismos: MEC05, MEC06, MEC09, MEC10.
- Modelos: DSEQ-C01, DSEQ-O01, DCLA-B06; componentes CMP-B06 e CMP-B10.
- Tabelas: usuario, credencial, sessao, evento_auditoria (EOBD-01, EOBD-04).
- Qualidade (ISO/IEC 25010): autenticidade, confidencialidade, resistência.

**4. Pré-condições.**

1. A requisição chegou por HTTPS, encaminhada pelo servidor web (MEC04).
2. `email` e `senha` foram informados (não vazios).
3. Toda conta cadastrada tem uma linha em `credencial`, criada no cadastro (UC02).
4. A operação é pública: não exige sessão nem passa por Autorização.

**5. Pós-condições** (senha correta, conta ativa e não bloqueada).

1. *Instância criada*: uma `sessao` `s`, com `id` e `token_csrf` aleatórios de 32 bytes, `criada_em = ultimo_acesso_em = agora` e `expira_em = agora + 8 h`.
2. *Associação formada*: `s.id_usuario` aponta para o usuário da conta.
3. *Instância excluída*: se `idSessaoAnterior` foi informado e existia, aquela `sessao` foi apagada.
4. *Atributos modificados*: `credencial.tentativas_falhas = 0` e `credencial.bloqueada_ate = NULL`.
5. *Instância criada*: um `evento_auditoria` com `operacao = LOGIN`, `entidade = USUARIO`, `id_alvo = id_ator =` id do usuário e `ocorrido_em = agora`.
6. A resposta é `200 {perfil, tokenCsrf}`, com o cookie `SF_SESSAO` (`HttpOnly`, `Secure`, `SameSite=Lax`, `Max-Age=28800`).

Com senha incorreta e conta ativa e não bloqueada, a operação também grava: `tentativas_falhas` aumenta em 1; se chegou a 5, `bloqueada_ate = agora + 15 min` e o evento é `BLOQUEIO`, senão é `FALHA_LOGIN`. Nenhuma sessão é criada.

**6. Exceções.**

| Condição | Resposta do sistema |
|---|---|
| E-mail ou senha ausente | 422 com o campo, sem consultar o banco (UC01, 3a) |
| Conta inexistente | 401 "e-mail ou senha inválidos"; verificação fictícia para igualar o tempo; nada gravado |
| Conta inativa ou bloqueada (`bloqueada_ate > agora`) | 401 com a mesma mensagem; o contador não muda (UC01, 4a e 4b) |
| Senha incorreta | 401 com a mesma mensagem; contador, bloqueio e auditoria gravados |
| Falha do SGBD | 500; a transação é desfeita e nenhuma sessão é criada |

: Exceções do CO-01 {#tbl:co-01}

**7. Notas técnicas.**

- A linha da credencial é lida com `SELECT ... FOR UPDATE`, para que tentativas simultâneas não percam contagem.
- A comparação do verificador é feita em tempo constante pela biblioteca de Argon2id.
- A senha não aparece no log técnico (MEC16) nem nos metadados da auditoria.

#### CO-02 — abrirRodada

**1. Operação.** `RodadaService.abrirRodada(cmd: AbrirRodadaCmd, ctx: ContextoAutorizado): RodadaAberta`, em que `cmd = {nome, idTime, participantes[], competencias[], prazo, anonimaEntrePares}`.

**2. Responsabilidades.**

- Conferir, por `ICadastros`, que os participantes são membros ativos do time e que as competências existem e estão ativas.
- Validar a seleção: pelo menos dois participantes, ao menos uma competência e prazo no futuro.
- Criar a rodada com o gestor da sessão, e não com um gestor vindo do corpo da requisição.
- Copiar nome, descrição e escala de cada competência para a rodada (MEC11).
- Gerar uma avaliação para cada par de avaliador e avaliado entre os participantes, inclusive a autoavaliação, com a relação correta.
- Avisar cada participante e registrar a abertura na auditoria.
- Fazer tudo numa única transação (RNF19).

**3. Referências cruzadas.**

- Caso de uso: UC08 — Conduzir rodada de avaliação, passos 1 a 5. Requisitos: RF16, RN03, RN05, RNF12, RNF19.
- Mecanismos: MEC07, MEC10, MEC11, MEC12.
- Modelos: DSEQ-C08, DSEQ-O02, DCLA-B04; componentes CMP-B04, CMP-B01, CMP-B07, CMP-B08 e CMP-B10.
- Tabelas: rodada, rodada_participante, rodada_competencia, avaliacao, notificacao, evento_auditoria.

**4. Pré-condições.**

1. `ctx` foi emitido por Autorização para a ação `RODADA_ABRIR` (DSEQ-C02): o usuário tem perfil GESTOR e é o `id_gestor` do time `cmd.idTime` (RN05).
2. O time `cmd.idTime` existe.

**5. Pós-condições.** Sendo `n` o número de participantes e `k` o de competências:

1. *Instância criada*: uma `rodada` `r` com `status = ABERTA`, `aberta_em = agora`, `encerrada_em = NULL`, `id_gestor = ctx.idUsuario` e os demais atributos copiados de `cmd`.
2. *Associação formada*: `r.id_time` aponta para o time; `r.id_gestor`, para o gestor.
3. *Instâncias criadas*: `n` linhas em `rodada_participante`, uma por participante, formando a associação entre `r` e cada usuário.
4. *Instâncias criadas*: `k` linhas em `rodada_competencia`, com `nome_copia` e `descricao_copia` iguais aos valores atuais da competência, `nota_minima = 1`, `nota_maxima = 5`, `ordem` de 1 a `k` e `id_competencia_origem` apontando para a competência do catálogo.
5. *Instâncias criadas*: `n × n` linhas em `avaliacao`, uma por par (avaliador, avaliado), com `status = PENDENTE` e `relacao` igual a AUTO quando avaliador e avaliado são a mesma pessoa, GESTOR quando o avaliador é o gestor da rodada, e PAR nos demais casos.
6. *Instâncias criadas*: `n` linhas em `notificacao`, do tipo RODADA_ABERTA, com `chave_envio = "RODADA_ABERTA:" + r.id + ":" + id do destinatário`.
7. *Instância criada*: um `evento_auditoria` com `operacao = ABRIR`, `entidade = RODADA` e `id_alvo = r.id`.
8. Nenhuma linha de `competencia` ou de `usuario` foi alterada.
9. Todas as instâncias acima foram confirmadas juntas; a resposta é `201 {id, totalAvaliacoes}`.

**6. Exceções.**

| Condição | Resposta do sistema |
|---|---|
| Sem sessão válida | 401 (DSEQ-C02) |
| Usuário não é gestor do time | 403, sem revelar dados do time (RN05) |
| Time inativo, participante fora do time ou inativo, menos de 2 participantes, nenhuma competência, competência inativa ou inexistente, prazo não posterior a hoje, nome vazio | 422 com o campo e o motivo; nada é gravado (UC08, 4a) |
| Falha em qualquer gravação | 500; a transação é desfeita e não fica rodada aberta pela metade (UC08, 5a) |

: Exceções do CO-02 {#tbl:co-02}

**7. Notas técnicas.**

- Com 200 participantes, a operação grava cerca de 40.000 avaliações. A inserção é feita em lotes de 1.000 linhas, na mesma transação, para caber nos 10 s do RNF12.
- O gestor sempre é identificado nas avaliações que faz, mesmo em rodada anônima (RN03).
- O prazo é comparado com a data de hoje no fuso da organização.

#### CO-03 — enviarRespostas

**1. Operação.** `RodadaService.enviarRespostas(idRodada: UUID, ctx: ContextoAutorizado): EnvioConcluido`

**2. Responsabilidades.**

- Conferir que a rodada aceita respostas: está ABERTA e o prazo não passou.
- Conferir que cada avaliação do participante tem uma nota por competência e o comentário com fatos (RI07).
- Marcar todas as avaliações do participante como enviadas, de uma vez.
- Registrar o envio de cada avaliação na auditoria.
- Impedir envio parcial, envio duplicado e alteração posterior (RI01).

**3. Referências cruzadas.**

- Caso de uso: UC09 — Responder rodada de avaliação, passos 5 e 6. Requisitos: RF17, RF18, RN01, RN06, RNF19, RNF22.
- Mecanismos: MEC07, MEC08, MEC10.
- Modelos: DSEQ-C09, DSEQ-O03, DCLA-B04; componentes CMP-B04, CMP-B07 e CMP-B10.
- Tabelas: rodada, rodada_competencia, avaliacao, resposta_avaliacao, evento_auditoria.

**4. Pré-condições.**

1. `ctx` foi emitido por Autorização para a ação `RODADA_RESPONDER` (DSEQ-C02): o usuário é participante da rodada `idRodada`.
2. As respostas foram gravadas antes como rascunho (`salvarRascunho`, DSEQ-C09).

**5. Pós-condições.**

1. *Atributos modificados*: em cada `avaliacao` `a` com `a.id_rodada = idRodada` e `a.id_avaliador = ctx.idUsuario`, `a.status = ENVIADA` e `a.enviada_em = agora`.
2. *Instâncias criadas*: um `evento_auditoria` por avaliação enviada, com `operacao = ENVIAR`, `entidade = AVALIACAO` e `id_alvo = a.id`.
3. Nenhuma `resposta_avaliacao` foi criada, alterada ou excluída: as notas enviadas são as do último rascunho.
4. A partir daqui, cada `a` e suas respostas não podem mais ser alteradas (RI01, gatilho do EOBD-03).
5. A `rodada` não foi alterada. A resposta é `200 {quantidade}`.

**6. Exceções.**

| Condição | Resposta do sistema |
|---|---|
| Sem sessão válida, ou usuário fora da rodada | 401 ou 403 (DSEQ-C02; UC09, 6a) |
| Rodada não ABERTA ou prazo vencido | 409 com o motivo; nada é gravado (UC09, 6a) |
| Todas as avaliações já enviadas | 409 "envio já concluído"; as respostas registradas são preservadas (UC09, 6b) |
| Alguma avaliação incompleta | 422 com a lista de avaliados pendentes; nada é gravado e os rascunhos continuam (UC09, 5a) |
| Falha do SGBD | 500; a transação é desfeita |

: Exceções do CO-03 {#tbl:co-03}

**7. Notas técnicas.**

- A rodada é lida com `FOR SHARE` e as avaliações com `FOR UPDATE`, o que serializa o duplo clique e impede o encerramento simultâneo pelo Agendador (RNF19).
- "Prazo não passou" significa que a data de hoje, no fuso da organização, não é posterior a `rodada.prazo`.
- O envio não gera notificação: o gestor vê o andamento no acompanhamento da rodada (RF18, DSEQ-C10).

### 5.4.5 Verificação de consistência {#sec-n4-consistencia}

Os critérios de consistência do enunciado (Apêndice 2) que envolvem o Nível 4 foram verificados assim:

- **EOBD × ECBD.** As 22 entidades dos ECBD-01 a ECBD-04 têm uma tabela cada, com os mesmos atributos do DDC e os tamanhos dele. A única diferença é `notificacao.criada_em`, gravada como o campo comum `criado_em`.
- **DCla × DCmp (critério l).** Todo componente CMP dos DCMP-01 a DCMP-03 tem classes em um DCLA (Tabela [-@tbl:dcla]), e toda classe de DCLA pertence a um único CMP. As interfaces dos DCLA são as da tabela de interfaces internas da Seção 5.3.1, com as mesmas operações.
- **DSeq × DCla (critérios o e p).** Todo objeto dos DSEQ-O01 a O03 é instância de uma classe do DCLA-B04 ou do DCLA-B06, e toda mensagem a um objeto é uma operação dessa classe. As mensagens a outros componentes são operações das interfaces `IAutorizacao`, `ICadastros`, `INotificacao` e `IAuditoria`.
- **Contratos (critérios g e p).** As três operações dos DSEQ-O têm contrato (CO-01 a CO-03). O enunciado pede três exemplos, e por isso as demais operações dos DCLA não têm contrato próprio nem DSEQ-O. O comportamento delas está descrito, no nível de componentes, nos DSEQ-C01 a C15 da Seção 5.3, e as regras que elas aplicam estão nas restrições RI01 a RI10 e na Tabela [-@tbl:eobd-ri].

### 5.4.6 Decisões, pendências e repasses {#sec-n4-pendencias}

Decisões tomadas nesta seção, a confirmar com a equipe:

1. **PostgreSQL 16 como SGBD** e **framework Java não fixado**, com diagramas de classes neutros ([início da Seção 5.4](#sec-nivel-4)).
2. **Rota de login.** Os DSEQ-O seguem a Seção 5.3 e o MEC03: login por `POST /api/sessao`, com resposta 200 em JSON. A Seção 4.5.2 descreve `POST /login` com redirecionamento 303 e páginas montadas no servidor. É a mesma divergência já registrada na pendência 1 da Seção 5.3.6. O nome do cookie, `SF_SESSAO`, foi tirado da Seção 4.
3. **Mensagem de conta bloqueada.** O UC01 (extensão 4b) diz que o sistema "informa a indisponibilidade temporária". O MEC05 e o DSEQ-C01 dizem que a mensagem é a mesma de senha errada, para não revelar quais contas existem. O CO-01 segue o MEC05, que é a decisão de segurança; o UC01 precisa ser ajustado.
4. **Regras que ficam só na aplicação.** RI04 (perfil do gestor), RI09 (data do check-in entre a criação e a data final) e a parte do RI05 que exige que a resposta seja da mesma rodada da avaliação dependem de outra tabela ou do relógio e ficam no domínio, e não em `CHECK`.

Pendências e repasses:

- **5.1 (DImp).** Trocar "SGBD relacional, produto a definir" por **PostgreSQL 16** no nó do SGBD.
- **Seção 3 (MEC18).** O MEC18 manda pseudonimizar "nome, e-mail e cargo". No ECBD, o cargo é uma referência ao catálogo (`id_cargo`) e não identifica a pessoa sozinho; `Usuario.anonimizar` troca nome e e-mail. Confirmar se o cargo deve mesmo mudar.
- **Consulta da auditoria pelo RH (MEC09).** O DCMP-03 não mostra rota para essa consulta. Os índices de `evento_auditoria` já a suportam; falta acrescentar a rota (por exemplo, `GET /api/auditoria`) em Auditoria, se a equipe mantiver a consulta.
- **Cancelamento de rodada.** O status CANCELADA existe no ECBD e no EOBD, mas nenhum caso de uso ou DSEQ o usa. Ou se cria a operação, ou se retira o valor.
- **Senha inicial** (pendência 5 da Seção 5.3.6): `UsuarioRepository.inserir` recebe o verificador da senha inicial, mas a forma de entregá-la ao usuário continua em aberto.
- **Apêndice I, Seção I.6.** Registrar o prompt usado nesta seção, citado na referência ANTHROPIC (2026).
