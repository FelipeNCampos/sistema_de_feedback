# 1. Introdução {#sec-introducao}

<!-- Autor: Kezer dos Santos. Revisor: todos os integrantes. -->

## 1.1 Visão geral do documento {#sec-visao-geral}

Este documento descreve a arquitetura e o desenho detalhado do **Sistema de Feedback**, uma aplicação web para registrar, dar e acompanhar feedbacks e o desenvolvimento de competências. O sistema foi especificado nas Partes I e II da Atividade Prática Supervisionada (APS) da disciplina Domínios de Software. Aqui, os artefatos daquelas etapas (lista geral de requisitos, especificação suplementar segundo a ISO/IEC 25010, matriz de rastreabilidade, casos de uso, modelo de processo em BPMN, protótipos de tela, modelo entidade-relacionamento e dicionário de dados) viram uma descrição arquitetural verificável e rastreável.

A descrição usa os conceitos da ISO/IEC/IEEE 42010 (ISO/IEC/IEEE, 2022): as partes interessadas (*stakeholders*) têm preocupações (*concerns*), e cada modelo da arquitetura responde a uma ou mais delas. Os modelos seguem o modelo C4 adaptado pela disciplina, em quatro níveis: contexto; containers e cenários; componentes e comportamentos; e código.

O documento tem três públicos:

- a **docente avaliadora**, que verifica a conformidade com o enunciado e a rastreabilidade;
- a **equipe de desenvolvimento e manutenção**, que implementa o sistema a partir dos níveis 3 e 4;
- os **representantes do negócio** (RH e gestores), que validam as Seções 1, 2, 5.1 e 5.2, escritas no vocabulário do domínio.

**Linha de base.** Os identificadores são os da lista geral de requisitos v0.3 (RF01 a RF22, RN01 a RN06), da especificação suplementar ISO/IEC 25010 v0.1 (RNF01 a RNF33) e da matriz de rastreabilidade v0.1 (FNT, NEC, CV e LAC). Nenhum deles foi renumerado. Este documento cria apenas os stakeholders (SH), as preocupações (PRE), os mecanismos arquiteturais (MEC) e os requisitos RNF34 e RNF35. RF23 a RF26, propostos na especificação do UC03, aparecem marcados como *propostos* até a equipe decidir se entram no escopo. Os prefixos dos identificadores estão na Tabela [-@tbl:prefixos] e as siglas, na Tabela [-@tbl:siglas].

