# Compila el juego para la consola: game\build-windows\Release\BattleShip.dll
# Y, de paso, la herramienta que saca los datos de la ROM. Si se corta, se repite y sigue por donde iba.
. (Join-Path $PSScriptRoot 'comun.ps1')
Confirm-Ruta "$juego\torch\CMakeLists.txt" 'Falta el juego o uno de sus submódulos: ejecuta preparar.ps1.'
Confirm-Ruta $python 'Falta el Python del juego: ejecuta preparar.ps1.'

# VCPKG_ROOT puede venir apuntando al vcpkg de Visual Studio, que no es un clon de Git, y el proyecto lo rechaza:
# «Could not clone vcpkg».
$env:VCPKG_ROOT = "$juego\vcpkg"

Invoke-Paso 'compilar-1-configurar' {
    & cmake -S $juego -B $nativo -G 'Visual Studio 17 2022' -T v143 -A x64 `
        -DBATTLESHIP_UWP=ON -DSSB64_VERSION=us "-DPython3_EXECUTABLE=$($python -replace '\\', '/')" -DCMAKE_BUILD_TYPE=Release
}
Invoke-Paso 'compilar-2-juego' { & cmake --build $nativo --config Release --parallel }
$dll = Join-Path $nativo 'Release\BattleShip.dll'
Confirm-Ruta $dll 'La compilación no ha dejado la biblioteca del juego.'
Write-Host ('listo: {0}  ({1:N1} MB)' -f $dll, ((Get-Item -LiteralPath $dll).Length / 1MB)) -ForegroundColor Green
