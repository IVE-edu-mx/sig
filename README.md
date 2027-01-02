# Sistemas de Información Geográfica · IVE

Repositorio académico de la asignatura de posgrado en Sistemas de Información Geográfica (SIG). Integra materiales, prácticas y herramientas geoespaciales para la formación en análisis espacial aplicado a la ecología, el manejo de la vida silvestre y la conservación de la biodiversidad.

## Instala las herramientas de SIG

**Instalador piloto 0.5.0-pre.1, en revisión docente.** Para realizar la instalación piloto, abre PowerShell en Windows o Terminal en macOS. Copia **solo el comando de tu sistema** con el botón de la esquina superior derecha, pégalo y pulsa **Enter**.

### Windows x64 · PowerShell

```powershell
& { $ErrorActionPreference='Stop'; $p=powershell.exe -NoProfile -Command Get-ExecutionPolicy; if($p -in 'Restricted','AllSigned'){throw "Politica $p. Consulta la guia de firmas del IVE."}; $f="$env:TEMP\IVE-$([guid]::NewGuid()).ps1"; try { iwr -UseBasicParsing 'https://raw.githubusercontent.com/IVE-edu-mx/sig/9a7b5f2c08d7d63b2a482adb46bf9c49b8c2b5b8/instaladores/iniciar.ps1' -OutFile $f; if((Get-FileHash -LiteralPath $f).Hash -ne '8dbb9ede6b2b81581fe3ec1a1442c3f57e9ac27ee219d18525cd2f1c17acd58d'){throw 'Descarga no valida'}; powershell.exe -NoProfile -File $f } finally { Remove-Item -LiteralPath $f -ErrorAction SilentlyContinue } }
```

### macOS · Terminal

```bash
(f=$(mktemp) || exit 1; trap 'rm -f "$f"' EXIT; curl -fsSL 'https://raw.githubusercontent.com/IVE-edu-mx/sig/9a7b5f2c08d7d63b2a482adb46bf9c49b8c2b5b8/instaladores/iniciar.sh' -o "$f" && printf '%s  %s\n' 'ca301694f953cdf1c2ce229acf64187d27da1529e1d724385226626b4e4c92c6' "$f" | shasum -a 256 -c - && /bin/bash "$f")
```

### Completa la instalación

1. Lee el plan de instalación. Escribe **SI** para continuar o pulsa **Enter** para cancelar.
2. Sigue las indicaciones y atiende las solicitudes de permisos. El asistente prepara Git, rig, R 4.6.2, RStudio Desktop, la biblioteca personal y pak. En Windows también instala Windows Terminal y Rtools45. Después prepara sf y terra, y comprueba QGIS.
3. Si falta QGIS en Windows, sigue la [guía de OSGeo4W](instaladores/GUIA.md#si-falta-qgis) y vuelve a ejecutar el comando. En macOS, puedes confirmar con **LTR** cuando se ofrezca la versión del curso.
4. Al terminar, busca **Base R OK**, **R espacial OK** y **Control QGIS OK**. En Windows, busca también **Rtools OK**. [Comprueba RStudio](instaladores/GUIA.md#cómo-saber-que-terminó).

**¿Recibiste un aviso de firma?** Detente y consulta la [guía de firmas](instaladores/GUIA.md#firmas-en-windows). Si te falta WinGet o Homebrew, revisa los [requisitos](instaladores/GUIA.md#requisitos). Puedes compartir el primer error con tu docente sin enviar datos personales.