| Prefixo | Significado | Onde é definido |
|---------|----------------------------------------------|-----------------------------------------------|
| SH | Stakeholder (parte interessada) | [Seção 2.1](#sec-stakeholders) |
| PRE | Preocupação de um stakeholder | [Seção 2.2](#sec-preocupacoes) |
| NEC | Necessidade do negócio | Matriz de rastreabilidade (Parte II) |
| FNT | Fonte de requisito | Matriz de rastreabilidade (Parte II) |
| RF | Requisito funcional | Lista geral de requisitos (Parte II) |
| RN | Regra de negócio | Lista geral de requisitos (Parte II) |
| RNF | Requisito não funcional | [Seção 3.1](#sec-rnf) |
| UC | Caso de uso | Seções 5.1 (DCdu) e 5.2 (descrição) |
| CV | Critério de verificação | Matriz de rastreabilidade (Parte II) |
| LAC | Lacuna de requisito | Matriz de rastreabilidade (Parte II) |
| MEC | Mecanismo arquitetural | [Seção 3.2](#sec-racional) |
| E1-\* | Item da síntese da entrevista 1 | Síntese da entrevista (Parte I) |

: Prefixos dos identificadores usados no documento {#tbl:prefixos}

| Sigla | Significado |
|---------|--------------------------------------------------------------------------|
| DImp | Diagrama UML de Implantação |
| DPN | Diagrama de Processo de Negócio (atividades UML ou BPMN) |
| BPMN | *Business Process Model and Notation* |
| DCdu | Diagrama UML de Casos de Uso |
| DPac | Diagrama UML de Pacotes |
| PIhc | Protótipo de Interação Humano-Computador |
| DCmp | Diagrama UML de Componentes |
| ECBD | Esquema Conceitual de Banco de Dados |
| DCD | Diagrama UML de Classes de Dados |
| MER | Modelo Entidade-Relacionamento |
| DDC | Dicionário de Dados Conceituais |
| DSeq | Diagrama UML de Sequência |
| EOBD | Esquema Operacional de Banco de Dados |
| DCla | Diagrama UML de Classes |
| API | Interface de programação de aplicação (*Application Programming Interface*) |
| CSRF | Falsificação de requisição entre sites (*Cross-Site Request Forgery*) |
| HTTP(S) | Protocolo de transferência de hipertexto (seguro) |
| LGPD | Lei Geral de Proteção de Dados Pessoais (BRASIL, 2018) |
| RBAC | Controle de acesso baseado em papéis (*Role-Based Access Control*) |
| RPO / RTO | Perda máxima de dados admitida / tempo máximo de restauração |
| SGBD | Sistema Gerenciador de Banco de Dados |
| TLS | Protocolo de segurança da camada de transporte (*Transport Layer Security*) |

: Siglas usadas no documento {#tbl:siglas}

Os termos do domínio têm o sentido da Tabela [-@tbl:glossario]. O termo **rodada de avaliação** substitui "coleta" (IEEE 830 e MER da Parte I) e "ciclo de feedback" (divisão de tarefas), o que fecha a lacuna LAC06.

| Termo | Definição |
|----------------------|--------------------------------------------------------------------|
| Feedback | Comunicação registrada de um emissor a um receptor sobre um comportamento ou resultado, sempre apoiada em um fato (RN01). Não pode ser editado nem excluído depois do envio (RN02). |
| Fato | Descrição objetiva do comportamento ou resultado observado que sustenta o feedback. Preenchimento obrigatório. |
| Positivo / construtivo | Tipo do feedback. O positivo reconhece ação, resultado e impacto; o construtivo parte de um ponto positivo, apresenta o fato e o impacto e termina em plano de ação. O sistema não usa a categoria "negativo". |
| Feedback informal | Feedback avulso, dado a qualquer momento, fora de uma rodada de avaliação (UC04). |
| Rodada de avaliação | Avaliação formal com prazo, criada pelo gestor, em que os participantes do time avaliam uns aos outros e a si mesmos com nota de 1 a 5 por competência (UC08, UC09). |
| Autoavaliação | Avaliação que o participante faz de si mesmo na rodada, comparada depois com a média dos outros (RF19). |
| Plano de ação | Acordo entre gestor e colaborador com objetivo, ações, datas de check-in e data final (UC07). |
| Check-in | Registro intermediário do andamento de um plano de ação (RF14). |
| Competência | Capacidade avaliada. Pode ser **fixa do cargo** ou **específica** de um colaborador (RF04, RF05). |
| Perfil | Conjunto de permissões de acesso: Colaborador, Gestor ou RH. O Gestor herda as permissões do Colaborador. |

: Glossário do domínio {#tbl:glossario}

## 1.2 Objetivo do sistema {#sec-objetivo}

Hoje o feedback se perde. O registro fica em papel, em planilha ou na memória do gestor, e ninguém consegue dizer depois se a pessoa melhorou, quais pessoas do time ficaram sem feedback no período ou como a percepção sobre alguém evoluiu ao longo do tempo. O modelo do processo atual (Seção 5.1, DPN) registra essas dores como D01 a D08.

O objetivo do Sistema de Feedback é **dar memória e acompanhamento ao feedback baseado em fatos**, apoiando de ponta a ponta o roteiro descrito pela especialista do domínio (FNT02):

> coletar fatos → dar o feedback → combinar um plano de ação → acompanhar com check-ins → encerrar.

Para isso, o sistema oferece:

- **feedback em uma única tela**, positivo ou construtivo, com o fato obrigatório e um roteiro de escrita conforme o tipo (UC04);
- **plano de ação** feito pelos dois lados, com check-ins, lembretes e encerramento como "melhorou" ou "não melhorou" (UC06, UC07);
- **rodada de avaliação** entre os membros do time, com autoavaliação, anonimato opcional entre pares e controle de quem respondeu (UC08, UC09);
- **acompanhamento**: "Meu desenvolvimento" para o colaborador, "Meu time" para o gestor e histórico com gráfico de evolução para gestor e RH (UC05, UC10, UC11);
- **cadastros** de usuários, times e competências mantidos pelo RH (UC01 a UC03).

Princípios que orientam a arquitetura: **pouca burocracia** (dar um feedback não pode custar mais que uma tela), **registro oficial** (nada é apagado) e **foco no desenvolvimento** da pessoa. Ficam fora do escopo: decisão de promoção, salário ou punição; canal de denúncia; aplicativo móvel nativo; integração com sistemas de RH. Cada organização tem a própria instalação e a própria base de dados (E1-RF29), acessada pelo navegador no computador ou no celular.

## 1.3 Estrutura do documento {#sec-estrutura}

A Tabela [-@tbl:estrutura] mostra as seções e a pergunta que cada uma responde.

| Seção | Conteúdo | Pergunta respondida |
|------------------|--------------------------------------------------|----------------------------------------------|
| 1. Introdução | Visão geral, objetivo do sistema, convenções e glossário | O que é o sistema e como ler o documento? |
| 2. Stakeholders e preocupações | Partes interessadas, preocupações e matriz de rastreabilidade com os requisitos | Para quem o sistema existe e o que cada um espera dele? |
| 3. Requisitos não funcionais | Requisitos de qualidade pela ISO/IEC 25010 e racional dos mecanismos arquiteturais | Com que qualidade o sistema deve funcionar e com quais decisões isso é garantido? |
| 4. Ambiente operacional web | Navegador, servidor web e de aplicação, HTTP, ciclo da requisição, sessão e formas de invocação | Como uma requisição é processada do clique até a resposta? |
| 5.1 Nível 1: contexto | DImp, DPN (BPMN) e DCdu | Onde o sistema termina e quem interage com ele? |
| 5.2 Nível 2: containers e cenários | DPac, descrição dos casos de uso (Larman, cap. 6) e PIhc | Em quais unidades o sistema se divide e como cada caso de uso acontece? |
| 5.3 Nível 3: componentes | DCmp, ECBD (MER e DDC) e DSeq entre componentes | Quais componentes existem e como conversam? |
| 5.4 Nível 4: código | EOBD, DCla, DSeq de operações e contratos de operação (Larman, cap. 11) | Como cada componente é implementado? |
| Referências e apêndices | Bibliografia citada, prompts de IA e registros da equipe | De onde vieram as ideias de terceiros? |

: Estrutura do documento {#tbl:estrutura}

**Como navegar.** A rastreabilidade segue uma cadeia de identificadores: stakeholder (SH, [Seção 2.1](#sec-stakeholders)) → preocupação (PRE, [Seção 2.2](#sec-preocupacoes)) → requisito e caso de uso (RF, RN, RNF, UC, [Seção 2.3](#sec-matriz)) → mecanismo arquitetural (MEC, [Seção 3.2](#sec-racional)) → elemento dos modelos da Seção 5. Toda tabela das Seções 2 e 3 traz a coluna com o identificador do elo seguinte. Assim, o leitor parte de qualquer ponto e chega à decisão ou ao modelo sem percorrer o documento inteiro. A tabela de autoria, no início, indica autor e revisor de cada item de informação.

# 2. Identificação dos stakeholders e suas preocupações {#sec-stakeholders-preocupacoes}

<!-- Autor: Kezer dos Santos. Revisor: todos os integrantes. -->

## 2.1 Usuários, operadores, adquirentes, proprietários, fornecedores, desenvolvedores e demais partes interessadas {#sec-stakeholders}

Os stakeholders foram identificados pelas categorias da ISO/IEC/IEEE 42010 (ISO/IEC/IEEE, 2022), que também são as do enunciado, a partir da entrevista com a especialista do domínio (FNT02 e FNT03), do enunciado da disciplina (FNT01) e das decisões da equipe (FNT04). A Tabela [-@tbl:stakeholders] lista cada um deles.

| ID | Stakeholder | Categoria | Descrição | Interação |
|------|----------------------|------------------------|-----------------------------------------------------------|-------------|
| SH01 | Colaborador | Usuário; titular de dados | Qualquer funcionário. Dá e recebe feedback, responde rodadas (inclusive a autoavaliação), edita as ações do próprio plano e acompanha o próprio desenvolvimento. Nas rodadas, também atua como par avaliador. | Direta |
| SH02 | Gestor | Usuário | Líder de um time. Tem tudo o que o Colaborador tem e, além disso, agenda conversas, cria planos de ação, conduz rodadas e acompanha o painel "Meu time". | Direta |
| SH03 | RH | Usuário; operador funcional | Área de pessoas. Cadastra usuários, times e competências e consulta o histórico da organização. Também assume o papel de administrador de cadastro (E1, seção 3). | Direta |
| SH04 | Operador de infraestrutura | Operador | Equipe de TI da organização ou do provedor contratado. Instala, atualiza, monitora, faz cópias de segurança e restaura o sistema. | Direta, técnica |
| SH05 | Organização contratante | Adquirente; proprietário | Empresa que adquire e implanta o sistema em base própria (E1-RF29). É a controladora dos dados pessoais perante a LGPD. | Indireta |
| SH06 | Especialista do domínio | Cliente da elicitação | Profissional que descreveu o processo de feedback na entrevista 1 (FNT02). Valida se o software respeita o rito do feedback. | Indireta |
| SH07 | Docente da disciplina | Adquirente acadêmico; avaliador | Define o enunciado e avalia a conformidade, a rastreabilidade e a corretude dos modelos. | Indireta |
| SH08 | Equipe de desenvolvimento | Desenvolvedor; mantenedor | Equipe que projeta, implementa, testa e mantém o sistema. | Direta, técnica |
| SH09 | Fornecedores de software e infraestrutura | Fornecedor | Fabricantes de navegadores, do servidor web, do servidor de aplicação e do SGBD; provedor de hospedagem; autoridade certificadora do certificado TLS. | Indireta |
| SH10 | Encarregado de dados e autoridade reguladora | Regulador; demais partes | Encarregado pelo tratamento de dados pessoais da organização e a Autoridade Nacional de Proteção de Dados, que fiscaliza o cumprimento da LGPD (BRASIL, 2018). | Indireta |

: Stakeholders do Sistema de Feedback {#tbl:stakeholders}

"Par", "avaliador", "emissor" e "receptor" são papéis que SH01 e SH02 assumem conforme a situação, não stakeholders distintos. Na APS, a especialista do domínio (SH06) é também a docente (SH07). Os papéis aparecem separados porque as preocupações são diferentes: a de SH06 é o processo de feedback; a de SH07 é a qualidade do projeto.

Os usuários diretos (SH01 a SH03) estão no Diagrama de Casos de Uso (Seção 5.1). Os nós operados por SH04 e fornecidos por SH09 estão no Diagrama de Implantação (Seção 5.1). As preocupações de SH05 e SH10 aparecem nos requisitos de segurança e privacidade ([Seção 3.1.6](#sec-rnf-seguranca)).

## 2.2 Preocupações de cada stakeholder em relação ao sistema {#sec-preocupacoes}

A Tabela [-@tbl:preocupacoes] registra o que cada stakeholder espera do sistema, com a fonte de onde a preocupação foi tirada. Quando a preocupação é de mais de um stakeholder, o primeiro listado é o principal interessado.

| ID | Stakeholder | Preocupação | Origem |
|-------|-------------|--------------------------------------------------------------------|--------------------|
| PRE01 | SH01 | Ser avaliado por fatos observáveis, e não por opinião sobre a personalidade. | FNT02; E1-RF02, E1-RN01 |
| PRE02 | SH01 | Saber quem pode ver o que recebeu e o que respondeu, e ter o anonimato entre pares respeitado quando ele estiver ligado. | FNT01, FNT02; E1-RF18, E1-RF19 |
| PRE03 | SH01 | Construir o plano de ação junto com o gestor, em vez de recebê-lo pronto. | FNT02; E1-RN04 |
| PRE04 | SH01 | Ver em um único lugar os feedbacks, os planos e os resultados recebidos, e como evoluiu ao longo do tempo. | FNT02; E1-RF15 |
| PRE05 | SH01, SH02 | Usar o sistema no computador e no celular, rápido e sem burocracia. | FNT01, FNT04 |
| PRE06 | SH01, SH02 | Não gravar por engano um registro que depois não poderá ser editado nem apagado. | FNT02; E1-RF28 |
| PRE07 | SH02 | Registrar o feedback no momento do fato, sem perdê-lo, e ter o receptor avisado. | FNT02; E1-RF01, E1-RNF03 |
| PRE08 | SH02 | Saber se o colaborador melhorou depois do feedback. | FNT02; E1-RF07 |
| PRE09 | SH02 | Ver quem do time ficou sem feedback nos últimos 6 meses, os planos atrasados e as rodadas em andamento. | FNT02; E1-RF16 |
| PRE10 | SH02 | Conduzir a rodada no time, ver quem não respondeu e comparar a autoavaliação com a média dos outros. | FNT01, FNT02; E1-RF20 a E1-RF23 |
| PRE11 | SH02, SH01 | Ser lembrado das conversas, dos check-ins e dos prazos sem depender da memória. | FNT02; E1-RF08 |
| PRE12 | SH03 | Manter pessoas, times e competências pela própria interface, sem depender da equipe técnica. | FNT02; E1-RF11, E1-RF12, E1-RF27 |
| PRE13 | SH03, SH05 | Ter um histórico oficial, completo e com autoria, que não seja alterado nem apagado. | FNT02; E1-RF28, E1-RN09 |
| PRE14 | SH03, SH02 | Comparar a evolução entre rodadas sem misturar réguas diferentes. | FNT02; E1-RF14, E1-RF15 |
| PRE15 | SH04 | Manter o sistema disponível no expediente e recuperar os dados depois de uma falha. | FNT04 |
| PRE16 | SH04, SH08 | Instalar e atualizar o sistema de forma simples e reproduzível, uma instalação por organização. | FNT02; E1-RF29 |
| PRE17 | SH04, SH08 | Diagnosticar erros sem ter acesso ao conteúdo dos feedbacks. | FNT01, FNT04 |
| PRE18 | SH05, SH10, SH01 | Cumprir a LGPD: finalidade informada, coleta mínima, direito do titular de consultar e corrigir os próprios dados e prazo de retenção definido. | FNT01, FNT02; E1-RNF01, E1-RNF02 |
| PRE19 | SH05 | Impedir o acesso de pessoas não autorizadas e o uso indevido de contas. | FNT01 |
| PRE20 | SH05 | Atender o porte da organização (até 1.000 usuários) sem prejudicar o uso diário. | FNT04 |
| PRE21 | SH06 | Fazer o software apoiar o rito do feedback (estrutura do positivo e do construtivo, plano feito pelos dois) e impedir que vire canal de denúncia ou de punição. | FNT02; E1-RF05, E1-RN10, E1-RN12 |
| PRE22 | SH07 | Ter rastreabilidade entre requisitos, casos de uso, arquitetura e código, com aderência ao C4 adaptado e à ISO/IEC 25010. | FNT01 |
| PRE23 | SH08 | Manter as regras de negócio isoladas e testáveis, para mudá-las sem quebrar o resto. | FNT04 |
| PRE24 | SH09, SH05 | Usar padrões abertos e navegadores de mercado, sem componente proprietário obrigatório. | FNT01, FNT04 |

: Preocupações dos stakeholders {#tbl:preocupacoes}

## 2.3 Matriz de rastreabilidade entre stakeholders, preocupações e requisitos {#sec-matriz}

A Tabela [-@tbl:matriz-pre] liga cada preocupação à necessidade de negócio que a originou, aos requisitos funcionais e regras que a atendem, aos requisitos não funcionais que a qualificam, aos casos de uso em que aparece e aos mecanismos arquiteturais que a garantem. Ela complementa a matriz de rastreabilidade da Parte II, que liga requisito → caso de uso → critério de verificação. Esta matriz acrescenta a ponta de cima (stakeholder e preocupação) e a de baixo (mecanismo).

| PRE | SH | NEC | RF / RN | RNF | UC | MEC |
|-------|------------|-------------|------------------------------|----------------------------------|------------|--------------------|
| PRE01 | SH01 | NEC02 | RF06, RF17, RN01 | RNF32 | UC04, UC09 | MEC02, MEC17 |
| PRE02 | SH01 | NEC10 | RF16, RN03, RN04 | RNF21, RNF24 | UC08, UC09 | MEC07, MEC17 |
| PRE03 | SH01 | NEC04 | RF12, RF13 | — | UC07 | MEC07 |
| PRE04 | SH01 | NEC09 | RF20, RF22 | RNF10 | UC05, UC11 | MEC03, MEC13 |
| PRE05 | SH01, SH02 | NEC01 | RF06 | RNF01, RNF05, RNF06, RNF09, RNF15 | UC04 | MEC03, MEC17 |
| PRE06 | SH01, SH02 | NEC07 | RF08, RN02 | RNF16, RNF17 | UC04 | MEC02, MEC17 |
| PRE07 | SH02 | NEC01 | RF06, RF09 | RNF09, RNF19 | UC04, UC05 | MEC02, MEC03, MEC10, MEC12 |
| PRE08 | SH02 | NEC04 | RF10, RF12, RF14, RF15 | — | UC04, UC07 | MEC02 |
| PRE09 | SH02 | NEC08 | RF03, RF21 | RNF08, RNF10 | UC10 | MEC02, MEC11, MEC13 |
| PRE10 | SH02 | NEC06 | RF16, RF17, RF18, RF19, RN05, RN06 | RNF08, RNF12, RNF19 | UC08, UC09 | MEC02, MEC10, MEC11 |
| PRE11 | SH02, SH01 | NEC04 | RF11, RF14 | RNF35 | UC06, UC07 | MEC12 |
| PRE12 | SH03 | NEC05 | RF02, RF03, RF04, RF05, RF23\*, RF24\* | RNF14, RNF29 | UC02, UC03 | MEC01, MEC07, MEC11 |
| PRE13 | SH03, SH05 | NEC07 | RF02, RF08, RN02 | RNF04, RNF22 | UC04, UC11 | MEC08, MEC09 |
| PRE14 | SH03, SH02 | NEC09 | RF22, RF25\*, RF26\* | RNF08, RNF31 | UC08, UC11 | MEC02, MEC11, MEC13 |
| PRE15 | SH04 | — | — | RNF18, RNF19, RNF20 | — | MEC01, MEC10, MEC14, MEC15 |
| PRE16 | SH04, SH08 | — | — | RNF30 | — | MEC01, MEC15 |
| PRE17 | SH04, SH08 | NEC10 | — | RNF28 | — | MEC16 |
| PRE18 | SH05, SH10, SH01 | NEC10 | RF02, RF20, RN04 | RNF02, RNF25 | UC02, UC05 | MEC07, MEC09, MEC16, MEC17, MEC18 |
| PRE19 | SH05 | NEC10 | RF01 | RNF03, RNF21, RNF23, RNF34 | UC01 | MEC04, MEC05, MEC06, MEC07 |
| PRE20 | SH05 | — | — | RNF10, RNF11, RNF12, RNF31 | — | MEC01, MEC10, MEC13 |
| PRE21 | SH06 | NEC03 | RF07, RN01, RN06 | RNF32, RNF33 | UC04, UC09 | MEC02, MEC17 |
| PRE22 | SH07 | — | Todos | RNF07 | Todos | Seções 2.3, 3.1 e 5 |
| PRE23 | SH08 | — | RN01 a RN06 | RNF26, RNF27 | — | MEC02 |
| PRE24 | SH09, SH05 | — | — | RNF13, RNF14 | — | MEC01, MEC03, MEC04 |

: Matriz de rastreabilidade entre stakeholders, preocupações, requisitos e mecanismos. \* Requisito proposto na especificação do UC03, pendente de inclusão na lista geral {#tbl:matriz-pre}

**Cobertura.** A matriz foi conferida nos dois sentidos:

- cada stakeholder da Tabela [-@tbl:stakeholders] tem pelo menos uma preocupação;
- cada preocupação tem pelo menos um requisito (RF, RN ou RNF) e um mecanismo ou modelo que a atende;
- cada requisito da linha de base (RF01 a RF22, RN01 a RN06 e RNF01 a RNF35) e cada caso de uso (UC01 a UC11) aparece em pelo menos uma preocupação. Nenhum requisito ficou sem stakeholder interessado.

**Leitura.** Duas observações orientam o projeto:

1. As preocupações PRE15, PRE16, PRE17, PRE20 e PRE24 não têm requisito funcional nem caso de uso. São preocupações de operação e de qualidade, atendidas apenas por requisitos não funcionais e mecanismos, e por isso não aparecem nos casos de uso da Seção 5.2. Elas aparecem no Diagrama de Implantação e nos modelos de componentes.
2. As preocupações com mais mecanismos são PRE18 (LGPD) e PRE19 (acesso indevido). Elas concentram o risco do sistema, que guarda opiniões sobre pessoas identificadas. É por isso que a segurança tem o maior conjunto de requisitos na [Seção 3.1.6](#sec-rnf-seguranca).

**Lacunas herdadas.** PRE18 continua parcial em dois pontos, que estão na matriz da Parte II: LAC01 (prazo de retenção) e LAC03 (direitos do titular sem caso de uso próprio). As decisões adotadas para os dois estão no RNF25, no MEC18 e no MEC07, e a validação com a equipe está na [Seção 3.2](#sec-pendencias).

# 3. Requisitos não funcionais e como são atendidos {#sec-rnf-atendimento}

<!-- Autor: Kezer dos Santos. Revisor: todos os integrantes. -->

## 3.1 Descrição dos requisitos não funcionais (ISO/IEC 25010) {#sec-rnf}

Os requisitos não funcionais estão organizados pelas características de qualidade de produto da ISO/IEC 25010. As subseções seguem a ordem e os nomes do enunciado, que correspondem à edição de 2011 (ISO/IEC, 2011) acrescida da característica segurança (*safety*), introduzida na edição de 2023 (ISO/IEC, 2023). As subcaracterísticas seguem a edição de 2023; quando o nome mudou, a subseção traz a correspondência.

Os requisitos RNF01 a RNF33 vêm da especificação suplementar da Parte II, com o mesmo identificador. RNF24 e RNF25 foram completados com as decisões tomadas aqui. RNF34 e RNF35 são novos e saíram da necessidade de projetar a sessão (Seção 4) e os lembretes (RF11, RF14). Todo requisito tem medida e critério de aceitação. As metas numéricas são metas de projeto, ainda a validar, e não desempenho medido. A última coluna aponta o mecanismo que atende o requisito, descrito na [Seção 3.2](#sec-racional). As Tabelas [-@tbl:rnf-adequacao] a [-@tbl:rnf-safety] trazem os requisitos de cada característica.

### 3.1.1 Adequação funcional {#sec-rnf-adequacao}

Grau em que o produto oferece funções que atendem às necessidades declaradas e implícitas quando usado nas condições especificadas (ISO/IEC, 2023).

| ID | Subcaracterística | Requisito | Medida e critério | MEC |
|-------|---------------|------------------------------------------------|----------------------------------------|--------|
| RNF07 | Completude funcional | Todo requisito funcional tem caso de uso e critério de verificação antes de ser considerado pronto. | 100% dos RF com UC e CV na matriz de rastreabilidade. | Seção 2.3 |
| RNF08 | Correção funcional | Médias por competência, comparação entre autoavaliação e média dos outros e contagem de dias desde o último feedback batem com o cálculo manual sobre a mesma massa de dados. | Divergência zero em 10 casos de teste; arredondamento só na exibição, com duas casas. | MEC02, MEC11 |
| RNF09 | Adequação funcional | Dar um feedback completo cabe em uma única tela, sem navegação intermediária. | Uma tela, conforme RF06. | MEC03 |

: Requisitos de adequação funcional {#tbl:rnf-adequacao}

### 3.1.2 Eficiência de desempenho {#sec-rnf-desempenho}

Desempenho em relação à quantidade de recursos usados nas condições especificadas (ISO/IEC, 2023).

| ID | Subcaracterística | Requisito | Medida e critério | MEC |
|-------|---------------|------------------------------------------------|----------------------------------------|--------|
| RNF10 | Comportamento temporal | Consultas de cadastro, painel e histórico respondem rápido, com paginação. | 95% das requisições em até 2 s, com 50 usuários simultâneos e base de 100.000 respostas, em homologação documentada. | MEC13 |
| RNF11 | Capacidade | O sistema suporta o porte máximo previsto para uma organização. | 1.000 usuários, 50 times e 200 participantes por rodada. | MEC01, MEC13 |
| RNF12 | Utilização de recursos | Abrir uma rodada e gerar as avaliações não bloqueia o restante da aplicação. | Operação concluída em até 10 s para 200 participantes, sem indisponibilidade das demais telas. | MEC10 |
| RNF35 | Comportamento temporal | Os lembretes de conversa agendada, check-in e prazo de rodada aparecem na plataforma no momento previsto. | Notificação disponível até 15 min depois do horário previsto; lembrete de conversa 24 h antes; lembrete de check-in e de prazo no próprio dia. | MEC12 |

: Requisitos de eficiência de desempenho {#tbl:rnf-desempenho}

### 3.1.3 Compatibilidade {#sec-rnf-compatibilidade}

Grau em que o produto troca informações com outros produtos e executa suas funções compartilhando o mesmo ambiente (ISO/IEC, 2023).

| ID | Subcaracterística | Requisito | Medida e critério | MEC |
|-------|---------------|------------------------------------------------|----------------------------------------|--------|
| RNF13 | Coexistência | A aplicação funciona nos navegadores de uso corrente. | Chrome, Firefox, Edge e Safari, nas duas versões mais recentes de cada, sem erro de layout nem de função. | MEC03 |
| RNF14 | Interoperabilidade | Não há integração obrigatória com sistema de RH; o cadastro inicial é feito manualmente. | Cadastro manual concluído sem arquivo nem sistema externo. | MEC01 |

: Requisitos de compatibilidade {#tbl:rnf-compatibilidade}

### 3.1.4 Usabilidade (capacidade de interação) {#sec-rnf-usabilidade}

Grau em que o produto pode ser usado por usuários especificados para atingir objetivos com eficácia, eficiência e satisfação. Na edição de 2023, a característica passou a se chamar capacidade de interação, e a acessibilidade virou inclusividade e assistência ao usuário (ISO/IEC, 2023).

| ID | Subcaracterística | Requisito | Medida e critério | MEC |
|-------|---------------|------------------------------------------------|----------------------------------------|--------|
| RNF01 | Operabilidade | Aplicação web responsiva, usável no computador e no celular pelo navegador. | Sem rolagem horizontal entre 360 e 1.440 px de largura. | MEC03 |
| RNF05 | Operabilidade | Linguagem simples, em português do Brasil, e feedback em uma tela só. | Verificado por RNF09 e por inspeção dos textos da interface. | MEC03, MEC17 |
| RNF06 | Inclusividade (acessibilidade) | Campos com rótulo associado, contraste adequado e navegação por teclado. | Contraste mínimo de 4,5:1 (W3C, 2023); todos os formulários percorríveis só com teclado; nenhum erro de rótulo em verificador automático. | MEC17 |
| RNF15 | Reconhecibilidade e apreensibilidade | Um colaborador sem treinamento dá o primeiro feedback apenas pela interface. | Em teste com 10 pessoas, pelo menos 8 concluem em até 3 min sem ajuda. | MEC17 |
| RNF16 | Proteção contra erro do usuário | Como o feedback é imutável (RN02), a interface pede confirmação explícita antes do envio, mostrando o que será gravado. | Confirmação presente; cancelar preserva o texto digitado. | MEC17 |
| RNF17 | Autodescritividade | Erros de validação indicam o campo e a condição inválida, preservando os dados já preenchidos. | Nenhum campo perdido depois de um erro, em teste de formulário. | MEC02, MEC17 |

: Requisitos de usabilidade {#tbl:rnf-usabilidade}

### 3.1.5 Confiabilidade {#sec-rnf-confiabilidade}

Grau em que o produto executa as funções especificadas, nas condições e no período especificados, sem falhas (ISO/IEC, 2023). A subcaracterística maturidade, de 2011, passou a se chamar ausência de falhas.

| ID | Subcaracterística | Requisito | Medida e critério | MEC |
|-------|---------------|------------------------------------------------|----------------------------------------|--------|
| RNF18 | Disponibilidade | O serviço fica disponível no horário de trabalho da organização. | 99% no mês, medido entre 8h e 18h em dias úteis. | MEC01, MEC14, MEC15 |
| RNF19 | Ausência de falhas e tolerância a falhas | Abrir rodada, gerar avaliações, enviar resposta e enviar feedback são operações atômicas. | Uma falha no meio não deixa rodada parcialmente aberta nem envio pela metade; duas requisições simultâneas não geram duplicata. | MEC10 |
| RNF20 | Recuperabilidade | Existem cópia de segurança e restauração verificadas. | Backup diário; RPO de 24 h; RTO de 4 h, comprovado por simulação registrada. | MEC14 |

: Requisitos de confiabilidade {#tbl:rnf-confiabilidade}

### 3.1.6 Segurança (*security*) {#sec-rnf-seguranca}

Grau em que o produto protege informações e dados, para que pessoas e sistemas tenham acesso apenas na medida de suas autorizações, e se defende de ataques (ISO/IEC, 2023). A edição de 2023 acrescentou a subcaracterística resistência. Esta é a característica com mais requisitos, porque o sistema guarda opiniões sobre pessoas identificadas (PRE18, PRE19).

| ID | Subcaracterística | Requisito | Medida e critério | MEC |
|-------|---------------|------------------------------------------------|----------------------------------------|--------|
| RNF03 | Autenticidade; confidencialidade | Acesso só com autenticação, senha armazenada com função de derivação de chave e comunicação por HTTPS. | Argon2id com parâmetros registrados; nenhuma senha em texto puro em banco ou log; todo tráfego de produção em HTTPS. | MEC04, MEC05, MEC06 |
| RNF34 | Autenticidade | A sessão expira por inatividade e por tempo total; sair do sistema e desativar o usuário encerram a sessão na hora. | Expiração após 30 min sem atividade e 8 h depois do login; requisição com sessão expirada ou encerrada recebe HTTP 401; teste com relógio simulado. | MEC06 |
| RNF21 | Confidencialidade | Autenticação e autorização validadas **no servidor** em toda operação, segundo a visibilidade de RN04. | Acesso direto ao identificador de registro de outro usuário é rejeitado (HTTP 403), inclusive por chamada à API (CV01, CV17). | MEC07 |
| RNF22 | Integridade | Feedback, comentário e resposta enviados não podem ser alterados nem apagados. | Tentativa de alteração rejeitada pela aplicação e pelo banco; ajuste só por comentário (RN02). | MEC08 |
| RNF04 | Não repúdio; responsabilização | Autor e instante de cada feedback, comentário, plano, check-in e alteração de cadastro ficam registrados. | Todo registro consultável com autor e data; usuário comum não altera nem apaga evento de auditoria. | MEC08, MEC09 |
| RNF23 | Resistência | As tentativas de autenticação são limitadas. | Bloqueio temporário de 15 min após 5 tentativas erradas seguidas na mesma conta. | MEC05 |
| RNF02 | Confidencialidade (privacidade, LGPD) | Coletar só o necessário, informar a finalidade, permitir que o titular consulte e peça correção dos próprios dados e restringir o acesso conforme RN04. | Aviso de finalidade no primeiro acesso; dados cadastrais visíveis ao titular e correção pedida ao RH pelo UC02; conteúdo de feedback ausente dos logs técnicos. | MEC07, MEC16, MEC17, MEC18 |
| RNF24 | Confidencialidade | Com o anonimato ligado na rodada, a autoria das respostas entre pares fica guardada só para o controle de quem respondeu (RF18) e nunca é devolvida, para nenhum perfil, pelas consultas de resultado. Antes de responder, a tela informa quem verá o quê. | Autor ausente da interface e da resposta da API para gestor, RH e receptor; resultado entre pares só exibido de forma agregada, com pelo menos 2 respondentes pares; aviso presente na tela. | MEC07, MEC17 |
| RNF25 | Confidencialidade (privacidade, LGPD) | O histórico de feedbacks é mantido enquanto a pessoa estiver na organização e por 5 anos depois da desativação. Depois disso, os dados que a identificam são anonimizados, sem apagar o registro. | Rotina de retenção executada e registrada em auditoria; após o prazo, nenhum dado pessoal do titular é recuperável por consulta. | MEC09, MEC18 |

: Requisitos de segurança {#tbl:rnf-seguranca}

### 3.1.7 Manutenibilidade {#sec-rnf-manutenibilidade}

Grau de eficácia e eficiência com que o produto pode ser modificado pelos mantenedores (ISO/IEC, 2023).

| ID | Subcaracterística | Requisito | Medida e critério | MEC |
|-------|---------------|------------------------------------------------|----------------------------------------|--------|
| RNF26 | Modularidade | As regras de negócio (RN01 a RN06) ficam em camada própria, independente da interface. | Nenhuma regra implementada só na interface; verificação por inspeção. | MEC02 |
| RNF27 | Testabilidade | Regras de negócio e cálculos são cobertos por teste automatizado. | Cobertura de pelo menos 70% nas classes de regra e de cálculo. | MEC02 |
| RNF28 | Analisabilidade | Os logs técnicos permitem diagnosticar erros sem expor conteúdo de feedback. | Nenhum texto de feedback, comentário ou credencial nos logs. | MEC16 |

: Requisitos de manutenibilidade {#tbl:rnf-manutenibilidade}

### 3.1.8 Portabilidade (flexibilidade) {#sec-rnf-portabilidade}

Grau em que o produto pode ser adaptado a mudanças de requisitos, de contexto de uso ou de ambiente. Na edição de 2023, portabilidade virou flexibilidade e ganhou a subcaracterística escalabilidade (ISO/IEC, 2023).

| ID | Subcaracterística | Requisito | Medida e critério | MEC |
|-------|---------------|------------------------------------------------|----------------------------------------|--------|
| RNF29 | Adaptabilidade | Competências, prazos e participantes das rodadas são configurados pelo RH ou pelo gestor, sem alterar código. | Mudança feita pela interface, sem nova implantação. | MEC11 |
| RNF30 | Instalabilidade | O ambiente é reproduzível em qualquer máquina. | A aplicação sobe numa máquina limpa seguindo o README, com um único comando de contêiner. | MEC01, MEC15 |
| RNF31 | Escalabilidade | O modelo de dados não impede o crescimento do histórico. | Consultas de histórico com índice e paginação; nenhuma varredura completa de tabela nas telas de uso diário. | MEC13 |

: Requisitos de portabilidade {#tbl:rnf-portabilidade}

### 3.1.9 Segurança (*safety*) {#sec-rnf-safety}

Grau em que o produto, nas condições definidas, evita estados em que vidas, saúde, propriedade ou o ambiente fiquem em perigo (ISO/IEC, 2023). Não há risco físico direto. A característica se aplica no sentido de **risco operacional à pessoa**, que foi o ponto mais enfatizado pela especialista do domínio: um feedback mal dado destrói em vez de desenvolver (FNT02).

| ID | Subcaracterística | Requisito | Medida e critério | MEC |
|-------|---------------|------------------------------------------------|----------------------------------------|--------|
| RNF32 | Restrição operacional | A interface conduz o emissor à estrutura adequada do feedback e exige o fato que o sustenta. | Fato obrigatório (RN01) e roteiro por tipo (RF07), verificados por CV04 e CV05. | MEC02, MEC17 |
| RNF33 | Alerta de perigo | O sistema deixa claro que não é canal de denúncia e indica o canal próprio da organização. | Texto de orientação presente na tela de feedback e na de resposta de rodada. | MEC17 |

: Requisitos de segurança (safety) {#tbl:rnf-safety}

## 3.2 Racional dos mecanismos arquiteturais {#sec-racional}

Esta seção justifica as decisões de arquitetura tomadas para atender aos requisitos da [Seção 3.1](#sec-rnf). Cada mecanismo segue o formato de registro de decisão arquitetural (NYGARD, 2011): requisitos atendidos, decisão, racional, alternativas descartadas e consequências. Sempre que possível, a decisão aplica uma tática arquitetural reconhecida (BASS; CLEMENTS; KAZMAN, 2021). Os mecanismos não escolhem produto (servidor web, linguagem ou SGBD específicos): essa escolha fica nas Seções 4 e 5.1, e qualquer produto que respeite as decisões abaixo é compatível.

**Visão geral da solução.** O sistema é uma aplicação web cliente-servidor com quatro elementos de execução: o **navegador**, que executa a interface; o **servidor web**, que termina o HTTPS, entrega os arquivos estáticos da interface e encaminha as chamadas de API; o **servidor de aplicação**, que executa as regras de negócio e um agendador de tarefas; e o **SGBD relacional**, que guarda os dados. Cada organização tem uma instalação própria. A Seção 4 detalha o papel de cada elemento no processamento de uma requisição, e a Seção 5.1 os representa no Diagrama de Implantação.

### MEC01 — Aplicação web em camadas físicas, com uma instalação por organização {#sec-mec01}

- **Atende:** RNF11, RNF14, RNF18, RNF30; PRE12, PRE15, PRE16, PRE20, PRE24.
- **Decisão.** Uma única aplicação de servidor, organizada em módulos internos (monólito modular), atrás de um servidor web e ligada a um SGBD. Cada organização recebe uma instalação e uma base de dados próprias.
- **Racional.** O porte máximo (1.000 usuários e 50 simultâneos, RNF11) é atendido com folga por um único processo de aplicação. Dividir em serviços independentes multiplicaria a implantação, o monitoramento e as falhas de rede sem nenhum ganho para esse porte. A instalação por organização segue a especialista do domínio, que recusou uma base compartilhada entre empresas (E1-RF29, E1-FE04), e simplifica a LGPD, porque cada controladora tem a sua base.
- **Alternativas descartadas.** Microsserviços, pelo custo operacional desproporcional. Serviço multiempresa com base compartilhada, pela recusa da cliente e pelo risco de vazamento entre organizações.
- **Consequências.** A escalabilidade é vertical (máquina maior), e não horizontal; está dentro da meta de RNF11. A separação em módulos internos tem de ser mantida por disciplina de projeto (MEC02), já que não há fronteira física entre eles.

### MEC02 — Camadas lógicas no servidor, com as regras no domínio {#sec-mec02}

- **Atende:** RNF08, RNF17, RNF26, RNF27, RNF32; PRE01, PRE06, PRE07, PRE08, PRE09, PRE10, PRE14, PRE21, PRE23.
- **Decisão.** O servidor de aplicação se divide em quatro camadas: **apresentação** (recebe e responde HTTP, converte JSON), **aplicação** (coordena cada caso de uso e controla a transação), **domínio** (entidades e regras RN01 a RN06, cálculos de médias e comparação) e **persistência** (repositórios de acesso ao SGBD). Apresentação usa aplicação; aplicação coordena o domínio e acessa os dados por contratos de repositório definidos no domínio. Persistência implementa esses contratos e depende do domínio, que não depende do banco. Toda entrada é validada no servidor, mesmo que a interface já tenha validado.
- **Racional.** Isolar as regras no domínio permite testá-las sem banco e sem interface (RNF27), e uma mudança de regra não se espalha pelas telas (RNF26). A validação no servidor é a única confiável, porque qualquer cliente HTTP pode ignorar a interface (OWASP, 2025a). A validação na interface serve apenas de conforto ao usuário (RNF17).
- **Alternativas descartadas.** Regras dentro de procedimentos armazenados no banco, pela dificuldade de testar e versionar. Regras na interface, que podem ser contornadas.
- **Consequências.** A organização em camadas define os pacotes do back-end no DPac (Seção 5.2) e a estrutura interna dos componentes no DCmp e no DCla (Seções 5.3 e 5.4).

### MEC03 — Interface responsiva no navegador, consumindo API HTTP/JSON da mesma origem {#sec-mec03}

- **Atende:** RNF01, RNF05, RNF09, RNF13; PRE04, PRE05, PRE07, PRE24.
- **Decisão.** O front-end é um conjunto de arquivos estáticos (HTML, CSS e JavaScript) entregue pelo servidor web e executado no navegador. Ele chama a API do servidor de aplicação por HTTPS, com JSON, **na mesma origem** (mesmo domínio e porta; o servidor web encaminha o caminho `/api` ao servidor de aplicação). O layout é responsivo, projetado primeiro para a tela do celular.
- **Racional.** A separação entre front-end e back-end segue o DPac de referência do enunciado e deixa a API como fronteira única para as verificações de segurança (MEC07). Usar a mesma origem dispensa CORS e permite sessão por cookie (MEC06). Um layout responsivo atende o celular sem aplicativo nativo, que está fora do escopo. HTML, CSS e JavaScript padronizados funcionam em todos os navegadores de RNF13 sem extensão proprietária.
- **Alternativas descartadas.** Aplicativo móvel nativo, fora do escopo. Páginas inteiramente geradas no servidor a cada clique: viável, mas misturaria as regras de interface ao back-end e dificultaria a fronteira única da API.
- **Consequências.** As formas de invocação descritas na Seção 4 são duas: o navegador pede os arquivos da interface (GET de recurso estático) e a interface chama a API (GET para consultas; POST, PUT e PATCH para comandos).

### MEC04 — HTTPS com TLS no servidor web e cabeçalhos de segurança {#sec-mec04}

- **Atende:** RNF03; PRE19, PRE24.
- **Decisão.** Todo tráfego externo usa HTTPS com TLS 1.2 ou superior, preferencialmente TLS 1.3 (RESCORLA, 2018), terminado no servidor web. Requisições HTTP na porta 80 são redirecionadas para HTTPS. As respostas incluem `Strict-Transport-Security` (HODGES; JACKSON; BARTH, 2012), `Content-Security-Policy`, `X-Content-Type-Options: nosniff` e `Referrer-Policy`.
- **Racional.** Sem TLS, a senha e o cookie de sessão trafegariam legíveis na rede. O HSTS impede que o navegador volte a usar HTTP. A política de conteúdo reduz o efeito de uma injeção de script, que poderia ler feedbacks na tela da vítima.
- **Alternativas descartadas.** Terminar o TLS no servidor de aplicação: funciona, mas concentra no processo de negócio uma função que o servidor web executa com mais eficiência e configuração padronizada.
- **Consequências.** O certificado é emitido por uma autoridade certificadora (SH09) e renovado pelo operador (SH04). O tráfego entre servidor web e servidor de aplicação fica na rede interna da instalação.

### MEC05 — Senha com derivação de chave e limitação de tentativas {#sec-mec05}

- **Atende:** RNF03, RNF23; PRE19.
- **Decisão.** A senha é guardada como resultado de Argon2id, com sal aleatório e parâmetros registrados (BIRYUKOV *et al.*, 2021), nunca em texto puro nem com criptografia reversível. Depois de 5 tentativas erradas seguidas, a conta fica bloqueada por 15 minutos, e a mensagem de erro não diz se o e-mail existe.
- **Racional.** Uma função de derivação lenta e com alto uso de memória torna caro o ataque por força bruta, caso a base vaze (OWASP, 2025a). O bloqueio temporário barra a tentativa automatizada sem exigir atendimento do RH, como exigiria um bloqueio permanente.
- **Alternativas descartadas.** Hash rápido (SHA-256 puro), inadequado para senhas. Login único corporativo (SSO), que exigiria integração externa, fora do escopo (RNF14); fica como evolução.
- **Consequências.** O login leva alguns décimos de segundo a mais, o que é aceitável. O componente de autenticação aparece no DCmp (Seção 5.3).

### MEC06 — Sessão no servidor, identificada por cookie seguro {#sec-mec06}

- **Atende:** RNF34, RNF03; PRE19.
- **Decisão.** Depois do login, o servidor cria uma sessão (usuário, perfil, instante de criação e de último acesso) e devolve só um identificador aleatório, num cookie `HttpOnly`, `Secure` e `SameSite=Lax` (BARTH, 2011). O identificador é trocado a cada login. A sessão expira após 30 minutos sem atividade ou 8 horas depois do login. Sair do sistema ou desativar o usuário (RF02) apaga a sessão no servidor. Requisições que mudam estado (POST, PUT, PATCH) exigem também um token anti-CSRF.
- **Racional.** HTTP não guarda estado entre requisições; a sessão é o mecanismo que liga cada requisição ao usuário autenticado (Seção 4). Guardar a sessão no servidor permite encerrá-la na hora, o que RNF34 exige quando um usuário é desativado. `HttpOnly` impede que um script leia o cookie, `Secure` impede o envio fora de HTTPS e `SameSite` com o token anti-CSRF impede que outro site dispare ações em nome do usuário (OWASP, 2025a).
- **Alternativas descartadas.** Token JWT sem estado guardado no navegador: dispensa armazenamento no servidor, mas não pode ser revogado antes de expirar, a menos que se mantenha uma lista de revogação, o que anula a vantagem. Com 50 usuários simultâneos, guardar a sessão no servidor não tem custo relevante.
- **Consequências.** As sessões ficam numa tabela ou armazenamento do servidor de aplicação, que precisa aparecer no EOBD (Seção 5.4) se for persistida no SGBD.

### MEC07 — Autorização no servidor por perfil e por escopo do registro {#sec-mec07}

- **Atende:** RNF21, RNF24, RNF02; PRE02, PRE03, PRE12, PRE18, PRE19.
- **Decisão.** Toda operação da API passa por duas verificações no servidor, nesta ordem: **perfil** (RBAC: Colaborador, Gestor, RH; o Gestor herda o Colaborador) e **escopo do registro**, conforme RN04 (o receptor vê o que recebeu, o emissor vê o que deu, o gestor vê o do seu time e o RH vê tudo). Na dúvida, o acesso é negado. Identificadores vindos do cliente nunca são considerados prova de permissão. As consultas devolvem objetos de transferência (DTO) montados para cada perfil. Em rodada anônima, o DTO de resultado entre pares não tem o campo de autor (RNF24).
- **Racional.** Esconder um botão na interface não protege nada: a API pode ser chamada direto. A falha mais comum em aplicações web é o acesso a registro de outro usuário trocando o identificador na URL (OWASP, 2025b), que é exatamente o caso de CV01 e CV17. Centralizar a verificação num único componente evita esquecê-la em algum endpoint. Montar o DTO por perfil faz com que o anonimato seja garantido pelo servidor, e não apenas escondido pela tela.
- **Alternativas descartadas.** Filtrar só na interface, que é inseguro. Lista de controle de acesso por registro, desnecessária quando RN04 já define a regra por relação (dono, emissor, time).
- **Consequências.** O componente de autorização é usado por todos os componentes de negócio e precisa aparecer nos DSeq das Seções 5.3 e 5.4 antes de cada acesso a dados. O titular consulta os próprios dados cadastrais e pede correção ao RH, que a faz pelo UC02. Essa é a solução adotada para LAC03, sem caso de uso novo.

### MEC08 — Registros imutáveis e desativação lógica {#sec-mec08}

- **Atende:** RNF22, RNF04; PRE13.
- **Decisão.** Feedback, comentário, resposta de rodada enviada, check-in e evento de auditoria são **somente inclusão**: o domínio não oferece operação de alterar nem de excluir, e o usuário do banco usado pela aplicação não tem permissão de `UPDATE` nem de `DELETE` nessas tabelas. Usuários, times e competências não são apagados, e sim desativados por um indicador de situação (RF02).
- **Racional.** RN02 e a fala da especialista ("apagar não", E1-RF28) fazem do feedback um registro oficial. Uma regra só na aplicação pode ser contornada por um defeito ou por acesso direto ao banco; a restrição de permissão no SGBD é uma segunda barreira (defesa em profundidade). A desativação preserva o histórico de quem saiu da organização.
- **Alternativas descartadas.** Exclusão lógica também para feedback (marcar como apagado), que contrariaria RN02. Edição com histórico de versões: mais complexa e desnecessária, já que o ajuste é feito por comentário.
- **Consequências.** Um feedback enviado com erro não tem conserto, só comentário. Por isso a confirmação antes do envio (MEC17) é obrigatória. O EOBD precisa registrar a política de permissões por tabela.

### MEC09 — Trilha de auditoria {#sec-mec09}

- **Atende:** RNF04, RNF25; PRE13, PRE18.
- **Decisão.** Cada criação, mudança de estado ou alteração de cadastro gera um evento de auditoria com autor, instante, operação, entidade e identificador do registro, sem o texto do feedback ou do comentário. Os eventos são somente inclusão (MEC08) e consultáveis pelo RH.
- **Racional.** Registrar quem fez o quê e quando dá não repúdio e responsabilização (ISO/IEC, 2023). Deixar o conteúdo de fora evita duplicar dado pessoal sensível e mantém a auditoria fora do alcance da rotina de retenção (MEC18).
- **Alternativas descartadas.** Auditar só pelos campos "criado por" e "criado em" de cada tabela: não registra mudanças de estado nem alterações de cadastro.
- **Consequências.** A entidade de evento de auditoria, já existente no MER da Parte I, permanece no ECBD (Seção 5.3).

### MEC10 — Transações e restrições de integridade no SGBD relacional {#sec-mec10}

- **Atende:** RNF12, RNF19; PRE07, PRE10, PRE15, PRE20.
- **Decisão.** Os dados ficam num SGBD relacional com transações ACID. Cada caso de uso que grava mais de um registro (abrir rodada e gerar avaliações, enviar resposta de rodada, encerrar plano) roda numa única transação, aberta pela camada de aplicação (MEC02). Chaves únicas impedem duplicatas (uma avaliação por rodada, avaliador e avaliado; uma resposta por avaliação e competência), restrições `CHECK` limitam a nota a 1–5 e chaves estrangeiras impedem referências inexistentes.
- **Racional.** Os dados são fortemente relacionados (pessoa, time, rodada, avaliação, competência) e exigem consistência imediata. A transação garante que uma falha no meio não deixe rodada aberta pela metade, e a chave única resolve o duplo clique e as requisições simultâneas sem depender da interface (RNF19). Abrir uma rodada com 200 participantes gera cerca de 40.000 avaliações direcionadas mais as autoavaliações; uma inserção em lote numa transação cabe na meta de 10 s (RNF12).
- **Alternativas descartadas.** Banco orientado a documentos, que enfraquece as restrições entre entidades de que o domínio depende.
- **Consequências.** As restrições aparecem no EOBD (Seção 5.4) e são a fonte das exceções nos contratos de operação.

### MEC11 — Catálogo configurável e cópia congelada na abertura da rodada {#sec-mec11}

- **Atende:** RNF08, RNF29; PRE09, PRE10, PRE12, PRE14.
- **Decisão.** Competências e sua ligação com cargos são dados mantidos pelo RH e pelo gestor pela interface (RF04, RF05), não constantes no código. Ao abrir uma rodada, o sistema copia para ela o nome e a descrição de cada competência avaliada e a escala usada. Mudanças posteriores no catálogo não alteram rodadas abertas nem encerradas.
- **Racional.** A configuração por dados atende a adaptabilidade sem nova implantação (RNF29). A cópia congelada é o que torna válido o gráfico de evolução (RF22): sem ela, uma competência renomeada ou com escala diferente seria comparada como se fosse a mesma (CV19, CV22). Essa decisão já vinha da Parte I (RN05 do IEEE 830) e é mantida.
- **Alternativas descartadas.** Referenciar diretamente o catálogo atual, o que reescreveria o histórico a cada mudança.
- **Consequências.** O ECBD tem entidades de catálogo e entidades de cópia por rodada, com a ligação de origem preservada para a comparação entre rodadas.

### MEC12 — Agendador de tarefas e notificações na plataforma {#sec-mec12}

- **Atende:** RNF35; PRE07, PRE11.
- **Decisão.** O servidor de aplicação executa um agendador interno que roda a cada 5 minutos e gera notificações de conversa agendada (RF11), de check-in (RF14) e de prazo de rodada (RF16, RF19). Avisos de novo feedback (RF09) são gerados na própria transação que grava o feedback. As notificações ficam numa tabela, e a interface as busca a cada carregamento de tela e a cada 60 segundos enquanto aberta.
- **Racional.** As notificações são só na plataforma (decisão da equipe, FNT04). Um agendador interno ao monólito não exige mais um nó de implantação e atende a tolerância de 15 minutos de RNF35 com folga. Gravar a notificação no banco garante que ela não se perca se o usuário estiver desconectado.
- **Alternativas descartadas.** Envio de e-mail, fora do escopo desta versão. Conexão persistente (WebSocket) para notificação instantânea: complexidade desproporcional para lembretes cuja precisão exigida é de minutos.
- **Consequências.** O agendador aparece como componente no DCmp e como fluxo iniciado pelo tempo, e não por um ator, nos DSeq. Em caso de várias instâncias do servidor, a execução precisa de trava para não duplicar avisos (hoje há uma só instância, MEC01).

### MEC13 — Consultas paginadas, indexadas e agregadas no servidor {#sec-mec13}

- **Atende:** RNF10, RNF11, RNF31; PRE04, PRE09, PRE14, PRE20.
- **Decisão.** Listas de histórico e de cadastro são paginadas no servidor (no máximo 50 itens por página). As colunas usadas nos filtros do histórico e dos painéis (receptor, emissor, time, data, competência, rodada) têm índice. Médias, contagens e o indicador "sem feedback há 6 meses" são calculados no SGBD por consulta agregada, e não trazendo todos os registros para a aplicação.
- **Racional.** Com 100.000 respostas, trazer tudo para a memória da aplicação ou para o navegador estoura a meta de 2 s (RNF10). Índices evitam a varredura completa de tabela (RNF31), e a agregação no banco reduz o volume trafegado.
- **Alternativas descartadas.** Cache de resultados pré-calculados: desnecessário para o porte previsto e arriscado para a correção (RNF08). Fica como tática a adotar se o ensaio de carga não atingir a meta.
- **Consequências.** Os índices aparecem no EOBD (Seção 5.4). A API de consulta recebe página e tamanho como parâmetros da URL.

### MEC14 — Cópia de segurança e restauração verificada {#sec-mec14}

- **Atende:** RNF18, RNF20; PRE15.
- **Decisão.** Cópia de segurança completa e diária do banco, guardada fora do servidor do banco, com retenção de 30 cópias. A restauração é ensaiada a cada trimestre e registrada.
- **Racional.** A cópia diária atende o RPO de 24 h, e o ensaio é o que demonstra o RTO de 4 h. Cópia nunca restaurada não é garantia de recuperação (BASS; CLEMENTS; KAZMAN, 2021).
- **Alternativas descartadas.** Réplica em tempo real do banco: RPO próximo de zero, mas com custo de infraestrutura que a meta não justifica.
- **Consequências.** É procedimento de operação (SH04). Aparece no DImp como armazenamento de cópia de segurança separado do nó do SGBD.

### MEC15 — Implantação em contêineres com configuração externa {#sec-mec15}

- **Atende:** RNF30, RNF18; PRE15, PRE16.
- **Decisão.** Servidor web, servidor de aplicação e SGBD rodam em contêineres descritos num único arquivo de composição versionado no repositório. Endereços, credenciais e parâmetros ficam em variáveis de ambiente, nunca no código. Os contêineres reiniciam automaticamente em caso de falha e têm verificação de saúde.
- **Racional.** A mesma definição sobe o ambiente do desenvolvedor, o de homologação e o de cada organização (RNF30, E1-RF29). O reinício automático reduz o tempo fora do ar sem intervenção (RNF18). Credenciais fora do código evitam o vazamento pelo repositório.
- **Alternativas descartadas.** Instalação manual em cada servidor, que não é reproduzível.
- **Consequências.** Cada contêiner é um nó de execução no DImp (Seção 5.1).

### MEC16 — Registro técnico (log) sem dados sensíveis {#sec-mec16}

- **Atende:** RNF28, RNF02; PRE17, PRE18.
- **Decisão.** Os logs técnicos registram instante, identificador da requisição, rota, código de status HTTP, tempo de resposta, identificador interno do usuário e a pilha de erro. Nunca registram o corpo das requisições, texto de feedback ou comentário, senha, cookie ou token.
- **Racional.** O operador precisa diagnosticar erros (RNF28), mas não tem autorização para ler o conteúdo dos feedbacks (RN04). Log com dado pessoal também amplia a superfície de vazamento e fica fora da rotina de retenção (RNF25).
- **Alternativas descartadas.** Registrar o corpo das requisições para facilitar a depuração, o que viola RNF02.
- **Consequências.** O identificador da requisição liga o log técnico ao evento de auditoria (MEC09) sem copiar o conteúdo.

### MEC17 — Proteções na interface {#sec-mec17}

- **Atende:** RNF02, RNF05, RNF06, RNF15, RNF16, RNF17, RNF24, RNF32, RNF33; PRE01, PRE02, PRE05, PRE06, PRE18, PRE21.
- **Decisão.** A interface:
  - mostra o roteiro de escrita conforme o tipo do feedback (RF07) e marca o fato como obrigatório;
  - pede confirmação, com o resumo do que será gravado, antes de enviar feedback ou resposta de rodada; cancelar preserva o texto;
  - indica o campo e o motivo de cada erro sem apagar o que foi digitado;
  - mostra o aviso de anonimato antes da resposta de uma rodada, o aviso de que o sistema não é canal de denúncia e o aviso de finalidade dos dados no primeiro acesso;
  - segue as WCAG 2.2 no nível AA (W3C, 2023): rótulos associados, contraste de 4,5:1 e navegação por teclado.
- **Racional.** Como o feedback é imutável (MEC08), a proteção contra o erro tem de vir **antes** do envio. O roteiro e o fato obrigatório traduzem para a tela o rito descrito pela especialista (PRE21). Os avisos tornam explícito o que o sistema faz e o que não faz com a informação, em vez de deixar o usuário supor uma proteção que não existe.
- **Alternativas descartadas.** Permitir edição por alguns minutos depois do envio: contraria RN02 e cria dúvida sobre qual versão o receptor leu.
- **Consequências.** Esses elementos devem aparecer nos protótipos (PIhc, Seção 5.2). A confirmação acrescenta um clique ao fluxo, sem acrescentar tela (RNF09).

### MEC18 — Retenção e anonimização {#sec-mec18}

- **Atende:** RNF25, RNF02; PRE18.
- **Decisão.** Uma tarefa do agendador (MEC12), executada mensalmente, localiza usuários desativados há mais de 5 anos e substitui seus dados de identificação (nome, e-mail e cargo) por um pseudônimo irreversível. Os feedbacks e as respostas são mantidos para as estatísticas da organização. A execução gera evento de auditoria.
- **Racional.** A LGPD exige que o dado pessoal seja tratado apenas pelo tempo necessário à finalidade (BRASIL, 2018). Guardar para sempre, como previa o RN12 do IEEE 830 da Parte I, é o oposto da minimização. Apagar o feedback, por outro lado, contrariaria RN02. A anonimização atende os dois: o registro permanece, a pessoa deixa de ser identificável. O prazo de 5 anos é o sugerido pela especialista (E1-RNF02).
- **Alternativas descartadas.** Expurgo físico dos registros, que contraria RN02. Retenção indefinida, que contraria a LGPD.
- **Consequências.** Substitui o RN12 do IEEE 830 v0.1, que deixa de valer. O prazo precisa ser confirmado pela organização contratante na implantação (SH05).

### Mecanismos e modelos da Seção 5 {#sec-mec-modelos}

A Tabela [-@tbl:mec-modelos] indica onde cada mecanismo precisa aparecer nos modelos da Seção 5. Ela serve de lista de verificação de consistência entre esta seção e as seguintes.

| MEC | Elemento esperado nos modelos | Seção |
|-------|--------------------------------------------------------------------------|-------------|
| MEC01, MEC15 | Nós navegador, servidor web, servidor de aplicação e SGBD, em contêineres, numa instalação por organização | 4, 5.1 (DImp) |
| MEC02 | Pacotes front-end e back-end; camadas apresentação, aplicação, domínio e persistência | 5.2 (DPac), 5.3 (DCmp), 5.4 (DCla) |
| MEC03, MEC04 | Comunicação navegador → servidor web por HTTPS e servidor web → servidor de aplicação por HTTP interno | 4, 5.1 (DImp) |
| MEC05, MEC06 | Componente de autenticação e sessão; cookie de sessão no ciclo da requisição | 4, 5.3 (DCmp, DSeq) |
| MEC07 | Componente de autorização chamado antes de cada acesso a dados | 5.3 (DCmp, DSeq), 5.4 (DSeq, contratos) |
| MEC08, MEC09, MEC10 | Restrições, permissões por tabela, chaves únicas e entidade de evento de auditoria | 5.3 (ECBD), 5.4 (EOBD, contratos) |
| MEC11 | Entidades de catálogo e de cópia por rodada | 5.3 (ECBD, DDC) |
| MEC12, MEC18 | Componente agendador e entidade de notificação; fluxo iniciado pelo tempo | 5.3 (DCmp, DSeq) |
| MEC13 | Índices e consultas paginadas | 5.4 (EOBD) |
| MEC14 | Armazenamento de cópia de segurança separado do SGBD | 5.1 (DImp) |
| MEC16 | Saída de log do servidor de aplicação | 5.1 (DImp) |
| MEC17 | Roteiro, confirmação e avisos nas telas | 5.2 (PIhc) |

: Onde cada mecanismo aparece nos modelos da Seção 5 {#tbl:mec-modelos}

### Decisões assumidas e pendências {#sec-pendencias}

As decisões abaixo foram tomadas nesta seção para que a arquitetura pudesse ser projetada. Elas precisam ser confirmadas pela equipe e, quando indicado, pela organização contratante:

1. **Anonimato entre pares (RNF24, MEC07).** O RH vê quem respondeu a uma rodada anônima, mas não o que cada par respondeu. Isso limita a fala da especialista de que o RH consulta o histórico com identificação (E1-RF18) às respostas não anônimas.
2. **Retenção (RNF25, MEC18).** Cinco anos depois da desativação, seguidos de anonimização. Substitui o RN12 do IEEE 830 v0.1 e fecha LAC01.
3. **Direitos do titular (RNF02, MEC07).** Consulta pelo próprio usuário e correção pelo RH no UC02, sem caso de uso novo. Fecha LAC03.
4. **Modelos de questionário (RF23 a RF26).** A linha de base v0.3 mantém modelos de questionário fora do escopo; o DCdu e a Seção 5.2 usam "Manter competências". RF23 a RF26 permanecem registrados como propostas para eventual revisão futura.
5. **Novos requisitos.** RNF34 (sessão) e RNF35 (lembretes) foram incorporados à especificação suplementar.
6. **Produtos.** A escolha de servidor web, linguagem e framework do servidor de aplicação e SGBD é feita nas Seções 4 e 5.1 e deve respeitar MEC01 a MEC18.
