# Seção 4 — Descrição do ambiente operacional

Disciplina: Domínios de Software — UFG, Engenharia de Software — semestre 2026/2.
Tarefa: Parte III — Arquitetura e Desenho Detalhado.
Sistema: aplicação web de feedback e desenvolvimento de competências.

| Campo | Valor |
|---|---|
| Identificador | SECAO-04 |
| Versão | 0.2 |
| Data | 01/12/2026 |
| Revisor | Todos os integrantes |
| Situação | Revisada |
| Público | Equipe de desenvolvimento, mantenedores e avaliadores da disciplina |

Este item explica o ambiente em que o sistema executa e o processamento de uma requisição, do acionamento no navegador até a tela resultante. Os diagramas formais de implantação, pacotes e componentes permanecem na seção 5. As decisões da Tabela 4.7 precisam aparecer lá sem conflito.

O nome `feedback.exemplo.br` é ilustrativo. Não é um endereço implantado. Os trechos HTTP estão na forma textual da versão 1.1 para leitura. Se o navegador negociar HTTP/2, a semântica de método, caminho, cabeçalho e código de status permanece a mesma; muda a representação binária na rede (FIELDING; NOTTINGHAM; RESCHKE, 2022; FIELDING; NOTTINGHAM, 2022; THOMSON; BENFIELD, 2022).

## 4.1 Delimitação

O sistema é usado no navegador, em computador ou celular, em português, com acesso autenticado e comunicação cifrada em produção (Lista geral, RNF01 e RNF03; IEEE 830, RI03). Não há aplicativo nativo nem integração obrigatória com sistema de RH. Não há API pública: a API HTTP/JSON existe só para a interface do próprio sistema, na mesma origem (MEC03).

Três perfis usam o mesmo ambiente: Colaborador, Gestor e RH (RF01). O que muda entre eles é a autorização aplicada no servidor a cada operação (RN04), não o caminho de rede.

Há dois usos da palavra sessão, e este item não os mistura:

- **Sessão HTTP** é o estado de autenticação mantido entre requisições. É o assunto da seção 4.5.
- **Conversa de feedback** é o compromisso de data e hora entre emissor e receptor (RF11). É um registro de negócio no banco. Não autentica ninguém e não substitui o cookie de sessão.

O exemplo condutor é o UC04, registrar um feedback informal, feito por uma pessoa já autenticada no UC01. O envio precisa de fato obrigatório (RN01), torna-se imutável (RN02) e fica visível só para receptor, emissor, gestor do receptor e RH (RN04). Data e emissor são preenchidos pelo servidor (RF06).

## 4.2 Softwares de apoio e o papel de cada um

A Figura 4.1 separa quem interage, quem fala HTTP com o navegador e quem aplica a regra de negócio. A pessoa não abre conexão com o banco nem com o processo da aplicação.

```mermaid
flowchart TB
    pessoa[Pessoa usuária]
    nav[Navegador]
    dns[Resolvedor de nomes]
    web[Servidor web]
    app[Servidor de aplicação]
    sgbd[(SGBD relacional)]
    pessoa -->|clique, teclado ou URL| nav
    nav -->|consulta o nome| dns
    nav -->|HTTPS na porta 443| web
    web -->|arquivo estático| nav
    web -->|HTTP na rede interna| app
    app -->|transação| sgbd
```

Figura 4.1 — Softwares do ambiente operacional e o sentido de cada comunicação. O navegador só fala com o resolvedor de nomes e com o servidor web. O SGBD só é alcançado pelo servidor de aplicação.

Tabela 4.1 — Papel de cada software no processamento de uma requisição.

| Software | Função neste sistema | Resultado que produz | O que não faz |
|---|---|---|---|
| Navegador | Cliente HTTP. Carrega os arquivos da interface (HTML, CSS e o script compilado do TypeScript) e executa a interface, que chama a API com JSON. Guarda o cookie de sessão sem deixá-lo legível ao script da página. | Requisição HTTP enviada; tela desenhada a partir do JSON recebido | Não decide se o fato é válido, não grava feedback e não escolhe o perfil |
| Resolvedor de nomes (DNS) | Traduz `feedback.exemplo.br` em endereço IP antes da conexão | Endereço para o qual o navegador abre a conexão | Não vê URL completa, cookie nem corpo do feedback |
| Servidor web | Único processo exposto na rede. Termina o TLS, atende arquivo estático e encaminha o resto ao servidor de aplicação | Bytes cifrados na ida e na volta; arquivo estático sem passar pela regra de negócio; requisição interna quando o caminho é da aplicação | Não aplica RN01, RN02 ou RN04 |
| Servidor de aplicação | Lê a requisição já decifrada, recupera a sessão, autoriza, valida, executa a operação em transação e monta a resposta | Código de status, cabeçalhos e corpo em JSON (dados pedidos, registro criado ou erro); gravação confirmada ou desfeita | Não desenha pixels e não é acessível direto pelo navegador |
| SGBD relacional | Persiste usuários, feedbacks, rodadas, planos e o registro da sessão HTTP | Linhas confirmadas na transação, ou o estado anterior se a transação for desfeita | Não autentica a conexão HTTPS e não monta a resposta |

A separação atende a modularidade pedida para as regras de negócio: a interface não é o lugar onde a regra vale (Especificação suplementar, RNF26). O navegador pode ser contornado por uma ferramenta que envie HTTP direto. Por isso autenticação e autorização são revalidadas no servidor em toda operação, inclusive quando alguém informa o identificador de um registro alheio (Especificação suplementar, RNF21; IEEE 830, seção 3.4, requisito de segurança). O número RNF01 não é usado aqui de propósito: na lista geral ele designa a plataforma responsiva, e na IEEE 830 designa outro requisito.

