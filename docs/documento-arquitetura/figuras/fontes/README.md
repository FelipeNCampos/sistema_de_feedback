# Fontes dos diagramas (PlantUML)

Fontes das figuras das Seções 5.1 (Caique Duarte), 5.3 (Gabriel Matos) e 5.4 (Gabriel Tessarolo). Edite o `.puml` e gere o PNG de novo. Não edite o PNG à mão.

- `estilo.iuml`: fonte, tamanhos e cores comuns a todas as figuras.
- `er-comum.iuml` e `seq-comum.iuml`: convenções dos MER e dos diagramas de sequência.
- `dimp-*`: diagrama de implantação; `dpn-*`: processos de negócio (atividades); `dcdu-*`: casos de uso (Seção 5.1).
- `dcmp-*`: diagramas de componentes; `ecbd-*`: recortes do MER; `dseq-c*`: sequências entre componentes (Seção 5.3).
- `dcla-*`: diagramas de classes, um por componente do Back-end (`dcla-b*`) e três do Front-end (`dcla-f*`); `dseq-o*`: sequências de operação de classe (Seção 5.4). `dcla-comum.iuml` reúne as convenções dos diagramas de classes.
- O esquema operacional (EOBD) não é figura: sua fonte é `../../sql/eobd-bd-feedback.sql`.

Gerar todos os PNG em `figuras/` (precisa de Docker; a imagem já traz o Graphviz):

```sh
cd docs/documento-arquitetura/figuras
docker run --rm -v "$PWD:/data" -w /data/fontes plantuml/plantuml -tpng -o /data '*.puml'
```

Sem Docker: `java -jar plantuml.jar -tpng -o .. *.puml` dentro desta pasta, com o Graphviz instalado.
