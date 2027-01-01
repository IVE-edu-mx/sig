# Sistemas de Información Geográfica · IVE

Repositorio académico de la asignatura de posgrado en Sistemas de Información Geográfica (SIG). Integra materiales, prácticas y herramientas geoespaciales para la formación en análisis espacial aplicado a la ecología, el manejo de la vida silvestre y la conservación de la biodiversidad.

## Preparar mi equipo · piloto 0.4.0-pre.1

Para evaluación docente. Cierra RStudio y QGIS. Usa una cuenta normal y conexión a internet. Copia el bloque completo de tu sistema. Descarga tres archivos en una carpeta temporal, comprueba sus huellas y pregunta antes de instalar. Escribe **SI** para continuar o pulsa Intro para cancelar. Revisa las solicitudes del gestor y del sistema. Los permisos, las licencias y las descargas pueden requerir intervención.

### Windows x64 · PowerShell 5.1 o 7

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $base = 'https://raw.githubusercontent.com/IVE-edu-mx/sig/4326dac744e0d9c3cb5d7470319f6f75fc045cba/instaladores'
    $dir = Join-Path $env:TEMP ('IVE-' + [guid]::NewGuid().ToString('N'))
    $null = New-Item -ItemType Directory -Path $dir
    $huellas = @{
        'windows.ps1' = '7e7ea1790d12c07f9ee33e59433b04c36280ec125e17e371ae0e0a5d0f666ff9'
        'curso.R' = '53fb7f27851b47fd7f4eb5149e10756b2db64ece81e62146f374d543ae990a4a'
        'control.R' = '9c5175906dc8d17d1c1335e88b812def45d41d4bc91fbfdf6a8e4e3ef11aea3f'
    }
    foreach ($n in $huellas.Keys) {
        $p = Join-Path $dir $n
        Invoke-WebRequest -UseBasicParsing -Uri "$base/$n" -OutFile $p
        if ((Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash -ne $huellas[$n]) { throw "Revisar $n" }
    }
    & "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -File (Join-Path $dir 'windows.ps1') -Aplicar
}
```

Si faltan aplicaciones, necesitas [WinGet](https://learn.microsoft.com/windows/package-manager/winget/). Si la política de ejecución bloquea el script, conserva la configuración y avisa al docente. Si un instalador pide reiniciar la terminal, vuelve a copiar el bloque en la sesión nueva.

### macOS · Terminal

```bash
(
  set -eu
  base='https://raw.githubusercontent.com/IVE-edu-mx/sig/4326dac744e0d9c3cb5d7470319f6f75fc045cba/instaladores'
  cd "$(mktemp -d)"
  for f in macos.sh curso.R control.R; do
    curl -fsSL "$base/$f" -o "$f"
  done
  shasum -a 256 -c - <<'SUMAS'
7af91c6e518163d36c6d4c65663ce1fcda6a743d9da982d9fb5b7dc7341f6756  macos.sh
53fb7f27851b47fd7f4eb5149e10756b2db64ece81e62146f374d543ae990a4a  curso.R
9c5175906dc8d17d1c1335e88b812def45d41d4bc91fbfdf6a8e4e3ef11aea3f  control.R
SUMAS
  /bin/bash macos.sh --aplicar
)
```

Usa una terminal nativa. Para programas faltantes necesitas [Homebrew](https://brew.sh/). En Intel, verifica compatibilidad con tu versión de macOS. Si hay varias distribuciones de R 4.6, revisa la selección con el docente antes de continuar.

## Qué cambia

1. Busca Git, rig y RStudio en ubicaciones habituales. Si tienes instalaciones personalizadas, revisa primero la vista previa local. Puede omitir ubicaciones no estándar.
2. Instala componentes faltantes con el gestor correspondiente. Solicita R 4.6.2 mediante rig. Ante otras instalaciones detectadas pide conservar el valor predeterminado. No edita tus proyectos. Los proveedores pueden crear accesos, configurar PATH o pedir permisos. No hay reversión automática.
3. Usa rig 0.12.1 o compatible para resolver e instalar sf y terra si faltan, junto con sus dependencias en la biblioteca del usuario. El plan se muestra antes de aplicar dentro de la sesión autorizada. Puede cambiar dependencias. Las versiones de paquetes de R, Git, rig y RStudio dependen del catálogo del proveedor. Si trabajas en investigación, usa una cuenta de laboratorio separada.
4. Comprueba una transformación de coordenadas y una media ráster. Busca QGIS en una fase separada. Conserva instalaciones existentes. El asistente no desinstala ni actualiza QGIS, TauDEM o GRASS.

## Si falta QGIS

**Windows avanzado.** Abre [OSGeo4W Setup](https://download.osgeo.org/osgeo4w/v2/osgeo4w-setup.exe). Selecciona Advanced Install → Install from Internet → raíz local → servidor download.osgeo.org → Desktop → qgis-ltr-full-free. La referencia es 3.44.17-2. Revisa los cambios, las dependencias y las licencias. Si el catálogo cambió, detente y consulta. Para una instalación previa conserva su raíz. Usa una raíz nueva si necesitas preservar otra revisión. Repite el bloque al terminar.

**Windows básico.** Solo si el docente lo indica, añade -WinGetLTR después de -Aplicar en el comando de ejecución. Esta opción pide una segunda confirmación y solicita OSGeo.QGIS_LTR 3.44.17 exacto. Si solo figura 3.44.16 o falta esa edición, usa la ruta avanzada. No mezcles proveedores en una misma raíz.

**Mac.** Si falta QGIS, confirma con LTR únicamente si corresponde. El asistente consulta qgis@ltr antes de instalar. Si el canal ofrece otra versión, se detiene. Verifica el resultado y comunica si el lanzador está en una ubicación diferente.

## Cómo saber que terminó

Busca «R espacial OK» y «Control QGIS OK». Se requieren seis algoritmos y un buffer de 100 m con 32 segmentos por cuadrante en EPSG:32614. El resultado debe conservar la clave, ser válido y tener 31 403.3116 m² con error menor a 0.05 m². En Windows se comprueba GDAL 3.13.4 del motor. Los archivos geográficos se crean en una carpeta temporal.

Finalmente abre RStudio y comprueba en su consola la selección efectiva. Si falla, conserva tus otras versiones y consulta al docente.

```r
print(R.version.string)
print(Sys.which("git"))
stopifnot(getRversion() == "4.6.2", nzchar(Sys.which("git")),
          requireNamespace("sf"), requireNamespace("terra"))
```

Para reportar una incidencia comparte la etapa y el primer mensaje de error sin rutas personales ni credenciales. La instalación puede estar parcialmente completada. Repite el mismo bloque después de resolver el problema.

## Mantenimiento

Sin -Aplicar o --aplicar los lanzadores muestran una vista previa básica de Git, rig y RStudio. La comprobación completa de versiones y paquetes ocurre al aplicar. Para elegir la distribución docente en Windows agrega -RaizQgis 'C:\OSGeo4W'. El asistente no impone esa ruta en otras computadoras. Recomendamos probar cada edición en un equipo limpio y uno ya configurado por plataforma, comprobar la segunda ejecución y conservar configuraciones de proyectos y el GDAL independiente de TauDEM.

Adaptación del flujo docente de [intro-ciencia-datos](https://github.com/IVE-edu-mx/intro-ciencia-datos). Referencias de [rig](https://rig.r-lib.org/), [paquetes](https://rig.r-lib.org/reference/pkg.html), [QGIS](https://qgis.org/resources/installation-guide/) y [Procesos](https://docs.qgis.org/3.44/en/docs/user_manual/processing/standalone.html).