### 4.2.1 Navegador

O navegador é o cliente previsto. A compatibilidade exigida cobre Chrome, Firefox, Edge e Safari, nas duas versões mais recentes de cada um (Especificação suplementar, RNF13). A mesma interface serve larguras de 360 px a 1.440 px (RNF01). Não se assume tela grande nem mouse: os fluxos de preenchimento precisam funcionar por teclado, com rótulo nos campos (RNF06).

Funções usadas no processamento:

1. Interpreta a URL (esquema `https`, hospedeiro, caminho e consulta).
2. Consulta o cache de nomes e, se preciso, o DNS.
3. Abre ou reaproveita a conexão TCP e a sessão TLS com o servidor web.
4. Envia a requisição com o cookie de sessão, quando existir e as regras do cookie permitirem.
5. No primeiro acesso, pede o HTML de entrada e o CSS, o script e as imagens que ele cita. Depois disso, a troca de tela acontece no próprio navegador, e só os dados vão e voltam pela API.
6. Constrói a árvore do documento, aplica o estilo e executa o script da interface, que monta cada tela a partir do JSON.
7. Mostra erro de validação junto do campo, sem apagar o que já foi digitado (Especificação suplementar, RNF17).

O texto de feedback é tratado como conteúdo. A interface o insere na tela como texto, nunca como HTML. Essa regra já está no dicionário de dados e evita que um comentário altere a tela de quem o lê.

### 4.2.2 Servidor web

O servidor web adotado nesta seção é o Nginx, na função de terminação TLS e proxy reverso. Outro servidor com as mesmas funções (por exemplo, Apache HTTP Server) preservaria o ciclo descrito aqui. A escolha concreta fica registrada para o diagrama de implantação não ficar genérico.

Na chegada de cada requisição ele:

1. Completa o TLS com o navegador. Em produção só há HTTPS (RNF03, RI03). TLS 1.2 é o mínimo; a preferência é TLS 1.3 (RESCORLA, 2018).
2. Rejeita HTTP puro na porta 80 com redirecionamento permanente para HTTPS, para que um endereço antigo não circule senha nem cookie em claro.
3. Classifica o caminho:
   - caminhos fora de `/api/`: lê o arquivo da interface no próprio contêiner e responde, sem chamar a aplicação;
   - caminhos `/api/`: encaminha método, caminho, consulta, cabeçalhos permitidos e corpo ao servidor de aplicação, que só é alcançável pela rede interna dos contêineres (neste desenho, `aplicacao:8080`, o nome do contêiner do servidor de aplicação no arquivo de composição, MEC15).
4. Acrescenta, nesse encaminhamento, o protocolo original visto pelo cliente. O processo da aplicação só confia nesse dado porque não está exposto à internet. Um cabeçalho equivalente vindo direto do cliente seria ignorado.
5. Devolve ao navegador a resposta da aplicação, podendo comprimir o corpo. Não cacheia resposta autenticada da API.

Arquivos estáticos são o HTML de entrada, a folha de estilo, o script compilado da interface e as imagens de apoio. São os mesmos para todos os perfis e não contêm dado de negócio. O que depende de quem está autenticado (feedbacks, painéis, rodadas) só chega pela API, depois da autorização.

### 4.2.3 Servidor de aplicação

O servidor de aplicação é o processo que executa o sistema. O back-end é escrito em Java (Seção 5.1); o framework ainda não foi fixado. Esta seção fixa o contrato de execução, que independe dessa escolha:

1. Recebe HTTP do servidor web, nunca TLS direto do navegador.
2. Identifica a operação pelo método e pelo caminho.
3. Carrega a sessão a partir do cookie, se houver.
4. Recarrega do SGBD o usuário, o perfil e a situação ativo ou inativo. O perfil gravado no cookie não seria fonte suficiente: a desativação da conta tem de valer na requisição seguinte (RF02).
5. Autoriza conforme RN04. Falta de sessão produz o mesmo resultado de login. Sessão válida sem permissão produz recusa, sem revelar o conteúdo.
6. Valida a entrada. A regra de negócio roda em transação. Falha no meio desfaz a gravação (Especificação suplementar, RNF19).
7. Monta a resposta JSON e o código de status. Registra log técnico sem texto de feedback, comentário ou senha (Especificação suplementar, RNF28).

A tela é montada no navegador. O servidor de aplicação devolve só dados em JSON, e a interface os coloca em telas com rótulos, navegáveis por teclado (RNF05 e RNF06). Essa divisão segue o MEC03: a API é a fronteira única em que autenticação, autorização e validação acontecem.

### 4.2.4 Demais softwares de apoio

O **resolvedor DNS** entra só na abertura da conexão, ou quando o cache do navegador expira. Ele devolve o endereço do servidor web. Não há outro nome a resolver durante o uso normal: a versão atual não chama sistema externo de RH.

O **SGBD relacional** guarda o estado durável. O produto adotado é o PostgreSQL 16 (Seção 5.4). A escolha não altera o ciclo HTTP; altera apenas o software que confirma a transação. O registro da sessão HTTP fica nesse mesmo SGBD, para não acrescentar um quarto serviço só para sessão. Com a meta de 50 usuários simultâneos (Especificação suplementar, RNF10), uma consulta de sessão por requisição cabe no desenho.

