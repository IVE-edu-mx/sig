#!/bin/bash
# IVE | El asistente conserva la entrada del teclado para las confirmaciones.
set -eu
case "${1:-}" in
  '') modo=--aplicar ;;
  --vista-previa) modo='' ;;
  *) echo 'Opción desconocida.' >&2; exit 1 ;;
esac
echo 'IVE | 0.5.0-pre.1 | Preparando el asistente de Sistemas de Información Geográfica...'
dir=$(mktemp -d)
trap 'rm -rf -- "$dir"' EXIT
cd "$dir"
base='https://raw.githubusercontent.com/IVE-edu-mx/sig/4a6743377096cdab679e4d10073b518728571b4f/instaladores'
for f in macos.sh base.R curso.R control.R; do
  curl -fsSL --proto '=https' --max-time 60 --retry 2 "$base/$f" -o "$f" || {
    echo "No se pudo descargar $f. Comprueba la conexión y vuelve a intentarlo." >&2
    exit 1
  }
done
if ! shasum -a 256 -c - <<'SUMAS'
ea5ed6b5f38e865d973b10dc16b27dd1e19051e3f21dc6d018600bb99c091cb3  macos.sh
c139e6e12e941c3652e7dc788d804c721b5d2f5cbc528ed76d884d9f9e18e74e  base.R
53fb7f27851b47fd7f4eb5149e10756b2db64ece81e62146f374d543ae990a4a  curso.R
9c5175906dc8d17d1c1335e88b812def45d41d4bc91fbfdf6a8e4e3ef11aea3f  control.R
SUMAS
then
  echo 'Falló la verificación. No se inició la instalación.' >&2
  exit 1
fi
/bin/bash macos.sh "$modo"
