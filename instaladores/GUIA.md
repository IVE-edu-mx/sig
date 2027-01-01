# Ayuda de instalación · IVE

[Volver a la instalación en una línea](README.md)

Comienza en una cuenta normal con conexión a internet. No necesitas iniciar sesión en GitHub. En Windows, si faltan programas necesitas [WinGet](https://learn.microsoft.com/windows/package-manager/winget/). Si te pide reabrir PowerShell, ciérralo, vuelve a abrirlo y pega la misma línea. En macOS usa Terminal nativa con [Homebrew](https://brew.sh/). Revisa la compatibilidad de tu equipo si tienes Mac Intel.

Los lanzadores descargan el motor y los dos módulos de R desde una revisión fija y verifican sus huellas SHA-256 antes de iniciarlos. Una diferencia interrumpe la descarga antes de instalar. El plan puede modificar bibliotecas personales y dependencias. Si usas el equipo para investigación, valora una cuenta de laboratorio separada.

## Qué cambia

1. Busca Git, rig y RStudio en ubicaciones habituales. Si tienes instalaciones personalizadas, revisa primero la vista previa local. Puede omitir ubicaciones no estándar.
2. Instala componentes faltantes con el gestor correspondiente. Solicita R 4.6.2 mediante rig. Ante otras instalaciones detectadas pide conservar el valor predeterminado. No edita tus proyectos. Los proveedores pueden crear accesos, configurar PATH o pedir permisos. No hay reversión automática.
3. Usa rig 0.12.1 o compatible para resolver e instalar sf y terra si faltan, junto con sus dependencias en la biblioteca del usuario. El plan se muestra antes de aplicar dentro de la sesión autorizada. Puede cambiar dependencias. Las versiones de paquetes de R, Git, rig y RStudio dependen del catálogo del proveedor. Si trabajas en investigación, usa una cuenta de laboratorio separada.
4. Comprueba una transformación de coordenadas y una media ráster. Busca QGIS en una fase separada. Conserva instalaciones existentes. El asistente no desinstala ni actualiza QGIS, TauDEM o GRASS.

## Si falta QGIS

**Windows avanzado.** Abre [OSGeo4W Setup](https://download.osgeo.org/osgeo4w/v2/osgeo4w-setup.exe). Selecciona Advanced Install → Install from Internet → raíz local → servidor download.osgeo.org → Desktop → qgis-ltr-full-free. La referencia es 3.44.17-2. Revisa los cambios, las dependencias y las licencias. Si el catálogo cambió, detente y consulta. Para una instalación previa conserva su raíz. Usa una raíz nueva si necesitas preservar otra revisión. Repite la línea al terminar.

**Windows básico.** Solo si el docente lo indica, añade -WinGetLTR después de $f al final de la línea de Windows, justo antes de la llave de cierre. Esta opción pide una segunda confirmación y solicita OSGeo.QGIS_LTR 3.44.17 exacto. Si solo figura 3.44.16 o falta esa edición, usa la ruta avanzada. No mezcles proveedores en una misma raíz.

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

Con -VistaPrevia en iniciar.ps1 o --vista-previa en iniciar.sh los lanzadores muestran una vista previa básica de Git, rig y RStudio. La comprobación completa de versiones y paquetes ocurre al aplicar. Para elegir la distribución docente en Windows agrega -RaizQgis 'C:\OSGeo4W' antes de la llave de cierre. El asistente no impone esa ruta en otras computadoras. Recomendamos probar cada edición en un equipo limpio y uno ya configurado por plataforma, comprobar la segunda ejecución y conservar configuraciones de proyectos y el GDAL independiente de TauDEM.

Adaptación del flujo docente de [intro-ciencia-datos](https://github.com/IVE-edu-mx/intro-ciencia-datos). Referencias de [rig](https://rig.r-lib.org/), [paquetes](https://rig.r-lib.org/reference/pkg.html), [QGIS](https://qgis.org/resources/installation-guide/) y [Procesos](https://docs.qgis.org/3.44/en/docs/user_manual/processing/standalone.html).
