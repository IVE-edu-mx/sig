# Prueba activa. Solo usa datos sintéticos en un directorio temporal.
control <- function(motor) {
  stopifnot(file.exists(motor), getRversion()=="4.6.2")
  ejecutar <- function(args) {
    out <- system2(motor, args, stdout=TRUE, stderr=TRUE)
    if (!is.null(attr(out,"status"))) stop("Falló qgis_process. Revisar lanzador y dependencias.")
    out
  }
  versiones <- ejecutar("--version")
  print(versiones)
  if (!any(grepl("^QGIS 3[.]44[.]17([^0-9]|$)",versiones))) stop("Revisar la versión de QGIS.")
  if (.Platform$OS.type=="windows" && !any(grepl("GDAL/OGR version 3[.]13[.]4([^0-9]|$)",versiones))) stop("Revisar GDAL de QGIS.")
  lista <- ejecutar(c("--no-python","--skip-loading-plugins","list"))
  for (id in c("buffer","intersection","clip","dissolve","reprojectlayer","shortestpathpointtopoint")) {
    if (!any(grepl(paste0("native:",id,"([[:space:]]|$)"),lista))) stop("Falta native:",id)
  }
  tmp <- tempfile("ive-sig-")
  stopifnot(dir.create(tmp))
  on.exit(unlink(tmp,recursive=TRUE))
  entrada <- file.path(tmp,"punto.gpkg")
  salida <- file.path(tmp,"zona.gpkg")
  x <- sf::st_as_sf(data.frame(clave=1,x=500000,y=2100000),coords=c("x","y"),crs=32614)
  sf::st_write(x,entrada,quiet=TRUE)
  ejecutar(c("--no-python","--skip-loading-plugins","run","native:buffer","--",
             shQuote(paste0("INPUT=",entrada)),"DISTANCE=100","SEGMENTS=32",
             "DISSOLVE=false",shQuote(paste0("OUTPUT=",salida))))
  y <- sf::st_read(salida,quiet=TRUE)
  area <- as.numeric(sf::st_area(y))
  stopifnot(nrow(y)==1,"clave" %in% names(y),y$clave==1,sf::st_is_valid(y),
            sf::st_crs(y)$epsg==32614,abs(area-31403.3116)<0.05)
  message("Control QGIS OK. Área en metros cuadrados: ",round(area,4))
}
control(Sys.getenv("IVE_QGIS"))
