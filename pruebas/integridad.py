"""Desde el clon con historial completo, comprobar los enlaces y las huellas sin instalar."""
import hashlib
from pathlib import Path
import re
import subprocess

raiz = Path(__file__).resolve().parents[1]
base = 'https://raw.githubusercontent.com/IVE-edu-mx/sig/'
principal = (raiz/'README.md').read_text(encoding='utf-8')
instrucciones = (raiz/'instaladores/README.md').read_text(encoding='utf-8')
assert principal.endswith(instrucciones.replace('](GUIA.md', '](instaladores/GUIA.md'))

def comprobar(texto, nombre):
    revision = re.search(re.escape(base) + r'([0-9a-f]{40})/instaladores', texto)[1]
    ruta = 'instaladores/' + nombre
    archivo = subprocess.check_output(['git', 'show', revision+':'+ruta], cwd=raiz)
    assert (raiz/ruta).read_bytes() == archivo, ruta
    assert hashlib.sha256(archivo).hexdigest() in texto, ruta
    return archivo.decode('utf-8')

for lenguaje, inicio, motor in [('powershell','iniciar.ps1','windows.ps1'),('bash','iniciar.sh','macos.sh')]:
    bloque = instrucciones.split('```'+lenguaje+'\n')[1].split('\n```')[0]
    assert len(bloque.splitlines()) == 1 and '/'+inicio in bloque
    lanzador = comprobar(bloque, inicio)
    for nombre in (motor, 'base.R','curso.R','control.R'):
        assert nombre in lanzador
        comprobar(lanzador, nombre)
    print(lenguaje, 'OK. Una línea, un lanzador y cuatro módulos.')
