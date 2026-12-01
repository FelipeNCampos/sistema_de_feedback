# Documento de arquitetura e desenho detalhado

Um arquivo Markdown por bloco do enunciado. O script junta tudo num único `.md` e gera o PDF da entrega.

## Estrutura

| Arquivo                      | Conteúdo                                          |
| ---------------------------- | ------------------------------------------------- |
| `00-capa.md`                 | Capa                                              |
| `01-tabela-autoria.md`       | Tabela de artefatos, autores e revisores          |
| `02-secoes-1-a-3.md`         | Seções 1 a 3 (Kezer dos Santos)                   |
| `03-secao-4-ambiente-web.md` | Seção 4 (Vitoria Luz)                             |
| `04-secao-5-1-nivel-1.md`    | Seção 5.1 (Caique Duarte)                         |
| `05-secao-5-2-nivel-2.md`    | Seção 5.2 (Felipe Nunes)                          |
| `06-secao-5-3-nivel-3.md`    | Seção 5.3 (Gabriel Matos)                         |
| `07-secao-5-4-nivel-4.md`    | Seção 5.4 (Gabriel Tessarolo)                     |
| `08-referencias.md`          | Referências                                       |
| `09-apendices.md`            | Apêndices (prompts de IA e registros de reuniões) |
| `figuras/`                   | PNGs dos diagramas; fontes em `figuras/fontes/`   |
| `sql/`                       | Script do EOBD (Seção 5.4), PostgreSQL 16         |

Cada pessoa edita só o próprio arquivo, então não há conflito de merge.

## Gerar o PDF

Pré-requisitos (uma vez): Pandoc, uma distribuição LaTeX com `xelatex` (MiKTeX ou TeX Live) e, opcional, `pandoc-crossref` para numerar figuras e tabelas.

```powershell
powershell -ExecutionPolicy Bypass -File docs/documento-arquitetura/gerar-pdf.ps1
```

Saídas: `documento-arquitetura.md` (concatenado) e `documento-arquitetura.pdf`. Ambos são gerados, não editados à mão.
