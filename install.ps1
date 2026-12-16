# AutoForce Agentes: instala ou atualiza o app no Windows.
#   irm https://tbritos.github.io/agentes-autoforce-download/install.ps1 | iex
$ErrorActionPreference = "Stop"
$Repo = "tbritos/agentes-autoforce-releases"
$Asset = "AutoForce-Agentes-windows.exe"

function Say($m) { Write-Host "› $m" -ForegroundColor Cyan }
function Fail($m) { Write-Host "✗ $m" -ForegroundColor Red; exit 1 }

if (-not [Environment]::Is64BitOperatingSystem) { Fail "O AutoForce Agentes precisa do Windows 64-bit." }
$tmp = Join-Path $env:TEMP ("autoforce-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $tmp | Out-Null
$exe = Join-Path $tmp $Asset

try {
  Say "Baixando a versão mais nova…"
  Invoke-WebRequest "https://github.com/$Repo/releases/latest/download/$Asset" -OutFile $exe
  Say "Instalando (pode levar um minuto)…"
  Unblock-File $exe
  Start-Process -FilePath $exe -ArgumentList "/S" -Wait
  Say "Pronto! Abra o AutoForce Agentes pelo menu Iniciar e escolha “Este computador”."
} finally {
  Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
