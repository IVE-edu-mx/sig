# MCVS514. Se ejecuta en una sesión separada del proyecto del estudiante.
options(warn = 1)
if (getRversion() != "4.6.2") stop("Se requiere R 4.6.2. Se conserva la versión existente.")
selector <- Sys.getenv("IVE_R")
stopifnot(grepl("^4[.]6([.]2)?(-(arm64|x86_64))?$", selector))
# Usa la biblioteca del usuario de esta versión. No escribe en la biblioteca del sistema.
lib <- strsplit(Sys.getenv("R_LIBS_USER"), .Platform$path.sep, fixed = TRUE)[[1]][1]
if (is.na(lib) || !nzchar(lib) || lib == "NULL") stop("Falta una biblioteca personal.")
lib <- path.expand(lib)
paquetes <- c("sf", "terra")
faltan <- paquetes[!vapply(paquetes, function(x) nzchar(system.file(package=x)), logical(1))]
if (length(faltan)) {
  if (!dir.exists(lib) && !dir.create(lib, recursive=TRUE)) stop("No se pudo crear la biblioteca.")
  if (file.access(lib, 2) != 0) stop("Biblioteca sin permiso de escritura.")
  .libPaths(c(lib, .libPaths()))
  rig <- Sys.which("rig")
  ayuda <- suppressWarnings(system2(rig, c("pkg","install","--help"), stdout=TRUE, stderr=TRUE))
  flags <- c("--library","--r-version","--dry-run")
  if (!is.null(attr(ayuda,"status")) || !all(vapply(flags,function(f) any(grepl(f,ayuda,fixed=TRUE)),logical(1)))) {
    stop("Esta edición de rig no ofrece las opciones necesarias. Conserva tu instalación y consulta al docente.")
  }
  args <- c("pkg","install","--r-version",selector,"--library",shQuote(lib))
  if (system2(rig,c(args,"--dry-run",faltan)) != 0) stop("Falló el plan de paquetes.")
  if (system2(rig,c(args,faltan)) != 0) stop("Falló la instalación de paquetes.")
}
# Controles numéricos independientes de QGIS.
for (p in paquetes) message(p," ",packageVersion(p))
p <- sf::st_sfc(sf::st_point(c(-99,19)),crs=4326)
stopifnot(abs(sf::st_coordinates(sf::st_transform(p,32614))[1,1]-500000)<0.01)
r <- terra::rast(nrows=2,ncols=2)
terra::values(r) <- 1:4
stopifnot(abs(terra::global(r,"mean")[1,1]-2.5)<1e-8)
message("R espacial OK. Este 500000 m y media 2.5.")
