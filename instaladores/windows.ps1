#requires -Version 5.1
[CmdletBinding()]
param([switch]$Aplicar,[switch]$WinGetLTR,[string]$RaizQgis)
Set-StrictMode -Version 2.0
$ErrorActionPreference='Stop'
function Buscar([string]$Nombre,[string[]]$Rutas) {
    foreach($p in $Rutas){ if($p -and [IO.File]::Exists($p)){return $p} }
    $c=Get-Command $Nombre -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if($c){return $c.Source}
}
function Instalar([string]$Id,[string]$Version=''){
    if(!$winget){throw 'Falta WinGet. Instala App Installer en https://aka.ms/getwinget y repite.'}
    $op=@('install','--id',$Id,'--exact','--source','winget','--no-upgrade')
    if($Version){$op+=@('--version',$Version)}
    & $winget @op
    if($LASTEXITCODE -ne 0){throw "WinGet no completo $Id. Revisa el mensaje anterior."}
}
try {
    if([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT -or $env:PROCESSOR_ARCHITECTURE -ne 'AMD64'){throw 'Usa PowerShell de 64 bits en Windows x64.'}
    Set-Location -LiteralPath $PSScriptRoot
    [Environment]::CurrentDirectory=$PSScriptRoot
    $pf=$env:ProgramFiles
    $local=$env:LOCALAPPDATA
    $winget=Buscar 'winget.exe' @()
    $apps=@(
        @{exe='git.exe';id='Git.Git';paths=@("$pf\Git\cmd\git.exe","$local\Programs\Git\cmd\git.exe")},
        @{exe='rig.exe';id='Posit.rig';paths=@("$pf\rig\rig.exe","$pf\rig\bin\rig.exe","$pf\R\bin\rig.exe","$env:USERPROFILE\.local\bin\rig.exe")},
        @{exe='rstudio.exe';id='Posit.RStudio';paths=@("$pf\RStudio\rstudio.exe","$pf\RStudio\bin\rstudio.exe","$local\Programs\RStudio\rstudio.exe")}
    )
    foreach($a in $apps){
        $ruta=Buscar $a.exe $a.paths
        if($ruta){Write-Host "$($a.id) localizado"}else{Write-Host "$($a.id) pendiente"}
    }
    Write-Host 'Plan: conservar lo existente, completar Git, rig, R 4.6.2, RStudio, sf y terra. Comprobar QGIS LTR.'
    if($WinGetLTR){Write-Host 'Se habilita WinGet para QGIS LTR 3.44.17 si falta.'}
    if(!$Aplicar){Write-Host 'Vista previa sin instalaciones.';exit 0}
    if((Read-Host 'Escribe SI para aplicar el plan y ejecutar las pruebas') -cne 'SI'){exit 2}
    foreach($a in $apps){
        $ruta=Buscar $a.exe $a.paths
        if(!$ruta){
            Instalar $a.id
            $ruta=Buscar $a.exe $a.paths
            if(!$ruta){throw "Reabre PowerShell y repite para localizar $($a.id)."}
        }
        # Solo para este proceso y sus hijos.
        $env:Path=(Split-Path -Parent $ruta)+';'+$env:Path
        if($a.id -eq 'Git.Git'){
            & $ruta --version
            if($LASTEXITCODE -ne 0){throw 'Git no responde.'}
        }
        if($a.id -eq 'Posit.rig'){
            $rig=$ruta
            $lista=@(& $rig list --plain)
            if($LASTEXITCODE -ne 0){throw 'No se pudo obtener rig list --plain. Revisa la version de rig.'}
            if('4.6.2' -notin $lista -and '4.6.2-x86_64' -notin $lista){
                if(Test-Path -LiteralPath "$pf\R\R-4.6.2"){throw 'R 4.6.2 existe fuera del inventario de rig. Revisar antes de continuar.'}
                $op=@('add','4.6.2')
                if($lista.Count -or (Get-Command Rscript.exe -ErrorAction SilentlyContinue) -or (Test-Path "$pf\R\R-*")){$op+='--no-default'}
                & $rig @op
                if($LASTEXITCODE -ne 0){throw 'No se pudo agregar R 4.6.2 sin interferir con las versiones existentes.'}
            }
            $env:IVE_R='4.6.2'
            if('4.6.2-x86_64' -in $lista){$env:IVE_R='4.6.2-x86_64'}
        }
    }
    & $rig run --no-project -r $env:IVE_R curso.R
    if($LASTEXITCODE -ne 0){throw 'Control de R pendiente. Se detiene la fase SIG.'}
    $url='https://download.osgeo.org/osgeo4w/v2/osgeo4w-setup.exe'
    $roots=@('C:\OSGeo4W','C:\OSGeo4W64',$env:OSGEO4W_ROOT)
    $roots+=@(Get-ChildItem -LiteralPath $pf -Directory -Filter 'QGIS*' | ForEach-Object {$_.FullName})
    if($RaizQgis){$roots=@($RaizQgis)}
    $roots=@($roots | Where-Object {$_ -and (Test-Path -LiteralPath $_ -PathType Container)} | Sort-Object -Unique)
    $candidatos=@(foreach($d in $roots){
        foreach($f in 'qgis_process-qgis-ltr.bat','qgis_process-qgis.bat'){
            $p=Join-Path $d "bin\$f"
            if([IO.File]::Exists($p)){$p}
        }
    })
    $ltr=@($candidatos | Where-Object {$_ -like '*-ltr.bat'})
    if($ltr.Count -eq 1){$motor=$ltr[0]}
    elseif($candidatos.Count -eq 1){$motor=$candidatos[0]}
    elseif($candidatos.Count -gt 1){throw 'Varias copias. Repite con -RaizQgis y la carpeta elegida.'}
    elseif($roots.Count -or $RaizQgis -or (Get-Command qgis_process* -ErrorAction SilentlyContinue)){throw "Revisar la raiz y el proveedor. OSGeo4W: $url"}
    else {
        Write-Host "QGIS no localizado. Instalacion avanzada: $url"
        Write-Host 'Advanced Install > Desktop > qgis-ltr-full-free. Repite el asistente al terminar.'
        if(!$WinGetLTR){exit 3}
        if((Read-Host 'Confirma que QGIS no esta instalado. Escribe LTR para instalar la opcion basica') -cne 'LTR'){exit 3}
        Instalar 'OSGeo.QGIS_LTR' '3.44.17'
        Write-Host 'Repite el asistente para validar la nueva instalacion.'
        exit 3
    }
    $env:IVE_QGIS=$motor
    & $rig run --no-project -r $env:IVE_R control.R
    if($LASTEXITCODE -ne 0){throw 'Control QGIS pendiente. Se conserva la instalacion.'}
    Write-Host 'Pruebas automaticas superadas. Confirma en RStudio la version de R y Git.'
    exit 0
} catch {Write-Host $_.Exception.Message -ForegroundColor Red;exit 1}