Relógio sincronizado entre aplicação e SGBD importa para a data do feedback (RNF04) e para a expiração da sessão. O horário exibido segue o fuso da organização; o instante persistido segue a convenção do dicionário.

## 4.3 Protocolo HTTP

HTTP é o protocolo de aplicação entre navegador e servidor web. A versão de semântica usada como referência é a RFC 9110. A propriedade que organiza o resto da seção é esta: cada requisição é independente. O servidor não reconhece a pessoa pelo fato de ela ter chamado antes, a menos que a própria requisição traga um identificador de sessão (seção 4.5).

### 4.3.1 Estrutura da requisição

Uma requisição HTTP/1.1 tem quatro partes (FIELDING; NOTTINGHAM, 2022):

1. Linha inicial: método, espaço, alvo, espaço, versão. Exemplo: `POST /api/feedbacks HTTP/1.1`.
2. Cabeçalhos, um por linha, no formato nome, dois-pontos e valor.
3. Uma linha em branco.
4. Corpo, obrigatório apenas quando a operação envia dados, como o envio de um feedback.

O alvo contém o caminho e, quando há filtro, a consulta. Em “histórico de um colaborador no último semestre”, o filtro de período, tipo e competência (RF22) vai na consulta do `GET`, porque é leitura. O texto do feedback não vai na consulta: iria parar em histórico de navegação, log de proxy e cabeçalho `Referer`.

### 4.3.2 Estrutura da resposta

A resposta tem:

1. Linha de status: versão, código numérico e razão. Exemplo: `HTTP/1.1 201 Created`.
2. Cabeçalhos.
3. Linha em branco.
4. Corpo, quando houver. Nas respostas da API, o corpo é JSON: os dados pedidos, o registro criado ou a descrição do erro.

O código numérico é a decisão da aplicação. O texto da razão não é o que o navegador usa para decidir o próximo passo.

### 4.3.3 Métodos usados

O método declara a intenção. O servidor não trata um `GET` como gravação. Pré-busca e atualização de página são comuns no navegador; se o envio do feedback fosse um `GET`, uma dessas ações poderia gravar um feedback sem novo gesto da pessoa.

Tabela 4.2 — Métodos HTTP e o uso neste sistema.

| Método | Propriedade usada | Uso no sistema | Exemplo |
|---|---|---|---|
| GET | Seguro e idempotente: só lê | Carregar a interface, listar, filtrar, abrir painel | `GET /`, `GET /api/paineis/meu-desenvolvimento`, `GET /api/historico?periodo=2026-1` |
| POST | Cria; repetir pode repetir o efeito | Login, enviar feedback, comentar, abrir rodada, enviar respostas, encerrar plano, sair | `POST /api/sessao`, `POST /api/feedbacks`, `POST /api/rodadas/{id}/envio`, `POST /api/sessao/encerramento` |
| PUT | Substitui; idempotente | Gravar a nota de uma avaliação de rodada, ligar competência a cargo | `PUT /api/rodadas/{id}/avaliacoes/{idAval}` |
| PATCH | Altera parte do registro | Editar usuário, desativar usuário, editar ação de plano, marcar notificação como lida | `PATCH /api/usuarios/{id}` |
| HEAD | Como o GET, sem corpo | Não é necessário à interface | — |
| OPTIONS | Pergunta capacidades | Não é necessário; não há API pública | — |

A especificação não pede exclusão física; por isso a API não oferece `DELETE`. Desativar usuário é um `PATCH` no campo `ativo`. Comentário em feedback já enviado é inclusão (`POST /api/feedbacks/{id}/comentarios`), não alteração do texto original (RN02).

Enviar a avaliação de uma rodada (RF17) é o `POST /api/rodadas/{id}/envio`, com uma diferença de efeito: o servidor só confirma se todas as respostas obrigatórias estiverem válidas, e confirma tudo numa transação só (RNF19 da especificação suplementar).

### 4.3.4 Cabeçalhos relevantes

Tabela 4.3 — Cabeçalhos que participam do processamento.

| Cabeçalho | Na ida ou na volta | Função no sistema |
|---|---|---|
| `Host` | Ida | Identifica o sítio virtual atendido pelo servidor web |
| `Cookie` | Ida | Leva o identificador opaco da sessão, depois do login |
| `Content-Type` | Ida | `application/json` no login, no feedback e nos demais comandos |
| `Content-Length` | Ida e volta | Tamanho do corpo |
| `Accept` | Ida | `application/json` nas chamadas à API; `text/html` só no carregamento da interface |
| `Accept-Language` | Ida | `pt-BR`; a interface já é gerada em português (RNF05) |
| `Origin` | Ida, nos comandos | Origem da chamada; a aplicação recusa comando de outra origem |
| `X-CSRF-Token` | Ida, em POST, PUT e PATCH | Token anti-CSRF recebido no login; sem ele ou com valor diferente, a resposta é 403 |
| `Set-Cookie` | Volta | Cria ou encerra o cookie de sessão |
| `Location` | Volta | Endereço do registro criado, junto com o 201 |
| `Cache-Control` | Volta | `no-store` em toda resposta autenticada da API e na resposta do login, para que feedback e senha não fiquem em cache compartilhado |
| `Content-Type` | Volta | `application/json; charset=utf-8` na API; tipo do arquivo nos estáticos |
| `X-Content-Type-Options: nosniff` | Volta | Impede o navegador de reinterpretar o tipo do corpo |

