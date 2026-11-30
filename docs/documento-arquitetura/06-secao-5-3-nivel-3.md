## 5.3 Nível 3: modelos de componentes e comportamentos {#sec-nivel-3}

<!-- Autor: PESSOA 5. Revisor: a definir. -->

O nível de componentes detalha a estrutura interna de cada pacote do Diagrama de Pacotes (DPac, Seção 5.2) e o comportamento das interações entre componentes. Esta seção tem dois públicos. A **equipe de desenvolvimento** usa os modelos para saber quais componentes implementar, que interface cada um oferece e quais dados guarda. A **docente avaliadora** usa os modelos para verificar a consistência com os demais níveis. Os modelos descrevem a **solução** (como o software é construído), e não o problema: o vocabulário do domínio aparece nos nomes, e os detalhes de tecnologia ficam só onde a decisão já foi tomada nas Seções 3 e 4.

A seção aplica as decisões da [Seção 3.2](#sec-racional): monólito modular (MEC01), camadas lógicas no servidor (MEC02), interface no navegador consumindo uma API HTTP/JSON na mesma origem (MEC03), autenticação e sessão (MEC05, MEC06), autorização centralizada (MEC07), registros imutáveis (MEC08), auditoria (MEC09), transações (MEC10), cópia congelada do catálogo (MEC11), agendador (MEC12), consultas agregadas (MEC13), log sem conteúdo (MEC16) e retenção (MEC18). A Tabela [-@tbl:n3-modelos] lista os modelos e seus identificadores.

| ID | Modelo | Tipo | Subseção |
|---|---|---|---|
| DCMP-01 | Componentes do pacote Front-end | Diagrama UML de componentes | [5.3.1](#sec-dcmp) |
| DCMP-02 | Componentes de negócio do pacote Back-end | Diagrama UML de componentes | [5.3.1](#sec-dcmp) |
| DCMP-03 | Serviços transversais do pacote Back-end | Diagrama UML de componentes | [5.3.1](#sec-dcmp) |
| ECBD-01 a ECBD-04 | Esquema conceitual do pacote Banco de dados, em quatro recortes | MER | [5.3.2](#sec-ecbd) |
| DDC | Dicionário de dados conceituais | Especificação textual | [5.3.3](#sec-ddc) |
| DSEQ-C01 a DSEQ-C15 | Interações entre componentes | Diagrama UML de sequência | [5.3.4](#sec-dseq-componentes) |

: Modelos do Nível 3 e seus identificadores {#tbl:n3-modelos}

**Notação.** Os diagramas de componentes e de sequência seguem a UML 2.5.1 (OMG, 2017). Os MER usam a notação "pé de galinha" para cardinalidade (ELMASRI; NAVATHE, 2016), derivada do modelo entidade-relacionamento de Chen (1976). Cada diagrama tem legenda própria. As fontes dos diagramas estão em `figuras/fontes/`, no formato PlantUML (PLANTUML, 2026), e as figuras são geradas a partir delas. A primeira versão dos modelos desta seção foi elaborada com apoio de um assistente de IA (ANTHROPIC, 2026), a partir dos artefatos do repositório. O prompt e as decisões tomadas pela autora estão no Apêndice I, Seção I.5. Os prefixos novos desta seção são **CMP** (componente), **DCMP** (diagrama de componentes), **ECBD** (recorte do esquema conceitual) e **DSEQ-C** (sequência entre componentes). A sequência de operações de classe, do Nível 4, usa outro prefixo, para não haver confusão.

### 5.3.1 Diagramas de componentes (DCmp) {#sec-dcmp}

**Pacotes.** A seção parte de três pacotes, que o DPac da Seção 5.2 deve usar com os mesmos nomes:

- **Front-end**: arquivos estáticos (HTML, CSS e JavaScript) entregues pelo servidor web e executados no navegador (MEC03);
- **Back-end**: o processo do servidor de aplicação, um monólito modular (MEC01);
- **Banco de dados**: o esquema **BD Feedback** no SGBD relacional, onde ficam os dados persistentes (MEC10).

Front-end e Back-end têm componentes e, por isso, têm DCmp. Banco de dados não tem componente executável. Ele tem o ECBD ([Seção 5.3.2](#sec-ecbd)), e nos DCmp aparece como o artefato «database» do qual os componentes dependem. O Back-end tem onze componentes. Para respeitar o limite de cerca de nove elementos por diagrama, eles foram divididos em dois diagramas: os módulos de negócio (DCMP-02) e os serviços transversais (DCMP-03).

**Camadas internas.** Cada componente do Back-end tem internamente as quatro camadas do MEC02 (apresentação, aplicação, domínio e persistência). Os DCmp não mostram as camadas: eles mostram as fronteiras entre componentes. As camadas aparecem no Diagrama de Classes de cada componente (DCla, Seção 5.4).

#### DCMP-01 — Front-end

A @fig:dcmp-01 mostra os componentes que rodam no navegador. O Shell da SPA monta o menu conforme o perfil e abre as telas. Cada grupo de telas corresponde a um conjunto de casos de uso e usa o Cliente de API, que é o único componente que fala HTTP. O Cliente de API envia o cookie de sessão, que o navegador anexa e o script não lê (MEC06), e acrescenta o token anti-CSRF nas requisições que mudam estado. A Central de Notificações consulta os avisos a cada 60 segundos (MEC12).

![DCMP-01 — Componentes do pacote Front-end](figuras/dcmp-01-front-end.png){#fig:dcmp-01 width=100%}

#### DCMP-02 — Back-end: módulos de negócio

A @fig:dcmp-02 mostra os cinco componentes de negócio. Cada um fornece uma parte da API HTTP/JSON (as rotas aparecem dentro do componente) e guarda os próprios dados no BD Feedback. Quando um componente precisa de dado de outro módulo, ele usa a interface do dono do dado: Feedback, Plano de Ação e Rodada consultam usuários e competências por `ICadastros`, e Plano de Ação lê o feedback de origem por `IFeedback`. Acompanhamento é o único que lê tabelas de outros módulos diretamente, porque monta os painéis com consultas agregadas no SGBD (MEC13), e só lê.

![DCMP-02 — Componentes de negócio do pacote Back-end](figuras/dcmp-02-back-end-negocio.png){#fig:dcmp-02 width=100%}

#### DCMP-03 — Back-end: serviços transversais

A @fig:dcmp-03 mostra os seis serviços usados por todos os módulos. Autorização é chamada no início de toda operação e, por sua vez, valida a sessão em Autenticação e Sessão (DSEQ-C02). O Agendador não tem rota HTTP: ele é acionado pelo tempo e chama as interfaces `ILembrete` e `IRetencao`, fornecidas pelos módulos de negócio. Registro técnico escreve o log na saída do contêiner, sem conteúdo de feedback (MEC16).

![DCMP-03 — Serviços transversais do pacote Back-end](figuras/dcmp-03-back-end-transversal.png){#fig:dcmp-03 width=100%}

#### Catálogo de componentes e interfaces

A Tabela [-@tbl:componentes] identifica cada componente, o diagrama em que aparece, o que ele atende e os diagramas de sequência que o mostram em ação. Os identificadores CMP são os que o DCla da Seção 5.4 deve usar, um diagrama de classes por componente.

| ID | Componente | Pacote / DCMP | Atende | DSEQ-C |
|---|---|---|---|---|
| CMP-F01 | Shell da SPA | Front-end / 01 | RF01 (menu por perfil), RNF01 | C14 |
| CMP-F02 | Telas de Autenticação | Front-end / 01 | UC01 | C01 |
| CMP-F03 | Telas de Feedback | Front-end / 01 | UC04, UC06, RF08 | C03, C04, C05 |
| CMP-F04 | Telas de Plano de Ação | Front-end / 01 | UC07 | C06, C07 |
| CMP-F05 | Telas de Rodada | Front-end / 01 | UC08, UC09 | C08, C09, C10 |
| CMP-F06 | Telas de Acompanhamento | Front-end / 01 | UC05, UC10, UC11, RF05 | C04, C11, C12 |
| CMP-F07 | Telas de Cadastro (RH) | Front-end / 01 | UC02, UC03 | C12 |
| CMP-F08 | Central de Notificações | Front-end / 01 | RF09, MEC12 | C14 |
| CMP-F09 | Cliente de API | Front-end / 01 | MEC03, MEC06 | C01, C03 a C12, C14 |
| CMP-B01 | Cadastros | Back-end / 02 | UC02, UC03; RF02 a RF05 | C03, C05, C06, C08, C12, C15 |
| CMP-B02 | Feedback | Back-end / 02 | UC04, UC06; RF06 a RF11 | C03, C04, C05, C06, C13 |
| CMP-B03 | Plano de Ação | Back-end / 02 | UC07; RF12 a RF15 | C06, C07, C13 |
| CMP-B04 | Rodada de Avaliação | Back-end / 02 | UC08, UC09; RF16 a RF19 | C08, C09, C10, C13 |
| CMP-B05 | Acompanhamento | Back-end / 02 | UC05, UC10, UC11; RF20 a RF22 | C04, C11 |
| CMP-B06 | Autenticação e Sessão | Back-end / 03 | UC01; MEC05, MEC06 | C01, C02, C12 |
| CMP-B07 | Autorização | Back-end / 03 | RN03, RN04; MEC07 | C02 |
| CMP-B08 | Notificação | Back-end / 03 | RF09, RF11, RF14; MEC12 | C03 a C08, C13, C14 |
| CMP-B09 | Agendador | Back-end / 03 | RNF35; MEC12, MEC18 | C13, C15 |
| CMP-B10 | Auditoria | Back-end / 03 | RNF04; MEC09 | C01, C03 a C09, C12, C13, C15 |
| CMP-B11 | Registro técnico | Back-end / 03 | RNF28; MEC16 | C02 |

: Componentes do Nível 3 {#tbl:componentes}

A Tabela [-@tbl:interfaces] lista as interfaces internas entre componentes do Back-end, com as operações que aparecem nos DSEQ-C. As rotas HTTP de cada componente estão nos DCMP e nos DSEQ-C.

| Interface | Fornecida por | Exigida por | Operações |
|---|---|---|---|
| IAutenticacao | CMP-B06 | CMP-B07, CMP-B01 | `validarSessao(idSessao, tokenCsrf, metodo)`; `encerrarSessoes(idUsuario)` |
| IAutorizacao | CMP-B07 | CMP-B01 a CMP-B05, CMP-B08 | `autorizar(idSessao, tokenCsrf, acao, alvo)` |
| INotificacao | CMP-B08 | CMP-B02, CMP-B03, CMP-B04 | `notificar(destinatarios, tipo, referencia, chaveEnvio)` |
| IAuditoria | CMP-B10 | CMP-B01 a CMP-B04, CMP-B06 | `registrar(operacao, entidade, idAlvo)`; o ator e o identificador da requisição vêm do contexto |
| ICadastros | CMP-B01 | CMP-B02, CMP-B03, CMP-B04 | `obterUsuarioAtivo(id)`; `listarMembrosAtivos(idTime)`; `obterCompetencias(ids)` |
| IFeedback | CMP-B02 | CMP-B03 | `obterFeedback(id)` |
| ILembrete | CMP-B02, CMP-B03, CMP-B04 | CMP-B09 | `gerarLembretes(agora)` |
| IRetencao | CMP-B01 | CMP-B09 | `anonimizarExpirados(limite)` |

: Interfaces internas do Back-end {#tbl:interfaces}

### 5.3.2 Esquema conceitual de banco de dados (ECBD) {#sec-ecbd}

O pacote Banco de dados é o único com dados persistentes. Seu esquema conceitual é apresentado como MER em quatro recortes, um assunto por diagrama, para que cada figura fique legível. Uma entidade definida em um recorte aparece nos outros só pela chave, marcada com o estereótipo do recorte de origem. O detalhamento físico (tipos do SGBD, tamanhos, índices e permissões por tabela) é o EOBD da Seção 5.4.

**Por que o MER da Parte I foi refeito.** O MER e o dicionário da Parte I modelavam "coletas" criadas pelo RH, com perguntas em escalas de 0 a 10 ou de sim/não e avaliação apenas entre pares. Depois disso, a lista geral de requisitos v0.3 e as Seções 1 a 3 adotaram a rodada de avaliação criada pelo gestor, com autoavaliação e nota de 1 a 5 por competência. Além disso, acrescentaram feedback avulso, plano de ação, conversa agendada e notificações, que o modelo antigo não tinha. A Tabela [-@tbl:parte1-parte3] resume as mudanças. Os conceitos que continuam válidos foram mantidos: cópia congelada do questionário, desativação em vez de exclusão, unicidade de avaliação por avaliador e avaliado, e evento de auditoria.

| Parte I | Nível 3 (Parte III) | Motivo |
|---|---|---|
| COLETA (RH) | RODADA (gestor) | RF16; termo fixado no glossário da Seção 1 (LAC06) |
| GRUPO_PARAM, PARAM | COMPETENCIA, COMPETENCIA_CARGO, COMPETENCIA_ESPECIFICA | RF04 e RF05: competências fixas por cargo e específicas por pessoa |
| COLETA_GRUPO, COLETA_PARAM | RODADA_COMPETENCIA | Mantém a cópia congelada (MEC11) no nível da competência |
| COLETA_PAR, COLETA_TIME, RELACAO_TRABALHO | RODADA_PARTICIPANTE | A rodada é limitada aos participantes do time escolhidos pelo gestor (RN05); todos avaliam todos |
| Escalas 0–10, 0–5 e booleana; FEEDBACK.valor em JSON | RESPOSTA_AVALIACAO.nota de 1 a 5 | Escala única definida pela equipe (lista geral, seção 2) |
| Sem autoavaliação | AVALIACAO.relacao = AUTO | RF17, RF19 |
| Perfis RH, PROF, GESTOR | Perfis COLABORADOR, GESTOR, RH | Nomes da lista geral (seção 3) |
| — | FEEDBACK, COMENTARIO, CONVERSA_AGENDADA | RF06 a RF11 (no modelo antigo, "feedback" era a resposta de uma pergunta) |
| — | PLANO_ACAO, ACAO_PLANO, CHECKIN_PREVISTO, REGISTRO_CHECKIN | RF12 a RF15 |
| — | CARGO, CREDENCIAL, NOTIFICACAO, SESSAO | RF04, MEC05, MEC12, MEC06 |
| EVENTO_AUDITORIA | EVENTO_AUDITORIA | Mantido, com identificador da requisição (MEC16) |

: Mudanças do MER da Parte I para o Nível 3 {#tbl:parte1-parte3}

#### ECBD-01 — Organização e catálogo de competências

A @fig:ecbd-01 mostra quem são as pessoas e o que pode ser avaliado. USUARIO guarda a identidade, o perfil e a lotação. A senha fica em CREDENCIAL, separada do cadastro, para que nenhuma consulta de usuário traga o verificador da senha (MEC05). Um TIME tem no máximo um gestor, e um gestor pode gerenciar mais de um time. As competências fixas de cada cargo ficam em COMPETENCIA_CARGO (RF04). As competências específicas que o gestor atribui a uma pessoa ficam em COMPETENCIA_ESPECIFICA (RF05).

![ECBD-01 — MER: organização e catálogo de competências](figuras/ecbd-01-organizacao.png){#fig:ecbd-01 width=80%}

#### ECBD-02 — Feedback, conversa agendada e plano de ação

A @fig:ecbd-02 mostra o roteiro "fato → feedback → plano → check-ins → encerramento". FEEDBACK, COMENTARIO e REGISTRO_CHECKIN são somente inclusão (RN02, MEC08). Um feedback pode nascer de uma rodada (RF19), e um plano pode nascer de um feedback construtivo (RF10) ou de uma rodada (RF12). As datas de check-in combinadas na criação do plano ficam em CHECKIN_PREVISTO, que o Agendador usa para lembrar os dois lados. O que cada um escreve em cada data fica em REGISTRO_CHECKIN, como no protótipo da tela de plano de ação.

![ECBD-02 — MER: feedback, conversa agendada e plano de ação](figuras/ecbd-02-feedback-plano.png){#fig:ecbd-02 width=80%}

#### ECBD-03 — Rodada de avaliação

A @fig:ecbd-03 mostra a rodada. Na abertura, a rodada copia as competências escolhidas para RODADA_COMPETENCIA (nome, descrição e escala), de modo que mudanças posteriores no catálogo não alteram rodadas abertas nem encerradas (MEC11). Também na abertura, gera uma AVALIACAO para cada combinação de avaliador e avaliado entre os participantes, inclusive a autoavaliação: com `n` participantes, são `n × n` avaliações. A relação é **AUTO** quando avaliador e avaliado são a mesma pessoa, **GESTOR** quando o avaliador é o gestor da rodada e **PAR** nos demais casos. O anonimato só vale para PAR (RN03, RNF24).

![ECBD-03 — MER: rodada de avaliação](figuras/ecbd-03-rodada.png){#fig:ecbd-03 width=80%}

#### ECBD-04 — Notificação, auditoria e sessão

A @fig:ecbd-04 reúne os dados de apoio à operação. NOTIFICACAO guarda os avisos na plataforma, gerados na transação de negócio ou pelo Agendador (MEC12). EVENTO_AUDITORIA é a trilha de auditoria (MEC09). SESSAO não é dado de negócio: é o registro da sessão HTTP, guardado no SGBD para poder ser encerrado na hora (MEC06, Seção 4.8), e está marcado como «mecanismo de execução».

![ECBD-04 — MER: notificação, auditoria e sessão](figuras/ecbd-04-apoio.png){#fig:ecbd-04 width=80%}

#### Restrições de integridade

As restrições abaixo valem para todo o ECBD. O EOBD as transforma em chaves, `CHECK`, índices e permissões (MEC08, MEC10), e os contratos de operação da Seção 5.4 as usam como pré-condições e exceções.

- **RI01** — FEEDBACK, COMENTARIO, REGISTRO_CHECKIN e EVENTO_AUDITORIA não são alterados nem excluídos depois de gravados (RN02, MEC08). AVALIACAO e RESPOSTA_AVALIACAO deixam de ser alteráveis quando o status passa a ENVIADA.
- **RI02** — Nenhuma entidade de negócio é excluída fisicamente. Usuário, time, cargo, competência e vínculos são desativados pelo atributo `ativo`. A única exclusão física é a de SESSAO, que não é dado de negócio.
- **RI03** — FEEDBACK.id_emissor ≠ FEEDBACK.id_receptor. FEEDBACK.fato não pode ser vazio depois de removidos os espaços (RN01).
- **RI04** — TIME.id_gestor, quando preenchido, aponta para usuário ativo com perfil GESTOR. Um gestor de time ativo não pode ser desativado sem antes ser substituído.
- **RI05** — AVALIACAO é única por (id_rodada, id_avaliador, id_avaliado), e avaliador e avaliado são participantes da rodada. RESPOSTA_AVALIACAO é única por (id_avaliacao, id_rodada_competencia), com nota inteira de 1 a 5 (MEC10).
- **RI06** — RODADA_COMPETENCIA, RODADA_PARTICIPANTE e AVALIACAO são criadas na mesma transação que abre a rodada; depois disso, a composição da rodada não muda (RNF19).
- **RI07** — Uma AVALIACAO só passa a ENVIADA se houver uma RESPOSTA_AVALIACAO para cada RODADA_COMPETENCIA da rodada e se `comentario_fatos` estiver preenchido. O envio só é aceito com a rodada ABERTA e antes do prazo.
- **RI08** — PLANO_ACAO.resultado e encerrado_em são preenchidos se, e somente se, o status é ENCERRADO. Plano encerrado não recebe ação nem check-in.
- **RI09** — CHECKIN_PREVISTO.data_prevista fica entre a criação do plano e a data final, e é única por plano.
- **RI10** — NOTIFICACAO.chave_envio é única, para que o mesmo lembrete não seja gerado duas vezes se o Agendador repetir uma janela (MEC12).

### 5.3.3 Dicionário de dados conceituais (DDC) {#sec-ddc}

O DDC descreve cada entidade dos ECBD-01 a ECBD-04 e seus atributos. Toda entidade do MER está no DDC, e vice-versa. Os domínios são conceituais: *identificador* (valor opaco e único, gerado pelo sistema), *texto (n)* (até `n` caracteres), *inteiro*, *data*, *data-hora* (instante com fuso, gravado em UTC e exibido no fuso da organização), *lógico* e *enumeração* (lista fechada de valores). Na coluna "Obr.", **S** significa obrigatório. O tipo físico de cada domínio é definido no EOBD.

**Campos comuns.** Toda entidade, exceto EVENTO_AUDITORIA e SESSAO, tem também `criado_em` e `atualizado_em` (data-hora, obrigatórios, preenchidos pelo servidor). Nas entidades somente inclusão, `atualizado_em` é igual a `criado_em`. Textos livres são tratados como conteúdo, nunca como HTML ou script.

#### USUARIO (ECBD-01)

Pessoa cadastrada pelo RH. Pode atuar como emissor, receptor, avaliador, avaliado e gestor, conforme a situação.

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id | Identificador do usuário | identificador | S | PK |
| nome | Nome exibido nas telas | texto (150) | S | Trocado por pseudônimo na anonimização (MEC18) |
| email | E-mail de login, normalizado em minúsculas | texto (254) | S | Único |
| perfil | Perfil de acesso | enumeração: COLABORADOR, GESTOR, RH | S | RF01; o Gestor herda o Colaborador |
| id_cargo | Cargo ocupado | identificador → CARGO | S | Define as competências fixas (RF04) |
| id_time | Time de lotação | identificador → TIME | N | Obrigatório para participar de rodada |
| ativo | Situação | lógico | S | Falso bloqueia o login e encerra as sessões (RF02, RNF34) |
| desativado_em | Instante da desativação | data-hora | N | Início do prazo de retenção (RNF25) |
| anonimizado_em | Instante da anonimização | data-hora | N | MEC18 |
| ciencia_finalidade_em | Ciência do aviso de finalidade dos dados | data-hora | N | Preenchido no primeiro acesso (RNF02) |

#### CREDENCIAL (ECBD-01)

Dados de autenticação, separados do cadastro. Criada junto com o usuário.

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id_usuario | Dono da credencial | identificador → USUARIO | S | PK |
| verificador_senha | Resultado da derivação da senha | texto (255) | S | Argon2id com sal; nunca a senha em texto (MEC05) |
| parametros_derivacao | Parâmetros usados na derivação | texto (100) | S | Permite trocar parâmetros sem invalidar senhas antigas |
| tentativas_falhas | Tentativas erradas seguidas | inteiro ≥ 0 | S | Zerada no login correto |
| bloqueada_ate | Fim do bloqueio temporário | data-hora | N | 15 min após 5 tentativas (RNF23) |
| alterada_em | Última troca de senha | data-hora | S | — |

#### TIME (ECBD-01)

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id | Identificador do time | identificador | S | PK |
| nome | Nome do time | texto (100) | S | Único |
| id_gestor | Gestor responsável | identificador → USUARIO | N | RI04 (RF03) |
| ativo | Situação | lógico | S | Time inativo não recebe nova rodada |

#### CARGO (ECBD-01)

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id | Identificador do cargo | identificador | S | PK |
| nome | Nome do cargo | texto (100) | S | Único; não concede permissão |
| ativo | Situação | lógico | S | — |

#### COMPETENCIA (ECBD-01)

Capacidade avaliada, mantida pelo RH (UC03).

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id | Identificador da competência | identificador | S | PK |
| nome | Nome da competência | texto (100) | S | Único |
| descricao | O que a competência significa | texto (500) | N | Copiada na abertura da rodada |
| indicador_sugerido | Como observar a competência | texto (300) | N | Sugestão para o plano de ação (UC03) |
| ativo | Situação | lógico | S | Inativa não aparece em nova rodada nem em novo feedback |

#### COMPETENCIA_CARGO (ECBD-01)

Competência fixa de um cargo (RF04).

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id_competencia | Competência | identificador → COMPETENCIA | S | PK composta |
| id_cargo | Cargo | identificador → CARGO | S | PK composta |
| ativo | Vínculo vigente | lógico | S | Desmarcar desativa; marcar de novo reativa a mesma linha |

#### COMPETENCIA_ESPECIFICA (ECBD-01)

Competência acrescentada pelo gestor a um colaborador, além das do cargo (RF05).

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id | Identificador | identificador | S | PK |
| id_colaborador | Colaborador | identificador → USUARIO | S | Único com id_competencia entre os ativos |
| id_competencia | Competência | identificador → COMPETENCIA | S | Competência ativa |
| id_gestor | Gestor que atribuiu | identificador → USUARIO | S | Gestor do time do colaborador |
| ativo | Vínculo vigente | lógico | S | — |

#### FEEDBACK (ECBD-02)

Comunicação registrada de um emissor a um receptor, sempre apoiada em um fato. Somente inclusão.

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id | Identificador | identificador | S | PK |
| id_emissor | Quem deu o feedback | identificador → USUARIO | S | Usuário da sessão, nunca vindo do corpo da requisição (RNF04) |
| id_receptor | Quem recebe | identificador → USUARIO | S | Ativo; diferente do emissor (RI03) |
| tipo | Tipo do feedback | enumeração: POSITIVO, CONSTRUTIVO | S | RF06 |
| fato | Comportamento ou resultado observado | texto (2.000) | S | RN01 |
| texto | Feedback em si, escrito com o roteiro | texto (4.000) | N | RF07 |
| id_competencia | Competência relacionada | identificador → COMPETENCIA | N | RF06 |
| id_rodada_origem | Rodada cujo resultado motivou o feedback | identificador → RODADA | N | RF19 |
| criado_em | Data do feedback | data-hora | S | Relógio do servidor |

#### COMENTARIO (ECBD-02)

Ajuste ou resposta a um feedback, já que o feedback não é editável (RF08). Somente inclusão.

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id | Identificador | identificador | S | PK |
| id_feedback | Feedback comentado | identificador → FEEDBACK | S | — |
| id_autor | Quem comentou | identificador → USUARIO | S | Emissor ou receptor do feedback |
| texto | Comentário | texto (2.000) | S | Não vazio |
| criado_em | Instante | data-hora | S | Relógio do servidor |

#### CONVERSA_AGENDADA (ECBD-02)

Compromisso de conversa de feedback marcado pelo gestor (RF11). É um registro de negócio e não tem relação com a sessão HTTP (Seção 4.5.4).

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id | Identificador | identificador | S | PK |
| id_gestor | Quem agendou | identificador → USUARIO | S | Perfil GESTOR |
| id_participante | Com quem | identificador → USUARIO | S | Ativo, do time gerido |
| id_feedback | Feedback que motivou a conversa | identificador → FEEDBACK | N | — |
| data_hora | Data e hora da conversa | data-hora | S | No futuro, na criação |
| assunto | Assunto | texto (150) | N | — |

#### PLANO_ACAO (ECBD-02)

Acordo entre gestor e colaborador para desenvolver um ponto (RF12 a RF15).

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id | Identificador | identificador | S | PK |
| id_colaborador | Pessoa do plano | identificador → USUARIO | S | Do time do gestor |
| id_gestor | Gestor que conduz | identificador → USUARIO | S | Perfil GESTOR |
| objetivo | O que se quer alcançar | texto (300) | S | Pode incluir o indicador (RF12) |
| indicador | "Como vamos saber que melhorou" | texto (300) | N | — |
| data_final | Data de encerramento prevista | data | S | Posterior à criação |
| status | Situação | enumeração: EM_ANDAMENTO, ENCERRADO | S | Começa em EM_ANDAMENTO |
| resultado | Resultado do encerramento | enumeração: MELHOROU, NAO_MELHOROU | N | RI08 (RF15) |
| encerrado_em | Instante do encerramento | data-hora | N | RI08 |
| id_feedback_origem | Feedback construtivo de origem | identificador → FEEDBACK | N | Tipo CONSTRUTIVO; receptor = colaborador (RF10) |
| id_rodada_origem | Rodada de origem | identificador → RODADA | N | RF19 |

#### ACAO_PLANO (ECBD-02)

Ação do plano, editável pelo gestor e pelo colaborador (RF13).

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id | Identificador | identificador | S | PK |
| id_plano | Plano | identificador → PLANO_ACAO | S | Plano EM_ANDAMENTO para alterar |
| descricao | O que fazer | texto (300) | S | — |
| id_responsavel | Quem faz | identificador → USUARIO | N | Gestor ou colaborador do plano |
| concluida | Marcada como feita | lógico | S | Começa falso |
| ativo | Ação vigente | lógico | S | Remover a ação desativa a linha (RI02) |

#### CHECKIN_PREVISTO (ECBD-02)

Data de check-in combinada no plano. O Agendador gera o lembrete nesse dia (RF14).

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id | Identificador | identificador | S | PK |
| id_plano | Plano | identificador → PLANO_ACAO | S | — |
| data_prevista | Data do check-in | data | S | RI09 |

#### REGISTRO_CHECKIN (ECBD-02)

Comentário rápido sobre o andamento, feito em uma data de check-in. Somente inclusão.

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id | Identificador | identificador | S | PK |
| id_checkin_previsto | Data a que se refere | identificador → CHECKIN_PREVISTO | S | Data já alcançada |
| id_autor | Quem registrou | identificador → USUARIO | S | Gestor ou colaborador do plano |
| comentario | Andamento | texto (1.000) | S | Não vazio |
| criado_em | Instante | data-hora | S | — |

#### RODADA (ECBD-03)

Avaliação formal com prazo, conduzida pelo gestor no seu time (RF16).

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id | Identificador | identificador | S | PK |
| id_gestor | Gestor que conduz | identificador → USUARIO | S | Gestor do time (RN05) |
| id_time | Time avaliado | identificador → TIME | S | Time ativo |
| nome | Nome da rodada | texto (150) | S | — |
| prazo | Último dia para responder | data | S | No futuro, na abertura |
| anonima_entre_pares | Anonimato das respostas PAR | lógico | S | RN03, RNF24 |
| status | Situação | enumeração: ABERTA, ENCERRADA, CANCELADA | S | O Agendador encerra a rodada depois do prazo (DSEQ-C13) |
| aberta_em | Instante da abertura | data-hora | S | — |
| encerrada_em | Instante do encerramento | data-hora | N | Obrigatório se ENCERRADA |

#### RODADA_PARTICIPANTE (ECBD-03)

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id_rodada | Rodada | identificador → RODADA | S | PK composta |
| id_usuario | Participante | identificador → USUARIO | S | PK composta; ativo e do time na abertura |

#### RODADA_COMPETENCIA (ECBD-03)

Cópia congelada de uma competência avaliada na rodada (MEC11).

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id | Identificador | identificador | S | PK |
| id_rodada | Rodada | identificador → RODADA | S | — |
| id_competencia_origem | Competência do catálogo | identificador → COMPETENCIA | S | Única por rodada; liga as rodadas no gráfico de evolução (RF22) |
| nome_copia | Nome no momento da abertura | texto (100) | S | Imutável |
| descricao_copia | Descrição no momento da abertura | texto (500) | N | Imutável |
| nota_minima | Menor nota da escala | inteiro | S | 1 nesta versão |
| nota_maxima | Maior nota da escala | inteiro | S | 5 nesta versão |
| ordem | Posição no formulário | inteiro > 0 | S | Única por rodada |

#### AVALIACAO (ECBD-03)

Avaliação de uma pessoa (avaliado) feita por outra ou por ela mesma (avaliador) em uma rodada (RF17).

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id | Identificador | identificador | S | PK |
| id_rodada | Rodada | identificador → RODADA | S | RI05 |
| id_avaliador | Quem avalia | identificador → USUARIO | S | Participante |
| id_avaliado | Quem é avaliado | identificador → USUARIO | S | Participante; igual ao avaliador na autoavaliação |
| relacao | Papel do avaliador | enumeração: AUTO, PAR, GESTOR | S | Calculada na abertura (ECBD-03) |
| status | Situação | enumeração: PENDENTE, RASCUNHO, ENVIADA | S | Não responder fica registrado, sem consequência (RN06) |
| comentario_fatos | Comentário com fatos que justificam as notas | texto (2.000) | N | Obrigatório para enviar (RI07) |
| enviada_em | Instante do envio | data-hora | N | Obrigatório se ENVIADA |

#### RESPOSTA_AVALIACAO (ECBD-03)

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id | Identificador | identificador | S | PK |
| id_avaliacao | Avaliação | identificador → AVALIACAO | S | RI05 |
| id_rodada_competencia | Competência copiada | identificador → RODADA_COMPETENCIA | S | Da mesma rodada da avaliação |
| nota | Nota | inteiro de 1 a 5 | S | Entre nota_minima e nota_maxima |

#### NOTIFICACAO (ECBD-04)

Aviso na plataforma (RF09, RF11, RF14). Não há envio de e-mail nesta versão.

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id | Identificador | identificador | S | PK |
| id_destinatario | Quem recebe | identificador → USUARIO | S | Só o destinatário consulta |
| tipo | Motivo do aviso | enumeração: NOVO_FEEDBACK, NOVO_COMENTARIO, CONVERSA_AGENDADA, LEMBRETE_CONVERSA, PLANO_CRIADO, PLANO_ENCERRADO, LEMBRETE_CHECKIN, RODADA_ABERTA, PRAZO_RODADA, RESULTADO_RODADA | S | — |
| mensagem | Texto curto exibido | texto (300) | S | Sem o fato nem o texto do feedback |
| entidade_ref | Tipo do registro de origem | texto (50) | S | Referência lógica |
| id_ref | Identificador do registro de origem | identificador | S | Referência lógica |
| chave_envio | Chave do aviso | texto (150) | S | Única (RI10) |
| criada_em | Instante | data-hora | S | — |
| lida_em | Quando foi lida | data-hora | N | — |

#### EVENTO_AUDITORIA (ECBD-04)

Trilha de auditoria (MEC09). Somente inclusão, consultada pelo RH. Não copia conteúdo de feedback, comentário ou resposta.

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id | Identificador | identificador | S | PK |
| id_ator | Quem executou | identificador → USUARIO | N | Vazio em evento do Agendador |
| operacao | Operação | texto (30): LOGIN, FALHA_LOGIN, BLOQUEIO, CRIAR, ALTERAR, DESATIVAR, ABRIR, ENVIAR, ENCERRAR, ANONIMIZAR | S | — |
| entidade | Entidade afetada | texto (50) | S | Nome da entidade no ECBD |
| id_alvo | Registro afetado | identificador | S | Referência lógica, sem FK; para chave composta, o identificador do primeiro componente e os demais em `metadados` |
| id_requisicao | Identificador da requisição HTTP | texto (64) | N | Liga ao log técnico (MEC16) |
| ocorrido_em | Instante | data-hora | S | Relógio do servidor |
| metadados | Estado anterior e posterior, quando houver | estrutura chave-valor | N | Sem senha, token ou texto de feedback |

#### SESSAO (ECBD-04)

Registro da sessão HTTP autenticada (MEC06). É mecanismo de execução, e não dado de negócio. É a única entidade com exclusão física.

| Atributo | Descrição | Domínio | Obr. | Regra |
|---|---|---|---|---|
| id | Identificador aleatório levado no cookie | texto (128) | S | PK; trocado a cada login |
| id_usuario | Dono da sessão | identificador → USUARIO | S | — |
| token_csrf | Token anti-CSRF da sessão | texto (128) | S | Exigido em POST, PUT e PATCH |
| criada_em | Instante do login | data-hora | S | Limite absoluto de 8 h (RNF34) |
| ultimo_acesso_em | Última requisição | data-hora | S | Limite de 30 min sem uso (RNF34) |
| expira_em | Fim absoluto | data-hora | S | criada_em + 8 h |

### 5.3.4 Diagramas de sequência entre componentes (DSeq) {#sec-dseq-componentes}

Cada diagrama desta subseção mostra uma interação entre os componentes dos DCMP para um caso de uso ou tarefa automática. Os participantes são componentes (CMP), o BD Feedback, os atores do DCdu e o "Tempo", que dispara o Agendador. As mensagens ao BD indicam a operação e a entidade do ECBD (por exemplo, `INSERT FEEDBACK`). Não são SQL literal: o SQL é detalhado no Nível 4.

A verificação de sessão e de permissão é igual em toda operação. Por isso ela aparece uma única vez, no DSEQ-C02, e os demais diagramas a citam com um fragmento `ref` (UML 2.5.1, uso de interação), indicando a ação e o escopo verificados naquele caso. A Tabela [-@tbl:dseq-c] lista os diagramas.

| ID | Interação | UC / RF | MEC | Figura |
|---|---|---|---|---|
| DSEQ-C01 | Fazer login | UC01; RF01 | MEC05, MEC06, MEC09 | @fig:dseq-c01 |
| DSEQ-C02 | Processar requisição autenticada | Todos; RN04 | MEC06, MEC07, MEC16 | @fig:dseq-c02 |
| DSEQ-C03 | Dar feedback | UC04; RF06 a RF10 | MEC08, MEC10, MEC12, MEC17 | @fig:dseq-c03 |
| DSEQ-C04 | Consultar "Meu desenvolvimento" e comentar feedback | UC05; RF08, RF20 | MEC08, MEC13 | @fig:dseq-c04 |
| DSEQ-C05 | Agendar conversa de feedback | UC06; RF11 | MEC12 | @fig:dseq-c05 |
| DSEQ-C06 | Criar plano de ação a partir de feedback construtivo | UC07; RF10, RF12 | MEC10, MEC12 | @fig:dseq-c06 |
| DSEQ-C07 | Editar ações, registrar check-in e encerrar plano | UC07; RF13 a RF15 | MEC08, MEC10 | @fig:dseq-c07 |
| DSEQ-C08 | Abrir rodada de avaliação | UC08; RF16 | MEC10, MEC11 | @fig:dseq-c08 |
| DSEQ-C09 | Responder rodada de avaliação | UC09; RF17 | MEC08, MEC17 | @fig:dseq-c09 |
| DSEQ-C10 | Acompanhar respostas e consultar resultado da rodada | UC08; RF18, RF19 | MEC07, MEC13 | @fig:dseq-c10 |
| DSEQ-C11 | Consultar "Meu time" e histórico | UC10, UC11; RF21, RF22 | MEC13 | @fig:dseq-c11 |
| DSEQ-C12 | Manter competências e desativar usuário | UC02, UC03; RF02, RF04, RF05 | MEC06, MEC08, MEC09 | @fig:dseq-c12 |
| DSEQ-C13 | Gerar lembretes e encerrar rodadas vencidas | UC06, UC07, UC08; RF11, RF14, RF19 | MEC12 | @fig:dseq-c13 |
| DSEQ-C14 | Consultar e abrir notificações | RF09 | MEC12 | @fig:dseq-c14 |
| DSEQ-C15 | Retenção e anonimização | RNF25 | MEC18 | @fig:dseq-c15 |

: Diagramas de sequência entre componentes {#tbl:dseq-c}

#### DSEQ-C01 — Fazer login

A senha é conferida com Argon2id. A mensagem de erro é a mesma para conta inexistente, conta bloqueada e senha errada, para não revelar quais e-mails existem (MEC05). Na quinta tentativa errada seguida, a conta fica bloqueada por 15 minutos (RNF23). No sucesso, a sessão é gravada e só o identificador aleatório volta ao navegador, no cookie.

![DSEQ-C01 — Fazer login (UC01)](figuras/dseq-c01-login.png){#fig:dseq-c01 width=90%}

#### DSEQ-C02 — Processar requisição autenticada

Fragmento comum a toda operação da API. O componente que recebe a requisição pede autorização antes de qualquer acesso a dados (MEC07). Autorização valida a sessão em Autenticação e Sessão, que relê do SGBD a conta e a situação. Assim, a desativação de um usuário vale na requisição seguinte. Em seguida, Autorização verifica o perfil e o escopo do registro conforme RN04. Ao final, a requisição é registrada no log técnico sem o corpo.

![DSEQ-C02 — Processar requisição autenticada](figuras/dseq-c02-requisicao-autenticada.png){#fig:dseq-c02 width=90%}

#### DSEQ-C03 — Dar feedback

A interface mostra o roteiro do tipo e pede confirmação antes do envio (MEC17). O emissor e a data vêm da sessão e do relógio do servidor, e não do corpo da requisição. O feedback, a notificação do receptor e o evento de auditoria são gravados na mesma transação: ou tudo é gravado, ou nada é. Se o feedback é construtivo, a tela oferece criar o plano de ação (DSEQ-C06).

![DSEQ-C03 — Dar feedback (UC04)](figuras/dseq-c03-dar-feedback.png){#fig:dseq-c03 width=100%}

#### DSEQ-C04 — Consultar "Meu desenvolvimento" e comentar feedback

O painel é montado por Acompanhamento com consultas agregadas. O feedback aberto e seus comentários vêm de Feedback, que verifica o escopo de leitura. O comentário é a única forma de ajuste de um feedback (RF08) e avisa a outra parte.

![DSEQ-C04 — Consultar "Meu desenvolvimento" e comentar feedback (UC05)](figuras/dseq-c04-comentar-meu-desenvolvimento.png){#fig:dseq-c04 width=100%}

#### DSEQ-C05 — Agendar conversa de feedback

O gestor agenda a conversa com alguém do time, e o participante é avisado. Os lembretes de 24 horas e de 1 hora antes são gerados depois pelo Agendador (DSEQ-C13).

![DSEQ-C05 — Agendar conversa de feedback (UC06)](figuras/dseq-c05-agendar-conversa.png){#fig:dseq-c05 width=90%}

#### DSEQ-C06 — Criar plano de ação a partir de feedback construtivo

Plano de Ação confere o feedback de origem pela interface `IFeedback`, sem ler a tabela de outro módulo. O plano, suas ações e as datas de check-in são gravados juntos, e o colaborador é avisado de que pode editar as ações.

![DSEQ-C06 — Criar plano de ação (UC07)](figuras/dseq-c06-criar-plano.png){#fig:dseq-c06 width=100%}

#### DSEQ-C07 — Editar ações, registrar check-in e encerrar plano

Gestor e colaborador editam as ações e registram check-ins. Só o gestor encerra o plano. O resultado "não melhorou" faz a tela sugerir um novo feedback (RF15).

![DSEQ-C07 — Editar ações, registrar check-in e encerrar plano (UC07)](figuras/dseq-c07-checkin-encerrar.png){#fig:dseq-c07 width=100%}

#### DSEQ-C08 — Abrir rodada de avaliação

Rodada confere os participantes e as competências em Cadastros. Depois, em uma única transação, cria a rodada, os participantes, a cópia congelada das competências e todas as avaliações, e avisa os participantes (RNF12, RNF19). Uma falha no meio desfaz tudo, e não fica rodada aberta pela metade.

![DSEQ-C08 — Abrir rodada de avaliação (UC08)](figuras/dseq-c08-abrir-rodada.png){#fig:dseq-c08 width=100%}

#### DSEQ-C09 — Responder rodada de avaliação

O participante salva um rascunho para cada pessoa, inclusive para si mesmo, e envia tudo de uma vez, como no protótipo da tela de resposta. O envio confere que todas as avaliações estão completas (RI07). Depois disso, as respostas não podem mais ser alteradas.

![DSEQ-C09 — Responder rodada de avaliação (UC09)](figuras/dseq-c09-responder-rodada.png){#fig:dseq-c09 width=100%}

#### DSEQ-C10 — Acompanhar respostas e consultar resultado da rodada

Durante a rodada, o gestor vê quem respondeu e quem não respondeu (RF18). Depois do prazo, o resultado compara a autoavaliação com a média dos outros, por competência (RF19). Em rodada anônima, Rodada monta o resultado entre pares sem autor e só o mostra com pelo menos dois respondentes pares (RNF24). O anonimato é garantido no servidor, e não só na tela (MEC07).

![DSEQ-C10 — Acompanhar respostas e consultar resultado da rodada](figuras/dseq-c10-resultado-rodada.png){#fig:dseq-c10 width=100%}

#### DSEQ-C11 — Consultar "Meu time" e histórico

Acompanhamento calcula no SGBD quem está sem feedback há 6 meses, os planos atrasados e a série do gráfico de evolução, e pagina o histórico em até 50 itens (MEC13). A série junta as rodadas pela competência de origem da cópia congelada, para não comparar réguas diferentes (PRE14).

![DSEQ-C11 — Consultar "Meu time" e histórico (UC10, UC11)](figuras/dseq-c11-meu-time-historico.png){#fig:dseq-c11 width=100%}

#### DSEQ-C12 — Manter competências e desativar usuário

O RH marca as competências fixas de cada cargo, e o gestor acrescenta competência específica a um colaborador na tela de histórico dele, como indica o protótipo de competências. Ao desativar um usuário, Cadastros pede a Autenticação e Sessão que encerre as sessões dele na mesma transação (RNF34).

![DSEQ-C12 — Manter competências e desativar usuário (UC02, UC03)](figuras/dseq-c12-manter-cadastros.png){#fig:dseq-c12 width=100%}

#### DSEQ-C13 — Gerar lembretes e encerrar rodadas vencidas

Fluxo iniciado pelo tempo, e não por um ator (MEC12). A cada 5 minutos, o Agendador pede a cada módulo que gere os próprios lembretes. A chave de envio única impede aviso repetido (RI10). As rodadas com prazo vencido são encerradas e o resultado é liberado (RF19).

![DSEQ-C13 — Gerar lembretes e encerrar rodadas vencidas](figuras/dseq-c13-lembretes.png){#fig:dseq-c13 width=90%}

#### DSEQ-C14 — Consultar e abrir notificações

A Central de Notificações busca os avisos não lidos ao trocar de tela e a cada 60 segundos. Ao abrir um aviso, ele é marcado como lido, e o Shell leva o usuário ao registro de origem.

![DSEQ-C14 — Consultar e abrir notificações](figuras/dseq-c14-notificacoes.png){#fig:dseq-c14 width=90%}

#### DSEQ-C15 — Retenção e anonimização

Uma vez por mês, o Agendador pede a Cadastros que anonimize os usuários desativados há mais de 5 anos (RNF25, MEC18). Os feedbacks e as respostas continuam guardados (RN02), mas deixam de identificar a pessoa.

![DSEQ-C15 — Retenção e anonimização](figuras/dseq-c15-retencao.png){#fig:dseq-c15 width=80%}

### 5.3.5 Verificação de consistência {#sec-n3-consistencia}

A Tabela [-@tbl:n3-crud] cruza componentes e entidades: quem cria (C), lê (R), altera (U) ou exclui (D) cada entidade, e em quais DSEQ-C a entidade aparece. Ela atende aos critérios de consistência do enunciado: cada entidade do MER está no DDC (a); os componentes que dependem do ECBD estão nos DCmp (d); e cada entidade é referenciada em algum DSeq (e).

| Entidade | B01 Cad. | B02 Feed. | B03 Plano | B04 Rod. | B05 Acomp. | B06 Aut. | B07 Autz. | B08 Not. | B10 Aud. | DSEQ-C |
|---|---|---|---|---|---|---|---|---|---|---|
| USUARIO | CRU | | | | R | R | R | | | C01, C02, C03, C05, C06, C08, C11, C12, C15 |
| CREDENCIAL | CU | | | | | RU | | | | C01, C15 |
| TIME | CRU | | | | R | | R | | | C02, C08, C12 |
| CARGO | CRU | | | | | | | | | C12 |
| COMPETENCIA | CRU | | | | R | | | | | C08, C12 |
| COMPETENCIA_CARGO | CRU | | | | | | | | | C12 |
| COMPETENCIA_ESPECIFICA | CRU | | | | | | | | | C12 |
| FEEDBACK | | CR | | | R | | R | | | C03, C04, C06, C11 |
| COMENTARIO | | CR | | | | | | | | C04 |
| CONVERSA_AGENDADA | | CR | | | R | | | | | C04, C05, C13 |
| PLANO_ACAO | | | CRU | | R | | R | | | C04, C06, C07, C11, C13 |
| ACAO_PLANO | | | CRU | | | | | | | C06, C07 |
| CHECKIN_PREVISTO | | | CR | | R | | | | | C04, C06, C13 |
| REGISTRO_CHECKIN | | | CR | | | | | | | C07 |
| RODADA | | | | CRU | R | | R | | | C08, C10, C11, C13 |
| RODADA_PARTICIPANTE | | | | CR | | | R | | | C08 |
| RODADA_COMPETENCIA | | | | CR | R | | | | | C08, C09, C10, C11 |
| AVALIACAO | | | | CRU | R | | | | | C08, C09, C10, C13 |
| RESPOSTA_AVALIACAO | | | | CRU | R | | | | | C04, C09, C10, C11 |
| NOTIFICACAO | | | | | | | | CRU | | C03 a C08, C13, C14 |
| EVENTO_AUDITORIA | | | | | | | | | CR | C01, C03 a C09, C12, C13, C15 |
| SESSAO | | | | | | CRUD | | | | C01, C02, C12 |

: Componentes × entidades do ECBD (CRUD) e diagramas de sequência {#tbl:n3-crud}

Os demais elos de consistência estão na Tabela [-@tbl:componentes]: todo componente dos DCMP aparece em pelo menos um DSEQ-C, e todo participante de um DSEQ-C é componente de algum DCMP (critérios j e k, do lado do Nível 3). Agendador e Registro técnico não acessam o ECBD diretamente: o primeiro age pelas interfaces dos módulos, e o segundo escreve no log técnico. Nenhum DSEQ-C chama sistema externo, porque o sistema não tem integração externa (RNF14, critério i).

### 5.3.6 Decisões, pendências e repasses {#sec-n3-pendencias}

Decisões tomadas nesta seção, a confirmar com a equipe:

1. **Interface no navegador com API JSON (MEC03).** Os DCMP e DSEQ-C seguem o MEC03: a interface é uma aplicação de página única que chama `/api/*` com JSON. A Seção 4 descreve páginas HTML geradas no servidor com submissão de formulário. As duas descrições precisam ser alinhadas, e esta seção adota a decisão registrada no racional (Seção 3.2).
2. **Rodada todos-avaliam-todos.** Com `n` participantes, a abertura gera `n × n` avaliações, inclusive as autoavaliações, conforme RF17 e a estimativa do MEC10. Se o gestor for participante, suas avaliações têm relação GESTOR e são sempre identificadas (RN03).
3. **Encerramento automático da rodada.** O Agendador encerra a rodada no dia seguinte ao prazo e libera o resultado (RF19). Não há encerramento manual antecipado nesta versão.
4. **Modelos de questionário (RF23 a RF26).** Ficaram fora do ECBD, como na lista geral v0.3: a rodada escolhe as competências diretamente, como no protótipo de nova rodada. Se a equipe incluir esses requisitos, o ECBD-01 ganha as entidades de modelo de questionário, e a abertura da rodada (DSEQ-C08) passa a copiar o modelo.
5. **Senha inicial.** CREDENCIAL é criada no cadastro do usuário (UC02). A forma de entrega da senha inicial e a troca de senha não estão nos requisitos e ficam pendentes.

Repasses para as outras seções:

- **5.1 (DImp).** Mostrar o pacote Front-end (CMP-F01 a CMP-F09) no nó navegador, o Back-end (CMP-B01 a CMP-B11) no nó servidor de aplicação e o BD Feedback no nó SGBD.
- **5.2 (DPac).** Usar os pacotes Front-end, Back-end e Banco de dados, com os componentes da Tabela [-@tbl:componentes].
- **5.4 (DCla, EOBD, DSeq de operações e contratos).** Um DCla por componente CMP, com as operações das interfaces da Tabela [-@tbl:interfaces]. EOBD a partir do ECBD-01 a ECBD-04 e das restrições RI01 a RI10. Boas candidatas a contrato de operação: `abrirRodada` (DSEQ-C08), `enviarRespostas` (DSEQ-C09) e `criarFeedback` (DSEQ-C03).
