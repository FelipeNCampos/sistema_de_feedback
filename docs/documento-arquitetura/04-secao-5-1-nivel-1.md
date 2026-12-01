# 5. Projeto da arquitetura e desenho detalhado de componentes {#sec-projeto}

Esta seção apresenta os modelos estruturais e comportamentais do Sistema de Feedback segundo o modelo C4 adaptado pela disciplina, em quatro níveis: contexto (5.1), containers e cenários (5.2), componentes e comportamentos (5.3) e código (5.4). Cada nível detalha o anterior e reaproveita os identificadores das Seções 1 a 3 (SH, PRE, RF, RN, RNF, UC e MEC), para que se possa ir de um requisito ao modelo que o atende sem percorrer o documento inteiro.

## 5.1 Nível 1: modelos de contexto {#sec-nivel-1}

<!-- Autor: Caique Duarte. Revisor: todos os integrantes. -->

O nível de contexto delimita a fronteira do sistema e identifica quem interage com ele. Responde a três perguntas: **onde** o sistema executa e quem o alcança (Diagrama de Implantação), **em quais processos de negócio** ele entra (DPN) e **o que** cada ator faz com ele (Diagrama de Casos de Uso). O público principal são os representantes do negócio (RH e gestores) e a docente avaliadora. Por isso o texto usa o vocabulário do domínio, e os detalhes de tecnologia se limitam ao que já foi decidido: Nginx (Seção 4), TypeScript no front-end e Java no back-end. A Tabela [-@tbl:n1-modelos] lista os modelos.