O cookie de sessão é emitido com os atributos `HttpOnly`, `Secure`, `SameSite=Lax` e `Path=/` (BARTH, 2011). `HttpOnly` impede que o script da página leia o identificador. `Secure` o restringe a HTTPS. `SameSite=Lax` faz com que um POST vindo de outro sítio não leve o cookie. `Path=/` vale para toda a aplicação, porque o perfil autenticado circula por mais de um caminho.

### 4.3.5 Códigos de status

Tabela 4.4 — Códigos usados e o fato do domínio que os produz.

| Código | Significado no protocolo | Quando ocorre aqui | O que a pessoa vê |
|---|---|---|---|
| 200 | Sucesso com corpo | Consulta autorizada; login aceito | Os dados na tela |
| 201 | Registro criado | Feedback gravado; rodada aberta; plano criado | A confirmação e o registro criado |
| 400 | A requisição é malformada | Corpo ausente, JSON inválido ou tipo de conteúdo inesperado | Mensagem genérica de falha, sem gravar |
| 401 | Falta autenticação | Sem sessão, sessão expirada ou credencial recusada | Tela de login, ou o mesmo aviso de falha de entrada |
| 403 | Autenticado, sem permissão | Colaborador chama rota de cadastro do RH; alguém pede feedback fora de RN04; comando sem o token anti-CSRF | Aviso de acesso recusado, sem o conteúdo |
| 404 | O recurso não existe no caminho | Registro ou rota inexistente | Aviso de registro inexistente |
| 409 | Conflito com o estado atual | Segundo envio das respostas de uma rodada já enviada | Aviso de que a operação já foi concluída, sem segunda gravação |
| 422 | O conteúdo é compreensível, mas viola regra | Fato em branco; nota fora de 1 a 5; receptor inativo | A tela marca o campo e o motivo, sem apagar o texto já digitado |
| 500 | Falha interna | Erro não previsto | Aviso genérico; a transação é desfeita |
| 503 | Indisponível | Aplicação ou SGBD fora do ar | Aviso de indisponibilidade, servido pelo servidor web |

Credencial inválida e conta bloqueada depois de cinco tentativas (Especificação suplementar, RNF23) respondem ambas com 401 e o mesmo texto: “E-mail ou senha inválidos.” O log do servidor distingue as causas. Códigos ou frases diferentes na tela informariam a quem tenta várias contas se o e-mail existe e se já está bloqueado.

Como a interface roda no navegador e recebe JSON, não há redirecionamento depois de um comando. O 201 devolve o registro criado, e a própria interface troca de tela. Atualizar a página recarrega a interface e repete só requisições `GET`, então não reenvia o feedback.

## 4.4 Ciclo completo de uma requisição

O ciclo abaixo é o primeiro acesso autenticado que grava alguma coisa: Ana, colaboradora já cadastrada, envia um feedback positivo para Bruno. Antes disso, a conexão pode já existir e ser reaproveitada. A interface já foi carregada no login (seção 4.6), então os arquivos estáticos não são pedidos de novo. DNS, TCP e TLS não se repetem enquanto a conexão persistente seguir aberta. O que se repete em toda invocação é o trecho HTTP, do passo 5 em diante.

```mermaid
sequenceDiagram
    actor Ana
    participant Nav as Navegador
    participant DNS as DNS
    participant Web as Servidor web
    participant App as Servidor de aplicação
    participant BD as SGBD
    Ana->>Nav: Confirmar envio
    Nav->>DNS: feedback.exemplo.br
    DNS-->>Nav: endereço IP
    Nav->>Web: TCP e TLS
    Nav->>Web: POST /api/feedbacks (JSON)
    Web->>App: HTTP interno
    App->>BD: sessão, perfil e transação
    BD-->>App: confirmação
    App-->>Web: 201 JSON
    Web-->>Nav: 201 JSON
    Nav-->>Ana: Tela confirmada
```

Figura 4.2 — Ciclo do envio de um feedback, do gesto de Ana até a tela. Os arquivos da interface já estavam carregados; só o JSON vai e volta.

### Passo 1 — Ação no navegador

Ana está na tela única de feedback (RF06), aberta pela interface sem carregar outra página. Receptor, tipo, fato, texto e competência opcional estão preenchidos. Ela aciona “Enviar”, a interface mostra o resumo do que será gravado (MEC17) e ela confirma. A interface monta um `POST /api/feedbacks` com o corpo em JSON e o cabeçalho `X-CSRF-Token` recebido no login; o navegador acrescenta o cookie de sessão (seção 4.5). Ainda não existe feedback gravado.

### Passo 2 — Resolução de nome

O navegador precisa do endereço de `feedback.exemplo.br`. Consulta, nesta ordem, o próprio cache e o resolvedor configurado no sistema operacional. O resolvedor percorre a hierarquia DNS se também não tiver a resposta em cache (MOCKAPETRIS, 1987a, 1987b). O resultado é um endereço IP do servidor web, possivelmente escolhido entre os registros retornados.

O DNS não recebe o caminho `/api/feedbacks` nem o fato descrito por Ana. Uma falha neste passo encerra o ciclo no navegador, com aviso de que o nome não foi encontrado. Servidor web e aplicação não são invocados.

### Passo 3 — Conexão de transporte

O navegador abre TCP com o endereço obtido, na porta 443. A abertura é o cumprimento de três vias: o cliente pede sincronismo, o servidor aceita e confirma, o cliente confirma. Só então há conexão capaz de carregar bytes em ordem. Se a conexão do acesso anterior ainda estiver aberta, este passo é pulado.

