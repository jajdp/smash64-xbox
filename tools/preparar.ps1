# Trae el juego y lo que necesita para compilarse, en las versiones con las que está probado, y le aplica el parche.
# Se puede repetir: lo que ya está se queda como está. No baja nada de Nintendo.
. (Join-Path $PSScriptRoot 'comun.ps1')
if (-not (Get-Command git -EA SilentlyContinue)) { throw 'Falta Git: https://git-scm.com/downloads/win' }
$env:GIT_TERMINAL_PROMPT = '0'             # si una dirección ya no existe, que falle en vez de pedir una contraseña

# Un repositorio en un commit concreto, sin su historia.
function Get-Arbol([string]$destino, [string]$url, [string]$commit) {
    & git init -q $destino
    & git -C $destino fetch -q --depth 1 $url $commit
    if ($LASTEXITCODE -eq 0) { & git -C $destino -c advice.detachedHead=false checkout -q $commit }
}

# Un Python 3.10 o más nuevo que funcione. El «python» de un Windows sin Python no lo es: solo sirve para abrir la Tienda.
function Find-Python {
    $ErrorActionPreference = 'SilentlyContinue'
    foreach ($orden in @('py', '-3'), @('python'), @('python3')) {
        if (-not (Get-Command $orden[0])) { continue }
        $opciones = @($orden | Select-Object -Skip 1)
        $ruta = & $orden[0] @opciones -c 'import sys, venv, ensurepip; print(sys.executable if sys.version_info > (3, 10) else 0)' 2>$null
        if ($ruta -and (Test-Path -LiteralPath $ruta)) { return $ruta }
    }
}
if (-not (Test-Path -LiteralPath $python)) {
    $suyo = Find-Python
    if (-not $suyo) { throw 'Falta Python 3.10 o más nuevo: https://www.python.org/downloads/windows/' }
}

# La rama «codex/uwp-perf-trace». La otra del autor, «codex/uwp-xbox», no prepara los sombreadores al arrancar y va a 41 FPS.
Invoke-Paso 'preparar-1-juego' { Get-Arbol $juego 'https://github.com/JRickey/BattleShip' '1a9c03eb0997db7c6ed01eb41efba7d4cb1dec0e' }
Invoke-Paso 'preparar-2-submodulos' { & git -C $juego submodule update --init --recursive --depth 1 }
# El proyecto clona el vcpkg del día. Dejándolo ya puesto en su sitio usa este, el que se probó.
Invoke-Paso 'preparar-3-vcpkg' { Get-Arbol "$juego\vcpkg" 'https://github.com/microsoft/vcpkg' '5f96cd15fd745122cf27e0524606d6c1efc5fd07' }
Invoke-Paso 'preparar-4-python' {
    if (-not (Test-Path -LiteralPath $python)) { & $suyo -m venv (Join-Path $raiz 'python') }
    if ($LASTEXITCODE -eq 0) { & $python -m pip install --disable-pip-version-check --only-binary=:all: pillow==12.3.0 }
}

if (Select-String -LiteralPath "$juego\uwp\CMakeLists.txt" -Pattern 'file(GLOB PKG_ASSETS' -SimpleMatch -Quiet) {
    Write-Host '== el parche ya estaba puesto' -ForegroundColor Cyan
} else {
    Invoke-Paso 'preparar-5-parche' { & git -C $juego apply --whitespace=nowarn (Join-Path $repo 'patches\01-package-all-tiles.patch') }
}
Write-Host "todo listo en $juego" -ForegroundColor Green
