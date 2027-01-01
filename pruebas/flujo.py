"""Pruebas en Linux con servicios externos simulados y carpetas desechables."""
import tempfile, subprocess as sp, shutil
from pathlib import Path as P
# Solo en Linux desechable. No utilizar para inferir compatibilidad nativa.
import sys
if not sys.platform.startswith('linux') or not shutil.which('pwsh'):
 raise SystemExit('Se requiere Linux y PowerShell 7 para la simulación.')
root=P(__file__).resolve().parents[1]
src=root/'instaladores'
ps=shutil.which('pwsh')
# Evitar cualquier gestor o rig real en las fases de instalación simuladas.
for n in ['rig','winget.exe','rig.exe','brew','wt.exe','rstudio.exe','git.exe']:
 if shutil.which(n,path='/usr/bin:/bin'):
  raise SystemExit('Usar un entorno de prueba sin '+n+' en /usr/bin ni /bin.')
contador=0
with tempfile.TemporaryDirectory(prefix='SIG prueba ') as carpeta:
 d=P(carpeta); b=d/'bin';b.mkdir()
 for f in src.glob('*.R'):shutil.copy(f,d)
 for n in ['git.exe','rig.exe','rig','rstudio.exe','winget.exe','git','uname','xcode-select','sysctl','id','sw_vers','wt.exe','brew']:
  f=b/n
  f.write_text(r'''#!/bin/bash
set -u
echo "${0##*/} $*" >> "$FAKE/log"
case "${0##*/} $1" in
  "uname -s") echo Darwin ;;
  "uname -m") echo "${ARCH:-arm64}" ;;
  "sw_vers -productVersion") echo "15.2" ;;
  "id -u") echo 501 ;;
  "rig list"|"rig.exe list") cat "$FAKE/versiones" ;;
  "rig add"|"rig.exe add") echo '4.6.2' >> "$FAKE/versiones" ;;
  "rig.exe rtools")
    if [ "$2" = list ]; then
       if [ -d "$FAKE/rt" ]; then printf '[{"name":"45","arch":"x86_64","path":"%s/rt"}]\n' "$FAKE"; else echo '[]';fi
    elif [ "$2" = add ]; then mkdir -p "$FAKE/rt/usr/bin";touch "$FAKE/rt/usr/bin/make.exe";fi ;;
  "rig run"|"rig.exe run") if [ "${!#}" = "$FALLA" ]; then exit 1;fi ;;
  "winget.exe install")
   case "$3" in
    Microsoft.WindowsTerminal) mv "$FAKE/pendiente" "$FAKE/bin/wt.exe";;
    Git.Git) mv "$FAKE/g" "$FAKE/bin/git.exe";;
    Posit.rig) mv "$FAKE/r" "$FAKE/bin/rig.exe";;
    Posit.RStudio) mv "$FAKE/s" "$FAKE/bin/rstudio.exe";;
   esac ;;
  "brew install")
   case "${!#}" in
    git) mv "$FAKE/g" "$FAKE/bin/git";;
    r-rig) mv "$FAKE/r" "$FAKE/bin/rig";;
    rstudio) mkdir -p "$FAKE/Applications/RStudio.app";;
   esac ;;
esac
exit 0
''')
  f.chmod(0o755)
 env=dict(PATH=str(b)+':/usr/bin:/bin',FAKE=carpeta,ProgramFiles=carpeta,LOCALAPPDATA=carpeta,USERPROFILE=carpeta,PROCESSOR_ARCHITECTURE='AMD64',HOME=carpeta,APPDATA=carpeta,FALLA='',LANG='C.UTF-8',TMPDIR=carpeta)
 (d/'Applications/RStudio.app').mkdir(parents=True)
 (d/'rt/usr/bin').mkdir(parents=True);(d/'rt/usr/bin/make.exe').touch()
 for name in ['windows.ps1','macos.sh']:
  win=name=='windows.ps1'
  s=(src/name).read_text().replace('[Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT','$false').replace("'C:\\OSGeo4W','C:\\OSGeo4W64',",'')
  s=s.replace('(/Applications/QGIS','(/no-directorio/QGIS')
  s=s.replace("Get-Command qgis_process*" ,"Get-Command inexistente_ive*").replace("+';'+$env:Path"," + ':' + $env:Path").replace('prefix=/opt/homebrew','prefix="$FAKE"').replace('prefix=/usr/local','prefix="$FAKE"')
  (d/name).write_text(s)
  exe=[ps,'-NoProfile','-File',str(d/name)] if win else ['bash',str(d/name)]
  def run(label,rc=0,answer='SI',args=None,installs=False,**extra):
   global contador
   (d/'log').write_text('')
   if args is None:args=['-Aplicar' if win else '--aplicar']
   r=sp.run(exe+args,text=True,input=answer+'\nno\n',env=dict(env,**extra),capture_output=True,timeout=15)
   log=(d/'log').read_text()
   print(name,label,r.returncode,flush=True)
   if not installs: assert not any(x in log for x in [' install ',' add ']),(r,log)
   assert r.returncode==rc, (r.stdout,r.stderr,log)
   contador+=1
   return log
  (d/'versiones').write_text('4.6.2\n')
  assert 'rig run' not in run('vista previa',0,args=[])
  assert 'rig run' not in run('cancelar',2,answer='no')
  log=run('QGIS ausente',3)
  assert log.index('base.R')<log.index('curso.R') and 'control.R' not in log
  assert 'curso.R' not in run('base fallida',1,FALLA='base.R')
  assert 'control.R' not in run('fallo espacial',1,FALLA='curso.R')
  if win:
   (d/'pendiente').write_bytes((b/'wt.exe').read_bytes());(d/'pendiente').chmod(0o755);(b/'wt.exe').unlink()
   (b/'winget.exe').rename(d/'sinwinget')
   assert not run('WinGet ausente',1)
   (d/'sinwinget').rename(b/'winget.exe')
   shutil.rmtree(d/'rt')
   for n,y in [('git.exe','g'),('rig.exe','r'),('rstudio.exe','s')]: (b/n).rename(d/y)
   (d/'versiones').write_text('4.5.1\n')
   log=run('instalación completa',3,installs=True)
   for op in ['Microsoft.WindowsTerminal','Git.Git','Posit.rig','Posit.RStudio','add 4.6.2 --no-default','rtools add 45 --arch x86_64']:assert op in log,log
   run('segunda ejecución',3)
   (d/'QGIS IVE/bin').mkdir(parents=True)
   (d/'QGIS IVE/bin/qgis_process-qgis-ltr.bat').touch()
   assert 'control.R' in run('QGIS existente')
   assert 'control.R' in run('control fallido',1,FALLA='control.R')
  else:
   (d/'versiones').write_text('4.6.1\n')
   assert 'curso.R' not in run('preservar otra 4.6',1)
   (d/'versiones').write_text('4.5.1\n')
   (b/'rig').rename(d/'r')
   # Limitar el PATH para no encontrar el binario real de rig de las pruebas.
   env['PATH']=str(b)+':/usr/bin:/bin'
   (d/'Applications/RStudio.app').rmdir()
   log=run('Homebrew',3,installs=True)
   for op in ['install r-rig','install --cask rstudio','add 4.6.2 --no-default']:assert op in log,log
   run('segunda ejecución',3)
   q=d/'Applications/QGIS-LTR.app/Contents/MacOS/bin/qgis_process'
   q.parent.mkdir(parents=True);q.touch();q.chmod(0o755)
   assert 'control.R' in run('QGIS Apple Silicon')
   assert 'control.R' in run('QGIS Intel',ARCH='x86_64')
print('Comprobaciones de flujo superadas:',contador)