### Passo 4 — Canal cifrado

Sobre o TCP, navegador e servidor web fazem o aperto de mão TLS. O servidor apresenta o certificado do nome `feedback.exemplo.br`. O navegador confere a cadeia até uma autoridade em que confia, o nome e o prazo. Os dois derivam chaves de sessão. A partir daí o HTTP viaja cifrado (RESCORLA, 2018).

Certificado inválido, nome trocado ou prazo vencido interrompe o ciclo antes de qualquer `POST`. A senha do login e o texto do feedback não chegam a sair do navegador. Isso é o atendimento de RNF03 na prática, não só a presença do esquema `https` na URL.

### Passo 5 — Envio da requisição

Com o canal pronto, o navegador envia a requisição. Em forma legível:

```http
POST /api/feedbacks HTTP/1.1
Host: feedback.exemplo.br
Content-Type: application/json
Content-Length: 234
Origin: https://feedback.exemplo.br
Cookie: SF_SESSAO=7f3c9a2e0b1846d5a1c44e90
X-CSRF-Token: c4e8b1d07a
Accept: application/json

{"id_receptor":"3f6a1c2e-9b7d-4e51-8a20-6c4d2b9e1f07","tipo":"POSITIVO","fato":"Entregou o relatório em 12/11 antes do prazo","texto":"O relatório antecipado destravou o time","id_competencia":"a91c0e4b-2d38-4f6a-b7e5-0c1d9f8a3b26"}
```

Os valores do cookie, do token e dos identificadores são fictícios. A senha de Ana não aparece: o login já ocorreu. O corpo traz o que ela digitou, ainda sem data e sem emissor. Esses dois campos o servidor calcula (RF06, RNF04).

### Passo 6 — Classificação no servidor web

O Nginx termina o TLS, reconhece o prefixo `/api/` e abre HTTP para `aplicacao:8080`, na rede interna dos contêineres. Encaminha método, caminho, cabeçalhos e corpo. Acrescenta o fato de a requisição original ter sido HTTPS. Não lê o fato do feedback para tomar decisão.

Se o processo da aplicação não responder, o Nginx devolve 503. Nada é gravado, porque a transação nem começou.

### Passo 7 — Processamento no servidor de aplicação

A aplicação executa, nesta ordem, e cada etapa tem um resultado observável:

1. **Leitura.** Interpreta método, caminho e corpo. JSON ilegível produz 400 e para.
2. **Sessão.** Busca `SF_SESSAO` no SGBD. Ausente, expirada ou desconhecida produz 401, e a interface leva Ana ao login. Nenhuma linha de feedback é escrita.
3. **Conta.** Lê a usuária dona da sessão. Conta inativa produz 401, e a sessão é invalidada. A desativação feita pelo RH passa a valer sem esperar o cookie vencer (RF02).
4. **Conferência da origem.** Confere `Origin` e compara o cabeçalho `X-CSRF-Token` com o token guardado na sessão no login. Falha produz 403. Isso impede que outro sítio envie um comando usando o navegador já autenticado de Ana (OWASP, 2026a).
5. **Autorização.** Enviar feedback é permitido a Colaborador e a Gestor. A consulta que monta a lista de receptores já restringiu quem pode ser escolhido. Se o receptor não estiver ativo, a resposta é 422.
6. **Validação.** Fato vazio ou só com espaços viola RN01 e produz 422 com o campo e o motivo; a interface mantém o que foi digitado. Tipo fora de positivo ou construtivo também produz 422. Competência em branco é aceita (RF06).
7. **Envio repetido.** A interface desativa o botão depois da confirmação, para que um duplo clique não gere dois envios. Nas respostas de rodada, a chave única no banco recusa a segunda gravação com 409 (MEC10).
8. **Transação.** Insere o feedback com emissor igual à usuária da sessão, receptor, tipo, fato, texto, competência se houver, e o instante do servidor. Registra autor e instante para rastreabilidade (RNF04). Confirma a transação. Só então o feedback passa a ser imutável (RN02).
9. **Notificação.** Na mesma transação, registra a notificação de Bruno na plataforma (RF09). Não há envio de e-mail nesta versão.
10. **Resposta.** Monta `201` com o identificador e o tipo do feedback criado, em JSON. O log técnico leva o identificador da operação e o código produzido, sem o fato e sem o texto (Especificação suplementar, RNF28).

Qualquer falha entre o início e a confirmação desfaz a transação. O resultado visível é 500, e a garantia mínima do UC04 se mantém: não fica feedback pela metade.

### Passo 8 — Geração e retorno da resposta

```http
HTTP/1.1 201 Created
Location: /api/feedbacks/8d2f0c7a-4b19-4e0a-9c33-1a6e5b7d90f2
Content-Type: application/json; charset=utf-8
Cache-Control: no-store

{"id":"8d2f0c7a-4b19-4e0a-9c33-1a6e5b7d90f2","tipo":"POSITIVO"}
```

O servidor web devolve esses bytes no canal TLS. Para abrir o feedback depois, a interface faz `GET /api/feedbacks/{id}`, que repete sessão, autorização e a regra de visibilidade. Ana é a emissora, então RN04 permite a leitura. Bruno também poderia ver, porque é o receptor. Uma terceira pessoa, fora do gestor de Bruno e do RH, receberia 403, mesmo com o identificador em mãos.

### Passo 9 — Renderização

