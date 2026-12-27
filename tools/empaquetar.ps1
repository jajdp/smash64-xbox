# Arma y firma lo que se instala en la consola: paquetes\BattleShip-UWP_<versión>_x64.msixbundle
#   empaquetar.ps1 -Version 1.0.0.0
# La versión tiene que subir en cada paquete nuevo: la consola no cambia uno por otro que lleve la misma.
param(
    [Parameter(Mandatory)][ValidatePattern('^\d+\.\d+\.\d+\.\d+$')][string]$Version,
    # El certificado de firma: su asunto («CN=...») o su huella. Si solo tienes uno, no hace falta decirlo.
    [string]$Certificado
)
. (Join-Path $PSScriptRoot 'comun.ps1')
Confirm-Ruta "$nativo\Release\BattleShip.dll" 'Falta el juego compilado: ejecuta antes compilar.ps1.'

# --- con qué se firma ------------------------------------------------------------------------------------------------
$mios = @(Get-ChildItem Cert:\CurrentUser\My -CodeSigningCert | Where-Object { $_.HasPrivateKey -and $_.NotAfter -gt (Get-Date) })
if ($Certificado) { $mios = @($mios | Where-Object { $_.Subject -eq $Certificado -or $_.Thumbprint -eq $Certificado }) }
if ($mios.Count -eq 0) { throw 'No hay ningún certificado con el que firmar. La guía de instalación dice cómo se crea uno.' }
if ($mios.Count -gt 1) {
    $mios | ForEach-Object { Write-Host "   $($_.Subject)   $($_.Thumbprint)" }
    throw 'Hay varios certificados de firma: elige uno con -Certificado «CN=...» o con su huella.'
}
$cert = $mios[0]

# --- el manifiesto: el del autor, a nombre de tu certificado ---------------------------------------------------------
$manifiesto = "$juego\uwp\Package.appxmanifest"
& git -C $juego checkout -q -- uwp/Package.appxmanifest      # siempre desde el original
if ($LASTEXITCODE) { throw 'Git no ha podido devolver el manifiesto a como lo dejó su autor.' }
$x = New-Object Xml.XmlDocument
$x.PreserveWhitespace = $true
$x.Load($manifiesto)
$x.Package.Identity.Publisher = $cert.Subject
if (Test-Path "$juego\uwp\Assets\SplashScreen*.png") {       # el del autor no declara pantalla de carga
    $visual = $x.Package.Applications.Application.VisualElements
    $carga = $x.CreateElement('uap', 'SplashScreen', $visual.NamespaceURI)
    $carga.SetAttribute('Image', 'Assets\SplashScreen.png')
    [void]$visual.AppendChild($carga)
}
$x.Save($manifiesto)

# --- el paquete ------------------------------------------------------------------------------------------------------
$envoltorio = "$juego\build-uwp"
$salida = "$envoltorio\paquete-$Version"
Invoke-Paso 'empaquetar-1-configurar' {
    & cmake -S "$juego\uwp" -B $envoltorio -G 'Visual Studio 17 2022' -A x64 `
        "-DBATTLESHIP_BUILD_DIR=$($nativo -replace '\\', '/')" -DBATTLESHIP_NATIVE_CONFIG=Release `
        "-DBATTLESHIP_PACKAGE_VERSION=$Version"
}
# AppxPackageValidationEnabled=false apaga un límite de la Tienda, 200 KB por imagen, que la consola no tiene.
Invoke-Paso 'empaquetar-2-paquete' {
    & $msbuild "$envoltorio\BattleShip-UWP.vcxproj" /p:Configuration=Release /p:Platform=x64 `
        /p:AppxBundle=Always /p:AppxBundlePlatforms=x64 /p:UapAppxPackageBuildMode=SideloadOnly `
        /p:AppxPackageValidationEnabled=false /p:AppxPackageSigningEnabled=true `
        "/p:PackageCertificateThumbprint=$($cert.Thumbprint)" "/p:AppxPackageDir=$salida\\" /verbosity:minimal
}
$hecho = Get-ChildItem -LiteralPath $salida -Recurse -Filter *.msixbundle | Select-Object -First 1
if (-not $hecho) { throw "MSBuild no ha dejado ningún paquete en $salida" }
$vclibs = Join-Path $hecho.DirectoryName 'Dependencies\x64\Microsoft.VCLibs.x64.14.00.appx'
Confirm-Ruta $vclibs 'MSBuild no ha dejado la biblioteca que el paquete necesita.'
New-Item -ItemType Directory -Force $paquetes | Out-Null
Copy-Item -LiteralPath $hecho.FullName, $vclibs -Destination $paquetes -Force
Write-Host ('listo: {0}  ({1:N1} MB), firmado por {2}' -f (Join-Path $paquetes $hecho.Name), ($hecho.Length / 1MB), $cert.Subject) -ForegroundColor Green
Write-Host "       con lo que necesita al lado: $(Split-Path -Leaf $vclibs)" -ForegroundColor Green
