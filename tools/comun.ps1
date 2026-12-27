# Lo que comparten los demás guiones: las rutas, Visual Studio y cómo se cuenta cada paso. No se ejecuta solo.
#
# Todo va en una misma carpeta, la que contiene a este repositorio:
#
#   <raíz>\smash64-xbox\   este repositorio
#   <raíz>\game\           BattleShip con sus submódulos: lo trae preparar.ps1
#   <raíz>\python\         un Python aparte con Pillow, para dos imágenes que el juego dibuja al compilarse
#   <raíz>\datos\          los datos del juego, sacados de tu ROM: los deja datos.ps1
#   <raíz>\paquetes\       lo que se instala en la consola: lo deja empaquetar.ps1
#   <raíz>\registros\      todo lo que dice cada paso
$ErrorActionPreference = 'Stop'
(Get-Process -Id $PID).PriorityClass = 'BelowNormal'       # compila con todos los núcleos sin estorbar a lo demás

$repo      = Split-Path -Parent $PSScriptRoot
$raiz      = Split-Path -Parent $repo
$juego     = Join-Path $raiz 'game'
$nativo    = Join-Path $juego 'build-windows'              # la compilación del juego
$python    = Join-Path $raiz 'python\Scripts\python.exe'
$datos     = Join-Path $raiz 'datos'
$paquetes  = Join-Path $raiz 'paquetes'
$registros = Join-Path $raiz 'registros'
if ($raiz -match '\s') { throw "La carpeta «$raiz» lleva espacios, y varias herramientas no los admiten: usa otra, como C:\smash64." }

function Confirm-Ruta([string]$ruta, [string]$que) {
    if (-not (Test-Path -LiteralPath $ruta)) { throw "No está $ruta`n   $que" }
}

# --- Visual Studio 2022, con lo que hace falta -----------------------------------------------------------------------
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
Confirm-Ruta $vswhere 'Falta Visual Studio 2022.'
$piezas = [ordered]@{
    'Microsoft.VisualStudio.Component.VC.Tools.x86.x64' = 'Desktop development with C++'
    'Microsoft.VisualStudio.Component.VC.CMake.Project' = 'C++ CMake tools for Windows'
    'Microsoft.VisualStudio.ComponentGroup.UWP.Support' = 'Universal Windows Platform tools'
}
$vs = & $vswhere -latest -products '*' -version '[17.0,18.0)' -requires @($piezas.Keys) -property installationPath
if (-not $vs) {
    $faltan = @($piezas.Keys | Where-Object { -not (& $vswhere -products '*' -version '[17.0,18.0)' -requires $_ -property installationPath) })
    throw 'A Visual Studio 2022 le falta: ' + (@($faltan | ForEach-Object { "«$($piezas[$_])»" }) -join ', ') + '. Se añade con su instalador.'
}
$msbuild = "$vs\MSBuild\Current\Bin\amd64\MSBuild.exe"
# El CMake de Visual Studio, antes que cualquier otro que tenga el equipo.
$env:PATH = "$vs\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin;$env:PATH"

# Ejecuta un paso guardando todo lo que dice en registros\<nombre>.log. Si falla, enseña lo que importa y se detiene.
# Sus variables empiezan todas por «paso»: la orden que recibe ve las de esta función antes que las de su propio guion.
function Invoke-Paso([string]$pasoNombre, [scriptblock]$pasoOrden) {
    New-Item -ItemType Directory -Force $registros | Out-Null
    $pasoRegistro = Join-Path $registros "$pasoNombre.log"
    Write-Host "== $pasoNombre" -ForegroundColor Cyan
    $pasoReloj = [Diagnostics.Stopwatch]::StartNew()
    $pasoAntes = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'     # para la PowerShell de Windows, un simple aviso por stderr es un error
    $global:LASTEXITCODE = 0
    $pasoSalida = New-Object IO.StreamWriter($pasoRegistro, $false, (New-Object Text.UTF8Encoding $false))
    try {
        & $pasoOrden *>&1 | ForEach-Object {
            $pasoSalida.WriteLine("$_")
            if ("$_" -match '^\s*([\w.+-]+)\.vcxproj -> ') { Write-Host -NoNewline ("`r   hecho: {0,-50}" -f $Matches[1]) }
        }
        $pasoCodigo = $LASTEXITCODE
    } finally { $pasoSalida.Close(); $ErrorActionPreference = $pasoAntes }
    if ($pasoCodigo) {
        Write-Host ''
        $pasoMalas = @(Select-String -LiteralPath $pasoRegistro -Pattern '\berror\b|unresolved external|fatal:' | Select-Object -First 8)
        if ($pasoMalas) { $pasoMalas | ForEach-Object { Write-Host "   $($_.Line)" } }
        else { Get-Content -LiteralPath $pasoRegistro -Tail 12 | ForEach-Object { Write-Host "   $_" } }
        throw "$pasoNombre ha fallado (código $pasoCodigo). Entero, en $pasoRegistro"
    }
    Write-Host ("`r   bien, {0:N0} s{1}" -f $pasoReloj.Elapsed.TotalSeconds, (' ' * 50)) -ForegroundColor Green
}
