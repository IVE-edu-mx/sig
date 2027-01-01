#!/bin/bash
# IVE | El asistente conserva la entrada del teclado para las confirmaciones.
set -eu
case "${1:-}" in
  '') modo=--aplicar ;;
  --vista-previa) modo='' ;;
  *) echo 'Opción desconocida.' >&2; exit 1 ;;
esac
echo 'IVE | Preparando el asistente de Sistemas de Información Geográfica...'
dir=$(mktemp -d)
trap 'rm -rf -- "$dir"' EXIT
cd "$dir"
base='https://raw.githubusercontent.com/IVE-edu-mx/sig/4326dac744e0d9c3cb5d7470319f6f75fc045cba/instaladores'
for f in macos.sh curso.R control.R; do
  curl -fsSL --proto '=https' --max-time 60 --retry 2 "$base/$f" -o "$f" || {
    echo "No se pudo descargar $f. Comprueba la conexión y vuelve a intentarlo." >&2
    exit 1
  }
done
if ! shasum -a 256 -c - <<'SUMAS'
7af91c6e518163d36c6d4c65663ce1fcda6a743d9da982d9fb5b7dc7341f6756  macos.sh
53fb7f27851b47fd7f4eb5149e10756b2db64ece81e62146f374d543ae990a4a  curso.R
9c5175906dc8d17d1c1335e88b812def45d41d4bc91fbfdf6a8e4e3ef11aea3f  control.R
SUMAS
then
  echo 'Falló la verificación. No se inició la instalación.' >&2
  exit 1
fi
/bin/bash macos.sh "$modo"
