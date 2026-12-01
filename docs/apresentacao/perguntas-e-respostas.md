# Perguntas e respostas para a apresentação

Sistema web de feedback e desenvolvimento de competências — Domínios de Software, Engenharia de Software, UFG.

Este roteiro reúne respostas com base na documentação disponível. As pendências indicam o que ainda precisa ser feito ou confirmado; não devem ser apresentadas como concluídas.

## 1. Como fizeram o levantamento dos requisitos?

**Resposta:** Começamos pela análise do enunciado e realizamos duas entrevistas. A primeira, com Adriana Silveira de Souza, ajudou a entender o processo de feedback, os atores e as necessidades. A segunda, com Nádia Decisão, trouxe a perspectiva de uma potencial usuária sobre a rotina, a usabilidade e a privacidade. Também preparamos um questionário e pesquisamos sistemas análogos em fontes públicas.

**Pendente:** incorporar os achados da segunda entrevista à lista de requisitos e à matriz de rastreabilidade. As aplicações do questionário não estão registradas.

**Fontes:** [lista geral](../requisitos/requisitos.md#2-fontes) e [matriz de rastreabilidade](../requisitos/matriz-de-rastreabilidade.md#2-fontes).

## 2. Como é o processo de negócio do feedback de vocês?

**Resposta:** O processo começa pela observação de um comportamento ou resultado e pelo registro de um fato. Depois, a pessoa comunica um feedback positivo ou construtivo. Quando há necessidade de desenvolvimento, gestor e colaborador combinam um plano de ação, acompanham o andamento em check-ins e, na data final, avaliam se houve melhora. Também há uma rodada formal em que participantes avaliam os colegas e fazem autoavaliação.

**Pendente:** ensaiar a explicação mostrando a diferença entre o processo atual, documentado em planilhas e conversas, e o processo proposto com o sistema.

**Fonte:** [processo de avaliação](../processos/bpmn-processo-avaliacao.md).

## 3. A entrevista foi comigo e com mais quem para levantar os requisitos?

**Resposta:** Além da entrevista com a professora Adriana Silveira de Souza, entrevistamos Nádia Decisão, identificada no registro como cliente potencial e usuária final. Com ela, conversamos sobre uso na rotina, planos de ação, notificações, privacidade e histórico.

**Pendente:** verificar se a data e outros dados de identificação ausentes da segunda entrevista são exigidos na entrega.

**Fonte:** [transcrição da segunda entrevista](../elicitacao/entrevista-02-transcricao.md#1-identificação).

## 4. Buscaram alguma literatura sobre o assunto?

**Resposta:** Consultamos referências de engenharia de software e arquitetura, como Larman e a ISO/IEC 25010, e pesquisamos material público sobre ferramentas de feedback. Ainda precisamos complementar o trabalho com literatura específica sobre feedback e avaliação de desempenho.

**Pendente:** buscar e registrar referências sobre o domínio de feedback, explicar o que foi aprendido e relacionar os achados aos requisitos.

**Fonte:** [referências](../documento-arquitetura/08-referencias.md).

## 5. Chegaram a fazer o questionário?

**Resposta:** Preparamos o instrumento de levantamento, mas as duas aplicações ainda não estão registradas. Portanto, ainda não usamos respostas de questionário para justificar os requisitos.

**Pendente:** aplicar o questionário às pessoas exigidas, guardar as respostas e elaborar uma síntese dos requisitos confirmados, acrescentados ou questionados.

**Fontes:** [instrumento](../elicitacao/questionario-elicitacao.md), [registro das aplicações](../elicitacao/questionarios.md) e [síntese](../elicitacao/sintese-questionarios.md).

## 6. Qual software utilizaram para fazer a avaliação?

**Resposta:** Pesquisamos Qualtrics 360, Lattice, Culture Amp, 15Five e Microsoft Viva Glint com base em material público. Ainda não temos registrado um teste prático aprofundado em uma dessas ferramentas.

**Pendente:** escolher um sistema análogo, comunicar a escolha à professora se necessário e registrar a avaliação realizada nele.

**Fonte:** [análise dos sistemas análogos](../elicitacao/analise-software-alternativos.md#sistemas-selecionados-e-critério).

## 7. Vocês levantaram nele os principais requisitos?

**Resposta:** Na pesquisa documental, identificamos capacidades comuns, como avaliação 360°, configuração de competências, permissões, anonimato, relatórios e acompanhamento da evolução. Ainda precisamos detalhar esses requisitos em um sistema análogo escolhido e relacioná-los à nossa lista atual.

**Pendente:** produzir uma tabela com funcionalidade observada, evidência, requisito correspondente e diferença em relação ao projeto.

**Fonte:** [matriz comparativa de análogos](../elicitacao/analise-software-alternativos.md#matriz-comparativa).

## 8. Quais funcionalidades vocês utilizaram?

**Resposta:** Até o que está documentado, não registramos uso prático das funcionalidades. Pesquisamos, em fontes públicas, recursos como ciclos de avaliação, autoavaliação, avaliação por pares, questionários, relatórios e planos de desenvolvimento.

**Pendente:** ao testar uma ferramenta, registrar quais funções realmente foram utilizadas, com prints ou anotações. Não apresentar recursos pesquisados como se tivessem sido testados.

**Fonte:** [pesquisa de funcionalidades](../elicitacao/analise-software-alternativos.md#pesquisa-dos-sistemas-análogos-funcionalidades).

## 9. O que é um feedback para vocês?

**Resposta:** Feedback é a comunicação de uma avaliação sobre um comportamento ou resultado, apoiada em fatos. Ele pode reconhecer algo positivo ou orientar uma melhoria. A avaliação é o julgamento; o feedback é a comunicação desse julgamento.

**Pendente:** alinhar essa definição com o modelo de domínio anterior, que também usa a palavra *feedback* para uma resposta de questionário.

**Fontes:** [entrevista 1](../elicitacao/entrevista-01-transcricao.md) e [modelo de domínio](../modelagem/dominio.md).

## 10. Chegaram a fazer uma descrição das atividades do sistema análogo?

**Resposta:** Fizemos uma descrição comparativa das funcionalidades dos sistemas pesquisados, mas ainda não documentamos em profundidade as atividades de uma ferramenta utilizada pela equipe.

**Pendente:** descrever um fluxo observado, por exemplo: configurar uma avaliação → escolher participantes → responder → encerrar o ciclo → consultar os resultados. Associar prints ou outras evidências aos passos.

**Fonte:** [análise dos análogos](../elicitacao/analise-software-alternativos.md).

## 11. Quais os requisitos não funcionais que vocês identificaram? Apenas as características.

**Resposta:** Organizamos os requisitos pelas seguintes características: adequação funcional, eficiência de desempenho, compatibilidade, capacidade de interação, confiabilidade, segurança, manutenibilidade, flexibilidade e segurança física.

**Pendente:** confirmar qual edição da ISO/IEC 25010 a disciplina utiliza. A organização acima segue a edição de 2023; os RNF novos ainda precisam ser incorporados à lista geral.

**Fonte:** [resumo por característica](../requisitos/especificacao-suplementar-iso25010.md#11-resumo-por-característica).

## 12. Dentro da capacidade de operação, quais características vocês documentaram e consideraram importantes?

**Resposta:** Na característica que chamamos de capacidade de interação, documentamos operabilidade, acessibilidade ou inclusividade, facilidade de reconhecer e aprender a interface, proteção contra erros e mensagens claras. Por exemplo: a aplicação deve funcionar em computador e celular, usar linguagem simples, permitir dar feedback em uma tela e pedir confirmação antes do envio.

**Pendente:** confirmar se a pergunta se refere à característica geral *capacidade de interação* ou especificamente à subcaracterística *operabilidade*. A documentação trata esses pontos como requisitos de qualidade.

**Fonte:** [capacidade de interação](../requisitos/especificacao-suplementar-iso25010.md#5-capacidade-de-interação).

## 13. O que é persistência de dados? Isso entra em qual requisito?

**Resposta:** Persistência é guardar os dados para que continuem disponíveis depois que o sistema é fechado ou reiniciado. No projeto, o banco de dados e os repositórios são a solução técnica para armazenar, por exemplo, feedbacks, planos e resultados. Isso apoia requisitos funcionais de registro e consulta e requisitos de qualidade ligados à integridade, retenção e recuperação.

**Pendente:** preparar um exemplo concreto com RF06, registro de feedback, e RF22, consulta ao histórico. Persistência, sozinha, não identifica um único requisito.

**Fonte:** [arquitetura em camadas — MEC02](../documento-arquitetura/02-secoes-1-a-3.md#sec-mec02).

## 14. Mostrar o GitHub

**Resposta:** O trabalho está no [repositório sistema_de_feedback](https://github.com/FelipeNCampos/sistema_de_feedback). Nele organizamos entrevistas, requisitos, processos, casos de uso, modelos, protótipos e documento de arquitetura.

**Pendente:** antes da apresentação, abrir a [lista de requisitos](../requisitos/requisitos.md), os [diagramas de processo](../processos/bpmn-processo-avaliacao.md), a [seção 5.2](../documento-arquitetura/05-secao-5-2-nivel-2.md) e o [protótipo navegável](../../prototipo-html/index.html).

## Prioridades antes da apresentação

1. Aplicar e registrar os questionários exigidos e sintetizar os resultados.
2. Escolher e avaliar um sistema análogo em profundidade, registrando atividades, funcionalidades usadas e evidências.
3. Acrescentar literatura específica sobre feedback e avaliação de desempenho.
4. Incorporar os achados da segunda entrevista aos requisitos e à matriz de rastreabilidade.
5. Alinhar a análise de análogos à lista atual: o documento usa trechos de uma versão anterior da especificação, com nomes e regras diferentes dos adotados na seção 5.2.