A interface lê o 201 e troca a tela sem recarregar a página: mostra a confirmação e, se o feedback fosse construtivo, ofereceria “Criar plano de ação” (RF10). O HTML, o CSS e o script dessa tela vieram no primeiro acesso, servidos pelo servidor web sem passar pela aplicação e sem consultar sessão de negócio. Em seguida o navegador calcula o layout, inclusive na largura de um celular (RNF01), associa os rótulos aos campos (RNF06) e apresenta a confirmação. A renderização termina no cliente. Nenhum software do servidor “desenha” a tela; eles produzem a representação que o navegador desenha.

## 4.5 Sessão HTTP e manutenção de estado

### 4.5.1 Por que a sessão existe

O protocolo não carrega, de uma requisição para a outra, a identidade de Ana (FIELDING; NOTTINGHAM; RESCHKE, 2022). Sem um mecanismo adicional, o `POST /api/feedbacks` chegaria anônimo e o servidor não poderia preencher o emissor nem aplicar RN04.

O mecanismo desta seção é sessão no servidor identificada por cookie (BARTH, 2011; OWASP, 2026b):

- No login bem-sucedido, a aplicação cria um registro de sessão no SGBD e manda o identificador só no `Set-Cookie`.
- O identificador é opaco e aleatório. Não é o e-mail, não é o perfil e não é um número sequencial de usuário.
- A cada requisição seguinte o navegador devolve o cookie. A aplicação lê o registro, recarrega a conta e só então executa a operação.
- O registro guarda: identificador da sessão, identificador da conta, instante de criação, instante do último uso, instante de expiração e o token anti-CSRF.
- O registro não guarda senha, fato, texto de feedback nem lista de permissões copiada. O perfil é lido da conta a cada requisição.

Guardar o perfil só dentro de um token auto contido no navegador atrasaria o efeito da desativação e da troca de perfil feitas pelo RH. Qualquer desenho desse tipo precisaria, ainda assim, de uma consulta ao servidor para revogar o token. A fonte autoritativa já fica, então, no servidor.

### 4.5.2 Ciclo de vida da sessão

**Criação, no UC01.** Sem sessão, a interface mostra a tela de login. `POST /api/sessao` envia e-mail e senha em JSON, sob HTTPS. A aplicação localiza a conta ativa, confere a senha com Argon2id (MEC05) e, se conferir, invalida qualquer sessão anterior daquele login ainda aberta no mesmo navegador, grava a sessão nova e responde:

```http
HTTP/1.1 200 OK
Set-Cookie: SF_SESSAO=7f3c9a2e0b1846d5a1c44e90; HttpOnly; Secure; SameSite=Lax; Path=/; Max-Age=28800
Content-Type: application/json; charset=utf-8
Cache-Control: no-store

{"perfil":"COLABORADOR","token_csrf":"c4e8b1d07a"}
```

Trocar o identificador no momento do login evita fixação de sessão: um identificador que o navegador já tivesse antes da senha ser aceita deixa de valer (OWASP, 2026b). O destino do Colaborador é “Meu desenvolvimento” (RF20). O do Gestor é “Meu time” (RF21). O do RH é a área de cadastros. A interface escolhe a tela a partir do perfil devolvido; como o servidor autoriza cada chamada, abrir outra tela não dá acesso a dados de outro perfil.

**Uso.** Cada operação de negócio repete os passos 2 a 5 da seção 4.4. A sessão prova quem chama. Não prova, sozinha, que essa pessoa pode ver aquele feedback.

**Expiração.** Parâmetros de projeto, a validar com a equipe: 30 minutos sem uso, ou no máximo 8 horas desde o login. O `Max-Age` do exemplo acompanha o limite absoluto de 8 horas. Expirada, a sessão é recusada com 401 e a interface volta ao login. Trabalho já gravado no SGBD não se perde. Rascunho de avaliação de rodada, quando existir, está no banco, não no cookie, e continua disponível no próximo login dentro do prazo da rodada.

**Saída.** `POST /api/sessao/encerramento` apaga o registro no SGBD e envia `Set-Cookie` com prazo vencido, para o navegador descartar o identificador. Um cookie antigo deixa de abrir tela.

**Bloqueio de credencial.** Após cinco senhas erradas consecutivas na mesma conta, a conta fica temporariamente impedida de abrir sessão nova (RNF23). A resposta visível permanece a do 401 genérico.

### 4.5.3 Onde cada estado mora

Tabela 4.5 — Estados do sistema e o lugar em que são mantidos.

| Estado | Onde vive | Duração | Exemplo |
|---|---|---|---|
| Conta autenticada | SGBD, apontada pelo cookie | Até sair, expirar ou a conta ser desativada | Ana permanece a emissora em vários POST |
| Token anti-CSRF | Registro da sessão e memória da interface | Até sair ou expirar | Cabeçalho `X-CSRF-Token` de cada comando |
| Resposta de rodada enviada | SGBD, com chave única | Definitiva | Segundo envio recebe 409 |
| Campos ainda não enviados | Memória do navegador, na tela | Até enviar, cancelar ou fechar a tela | Fato digitado e ainda não gravado |
| Feedback, rodada, plano, notificação | SGBD | Conforme as regras de retenção e de imutabilidade | O feedback depois do 201 |
| Filtro de histórico | Consulta da URL no GET à API | Uma requisição | Período e competência em RF22 |
| Permissão | Calculada no servidor a cada requisição, a partir da conta e de RN04 | Uma requisição | Gestor de outro time recebe 403 |

Cancelar o formulário antes do envio descarta só o estado do navegador. Não há o que desfazer no SGBD (fluxo alternativo do UC04).

