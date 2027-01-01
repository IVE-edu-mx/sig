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
    $url = 'https://raw.githubusercontent.com/IVE-edu-mx/sig/4a6743377096cdab679e4d10073b518728571b4f/instaladores'
    $archivos = [ordered]@{
        'windows.ps1' = '38c2cda82d68ce93a3417c2fd3a020a5173dc545cc5c41a06432f33db86c08b1'
        'base.R' = 'c139e6e12e941c3652e7dc788d804c721b5d2f5cbc528ed76d884d9f9e18e74e'
        'curso.R' = '53fb7f27851b47fd7f4eb5149e10756b2db64ece81e62146f374d543ae990a4a'
        'control.R' = '9c5175906dc8d17d1c1335e88b812def45d41d4bc91fbfdf6a8e4e3ef11aea3f'
    }
    Write-Host 'IVE | 0.5.0-pre.1 | Preparando el asistente de Sistemas de Informacion Geografica...'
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
    if ((Get-ExecutionPolicy) -eq 'RemoteSigned' -and (Get-Item -LiteralPath (Join-Path $dir 'windows.ps1') -Stream Zone.Identifier -ErrorAction SilentlyContinue)) {
        throw 'Windows marco la descarga como remota. Revisa la guia de firmas con tu docente.'
    }
    $opciones = @('-NoLogo','-NoProfile','-File',(Join-Path $dir 'windows.ps1'))
    if (!$VistaPrevia) { $opciones += '-Aplicar' }
    if ($WinGetLTR) { $opciones += '-WinGetLTR' }
    if ($RaizQgis) { $opciones += @('-RaizQgis',$RaizQgis) }
    $hostWin=Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    & $hostWin @opciones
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
