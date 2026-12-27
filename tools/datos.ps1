# Saca de tu ROM los datos del juego: datos\BattleShip.o2r
#   datos.ps1 -Rom 'D:\roms\Super Smash Bros. (USA).z64'
param([Parameter(Mandatory)][string]$Rom)
. (Join-Path $PSScriptRoot 'comun.ps1')
$torch = "$nativo\TorchExternal\src\TorchExternal-build\Release\torch.exe"
Confirm-Ruta $torch 'Falta la herramienta que lee la ROM: ejecuta antes compilar.ps1.'
Confirm-Ruta $Rom 'Es la ruta que has escrito para tu ROM.'
$Rom = (Resolve-Path -LiteralPath $Rom).ProviderPath

$buena = 'E2929E10FCCC0AA84E5776227E798ABC07CEDABF'
$huella = (Get-FileHash -LiteralPath $Rom -Algorithm SHA1).Hash
if ($huella -ne $buena) {
    throw "Esa no es la versión americana 1.0, en .z64: su SHA-1 es $huella y tendría que ser $buena"
}
New-Item -ItemType Directory -Force $datos | Out-Null
Invoke-Paso 'datos' { & $torch o2r $Rom -s $juego -d $datos }
$hecho = Join-Path $datos 'BattleShip.o2r'
Confirm-Ruta $hecho 'La herramienta no ha dejado el archivo de datos.'
Write-Host ('listo: {0}  ({1:N0} bytes)' -f $hecho, (Get-Item -LiteralPath $hecho).Length) -ForegroundColor Green