O que não é estado de autorização: o perfil guardado pela interface para montar o menu, ou o identificador de um registro de outra pessoa. Qualquer um desses pode ser alterado no cliente. A requisição seguinte continua passando pela autorização do servidor.

### 4.5.4 O que a sessão não é

A conversa agendada no RF11 tem data, hora e participante. É uma linha de negócio criada por um POST autenticado. Lembrar emissor e receptor na data combinada é outra operação, disparada pelo relógio da aplicação, e não pelo cookie. Essa operação também não amplia quem pode ler o feedback.

Compartilhar a URL de um feedback não compartilha a sessão. Quem abre o endereço no próprio navegador cai no login, ou recebe 403 se já estiver autenticado fora do conjunto definido em RN04.

## 4.6 Formas de invocação e o resultado em cada etapa

Invocar a aplicação, neste ambiente, é fazer uma requisição HTTP chegar ao servidor de aplicação. Há dois saltos: a pessoa, ou o próprio navegador, invoca o servidor web; o servidor web invoca a aplicação só quando o caminho não é estático.

Tabela 4.6 — Formas de invocação.

| Forma | Quem inicia | Como o servidor web invoca a aplicação | Exemplo | Resultado |
|---|---|---|---|---|
| Endereço digitado ou favorito | Pessoa | Não invoca a aplicação | `GET /` | 200 e o HTML de entrada; sem sessão, a interface mostra o login |
| Arquivo citado pela interface | Navegador, ao analisar o HTML | Não invoca a aplicação | `GET /estaticos/app.js` | 200 e o arquivo |
| Login | Pessoa | Proxy HTTP interno, com corpo | `POST /api/sessao` | 200, cookie e token anti-CSRF, ou 401 |
| Consulta pela interface | Pessoa, ao navegar | Proxy HTTP interno | `GET /api/paineis/meu-desenvolvimento` | 200 e o JSON do painel, ou 401 se a sessão não existir |
| Comando pela interface | Pessoa, ao confirmar | Proxy HTTP interno, com corpo | `POST /api/feedbacks` | 201 e registro confirmado, ou 422 sem registro |
| Reenvio das respostas de rodada | Pessoa ou navegador | Proxy HTTP interno | Segundo `POST /api/rodadas/{id}/envio` | 409 e uma única gravação |
| Registro alheio | Pessoa ou ferramenta | Proxy HTTP interno | `GET /api/feedbacks/{id}` de outro time | 403, sem o corpo do feedback |
| Saída | Pessoa | Proxy HTTP interno | `POST /api/sessao/encerramento` | Sessão apagada e cookie vencido |
| Serviço fora do ar | Qualquer forma anterior | A invocação interna falha | Qualquer caminho da aplicação | 503 gerado pelo servidor web |

A invocação interna é um proxy reverso: o Nginx abre uma requisição HTTP nova para o processo que já está em execução. Não se cria um processo do sistema operacional a cada clique, como faria o modelo antigo de CGI. Também não se embute a aplicação no processo do servidor web. O processo separado permite reiniciar a aplicação sem abandonar a terminação TLS, e impede acesso direto à porta 8080 a partir da rede externa.

Resultado por etapa, no envio bem-sucedido do feedback de Ana:

| Etapa | Resultado |
|---|---|
| Confirmação na tela | Requisição POST montada com JSON; banco intacto |
| DNS | Endereço IP do servidor web |
| TCP | Conexão na porta 443, ou reúso da conexão já aberta |
| TLS | Canal cifrado terminado no servidor web |
| Servidor web | Requisição HTTP interna, com o corpo íntegro |
| Sessão e conta | Identidade de Ana e perfil Colaborador recarregados |
| Validação | Entrada aceita, ou 422 com o campo e o motivo |
| Transação | Uma linha de feedback e uma notificação, confirmadas juntas |
| Resposta 201 | JSON com o identificador do feedback |
| Interface | Tela atualizada a partir do JSON, sem recarregar a página |
| Tela | Ana vê o feedback na lista dos que ela enviou; Bruno o verá no painel |

No login, as mesmas etapas de rede produzem outro resultado de aplicação: ou sessão nova, 200 com o perfil e a interface no painel do perfil, ou 401 sem `Set-Cookie` de sessão. A senha não é gravada. Só o verificador derivado dela já estava no SGBD, desde o cadastro feito pelo RH.

Na abertura de uma rodada com muitos participantes, a forma de invocação é o comando `POST /api/rodadas`. O resultado de negócio é outro: ou todas as avaliações previstas são geradas e a rodada muda de estado, ou a transação inteira é desfeita (RNF12 e RNF19 da especificação suplementar). O navegador recebe, respectivamente, 201 ou um erro. Não recebe uma rodada pela metade.

## 4.7 Rastreabilidade

Tabela 4.7 — Decisões deste item e o requisito que cada uma atende.

