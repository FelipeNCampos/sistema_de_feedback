# Concatena os arquivos de docs/documento-arquitetura em ordem num Markdown único e gera o PDF com Pandoc.
# Uso: powershell -ExecutionPolicy Bypass -File docs/documento-arquitetura/gerar-pdf.ps1

$ErrorActionPreference = 'Stop'
$pasta = $PSScriptRoot
$saida = Join-Path $pasta 'documento-arquitetura.md'
$pdf = Join-Path $pasta 'documento-arquitetura.pdf'

$arquivos = Get-ChildItem -Path $pasta -Filter '*.md' |
    Where-Object { $_.Name -match '^\d{2}-' } |
    Sort-Object Name

# Concatena: cada arquivo começa numa nova página (quebra de página em LaTeX).
$partes = foreach ($arquivo in $arquivos) {
    Get-Content -Raw -Encoding UTF8 -Path $arquivo.FullName
}
$partes = $partes | ForEach-Object { $_ -replace '(?s)^---\r?\n.*?\r?\n---\r?\n', '' }
$texto = ($partes -join "`n\newpage`n")
[System.IO.File]::WriteAllText($saida, $texto, [System.Text.UTF8Encoding]::new($false))

$argumentos = @(
    $saida,
    '-o', $pdf,
    '--from', 'markdown+raw_tex+implicit_figures',
    '--pdf-engine=xelatex',
    '--toc', '--toc-depth=3',
    '--number-sections',
    '--metadata', 'lang=pt-BR',
    '--metadata', 'title=Parte III — Arquitetura e Desenho Detalhado',
    '--variable', 'geometry=margin=2.5cm',
    '--variable', 'colorlinks=true',
    '--resource-path', $pasta
)

# Numeração de figuras e tabelas e referências cruzadas: usa pandoc-crossref se estiver instalado.
if (Get-Command pandoc-crossref -ErrorAction SilentlyContinue) {
    $argumentos += @('--filter', 'pandoc-crossref')
} else {
    Write-Warning 'pandoc-crossref não encontrado: figuras e tabelas não serão numeradas automaticamente.'
}

& pandoc @argumentos
Write-Host "PDF gerado: $pdf"
