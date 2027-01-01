# Sistemas de Información Geográfica · IVE

Repositorio académico de la asignatura de posgrado en Sistemas de Información Geográfica (SIG). Integra materiales, prácticas y herramientas geoespaciales para la formación en análisis espacial aplicado a la ecología, el manejo de la vida silvestre y la conservación de la biodiversidad.

## Instala las herramientas de SIG

Cierra RStudio y QGIS. Abre **PowerShell** en Windows o **Terminal** en Mac. Copia **solo la línea de tu sistema**, pégala y pulsa **Enter**. Puedes usar el botón de copiar en la esquina del recuadro.

### Windows · PowerShell

```powershell
& { $f="$env:TEMP\SIG-$([guid]::NewGuid()).ps1"; iwr 'https://raw.githubusercontent.com/IVE-edu-mx/sig/0cb80ba586691de069187ad2732ce00d9f4d5a57/instaladores/iniciar.ps1' -UseBasicParsing -OutFile $f -ErrorAction Stop; powershell.exe -NoProfile -File $f }
```

### macOS · Terminal

```bash
(f=$(mktemp) && curl -fsSL 'https://raw.githubusercontent.com/IVE-edu-mx/sig/0cb80ba586691de069187ad2732ce00d9f4d5a57/instaladores/iniciar.sh' -o "$f" && /bin/bash "$f")
```

### Sigue las indicaciones

1. Revisa el plan. Escribe **SI** y pulsa **Enter** para continuar. Pulsa solo **Enter** para cancelar.
2. El asistente prepara Git, rig, R, RStudio, sf y terra. Después comprueba QGIS. Tu equipo puede solicitar permisos.
3. Si te pide instalar QGIS en Windows, sigue la [guía de OSGeo4W](instaladores/GUIA.md#si-falta-qgis) y vuelve a pegar la misma línea. En Mac, escribe **LTR** si el asistente te ofrece instalar QGIS y deseas hacerlo.
4. Al ver **R espacial OK** y **Control QGIS OK**, abre RStudio y [comprueba la sesión](instaladores/GUIA.md#cómo-saber-que-terminó).

**¿Algo se detuvo?** Envíale al docente el primer error, sin datos personales. Si tu equipo bloquea un script, conserva la configuración.

[Requisitos y ayuda](instaladores/GUIA.md) · Piloto para evaluación docente · Windows x64 y macOS
