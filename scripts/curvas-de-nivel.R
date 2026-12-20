# Genera curvas de nivel aleatorias en SVG, en versión clara y oscura.
# Sólo usa R base. Correr desde la raíz del proyecto:
#
#   Rscript scripts/curvas-de-nivel.R          # 4 relieves al azar
#   Rscript scripts/curvas-de-nivel.R 10       # 10 relieves al azar
#   Rscript scripts/curvas-de-nivel.R 1 1234   # repite el relieve de semilla 1234
#
# Con cantidad > 1 y semilla, usa semillas consecutivas (1234, 1235, ...).
# Salida: img/curvas-de-nivel-<semilla>-claro.svg y -oscuro.svg

# Parámetros para jugar ----------------------------------------------------
ancho   <- 1920
alto    <- 1080
niveles <- 21         # más niveles = curvas más juntas
cerros  <- 12          # cantidad de cerros y pozos
radio   <- c(150, 375) # tamaño mínimo y máximo de cada uno, en px
trazo   <- 1.5         # grosor de la curva común
maestra <- 2.7         # grosor de la curva maestra (una cada 5)
paso    <- 8           # resolución de la grilla: menor = más suave y pesado

colores <- c(claro = "#8C6A4F", oscuro = "#C9A884") # --cota de cada tema

# Funciones ----------------------------------------------------------------

# Relieve: suma de cerros y pozos gaussianos, estirados y rotados al azar
relieve <- function(x, y) {
  z <- matrix(0, length(x), length(y))
  for (i in seq_len(cerros)) {
    cx <- runif(1, -0.1, 1.1) * ancho
    cy <- runif(1, -0.1, 1.1) * alto
    r <- runif(2, radio[1], radio[2])
    giro <- runif(1, 0, pi)
    altura <- sample(c(-1, 1), 1, prob = c(0.35, 0.65)) * runif(1, 0.4, 1)
    z <- z + altura * outer(x, y, function(px, py) {
      u <- (px - cx) * cos(giro) + (py - cy) * sin(giro)
      v <- (py - cy) * cos(giro) - (px - cx) * sin(giro)
      exp(-((u / r[1])^2 + (v / r[2])^2) / 2)
    })
  }
  z
}

generar <- function(semilla) {
  set.seed(semilla)
  x <- seq(0, ancho, by = paso)
  y <- seq(0, alto, by = paso)
  z <- relieve(x, y)

  # Se descartan los extremos, donde la curva sería un punto
  cotas <- seq(min(z), max(z), length.out = niveles + 2)[2:(niveles + 1)]
  curvas <- contourLines(x, y, z, levels = cotas)

  paths <- vapply(curvas, function(cv) {
    es_maestra <- which.min(abs(cotas - cv$level)) %% 5 == 0
    puntos <- paste(sprintf("%.1f %.1f", cv$x, cv$y), collapse = " L")
    sprintf('<path d="M%s" stroke-width="%s"/>', puntos,
            if (es_maestra) maestra else trazo)
  }, character(1))

  for (tema in names(colores)) {
    archivo <- file.path("img", sprintf("curvas-de-nivel-%d-%s.svg", semilla, tema))
    writeLines(c(
      sprintf('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" width="%d" height="%d">',
              ancho, alto, ancho, alto),
      sprintf('<g fill="none" stroke="%s" stroke-linecap="round" stroke-linejoin="round" opacity="0.85">',
              colores[[tema]]),
      paths, "</g>", "</svg>"
    ), archivo)
    message(archivo)
  }
}

# Ejecución ----------------------------------------------------------------
args <- suppressWarnings(as.integer(commandArgs(trailingOnly = TRUE)))
if (anyNA(args) || (length(args) > 0 && args[1] < 1)) {
  stop("Uso: Rscript scripts/curvas-de-nivel.R [cantidad] [semilla]")
}
if (!dir.exists("img")) stop("Corré el script desde la raíz del proyecto.")

cantidad <- if (length(args) >= 1) args[1] else 4L
semillas <- if (length(args) >= 2) {
  args[2] + seq_len(cantidad) - 1L
} else {
  sample.int(99999L, cantidad)
}

for (s in semillas) generar(s)