| Decisão | Atende | Efeito verificável |
|---|---|---|
| Uso exclusivo pelo navegador, sem aplicativo nativo | RNF01, RNF13 | Os fluxos da seção 4.4 e da Tabela 4.6 são HTTP de navegador |
| HTTPS com TLS terminado no servidor web | RNF03, RI03 | POST de login e de feedback só segue depois do TLS |
| Interface no navegador e API JSON na mesma origem (MEC03) | RNF05, RNF06, RNF17, RNF21 | 422 devolve o campo e o motivo; a interface mostra o erro junto do campo sem apagar o texto |
| Autorização em toda requisição, relendo a conta | RF01, RF02, RN04, RNF21 | 401 sem sessão; 403 fora de RN04; conta inativa perde a sessão na hora |
| Emissor e instante definidos no servidor | RF06, RNF04 | O corpo do POST não é a fonte desses dois dados |
| Transação única no envio e na abertura de rodada | RN02, RNF19, garantia mínima do UC04 | Falha produz 500 sem linha parcial; reenvio das respostas de rodada produz 409 |
| Cookie de sessão opaco, HttpOnly, Secure, SameSite=Lax | RNF03, RNF21 | O script da página não lê a sessão; comando de outra origem não traz o token anti-CSRF |
| Log sem conteúdo de feedback nem senha | Especificação suplementar, RNF28 | O passo 10 da seção 4.4 restringe o que é registrado |
| Resposta autenticada da API com `Cache-Control: no-store` | RNF03, RN04 | Resposta de feedback não fica em cache compartilhado |
| Arquivo estático sem passar pela aplicação | Separação da Tabela 4.1 | CSS não executa regra de negócio |

Os identificadores RF, RN e RNF sem outra indicação são os da Lista geral de requisitos, versão 0.3. Onde o número só existe na especificação suplementar ISO/IEC 25010, o texto diz isso. Os RF da IEEE 830 não são citados aqui, porque a numeração daquele arquivo não é a da lista geral. A exceção é RI03, identificador exclusivo daquele documento.

## 4.8 O que a seção 5 precisa preservar

Para o conjunto permanecer consistente:

- O diagrama de implantação mostra navegador, servidor web, servidor de aplicação e SGBD, com HTTPS só entre navegador e servidor web, e com o SGBD alcançável só pela aplicação.
- O envio de feedback, o login, a saída e a abertura de rodada aparecem como comandos `POST` na API, com a autorização no componente de aplicação, não no navegador.
- O cookie não vira atributo de negócio no modelo de dados conceitual. O registro de sessão é mecanismo de execução. Se for modelado, fica identificado como apoio operacional, separado de Feedback e de Conversa agendada.
- Nenhuma operação de caso de uso depende de API pública ou de integração com RH.

## Referências deste item

BARTH, A. *RFC 6265*: HTTP State Management Mechanism. IETF, 2011. Disponível em: https://www.rfc-editor.org/rfc/rfc6265. Acesso em: 29 nov. 2026.

FIELDING, R.; NOTTINGHAM, M. (ed.). *RFC 9112*: HTTP/1.1. IETF, 2022. Disponível em: https://www.rfc-editor.org/rfc/rfc9112. Acesso em: 29 nov. 2026.

FIELDING, R.; NOTTINGHAM, M.; RESCHKE, J. (ed.). *RFC 9110*: HTTP Semantics. IETF, 2022. Disponível em: https://www.rfc-editor.org/rfc/rfc9110. Acesso em: 29 nov. 2026.

MOCKAPETRIS, P. *RFC 1034*: Domain Names — Concepts and Facilities. IETF, 1987a. Disponível em: https://www.rfc-editor.org/rfc/rfc1034. Acesso em: 29 nov. 2026.

MOCKAPETRIS, P. *RFC 1035*: Domain Names — Implementation and Specification. IETF, 1987b. Disponível em: https://www.rfc-editor.org/rfc/rfc1035. Acesso em: 29 nov. 2026.

OWASP. Cross-Site Request Forgery Prevention Cheat Sheet. 2026a. Disponível em: https://cheatsheetseries.owasp.org/cheatsheets/Cross-Site_Request_Forgery_Prevention_Cheat_Sheet.html. Acesso em: 29 nov. 2026.

OWASP. Session Management Cheat Sheet. 2026b. Disponível em: https://cheatsheetseries.owasp.org/cheatsheets/Session_Management_Cheat_Sheet.html. Acesso em: 29 nov. 2026.

RESCORLA, E. *RFC 8446*: The Transport Layer Security (TLS) Protocol Version 1.3. IETF, 2018. Disponível em: https://www.rfc-editor.org/rfc/rfc8446. Acesso em: 29 nov. 2026.

THOMSON, M.; BENFIELD, C. (ed.). *RFC 9113*: HTTP/2. IETF, 2022. Disponível em: https://www.rfc-editor.org/rfc/rfc9113. Acesso em: 29 nov. 2026.

Documentos do próprio projeto citados no texto: Lista geral de requisitos (versão 0.3), especificação IEEE 830 (RI03 e a constatação de que linguagem e framework não estavam definidos), especificação suplementar ISO/IEC 25010, dicionário de dados e caso de uso UC04.

xAI. Grok, assistente de IA utilizado por meio do Cursor. Disponível em: https://x.ai/. Acesso em: 29 nov. 2026. Questão: Apêndice A deste item.

## Apêndice A — Questão submetida à ferramenta de IA

A minuta deste item foi redigida com apoio do Grok, da xAI, no Cursor, em 29 de novembro de 2026. A questão submetida foi:

> C:\Users\vitor\Downloads\Enunciado_Parte_III_Arquitetura_final_v2.pdf PESSOA 2 : Seção 4. Ambiente operacional web: browser, servidor web e de aplicação, HTTP, ciclo da requisição, sessões e formas de invocação.

A ferramenta leu o enunciado da Parte III e os artefatos já versionados do repositório (requisitos, caso de uso UC04, dicionário de dados e especificação suplementar) para situar o ciclo no sistema de feedback. A autoria e a responsabilidade pelo conteúdo permanecem com Vitoria Luz.
