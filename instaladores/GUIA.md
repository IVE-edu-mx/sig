# Guía de instalación · MCVS514

[Volver a la instalación en una línea](README.md) · Piloto 0.5.0-pre.1

## Requisitos

- **Windows x64.** Usa Windows PowerShell 5.1 de 64 bits o Windows Terminal con PowerShell. Puedes comenzar con la consola integrada. Si faltan aplicaciones, el asistente comprueba WinGet y puede solicitar el registro de App Installer. Si el registro falla, instala o actualiza [App Installer desde Microsoft Store](https://apps.microsoft.com/detail/9nblggh4nns1) y abre otra sesión. No se actualizan a la fuerza todos los programas del equipo.
- **Mac.** Usa Terminal nativa en Apple Silicon o Intel. Si faltan programas, necesitas [Homebrew](https://brew.sh/). No ejecutes la línea con sudo. Verifica que tu versión de macOS admita los programas del curso.
- **Ambos sistemas.** Se necesita internet. No necesitas cuenta de GitHub ni Git previamente instalado para usar el asistente desde GitHub. Los programas, licencias y permisos pueden requerir tu intervención. El instalador no revierte automáticamente lo que haya completado. En equipos con trabajos de investigación, revisa la biblioteca elegida antes de confirmar o usa una cuenta de laboratorio.

## Firmas en Windows

Este piloto se distribuye sin firma Authenticode. Si PowerShell bloquea el archivo, conserva la configuración de seguridad. Ejecuta este diagnóstico de solo lectura en PowerShell y comparte al docente únicamente las políticas.

```powershell
powershell.exe -NoProfile -Command "Get-ExecutionPolicy; Get-ExecutionPolicy -List"
```

| Resultado | Qué hacer |
|---|---|
| RemoteSigned | Windows puede exigir firma si el archivo conserva la marca de descarga. Revisa el origen y el contenido con el docente. |
| AllSigned | Solicita los scripts firmados por un editor de confianza. |
| Restricted | Consulta al responsable del equipo sobre un canal de instalación autorizado. |
| MachinePolicy o UserPolicy definidas | Respeta las directivas de tu institución. Contacta a soporte. |

La línea de inicio comprueba la política de Windows PowerShell antes de descargar y se detiene con AllSigned o Restricted. No cambia directivas ni desbloquea archivos. La huella SHA-256 detecta cambios de contenido y no otorga una firma digital. Referencias de Microsoft sobre [políticas](https://learn.microsoft.com/powershell/module/microsoft.powershell.core/about/about_execution_policies) y [archivos descargados](https://learn.microsoft.com/powershell/module/microsoft.powershell.utility/unblock-file).

## Etapas y alcance

1. El comando descarga un lanzador desde una revisión fija y verifica su SHA-256. El lanzador descarga el motor y tres módulos de R, y verifica los cuatro. Las descargas temporales se limpian al finalizar.
2. Se muestran datos del equipo y la presencia de las herramientas principales. Una instalación en una carpeta personalizada puede requerir revisión. Solo se inicia la preparación tras escribir SI.
3. Se conservan las instalaciones encontradas. Windows usa WinGet para Windows Terminal, Git, rig y RStudio. macOS usa Homebrew para completar Git, rig y RStudio. Se solicita R 4.6.2 con rig, intentando conservar la versión predeterminada si ya existe otra. Si la selección es ambigua o podría sustituir una edición 4.6 en Mac, se detiene.
4. En Windows se revisa Rtools45 x64 mediante rig y las rutas habituales. Si falta, se solicita solo esa edición. Se comprueba que R pueda compilar una biblioteca de prueba en una carpeta temporal. Los instaladores externos pueden cambiar el registro, las rutas de ejecución y la configuración de R. En modo de usuario, rig puede ajustar los archivos de entorno de otras versiones de R que compartan el compilador. No se desinstalan versiones.
5. `base.R` comprueba la versión elegida y crea la biblioteca personal indicada por R si hace falta. Si pak ya está instalado, comprueba su carga. Si falta, usa `rig system add-pak` con el selector de esa versión. Si la biblioteca o pak fallan, se detiene antes de los paquetes espaciales.
6. `curso.R` usa rig 0.12.1 o compatible. Simula y después instala sf y terra si faltan, junto con sus dependencias. Comprueba que el punto de longitud −99° y latitud 19° se proyecte con este de 500 000 m en EPSG:32614 y que la media de un ráster de prueba sea 2.5. Se conservan las versiones fijadas de R y QGIS. La disponibilidad y las demás versiones dependen de los proveedores. No hay un archivo de bloqueo completo de las dependencias.
7. `control.R` usa el motor de QGIS. El piloto no modifica instalaciones de QGIS existentes ni instala TauDEM, Julia, Rust o Cargo. Estos programas quedan para módulos posteriores. No se agrega al PATH global el GDAL de OSGeo4W.

## Si falta QGIS

**Windows avanzado.** Abre [OSGeo4W Setup](https://download.osgeo.org/osgeo4w/v2/osgeo4w-setup.exe). Selecciona Advanced Install → Install from Internet → raíz local → servidor download.osgeo.org → Desktop → qgis-ltr-full-free. La referencia es 3.44.17-2. Revisa los cambios, las dependencias y las licencias. Si el catálogo cambió, detente y consulta. Para una instalación previa conserva su raíz. Usa una raíz nueva si necesitas preservar otra revisión. Repite la línea al terminar.

**Windows básico.** Solo si el docente lo indica, añade `-WinGetLTR` inmediatamente después de `-File $f` en la línea de Windows. Esta opción pide una segunda confirmación y solicita OSGeo.QGIS_LTR 3.44.17 exacto. Si solo figura 3.44.16 o falta esa edición, usa la ruta avanzada. No mezcles proveedores en una misma raíz.

**Mac.** Si falta QGIS, confirma con LTR únicamente si corresponde. El asistente consulta qgis@ltr antes de instalar. Si el canal ofrece otra versión, se detiene. Verifica el resultado y comunica si el lanzador está en una ubicación diferente.

## Cómo saber que terminó

Busca «R espacial OK» y «Control QGIS OK». Se requieren seis algoritmos y un buffer de 100 m con 32 segmentos por cuadrante en EPSG:32614. El resultado debe conservar la clave, ser válido y tener 31 403.3116 m² con error menor a 0.05 m². En Windows se comprueba GDAL 3.13.4 del motor. Los archivos geográficos se crean en una carpeta temporal.

Finalmente abre RStudio y comprueba en su consola la selección efectiva. Si falla, conserva tus otras versiones y consulta al docente.

```r
print(R.version.string)
print(Sys.which("git"))
stopifnot(getRversion() == "4.6.2", nzchar(Sys.which("git")),
          requireNamespace("pak"), requireNamespace("sf"), requireNamespace("terra"))
```

Para reportar una incidencia comparte la etapa y el primer mensaje de error sin rutas personales ni credenciales. La instalación puede estar parcialmente completada. Repite la misma línea después de resolver el problema.

## Mantenimiento y validación

- Para una vista previa sin instalación, añade `-VistaPrevia` inmediatamente después de `-File $f` en Windows o `--vista-previa` después de `/bin/bash "$f"` en Mac. Para seleccionar la instalación docente de QGIS en Windows agrega `-RaizQgis 'C:\OSGeo4W'` después de `-File $f`.
- Al publicar, conserva los commits anteriores en el historial de la rama. Los comandos fijan revisiones y huellas de los archivos. Cualquier cambio en los motores requiere actualizar primero los lanzadores y después las referencias en ambos README. Una fusión que descarte los commits originales requiere regenerar las referencias.
- En Linux de prueba con Python 3 y PowerShell 7, `python3 pruebas/flujo.py` ejecuta 20 escenarios con gestores y plataformas simulados. `python3 pruebas/integridad.py` comprueba localmente ambas instrucciones, revisiones y huellas en un clon con historial completo. Se verificaron la carga de pak, las dos operaciones espaciales y el área del buffer en Linux con R 4.5.0 y QGIS 3.40.6 en copias de ensayo adaptadas solo para esas versiones.
- Antes del uso con estudiantes, validar en Windows x64 y macOS físicos o virtuales con y sin programas previos. Confirmar cancelación, detección de firmas, permisos, compilación en Windows, biblioteca personal, apertura de RStudio, conservación de la versión de R predeterminada, controles geográficos y una segunda ejecución sin reinstalaciones. Registrar cualquier diferencia antes de promover el piloto. No se ha certificado la instalación nativa.

Basado en [intro-ciencia-datos](https://github.com/IVE-edu-mx/intro-ciencia-datos/tree/main/instaladores). Consultar [rig](https://rig.r-lib.org/reference/add.html), [Rtools con rig](https://rig.r-lib.org/reference/rtools.html), [CRAN](https://cran.r-project.org/bin/windows/Rtools/), [WinGet](https://learn.microsoft.com/windows/package-manager/winget/), [QGIS para macOS](https://formulae.brew.sh/cask/qgis@ltr) y [procesamiento de QGIS](https://docs.qgis.org/3.44/en/docs/user_manual/processing/standalone.html).
