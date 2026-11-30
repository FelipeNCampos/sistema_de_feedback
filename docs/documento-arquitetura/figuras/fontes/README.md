# Fontes dos diagramas (PlantUML)

Fontes das figuras das Seções 5.1 (Caique Duarte) e 5.3 (Gabriel Matos). Edite o `.puml` e gere o PNG de novo. Não edite o PNG à mão.

- `estilo.iuml`: fonte, tamanhos e cores comuns a todas as figuras.
- `er-comum.iuml` e `seq-comum.iuml`: convenções dos MER e dos diagramas de sequência.
- `dimp-*`: diagrama de implantação; `dpn-*`: processos de negócio (atividades); `dcdu-*`: casos de uso (Seção 5.1).
- `dcmp-*`: diagramas de componentes; `ecbd-*`: recortes do MER; `dseq-c*`: sequências entre componentes.

Gerar todos os PNG em `figuras/` (precisa de Docker; a imagem já traz o Graphviz):

```sh
cd docs/documento-arquitetura/figuras
docker run --rm -v "$PWD:/data" -w /data/fontes plantuml/plantuml -tpng -o /data '*.puml'
```

Sem Docker: `java -jar plantuml.jar -tpng -o .. *.puml` dentro desta pasta, com o Graphviz instalado.
