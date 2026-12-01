## 5.2 Nível 2: modelos de contêineres e cenários

Esta seção apresenta a organização lógica da solução, os casos de uso em formato completo baseado em Larman (capítulo 6) e as telas existentes. O sistema é uma aplicação web de uma organização, com monólito modular no servidor e banco relacional (MEC01 e MEC02). As descrições representam requisitos e decisões de projeto, não funcionalidades já implementadas.

### Diagrama de pacotes (DPac)

A Figura 5.2-1 mostra as dependências de código. As setas tracejadas apontam do pacote dependente para aquele de que depende. O front-end usa a API de apresentação; apresentação usa aplicação, que coordena os casos de uso e conhece os contratos de repositório no domínio. Persistência implementa esses contratos e depende do domínio, sem que o domínio dependa do banco. O SGBD é um elemento externo de armazenamento. Em execução, a aplicação utiliza uma implementação dos contratos de persistência; a seta persistência → domínio representa dependência de código, não direção de chamadas. Autenticação e autorização são verificadas no servidor antes do acesso aos dados; o agendador e as notificações integram o monólito.

![Figura 5.2-1 — Diagrama de pacotes e dependências](figuras/diagrama-pacotes.png){#fig:pacotes width=90%}

O arquivo editável é `diagrama-pacotes.drawio`. A inversão de dependência entre domínio e persistência permite testar regras com implementações substitutas, conforme MEC02. As camadas são lógicas e compõem um único monólito modular; a comunicação do navegador com a API é HTTP/JSON por HTTPS (MEC03 e MEC04).

### Descrição completa dos casos de uso

Os identificadores seguem a lista geral e o diagrama de casos de uso. Para RF10 e RF12, a opção de plano é oferecida em feedback construtivo, e a efetivação cabe ao gestor autorizado. Em todos os casos, o escopo é o sistema de feedback e o nível é objetivo do usuário. Salvo no login, o ator está autenticado e as operações respeitam o perfil e a visibilidade de RN04. Uma falha de envio não deve deixar registros finais parcialmente gravados; rascunhos podem ser preservados quando previstos. Mensagens de validação identificam o problema e preservam o preenchimento. Os protótipos são imagens estáticas: estados de erro, confirmação e autorização podem não estar representados.

#### UC01 — Fazer login

**Ator principal:** colaborador, gestor ou RH. **Interessados:** usuário, que deseja acesso às suas funções; organização, que exige acesso autorizado. **Requisito:** RF01. **Gatilho:** o usuário precisa acessar o sistema. **Pré-condição:** conta cadastrada e ativa. **Garantia de sucesso:** sessão autenticada e acesso às funções permitidas pelo perfil. **Garantia mínima:** sem sessão válida, dados protegidos não são liberados.

**Cenário principal**

1. O usuário abre a página de login.
2. O sistema solicita identificação e senha.
3. O usuário informa as credenciais e confirma.
4. O sistema valida a conta e as credenciais e inicia a sessão.
5. O sistema apresenta a área apropriada ao perfil.

**Extensões**

- 3a. Campos ausentes: o sistema indica o preenchimento necessário e retorna ao passo 3.
- 4a. Credenciais incorretas ou conta inativa: o sistema recusa o acesso e informa que o e-mail ou a senha são inválidos; tentativas sucessivas seguem RNF23.
- 4b. Conta temporariamente bloqueada: o sistema recusa o acesso com a mesma mensagem de 4a, para não revelar que a conta existe (MEC05), e não inicia sessão.
- Após o acesso, a sessão expira conforme RNF34; o usuário precisa autenticar-se novamente.

**Protótipo:** Figura 5.2-2, tela de login.

#### UC02 — Manter usuários e times

**Ator principal:** RH. **Interessados:** RH, que mantém os cadastros; colaboradores e gestores, cujos vínculos e acesso dependem deles. **Requisitos:** RF02 e RF03; RN04. **Gatilho:** necessidade de cadastrar ou atualizar pessoas e times. **Pré-condição:** RH autenticado; para vincular uma pessoa, o time e o cargo correspondentes devem estar disponíveis. **Garantia de sucesso:** cadastro ou vínculo atualizado e rastreável. **Garantia mínima:** registros existentes e histórico permanecem íntegros.

**Cenário principal**

1. O RH abre a gestão de usuários e times.
2. O sistema exibe os cadastros disponíveis.
3. O RH escolhe cadastrar usuário e informa nome, e-mail, cargo, time e perfil.
4. O sistema valida os dados e apresenta o resumo da operação.
5. O RH confirma e o sistema grava o usuário e mostra o cadastro atualizado.

**Extensões**

- 3a. O RH seleciona um usuário existente, altera seus dados e confirma; o sistema valida e registra a alteração.
- 3b. O RH solicita a desativação de um usuário; após confirmação, o sistema o desativa, encerra sua sessão e preserva seu histórico.
- 3c. O RH escolhe cadastrar um time, informa seus dados e define seu gestor; o sistema valida e grava o time.
- 4a. Dados obrigatórios ausentes ou inconsistentes: o sistema aponta os campos e retorna ao passo 3.
- 4b. O ator não tem autorização: o sistema recusa a operação.
- Um titular pode consultar seus dados e solicitar correção ao RH; o RH realiza a correção pelo fluxo de alteração, conforme MEC07.

**Protótipo:** Figura 5.2-3, usuários e times. A figura representa a área de administração; estados específicos de cadastro e desativação exigem detalhamento visual.

#### UC03 — Manter competências

**Ator principal:** RH para catálogo e vínculos por cargo; gestor para competências específicas de pessoas do seu time. **Interessados:** RH, gestor e colaborador, que precisam de critérios pertinentes e histórico consistente. **Requisitos:** RF04 e RF05; RN04. **Gatilho:** necessidade de incluir ou ajustar uma competência. **Pré-condição:** ator autorizado; para vínculo, cargo ou colaborador deve existir. **Garantia de sucesso:** catálogo ou vínculo atualizado para uso futuro, preservando os resultados anteriores. **Garantia mínima:** nenhuma alteração inválida é gravada.

**Cenário principal**

1. O RH acessa o catálogo de competências.
2. O sistema apresenta competências e seus vínculos com cargos.
3. O RH informa uma competência e seleciona os cargos para os quais ela é fixa.
4. O sistema valida os dados e solicita confirmação.
5. O RH confirma e o sistema grava a competência e os vínculos.

**Extensões**

- 3a. O RH altera ou desativa competência existente; o sistema preserva as informações das rodadas já abertas ou encerradas, conforme MEC11.
- 3b. O gestor seleciona um colaborador de seu time e adiciona uma competência específica, além das fixas do cargo; o sistema grava o vínculo.
- 4a. Dados inválidos ou incompletos: o sistema indica o problema e retorna ao passo 3.
- 4b. Gestor tenta alterar pessoa fora de seu time: o sistema recusa a operação.

**Escopo:** conforme a lista geral v0.3, este caso trata competências; modelos reutilizáveis de questionário e RF23–RF26 permanecem fora da linha de base. A cópia congelada das competências da rodada segue MEC11.

**Protótipos:** Figuras 5.2-4 e 5.2-16. A primeira apresenta competências por cargo; a segunda mostra a seleção e o comando para adicionar uma competência específica à pessoa. A confirmação e o resultado dessa operação não estão demonstrados.

#### UC04 — Dar feedback

**Ator principal:** colaborador ou gestor. **Interessados:** emissor e receptor, que desejam registro baseado em fatos; gestor e RH, que acompanham conforme autorização. **Requisitos:** RF06–RF10; RN01, RN02 e RN04. **Gatilho:** o ator deseja registrar feedback avulso. **Pré-condição:** emissor autenticado e receptor ativo. **Garantia de sucesso:** feedback registrado sem edição ou exclusão posterior, com receptor notificado. **Garantia mínima:** se o envio não for concluído, nenhum feedback é registrado.

**Cenário principal**

1. O ator escolhe dar feedback.
2. O sistema apresenta, em uma tela, receptor, tipo, fato, texto de feedback e competência opcional; preenche emissor e data automaticamente e informa que não é canal de denúncia, indicando o canal próprio da organização (RNF33).
3. O ator escolhe o receptor e o tipo positivo ou construtivo.
4. O sistema apresenta a dica de roteiro correspondente.
5. O ator descreve o fato, escreve o feedback e, se desejar, seleciona uma competência.
6. O ator solicita o envio; o sistema valida os dados e apresenta um resumo para confirmação.
7. O ator confirma; o sistema registra o feedback e a notificação do receptor, e confirma o envio.

**Extensões**

- 3a. Ao trocar o tipo, o sistema atualiza a dica e preserva o texto preenchido.
- 6a. Fato ou outro dado obrigatório ausente, ou receptor inativo: o sistema indica o problema e preserva os dados; o ator corrige.
- 6b. O ator cancela a confirmação: o sistema preserva o texto e retorna à edição.
- 7a. Se construtivo, o sistema oferece criar plano de ação ligado ao feedback (UC07); somente o gestor autorizado pode efetivar sua criação, conforme RF12. Para emissor sem permissão de criação, a opção informa que o gestor responsável deve criar o plano.
- Após o envio, emissor e receptor podem acrescentar comentários; o feedback original não é alterado ou excluído.

**Protótipos:** Figuras 5.2-5 e 5.2-6, formulário em computador e celular; Figura 5.2-7, feedback recebido. A Figura 5.2-17 apresenta um exemplo de confirmação de envio, exigida por RNF16.

#### UC05 — Consultar Meu desenvolvimento

**Ator principal:** colaborador. **Interessados:** colaborador, que acompanha seu desenvolvimento; organização, que protege informações pessoais. **Requisitos:** RF08, RF09 e RF20; RN04. **Gatilho:** desejo de acompanhar feedbacks e compromissos. **Pré-condição:** usuário autenticado. **Garantia de sucesso:** somente dados autorizados do próprio usuário são exibidos. **Garantia mínima:** a consulta não altera informações; um comentário eventualmente enviado é uma operação distinta.

**Cenário principal**

1. O colaborador abre Meu desenvolvimento.
2. O sistema identifica o usuário e verifica sua autorização.
3. O sistema apresenta feedbacks recebidos, planos de ação, resultados disponíveis de rodadas e próximas datas.
4. O colaborador abre um item para consultar seus detalhes.
5. O sistema apresenta o detalhe correspondente conforme as regras de visibilidade.

**Extensões**

- 3a. Não há itens em uma categoria: o sistema apresenta a categoria vazia, sem expor dados de outra pessoa.
- 4a. O colaborador abre um feedback e acrescenta comentário; o sistema registra autor e data, preservando o texto original.
- 5a. Um item não está autorizado ou deixou de estar disponível: o sistema recusa o acesso e informa a indisponibilidade.

**Protótipos:** Figuras 5.2-8 e 5.2-7, painel e detalhe de feedback recebido.

#### UC06 — Agendar conversa de feedback

**Ator principal:** gestor. **Interessados:** gestor e participante, que precisam combinar e lembrar a conversa. **Requisito:** RF11; RNF35. **Gatilho:** o gestor decide marcar uma conversa. **Pré-condição:** gestor autenticado e participante cadastrado e ativo. **Garantia de sucesso:** conversa registrada e lembretes previstos para os dois. **Garantia mínima:** nenhum agendamento inválido é criado.

**Cenário principal**

1. O gestor escolhe agendar uma conversa.
2. O sistema solicita participante, data e hora.
3. O gestor preenche os dados e confirma.
4. O sistema valida e registra a conversa.
5. O sistema confirma o agendamento e programa lembretes na plataforma para os dois participantes, conforme RNF35.

**Extensões**

- 3a. O gestor cancela antes de confirmar: o caso termina sem agendamento.
- 4a. Dados ausentes, data ou hora inválida, ou participante indisponível: o sistema indica o problema e retorna ao passo 3.
- 5a. No momento previsto, o participante está desconectado: a notificação fica disponível na plataforma quando ele acessar.

**Protótipo:** Figura 5.2-9, agendar conversa. O exemplo usa data e hora no formato brasileiro e prevê lembrete 24 horas antes, conforme RNF35.

#### UC07 — Gerenciar plano de ação

**Atores principais:** gestor e colaborador. **Interessados:** ambos, que acompanham ações e evolução; RH, que consulta conforme autorização. **Requisitos:** RF12–RF15, RF10 e RF19. **Gatilho:** necessidade de planejar ou acompanhar uma melhoria. **Pré-condição:** ator autenticado; para criar o plano, o gestor é autorizado e o colaborador de seu time está cadastrado; para acompanhá-lo ou editá-lo, o plano já existe e o ator está autorizado. **Garantia de sucesso:** plano criado, atualizado ou encerrado com registro de responsável e datas. **Garantia mínima:** plano anterior permanece íntegro em caso de falha.

**Cenário principal**

1. O gestor inicia um plano para um colaborador, diretamente ou a partir de feedback construtivo ou resultado de rodada.
2. O sistema apresenta o formulário e o vínculo de origem, quando houver.
3. O gestor informa objetivo, ações, data final e datas de check-in.
4. O sistema valida os dados; o gestor confirma e o sistema registra o plano.
5. Gestor e colaborador acompanham o plano; o colaborador pode editar as ações.
6. Na data de cada check-in, o sistema lembra os dois; um deles registra comentário sobre o andamento.
7. Na data final, o gestor encerra o plano como “melhorou” ou “não melhorou”; o sistema registra o resultado.

**Extensões**

- 3a. Dados obrigatórios ou datas inválidas: o sistema indica o erro e permite correção.
- 5a. Pessoa sem autorização tenta editar ou consultar plano: o sistema recusa o acesso.
- 6a. O lembrete é apresentado na plataforma mesmo se o usuário estiver desconectado no momento da geração.
- 7a. Resultado “não melhorou”: o sistema sugere um novo feedback; o gestor pode iniciar UC04.
- 7b. O plano ainda não chegou à data final: permanece ativo para acompanhamento.

**Protótipos:** Figuras 5.2-10 e 5.2-11, criação e acompanhamento do plano. A Figura 5.2-11 apresenta o encerramento na data final, conforme RF15; a Figura 5.2-10 usa datas no formato brasileiro.

#### UC08 — Conduzir rodada de avaliação

**Ator principal:** gestor. **Interessados:** gestor e participantes, que precisam de avaliação e acompanhamento; RH, que consulta resultados autorizados. **Requisitos:** RF16, RF18 e RF19; RN03, RN05 e RN06. **Gatilho:** o gestor inicia uma avaliação do time. **Pré-condição:** gestor autenticado, time e participantes ativos, competências disponíveis. **Garantia de sucesso:** rodada aberta com parâmetros preservados, acompanhamento de respostas e resultados disponibilizados ao fim do prazo. **Garantia mínima:** uma abertura inválida ou interrompida não deixa rodada parcialmente aberta.

**Cenário principal**

1. O gestor inicia uma nova rodada.
2. O sistema apresenta participantes do time e competências disponíveis.
3. O gestor seleciona participantes, competências, prazo e opção de anonimato entre pares.
4. O sistema valida a seleção e informa que o gestor é sempre identificado.
5. O gestor confirma; o sistema abre a rodada, congela as competências e a escala, cria as avaliações e notifica os participantes.
6. Durante a rodada, o gestor consulta quem respondeu e quem ainda não respondeu.
7. Ao fim do prazo, o sistema apresenta para cada pessoa a autoavaliação e a média das avaliações dos demais, conforme as permissões e RNF24.
8. O gestor pode iniciar um feedback ou plano de ação a partir do resultado.

**Extensões**

- 4a. Seleção incompleta, participante fora do time ou prazo inválido: o sistema aponta o problema e retorna ao passo 3.
- 5a. Falha ao abrir: o sistema desfaz a operação e informa o gestor.
- 6a. Participante não responde: o sistema registra a pendência, sem aplicar consequência (RN06).
- 7a. Não há respostas suficientes para apresentar resultados anônimos entre pares: o sistema não os divulga; RNF24 exige pelo menos dois respondentes pares.
- 7b. Não existe autoavaliação ou avaliação de outros: o sistema indica dado indisponível, sem substituí-lo por zero.

**Protótipos:** Figuras 5.2-12 e 5.2-13, abertura e resultado da rodada. A Figura 5.2-13 mostra nominalmente respondentes e faltantes em uma rodada encerrada; o mesmo detalhe durante a rodada em andamento ainda não é mostrado. O exemplo usa médias compatíveis com três avaliações de notas inteiras e prazo no primeiro semestre de 2027.

#### UC09 — Responder rodada de avaliação

**Ator principal:** participante da rodada, colaborador ou gestor. **Interessados:** participante e pessoas avaliadas, que precisam de respostas fundamentadas e tratamento adequado do anonimato. **Requisito:** RF17; RN01, RN03 e RN05. **Gatilho:** abertura de rodada para o participante. **Pré-condição:** usuário autenticado, participante da rodada aberta e dentro do prazo. **Garantia de sucesso:** respostas registradas, incluindo autoavaliação, notas e comentários com fatos; situação de resposta atualizada. **Garantia mínima:** envio inválido não registra respostas finais parciais; eventuais rascunhos permanecem distintos das respostas enviadas.

**Cenário principal**

1. O participante acessa a rodada disponível.
2. O sistema apresenta as pessoas a avaliar, incluindo o próprio participante, as competências, a escala de 1 a 5, o aviso de visibilidade e anonimato e o aviso de que não é canal de denúncia, com indicação do canal próprio (RNF24 e RNF33).
3. O participante seleciona uma pessoa, informa uma nota de 1 a 5 para cada competência e escreve um comentário com fatos sobre a avaliação dessa pessoa.
4. O participante pode salvar o preenchimento como rascunho e repete a avaliação para as demais pessoas, incluindo a autoavaliação.
5. O sistema valida o preenchimento e apresenta o resumo para confirmação.
6. O participante confirma; o sistema registra as respostas e atualiza o acompanhamento da rodada.

**Extensões**

- 3a. Nota fora de 1 a 5 ou comentário com fato ausente: o sistema identifica o campo e permite corrigir.
- 5a. Avaliação obrigatória incompleta: o sistema indica os itens pendentes e preserva os dados preenchidos.
- 5b. O participante cancela a confirmação: retorna ao preenchimento sem perder o texto.
- 6a. Prazo expirou ou usuário não pertence à rodada: o sistema recusa o envio e informa o motivo.
- 6b. O envio já foi concluído: o sistema evita duplicação e preserva as respostas registradas.

**Protótipo:** Figura 5.2-14, resposta da rodada. O exemplo adota um comentário com fatos por pessoa avaliada, acompanhado de uma nota para cada competência, conforme RF17. A Figura 5.2-18 exemplifica a confirmação; erros e outras variações de anonimato ainda não estão demonstrados.

#### UC10 — Consultar painel Meu time

**Ator principal:** gestor. **Interessados:** gestor, que acompanha o time; colaboradores, que precisam de acesso restrito aos seus dados. **Requisito:** RF21; RN04. **Gatilho:** necessidade de acompanhar o time. **Pré-condição:** gestor autenticado com time atribuído. **Garantia de sucesso:** painel do time autorizado exibido. **Garantia mínima:** consulta não altera dados.

**Cenário principal**

1. O gestor abre Meu time.
2. O sistema identifica o time sob sua gestão e verifica a autorização.
3. O sistema mostra quem recebeu e quem não recebeu feedback nos últimos seis meses, planos ativos ou atrasados e rodadas em andamento.
4. O gestor seleciona um colaborador ou item.
5. O sistema apresenta os detalhes permitidos para o time do gestor.

**Extensões**

- 3a. Não há feedback, plano ou rodada: o sistema indica a ausência de dados na categoria correspondente.
- 5a. O item pertence a outro time ou o acesso é negado: o sistema não apresenta os dados.
- 4a. O gestor inicia uma ação disponível, como consultar histórico ou criar plano, seguindo UC11 ou UC07.

**Protótipo:** Figura 5.2-15, Meu time.

#### UC11 — Consultar histórico de feedbacks

**Atores principais:** gestor e RH. **Interessados:** gestor e RH, que precisam acompanhar a evolução; colaborador, que espera uso restrito dos seus dados. **Requisito:** RF22; RN04. **Gatilho:** necessidade de consultar a evolução de um colaborador. **Pré-condição:** ator autenticado e autorizado a consultar a pessoa; gestor limitado ao próprio time, RH à organização. **Garantia de sucesso:** histórico e gráfico compatíveis com filtros e regras de acesso exibidos. **Garantia mínima:** consulta não altera registros.

**Cenário principal**

1. O ator abre o histórico e seleciona um colaborador autorizado.
2. O sistema apresenta feedbacks e opções de filtro por período, tipo e competência.
3. O ator informa os filtros desejados.
4. O sistema apresenta os registros correspondentes e o gráfico de evolução das notas por competência entre rodadas comparáveis.
5. O ator consulta um registro ou ponto do gráfico; o sistema apresenta os detalhes permitidos.

**Extensões**

- 1a. Pessoa fora do escopo de acesso: o sistema recusa a consulta.
- 3a. Nenhum registro corresponde aos filtros: o sistema apresenta resultado vazio.
- 4a. Não há rodadas comparáveis suficientes: o sistema informa a ausência de dados para comparação, sem produzir gráfico enganoso.
- 5a. Respostas de pares anônimos seguem RNF24; seus autores não são revelados nos resultados.

**Protótipo:** Figura 5.2-16, histórico e evolução. A figura mostra o perfil do gestor; a consulta pelo RH não está representada por uma tela própria.

### Protótipos de IHC (PIhc)

As figuras associam os protótipos aos casos de uso; uma tela pode apoiar mais de um caso. São representações estáticas e não comprovam validações, controle de acesso ou comportamento em execução. As versões revisadas preservam os prints originais. Os avisos direcionam ao canal de denúncias da organização; o endereço efetivo desse canal deve ser fornecido pela organização na implantação.

![Figura 5.2-2 — UC01 — Login](../prototipo/01-tela-de-login.png){width=95%}

![Figura 5.2-3 — UC02 — Usuários e times](../prototipo/14-tela-de-usuarios-e-times-rh.jpg){width=95%}

![Figura 5.2-4 — UC03 — Competências e cargos](../prototipo/15-tela-de-competencias-rh.jpg){width=95%}

![Figura 5.2-5 — UC04 — Dar feedback no computador](../prototipo/03-dar-feedback-revisado.png){width=95%}

![Figura 5.2-6 — UC04 — Dar feedback no celular](../prototipo/04-feedback-celular-revisado.png){width=95%}

![Figura 5.2-7 — UC04 e UC05 — Feedback recebido](../prototipo/05-tela-de-feedback-recebido.jpg){width=95%}

![Figura 5.2-8 — UC05 — Meu desenvolvimento](../prototipo/02-desenvolvimento-revisado.png){width=95%}

![Figura 5.2-9 — UC06 — Agendar conversa](../prototipo/08-agendar-conversa-revisado.png){width=95%}

![Figura 5.2-10 — UC07 — Novo plano de ação](../prototipo/06-novo-plano-revisado.png){width=95%}

![Figura 5.2-11 — UC07 — Plano de ação](../prototipo/07-plano-acao-revisado.png){width=95%}

![Figura 5.2-12 — UC08 — Nova rodada de avaliação](../prototipo/10-nova-rodada-revisado.png){width=95%}

![Figura 5.2-13 — UC08 — Resultado da rodada](../prototipo/12-resultado-rodada-revisado.png){width=95%}

![Figura 5.2-14 — UC09 — Responder rodada](../prototipo/11-responder-rodada-revisado.png){width=95%}

![Figura 5.2-15 — UC10 — Meu time](../prototipo/09-tela-de-meu-time.jpg){width=95%}

![Figura 5.2-16 — UC11 — Histórico e evolução](../prototipo/13-historico-evolucao-revisado.png){width=95%}

![Figura 5.2-17 — UC04 — Confirmação de envio do feedback](../prototipo/16-confirmacao-feedback.png){width=95%}

![Figura 5.2-18 — UC09 — Confirmação de envio das respostas](../prototipo/17-confirmacao-rodada.png){width=95%}
