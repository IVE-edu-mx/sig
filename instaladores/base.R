# MCVS514 · Comprobar la versión antes de tocar una biblioteca existente.
preparar_base <- function() {
  if (getRversion() != "4.6.2") stop("Se necesita R 4.6.2. Se conserva la versión encontrada.")
  version <- Sys.getenv("IVE_R")
  stopifnot(grepl("^4[.]6([.]2)?(-(arm64|x86_64))?$", version))
  rig <- Sys.which("rig")
  if (!nzchar(rig)) stop("No se localizó rig en esta sesión.")
  rutas <- strsplit(Sys.getenv("R_LIBS_USER"), .Platform$path.sep, fixed = TRUE)[[1]]
  if (!length(rutas) || !nzchar(rutas[1]) || rutas[1] == "NULL") stop("Revisa R_LIBS_USER.")
  lib <- path.expand(rutas[1])
  if (!dir.exists(lib) && !dir.create(lib, recursive = TRUE)) stop("No se pudo crear la biblioteca personal.")
  lib <- normalizePath(lib, mustWork = TRUE)
  if (lib %in% normalizePath(c(.Library, .Library.site), mustWork = FALSE) || file.access(lib, 2) != 0)
    stop("Se requiere una biblioteca personal con permiso de escritura.")
  .libPaths(c(lib, .libPaths()))
  if (!nzchar(system.file(package = "pak"))) {
    message("Instalando pak para la versión de R seleccionada.")
    if (system2(rig, c("system", "add-pak", version)) != 0)
      stop("No se pudo instalar pak. Comprueba la versión de rig y la conexión.")
  }
  if (!requireNamespace("pak", quietly = TRUE))
    stop("pak no carga. Se conservan las bibliotecas para revisión.")
  message("Base R OK. R ", getRversion(), ", pak ", packageVersion("pak"), " y biblioteca personal.")
  if (.Platform$OS.type == "windows") {
    # Verificar el compilador desde la misma distribución de R, sin modificar el PATH global.
    tmp <- tempfile("ive-compilar-")
    stopifnot(dir.create(tmp))
    anterior <- setwd(tmp)
    on.exit({setwd(anterior); unlink(tmp, recursive = TRUE)}, add = TRUE)
    writeLines("void ive_suma(int *x) { *x += 1; }", "prueba.c")
    estado <- system2(file.path(R.home("bin"), "Rcmd.exe"), c("SHLIB", "prueba.c"))
    if (estado != 0 || !file.exists("prueba.dll")) stop("R no pudo compilar con Rtools. Revisa la configuración.")
    message("Rtools OK. Compilación de prueba superada.")
  }
}
preparar_base()
