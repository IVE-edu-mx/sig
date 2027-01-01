#requires -Version 5.1
# IVE | Se ejecuta como archivo en una nueva sesion de PowerShell.
[CmdletBinding()]
param([switch]$VistaPrevia, [switch]$WinGetLTR, [string]$RaizQgis)
$ErrorActionPreference = 'Stop'
$paso = 'preparar la carpeta temporal'
$dir = $null
$codigo = 1
try {
    $dir = Join-Path ([IO.Path]::GetTempPath()) ('IVE-SIG-' + [guid]::NewGuid().ToString('N'))
    $null = New-Item -ItemType Directory -Path $dir
    $url = 'https://raw.githubusercontent.com/IVE-edu-mx/sig/4326dac744e0d9c3cb5d7470319f6f75fc045cba/instaladores'
    $archivos = [ordered]@{
        'windows.ps1' = '7e7ea1790d12c07f9ee33e59433b04c36280ec125e17e371ae0e0a5d0f666ff9'
        'curso.R'     = '53fb7f27851b47fd7f4eb5149e10756b2db64ece81e62146f374d543ae990a4a'
        'control.R'   = '9c5175906dc8d17d1c1335e88b812def45d41d4bc91fbfdf6a8e4e3ef11aea3f'
    }
    Write-Host 'IVE | Preparando el asistente de Sistemas de Informacion Geografica...'
    foreach ($nombre in $archivos.Keys) {
        $paso = "descargar $nombre"
        $ruta = Join-Path $dir $nombre
        Invoke-WebRequest -UseBasicParsing -Uri "$url/$nombre" -OutFile $ruta -TimeoutSec 60
        $paso = "verificar $nombre"
        if ((Get-FileHash -LiteralPath $ruta -Algorithm SHA256).Hash -ne $archivos[$nombre]) {
            throw 'El archivo difiere de la copia aprobada. No se inicio la instalacion.'
        }
    }
    $paso = 'iniciar el asistente'
    $opciones = @('-NoLogo','-NoProfile','-File',(Join-Path $dir 'windows.ps1'))
    if (!$VistaPrevia) { $opciones += '-Aplicar' }
    if ($WinGetLTR) { $opciones += '-WinGetLTR' }
    if ($RaizQgis) { $opciones += @('-RaizQgis',$RaizQgis) }
    & (Join-Path $PSHOME 'powershell.exe') @opciones
    $codigo = $LASTEXITCODE
    switch ($codigo) {
        1 { Write-Host 'Revisa el primer error. Si necesitas ayuda, comunicalo al docente.' }
        2 { Write-Host 'Cancelado.' }
        3 { Write-Host 'QGIS pendiente. Sigue la guia y vuelve a pegar la misma linea.' }
    }
} catch {
    Write-Host "No se pudo $paso. $($_.Exception.Message)"
    $codigo = 1
} finally {
    if ($dir -and (Test-Path -LiteralPath $dir)) {
        Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
exit $codigo
