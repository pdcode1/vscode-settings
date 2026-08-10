# Instala todas as extensoes listadas em extensions.json (perfil Dev).
# Uso: .\install-extensions.ps1  (rode a partir de profiles/Dev, ou passe o caminho do json como parametro)

param(
  [string]$JsonFile = (Join-Path $PSScriptRoot "extensions.json")
)

if (-not (Get-Command code -ErrorAction SilentlyContinue)) {
  Write-Error "Comando 'code' nao encontrado no PATH. Abra o VS Code e rode 'Shell Command: Install code command in PATH'."
  exit 1
}

$extensions = (Get-Content $JsonFile -Raw | ConvertFrom-Json).extensions

foreach ($ext in $extensions) {
  Write-Host "Instalando $ext..."
  code --install-extension $ext
}
