# Documento de arquitetura e desenho detalhado

Um arquivo Markdown por bloco do enunciado. O script junta tudo num único `.md` e gera o PDF da entrega.

## Estrutura

| Arquivo | Conteúdo |
|---|---|
| `00-capa.md` | Capa |
| `01-tabela-autoria.md` | Tabela de artefatos, autores e revisores |
| `02-secoes-1-a-3.md` | Seções 1 a 3 (PESSOA 1) |
| `03-secao-4-ambiente-web.md` | Seção 4 (PESSOA 2) |
| `04-secao-5-1-nivel-1.md` | Seção 5.1 (PESSOA 3) |
| `05-secao-5-2-nivel-2.md` | Seção 5.2 (PESSOA 4) |
| `06-secao-5-3-nivel-3.md` | Seção 5.3 (PESSOA 5) |
| `07-secao-5-4-nivel-4.md` | Seção 5.4 (PESSOA 6) |
| `08-referencias.md` | Referências |
| `09-apendices.md` | Apêndices (prompts de IA e registros de reuniões) |
| `figuras/` | PNGs exportados dos diagramas `.drawio` |

Cada pessoa edita só o próprio arquivo, então não há conflito de merge.

## Gerar o PDF

Pré-requisitos (uma vez): Pandoc, uma distribuição LaTeX com `xelatex` (MiKTeX ou TeX Live) e, opcional, `pandoc-crossref` para numerar figuras e tabelas.

```powershell
powershell -ExecutionPolicy Bypass -File docs/documento-arquitetura/gerar-pdf.ps1
```

Saídas: `documento-arquitetura.md` (concatenado) e `documento-arquitetura.pdf`. Ambos são gerados, não editados à mão.

## Regras

- Não atribuir nomes às pessoas nos arquivos: usar PESSOA 1 a PESSOA 6.
- Figuras: exportar do `.drawio` como PNG para `figuras/` e referenciar com `![Legenda](figuras/nome.png){#fig:nome}`.
- Tabelas e figuras com título e legenda, e referência no texto.
- Não commitar o PDF gerado nem o `.md` concatenado, a menos que a equipe decida o contrário.
