#!/bin/bash
# Piloto MCVS514, Bash 3.2. Las variables modificadas viven en este proceso.
set -eu
cd "$(dirname "$0")"
fallo(){ printf '%s\n' "$*" >&2; exit 1; }
[ "$(uname -s)" = Darwin ] || fallo 'Se requiere macOS.'
[ "$(id -u)" != 0 ] || fallo 'Abre Terminal sin sudo.'
arch=$(uname -m)
case "$arch" in
  arm64) prefix=/opt/homebrew ;;
  x86_64) [ "$(sysctl -n sysctl.proc_translated 2>/dev/null || echo 0)" != 1 ] || fallo 'Usa una Terminal nativa sin Rosetta.'
          prefix=/usr/local ;;
  *) fallo 'Arquitectura pendiente de validar.' ;;
esac
export PATH="$prefix/bin:$HOME/.local/bin:$PATH"
export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_UPGRADE=1
brew_add(){
  [ -x "$prefix/bin/brew" ] || fallo 'Instala Homebrew desde https://brew.sh/ y repite el asistente.'
  "$prefix/bin/brew" install "$@"
}
git_ok(){
  command -v git >/dev/null || return 1
  [ "$(command -v git)" != /usr/bin/git ] || xcode-select -p >/dev/null 2>&1
}
studio_ok(){ [ -d /Applications/RStudio.app ] || [ -d "$HOME/Applications/RStudio.app" ]; }
printf 'IVE | SIG 0.5.0-pre.1 | macOS %s | %s\n' "$(sw_vers -productVersion)" "$arch"
echo "Disco disponible en la carpeta del usuario (KiB): $(df -Pk "$HOME" | awk 'END {print $4}')"
echo "Memoria física (bytes): $(sysctl -n hw.memsize)"
for f in base.R curso.R control.R; do
  [ -f "$f" ] || fallo "Falta $f. Usa la carpeta completa."
done
if [ -x "$prefix/bin/brew" ]; then echo 'Homebrew localizado'; else echo 'Homebrew ausente. Si faltan programas, consulta https://brew.sh/'; fi
echo 'Plan 1 | Completar Git, rig, R 4.6.2, RStudio, pak y biblioteca personal.'
echo 'Plan 2 | Instalar sf y terra si faltan. Verificar QGIS LTR.'
git_ok && echo 'Git localizado' || echo 'Git pendiente'
command -v rig >/dev/null && echo 'rig localizado' || echo 'rig pendiente'
studio_ok && echo 'RStudio localizado' || echo 'RStudio pendiente'
case "${1:-}" in
  '') echo 'Vista previa sin instalaciones.'; exit 0 ;;
  --aplicar) ;;
  *) fallo 'Opción desconocida.' ;;
esac
read -r -p 'Escribe SI para aplicar el plan y ejecutar las pruebas: ' respuesta
[ "$respuesta" = SI ] || exit 2
git_ok || brew_add git
hash -r
git --version
command -v rig >/dev/null || brew_add r-rig
lista=$(rig list --plain) || fallo 'Revisa la versión instalada de rig.'
seleccionar(){
  printf '%s\n' "$lista" | grep -E "^4[.]6([.]2)?(-$arch)?$" || true
}
IVE_R=$(seleccionar)
if [ -z "$IVE_R" ]; then
  if printf "%s\n" "$lista" | grep -Eq "^4[.]6([.-]|$)" || [ -d /Library/Frameworks/R.framework/Versions/4.6 ] || [ -d "/Library/Frameworks/R.framework/Versions/4.6-$arch" ]; then
    fallo "Ya existe otra compilación R 4.6. Revisa rig list para evitar reemplazarla."
  fi
  if [ -n "$lista" ] || command -v Rscript >/dev/null || [ -d /Library/Frameworks/R.framework ]; then
    rig add 4.6.2 --no-default
  else
    rig add 4.6.2
  fi
  lista=$(rig list --plain)
  IVE_R=$(seleccionar)
fi
[ -n "$IVE_R" ] && [[ "$IVE_R" != *$'\n'* ]] || fallo 'Revisa la selección de R y su arquitectura con rig list.'
export IVE_R
studio_ok || brew_add --cask rstudio
studio_ok || fallo 'Confirma la ubicación de RStudio.'
rig run --no-project -r "$IVE_R" base.R || fallo 'Base de R pendiente. Se detiene la fase geoespacial.'
rig run --no-project -r "$IVE_R" curso.R
# No usar un GDAL externo para interpretar la versión de QGIS.
shopt -s nullglob
apps=(/Applications/QGIS*.app "$HOME"/Applications/QGIS*.app)
if [ "${#apps[@]}" -eq 0 ]; then
  echo 'QGIS no localizado. Comprueba si hay una aplicación en otra carpeta.'
  read -r -p 'Si falta, escribe LTR para instalar QGIS 3.44.17 por Homebrew: ' ok
  [ "$ok" = LTR ] || exit 3
  [ -x "$prefix/bin/brew" ] || fallo 'Consulta https://brew.sh/'
  oferta=$("$prefix/bin/brew" info --cask qgis@ltr)
  printf '%s\n' "$oferta" | head -1 | grep -Eq '(^|[[:space:]])3[.]44[.]17([[:space:],]|$)' || fallo 'La oferta LTR difiere de la referencia. Revisar con el docente.'
  brew_add --cask qgis@ltr
  apps=(/Applications/QGIS*.app "$HOME"/Applications/QGIS*.app)
fi
[ "${#apps[@]}" -eq 1 ] || fallo 'Revisa las aplicaciones de QGIS disponibles. Se conservan todas.'
app=${apps[0]}
for motor in "$app/Contents/MacOS/bin/qgis_process" "$app/Contents/MacOS/qgis_process" "$app/Contents/bin/qgis_process"; do
  if [ -x "$motor" ]; then
    export IVE_QGIS="$motor"
    rig run --no-project -r "$IVE_R" control.R
    echo 'Controles superados. Confirma la versión de R y Git en RStudio.'
    exit 0
  fi
done
fallo 'No se localizó qgis_process dentro de la aplicación. Revisar la distribución.'