| ID             | Modelo                                                   | Tipo                         | Subseção           |
| -------------- | -------------------------------------------------------- | ---------------------------- | ------------------ |
| DIMP-01        | Implantação do sistema em uma organização, com os atores | Diagrama UML de implantação  | [5.1.1](#sec-dimp) |
| DPN-01, DPN-02 | Processos atuais, sem o sistema (AS-IS)                  | Diagrama UML de atividades   | [5.1.2](#sec-dpn)  |
| DPN-03, DPN-04 | Processos com o sistema (TO-BE)                          | Diagrama UML de atividades   | [5.1.2](#sec-dpn)  |
| DCDU-01        | Casos de uso do sistema (visão geral)                    | Diagrama UML de casos de uso | [5.1.3](#sec-dcdu) |
| DCDU-02        | Detalhe do UC07 Gerenciar plano de ação                  | Diagrama UML de casos de uso | [5.1.3](#sec-dcdu) |

: Modelos do Nível 1 e seus identificadores {#tbl:n1-modelos}

**Notação e fontes.** Todos os diagramas seguem a UML 2.5.1 (OMG, 2017) e têm legenda própria. Foram desenhados em PlantUML (PLANTUML, 2026), com o mesmo estilo das figuras da Seção 5.3; as fontes estão em `figuras/fontes/` (arquivos `dimp-*`, `dpn-*` e `dcdu-*`). O conteúdo vem de artefatos já existentes no repositório: o modelo do processo atual em BPMN da Parte II, o diagrama de casos de uso da Parte II, a lista geral de requisitos v0.3 e as Seções 3, 4 e 5.3 deste documento. Cada subseção diz de onde tirou cada elemento. A primeira versão desta seção foi elaborada com apoio de um assistente de IA (ANTHROPIC, 2026), a partir desses artefatos. Os prefixos novos desta seção são **DIMP** (diagrama de implantação), **DPN** (diagrama de processo de negócio) e **DCDU** (diagrama de casos de uso).

### 5.1.1 Diagrama de implantação (DImp) {#sec-dimp}

A @fig:dimp-01 mostra os nós em que o sistema executa numa organização, os caminhos de comunicação entre eles e os atores que os usam. Ela aplica três decisões da [Seção 3.2](#sec-racional): uma instalação e uma base de dados por organização (MEC01), navegador, servidor web, servidor de aplicação e SGBD como elementos de execução separados (MEC01, MEC03, MEC04) e esses três servidores em contêineres descritos por um único arquivo de composição (MEC15). O servidor web (Nginx) e a porta interna 8080 vêm da Seção 4; o front-end é escrito em TypeScript e o back-end em Java, por decisão da equipe.

![DIMP-01 — Implantação do Sistema de Feedback em uma organização](figuras/dimp-01-implantacao.png){#fig:dimp-01 width=100%}

**Atores.** Colaborador, Gestor e RH (SH01 a SH03) usam o sistema só pelo navegador, no computador ou no celular (RNF01). O Gestor herda as interações do Colaborador. O Operador de infraestrutura (SH04) não usa as telas: ele instala, atualiza, monitora e restaura a instalação. Os demais stakeholders da [Seção 2.1](#sec-stakeholders) não interagem com os nós e por isso não aparecem no diagrama.

**Nós e artefatos.** A Tabela [-@tbl:dimp-nos] descreve cada nó, o software que executa, o que está implantado nele e de onde veio a decisão. Os componentes CMP-F e CMP-B são os do catálogo da [Seção 5.3.1](#sec-dcmp).

| Nó                                  | Tipo                       | Software                                                                  | Artefato implantado                                                | Origem                    |
| ----------------------------------- | -------------------------- | ------------------------------------------------------------------------- | ------------------------------------------------------------------ | ------------------------- |
| Computador ou celular do usuário    | «device»                   | Navegador Chrome, Firefox, Edge ou Safari, nas duas versões mais recentes | Front-end em TypeScript, compilado para JavaScript (CMP-F01 a CMP-F09), baixado do servidor web | RNF01, RNF13; MEC03       |
| Resolvedor de nomes                 | «device», externo          | Serviço DNS                                                               | —                                                                  | Seção 4.2.4               |
| Servidor da organização             | «device»                   | Ambiente de contêineres                                                   | Arquivo de composição; uma instalação por organização              | MEC01, MEC15              |
| Contêiner do servidor web           | «executionEnvironment»     | Nginx                                                                     | Arquivos estáticos do Front-end; certificado TLS                   | MEC03, MEC04; Seção 4.2.2 |
| Contêiner do servidor de aplicação  | «executionEnvironment»     | Java (framework **a definir**)                                            | Back-end, monólito modular (CMP-B01 a CMP-B11), com o Agendador    | MEC01, MEC02, MEC12       |
| Contêiner do SGBD                   | «executionEnvironment»     | PostgreSQL 16 (Seção 5.4)                                                 | BD Feedback (esquema da Seção 5.3.2)                               | MEC10                     |
| Log técnico                         | artefato                   | Saída padrão do contêiner da aplicação                                    | Registros sem conteúdo de feedback                                 | MEC16                     |
| Armazenamento de cópia de segurança | «device», separado do SGBD | —                                                                         | Cópia completa diária, 30 cópias                                   | MEC14                     |

: Nós e artefatos do DIMP-01 {#tbl:dimp-nos}

**Caminhos de comunicação.** A Tabela [-@tbl:dimp-comunicacao] mostra quem fala com quem. Só o servidor web fica exposto à rede, e o SGBD só é alcançado pelo servidor de aplicação, como a Seção 4.8 pede que a Seção 5 preserve.

| De                    | Para                    | Protocolo e porta                                                           | Conteúdo                                                          | Origem             |
| --------------------- | ----------------------- | --------------------------------------------------------------------------- | ----------------------------------------------------------------- | ------------------ |
| Navegador             | Resolvedor DNS          | DNS                                                                         | Nome do sítio; nunca caminho, cookie ou corpo                     | Seção 4.4, passo 2 |
| Navegador             | Servidor web            | HTTPS, TLS 1.2 ou superior, porta 443; a porta 80 só redireciona para HTTPS | Arquivos estáticos e chamadas à aplicação, com o cookie de sessão | MEC04, MEC06       |
| Servidor web          | Servidor de aplicação   | HTTP na rede interna da instalação, porta 8080                              | Requisição já decifrada, com o protocolo original                 | MEC03; Seção 4.2.2 |
| Servidor de aplicação | SGBD                    | SQL na rede interna                                                         | Consultas e transações                                            | MEC10              |
| SGBD                  | Armazenamento de cópia  | Cópia diária                                                                | Cópia completa do BD Feedback                                     | MEC14              |
| Operador              | Servidor da organização | Meio de acesso **a definir**                                                | Instalação, atualização, monitoramento e restauração              | PRE15, PRE16       |

: Caminhos de comunicação do DIMP-01 {#tbl:dimp-comunicacao}

**O que não aparece.** Não há nó de e-mail, de integração com sistema de RH nem de aplicativo móvel, porque essas funções estão fora do escopo (lista geral v0.3, seção 7; RNF14). Também não há nó próprio para sessão nem para o agendador: a sessão fica no SGBD (MEC06, Seção 4.2.4) e o agendador roda dentro do servidor de aplicação (MEC12).

### 5.1.2 Diagramas de processo de negócio (DPN) {#sec-dpn}

O sistema entra em dois processos da organização: o **feedback do dia a dia** e a **avaliação formal**. Cada processo tem dois diagramas: como acontece hoje, sem o sistema (AS-IS), e como passa a acontecer com ele (TO-BE). O primeiro mostra o problema; o segundo mostra a fronteira do sistema dentro do processo e liga cada atividade ao caso de uso que a realiza.

O enunciado aceita diagrama de atividades UML ou BPMN. Os quatro foram feitos como diagramas de atividades UML com partições por papel, para manter a mesma notação e o mesmo estilo de todo o documento. Os DPN-01 e DPN-02 foram redesenhados, sem mudança de conteúdo, a partir do BPMN 2.0 do processo atual feito na Parte II (`docs/processos/bpmn-processo-avaliacao.drawio`), que continua sendo a fonte original. Os DPN-03 e DPN-04 partem da seção "Como o sistema muda o processo" do mesmo documento, do roteiro da especialista (FNT02) e dos requisitos RF06 a RF22.

#### DPN-01 e DPN-02 — Processos atuais (AS-IS)

A @fig:dpn-01 mostra o feedback do dia a dia hoje: o fato fica num caderno ou na memória, a conversa é marcada por fora e, no feedback construtivo, as ações são combinadas de boca e ninguém registra se a pessoa melhorou. A @fig:dpn-02 mostra a avaliação formal anual feita pelo RH em planilha, com cobrança manual de pendências e consolidação à mão. As notas marcam as dores **D01 a D08**, citadas na [Seção 1.2](#sec-objetivo) e descritas na Tabela [-@tbl:dpn-dores].

![DPN-01 — Feedback do dia a dia: processo atual, sem o sistema](figuras/dpn-01-feedback-atual.png){#fig:dpn-01 width=75%}

![DPN-02 — Avaliação formal anual: processo atual, sem o sistema](figuras/dpn-02-avaliacao-atual.png){#fig:dpn-02 width=100%}

#### DPN-03 e DPN-04 — Processos com o sistema (TO-BE)

A @fig:dpn-03 mostra o feedback do dia a dia com o sistema. O roteiro da especialista (coletar fatos, dar o feedback, combinar um plano de ação, acompanhar com check-ins e encerrar) passa a ser registrado de ponta a ponta. A conversa continua acontecendo entre as pessoas, fora do sistema; o sistema lembra a data, guarda o feedback com o fato e acompanha o plano até o encerramento. Se o plano termina como "não melhorou", o sistema sugere um novo feedback, e o ciclo recomeça.

![DPN-03 — Feedback do dia a dia com o sistema](figuras/dpn-03-feedback-com-sistema.png){#fig:dpn-03 width=85%}

A @fig:dpn-04 mostra a rodada de avaliação com o sistema. A principal mudança de papel é que a avaliação passa a ser criada pelo **gestor**, para o próprio time (RF16, RN05), e não pelo RH, como no DPN-02. Durante o prazo, os participantes respondem enquanto o gestor acompanha quem já respondeu. Depois do prazo, o sistema encerra a rodada e calcula o resultado comparando a autoavaliação com a média dos outros. O encerramento automático no dia seguinte ao prazo é uma decisão da [Seção 5.3.6](#sec-n3-pendencias). O RH deixa de operar a avaliação e passa a consultar o histórico (UC11).

![DPN-04 — Rodada de avaliação com o sistema](figuras/dpn-04-rodada-com-sistema.png){#fig:dpn-04 width=100%}

A partição "Sistema" dos DPN-03 e DPN-04 é a fronteira do sistema dentro do processo. Cada atividade dela é executada por um componente da [Seção 5.3](#sec-nivel-3): gravação e notificação pelo Feedback, pelo Plano de Ação, pela Rodada de Avaliação e pela Notificação; lembretes e encerramento da rodada pelo Agendador, que é o ator "Tempo" do DCDU-01.

#### Dores e o que as resolve

A Tabela [-@tbl:dpn-dores] liga cada dor do processo atual à atividade do processo com o sistema e ao caso de uso que a resolve. As dores e os requisitos são os da Parte II (`docs/processos/bpmn-processo-avaliacao.md`, seção 4).

| Dor | Processo atual (AS-IS)                             | Atividade com o sistema (TO-BE)                                                     | UC               | Requisitos       |
| --- | -------------------------------------------------- | ----------------------------------------------------------------------------------- | ---------------- | ---------------- |
| D01 | Fatos ficam no papel, no Excel ou na memória       | Registrar o feedback com fato obrigatório (DPN-03)                                  | UC04             | RF06, RF22       |
| D02 | Conversa marcada por fora, sem lembrete            | Agendar conversa e receber lembrete (DPN-03)                                        | UC06             | RF11             |
| D03 | Feedback genérico, sem fato concreto               | Fato obrigatório e roteiro por tipo (DPN-03)                                        | UC04             | RF06, RF07, RN01 |
| D04 | Ações combinadas de boca                           | Plano de ação criado pelo gestor e editado pelos dois (DPN-03)                      | UC07             | RF10, RF12, RF13 |
| D05 | Sem check-ins; ninguém sabe se melhorou            | Lembrete e registro de check-in; encerramento "melhorou" ou "não melhorou" (DPN-03) | UC07             | RF14, RF15       |
| D06 | Ninguém vê quem não respondeu                      | Acompanhar quem respondeu (DPN-04)                                                  | UC08             | RF18, RN06       |
| D07 | Resultado demora e não compara com a autoavaliação | Cálculo automático: autoavaliação × média dos outros (DPN-04)                       | UC08, UC09       | RF16, RF17, RF19 |
| D08 | Sem histórico nem evolução                         | "Meu desenvolvimento", "Meu time" e histórico com gráfico de evolução               | UC05, UC10, UC11 | RF20, RF21, RF22 |

: Dores do processo atual e como o sistema as resolve {#tbl:dpn-dores}

### 5.1.3 Diagramas de casos de uso (DCdu) {#sec-dcdu}

O DCDU-01 (@fig:dcdu-01) é a visão geral: o retângulo é a fronteira do sistema, os atores ficam fora dela e cada elipse é um caso de uso. Ele reproduz o diagrama de casos de uso da Parte II (`docs/casos-de-uso/casos-de-uso.drawio`, página "Visão geral"), com os mesmos atores, casos de uso e relações. A única diferença é o nome do UC03, que aqui segue a lista geral v0.3: "Manter competências", e não "Manter questionários e competências", porque os modelos de questionário ficaram fora do escopo na lista geral e na Seção 5.3.

![DCDU-01 — Casos de uso do Sistema de Feedback (visão geral)](figuras/dcdu-01-visao-geral.png){#fig:dcdu-01 width=100%}

**Atores.** A Tabela [-@tbl:dcdu-atores] liga cada ator ao stakeholder da [Seção 2.1](#sec-stakeholders).

| Ator              | Stakeholder | Tipo               | Observação                                                                                                                           |
| ----------------- | ----------- | ------------------ | ------------------------------------------------------------------------------------------------------------------------------------ |
| Colaborador       | SH01        | Principal          | Qualquer funcionário. Como par, avaliador, emissor ou receptor, é o mesmo ator                                                       |
| Gestor            | SH02        | Principal          | Herda todos os casos de uso do Colaborador (generalização)                                                                           |
| RH                | SH03        | Principal          | Mantém os cadastros e consulta o histórico da organização                                                                            |
| Tempo (agendador) | —           | Iniciador, interno | Representa o relógio do sistema, que dispara lembretes na data prevista. É o componente Agendador (CMP-B09, MEC12), e não uma pessoa |

: Atores do DCdu {#tbl:dcdu-atores}

**Casos de uso.** A Tabela [-@tbl:dcdu-ucs] liga cada caso de uso aos atores, aos requisitos da lista geral v0.3, ao processo de negócio em que aparece e aos componentes da Seção 5.3 que o realizam. A descrição completa de cada um, no formato de Larman (capítulo 6), e o protótipo de tela ficam na Seção 5.2.

| UC   | Nome                             | Atores                  | Requisitos       | DPN            | Componentes (Seção 5.3)   |
| ---- | -------------------------------- | ----------------------- | ---------------- | -------------- | ------------------------- |
| UC01 | Fazer login                      | Colaborador, Gestor, RH | RF01             | —              | CMP-F02, CMP-B06          |
| UC02 | Manter usuários e times          | RH                      | RF02, RF03       | —              | CMP-F07, CMP-B01          |
| UC03 | Manter competências              | RH, Gestor              | RF04, RF05       | —              | CMP-F07, CMP-F06, CMP-B01 |
| UC04 | Dar feedback                     | Colaborador, Gestor     | RF06 a RF10      | DPN-03, DPN-04 | CMP-F03, CMP-B02          |
| UC05 | Consultar "Meu desenvolvimento"  | Colaborador             | RF08, RF09, RF20 | DPN-03, DPN-04 | CMP-F06, CMP-B05          |
| UC06 | Agendar conversa de feedback     | Gestor                  | RF11             | DPN-03         | CMP-F03, CMP-B02          |
| UC07 | Gerenciar plano de ação          | Gestor, Colaborador     | RF12 a RF15      | DPN-03, DPN-04 | CMP-F04, CMP-B03          |
| UC08 | Conduzir rodada de avaliação     | Gestor                  | RF16, RF18, RF19 | DPN-04         | CMP-F05, CMP-B04          |
| UC09 | Responder rodada de avaliação    | Colaborador, Gestor     | RF17             | DPN-04         | CMP-F05, CMP-B04          |
| UC10 | Consultar painel "Meu time"      | Gestor                  | RF21             | —              | CMP-F06, CMP-B05          |
| UC11 | Consultar histórico de feedbacks | Gestor, RH              | RF22             | DPN-04         | CMP-F06, CMP-B05          |

: Casos de uso, requisitos, processos e componentes {#tbl:dcdu-ucs}

**Relações.** "Notificar participantes" é incluído («include») por UC04, UC06, UC07 e UC08, porque todos avisam alguém na plataforma (RF09, RF11, RF14); o ator Tempo o dispara nos lembretes. UC07 estende («extend») UC04 na condição "construtivo", que é o botão "Criar plano de ação" do RF10.

**Detalhe do UC07.** O DCDU-02 (@fig:dcdu-02) abre o UC07 nos seus passos, como a página "UC07 Plano de ação" do diagrama da Parte II. O gestor cria e encerra o plano; o colaborador também edita as ações e registra check-ins, para que o plano seja feito pelos dois (RF13, PRE03). O plano pode nascer de um feedback construtivo ou do resultado de uma rodada (RF12), e o encerramento como "não melhorou" é estendido por um novo feedback (RF15).

![DCDU-02 — Detalhe do UC07 Gerenciar plano de ação](figuras/dcdu-02-plano-de-acao.png){#fig:dcdu-02 width=90%}

**Fora da fronteira.** Ficam fora do sistema, e por isso sem caso de uso: decisão de promoção, salário ou punição; canal de denúncia; envio de e-mail; integração com sistemas de RH; aplicativo móvel nativo; e as funções deixadas de fora na lista geral v0.3 (solicitar feedback, avaliar a conversa, modelos de questionário, relatórios e exportação).
