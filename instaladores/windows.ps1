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
# La primera ronda solo consulta datos locales. No ejecuta instaladores.
function TerminalPresente {
    if (Get-Command Get-AppxPackage -ErrorAction SilentlyContinue) {
        if (Get-AppxPackage -Name Microsoft.WindowsTerminal -ErrorAction SilentlyContinue) { return $true }
    }
    return [bool](Buscar 'wt.exe' @())
}
function ObtenerWinGet {
    $ruta=Buscar 'winget.exe' @("$env:LOCALAPPDATA\Microsoft\WindowsApps\winget.exe")
    if ($ruta) {
        & $ruta --version | Out-Host
        if ($LASTEXITCODE -ne 0) { throw 'WinGet no responde. Actualiza App Installer en Microsoft Store y repite.' }
        return $ruta
    }
}
function PrepararWinGet {
    # Metodo de Microsoft para una primera sesion sin registro de App Installer.
    $cmd=Get-Command Add-AppxPackage -ErrorAction SilentlyContinue
    if ($cmd -and $cmd.Parameters.ContainsKey('RegisterByFamilyName')) {
        try {
            Add-AppxPackage -RegisterByFamilyName -MainPackage Microsoft.DesktopAppInstaller_8wekyb3d8bbwe -ErrorAction Stop | Out-Null
        } catch { Write-Host 'El sistema no pudo registrar App Installer.' }
    }
    $ruta=ObtenerWinGet
    if (!$ruta) { throw 'Abre https://apps.microsoft.com/detail/9nblggh4nns1 e instala o actualiza App Installer. Reabre PowerShell y repite la misma linea.' }
    return $ruta
}
function RevisarRtools([string]$RigExe) {
    # R 4.6.2 x64 usa Rtools45. No solicitar compiladores para las otras versiones de R.
    $json=& $RigExe rtools list --json
    if ($LASTEXITCODE -ne 0 -or !$json) { throw 'No se pudo consultar Rtools con rig. Revisa rig 0.12.1 o compatible.' }
    $datos=ConvertFrom-Json -InputObject ($json -join "`n")
    $rutas=@($env:RTOOLS45_HOME, 'C:\rtools45', "$env:APPDATA\rig\data\rtools\45")
    foreach ($item in $datos) {
        if ($item.name -eq '45' -and $item.arch -eq 'x86_64') { $rutas+=$item.path }
    }
    $vistas=@($rutas | Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Container) } | Sort-Object -Unique)
    foreach ($d in $vistas) {
        if (Test-Path -LiteralPath (Join-Path $d 'usr\bin\make.exe') -PathType Leaf) {
            Write-Host 'Rtools45 localizado. Se comprobara desde R.'
            return
        }
    }
    if ($vistas.Count) { throw 'Hay una carpeta de Rtools45 incompleta. Revisala antes de instalar.' }
    Write-Host 'Instalando Rtools45 para Windows x64 con rig...'
    & $RigExe rtools add 45 --arch x86_64
    if ($LASTEXITCODE -ne 0) { throw 'No se pudo instalar Rtools45. Revisa los permisos y el espacio libre.' }
}
function Inventario {
    Write-Host "IVE | SIG 0.5.0-pre.1 | Windows x64 | PowerShell $($PSVersionTable.PSVersion)"
    Write-Host "Politica de ejecucion: $(Get-ExecutionPolicy)"
    try {
        $os=Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
        $vol=Get-PSDrive -Name $env:SystemDrive.TrimEnd(':') -ErrorAction Stop
        Write-Host ('Windows {0} | RAM {1:N1} GiB | Disco del sistema libre {2:N1} GiB' -f $os.Version,($os.TotalVisibleMemorySize/1MB),($vol.Free/1GB))
    } catch { Write-Host 'Detalles de recursos no disponibles.' }
    foreach ($archivo in 'base.R','curso.R','control.R') {
        if (!(Test-Path -LiteralPath (Join-Path $PSScriptRoot $archivo) -PathType Leaf)) { throw "Falta $archivo. Usa la carpeta completa." }
    }
}
try {
    if([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT -or $env:PROCESSOR_ARCHITECTURE -ne 'AMD64'){throw 'Usa PowerShell de 64 bits en Windows x64.'}
    Set-Location -LiteralPath $PSScriptRoot
    [Environment]::CurrentDirectory=$PSScriptRoot
    Inventario
    $pf=$env:ProgramFiles
    $local=$env:LOCALAPPDATA
    $winget=Buscar 'winget.exe' @("$env:LOCALAPPDATA\Microsoft\WindowsApps\winget.exe")
    if ($winget) { Write-Host 'WinGet localizado' } else { Write-Host 'WinGet pendiente' }
    $terminal=TerminalPresente
    if ($terminal) { Write-Host 'Windows Terminal localizado' } else { Write-Host 'Windows Terminal pendiente' }
    $necesitaGestor=!$terminal
    $apps=@(
        @{exe='git.exe';id='Git.Git';paths=@("$pf\Git\cmd\git.exe","$local\Programs\Git\cmd\git.exe")},
        @{exe='rig.exe';id='Posit.rig';paths=@("$pf\rig\rig.exe","$env:USERPROFILE\.rig\bin\rig.exe","$pf\rig\bin\rig.exe","$pf\R\bin\rig.exe","$env:USERPROFILE\.local\bin\rig.exe")},
        @{exe='rstudio.exe';id='Posit.RStudio';paths=@("$pf\RStudio\rstudio.exe","$pf\RStudio\bin\rstudio.exe","$local\Programs\RStudio\rstudio.exe")}
    )
    foreach($a in $apps){
        $ruta=Buscar $a.exe $a.paths
        if($ruta){Write-Host "$($a.id) localizado"}else{$necesitaGestor=$true;Write-Host "$($a.id) pendiente"}
    }
    if (Test-Path -LiteralPath 'C:\OSGeo4W\bin\qgis_process-qgis-ltr.bat') {Write-Host 'QGIS LTR de OSGeo4W localizado.'}
    Write-Host 'Plan 1 | Completar Windows Terminal, Git, rig, R 4.6.2, Rtools45, RStudio, pak y biblioteca personal.'
    Write-Host 'Plan 2 | Instalar sf y terra si faltan. Comprobar QGIS LTR sin modificarlo.'
    Write-Host 'Si es necesario, se intentara registrar WinGet. Los gestores pueden solicitar permisos y configurar R.'
    if($WinGetLTR){Write-Host 'Se habilita WinGet para QGIS LTR 3.44.17 si falta.'}
    if(!$Aplicar){Write-Host 'Vista previa sin instalaciones.';exit 0}
    if((Read-Host 'Escribe SI para aplicar el plan y ejecutar las pruebas') -cne 'SI'){exit 2}
    if ($necesitaGestor) {
        if ($winget) { $winget=ObtenerWinGet } else { $winget=PrepararWinGet }
    }
    if (!$terminal) {
        Instalar 'Microsoft.WindowsTerminal'
        if (!(TerminalPresente)) {throw 'Reabre PowerShell y repite para comprobar Windows Terminal.'}
    }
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
            $lista=@(& $rig list --plain)
            if ($LASTEXITCODE -ne 0 -or ('4.6.2' -notin $lista -and '4.6.2-x86_64' -notin $lista)) {throw 'No se localizo R 4.6.2 en rig.'}
            $env:IVE_R='4.6.2'
            if('4.6.2-x86_64' -in $lista){$env:IVE_R='4.6.2-x86_64'}
        }
    }
    RevisarRtools $rig
    & $rig run --no-project -r $env:IVE_R base.R
    if ($LASTEXITCODE -ne 0) {throw 'Base de R pendiente. No se inicia la fase geoespacial.'}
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
        if (!$winget) { $winget=PrepararWinGet }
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
