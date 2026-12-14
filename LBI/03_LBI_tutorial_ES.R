######################################################################
# INDICADORES BASADOS EN TALLA (LBI)
# Script tutorial para evaluaciones de stocks con datos limitados
#
# Especie ejemplo: Tambaquí (Colossoma macropomum)
#
# Este script:
#   1. Carga los paquetes y las funciones LBI
#   2. Define los parámetros biológicos de la especie
#   3. Carga los datos de frecuencia de tallas
#   4. Convierte las frecuencias de talla en frecuencias en peso
#   5. Calcula los indicadores LBI
#   6. Genera gráficos y una tabla de estatus
#   7. Exporta los resultados y crea un informe automático
######################################################################


######################################################################
# 1. LIMPIAR EL ENTORNO DE TRABAJO
######################################################################

rm(list = ls())


######################################################################
# 2. CARGAR LOS PAQUETES
######################################################################

# Si algún paquete no está instalado, ejecute primero 01_install_packages.R
library(dplyr)
library(reshape2)
library(writexl)
library(gdtools)


######################################################################
# 3. CARGAR LAS FUNCIONES LBI
######################################################################

# El primer script contiene las funciones principales de los Indicadores
# Basados en Talla, desarrolladas por el ICES.
source(
  "https://raw.githubusercontent.com/ices-tools-dev/LBIndicator_shiny/master/utilities.R"
)

# El segundo script contiene funciones auxiliares para gráficos,
# tablas de estatus y generación del informe en esta práctica.
source(
  "https://raw.githubusercontent.com/wmedeirosleal/data_limited_course/main/R/lbi_toolbox.R"
)


######################################################################
# 4. DEFINIR LA INFORMACIÓN DEL STOCK Y LOS PARÁMETROS BIOLÓGICOS
######################################################################

# Nombre de la especie
species <- "Colossoma macropomum"

# Unidad de talla
length_unit <- "cm"

# Relación talla-peso:
#
#   W = a * L^b
#
# donde W es el peso (g) y L es la longitud total (cm).
# Fuente: Isaac & Ruffino (1996)
lw_a <- 0.028
lw_b <- 2.92

# Anchura de las clases de talla en los datos de entrada
bin_width <- 1

# Longitud asintótica (Linf) — Campos et al. (2015)
Linf <- 100

# Longitud de primera madurez (Lmat)
# Fuente: Araújo-Lima & Goulding (1998); Ruffino & Isaac (1996)
Lmat <- 50

# Razón entre la mortalidad natural (M) y la tasa de crecimiento
# de von Bertalanffy (K)  — Campos et al. (2015)
MK_ratio <- 1.55

# Número de años recientes mostrados en la tabla de estatus
recent_years <- 5


######################################################################
# 5. CARGAR LOS DATOS DE FRECUENCIA DE TALLAS
######################################################################

# Los datos de ejemplo se cargan desde un archivo CSV local.
# Para usar sus propios datos, reemplace la ruta a continuación por
# la ruta a su archivo, por ejemplo: data_source <- "mis_datos.csv"
data_source <- paste0(
  "https://raw.githubusercontent.com/medeiroswendel/",
  "stock-assessment-guide/main/LBI/TAM_Freq.csv"
)

length_freq <- read.csv(
  data_source,
  header = TRUE
)

# Inspeccionar las primeras filas del conjunto de datos.
head(length_freq)

# Estructura esperada:
#   - primera columna  : clase de talla (cm)
#   - columnas restantes: frecuencia por año

# Gráfico de distribución de frecuencias de talla por año
p1 <- lb_plot_freq(length_freq)
p1


######################################################################
# 6. CONVERTIR FRECUENCIAS DE TALLA EN FRECUENCIAS EN PESO
######################################################################

# Algunos cálculos de los LBI requieren las frecuencias expresadas
# en peso. La conversión utiliza la relación talla-peso definida arriba.
weight_freq <- freq_to_weight(
  length_freq,
  lw_a,
  lw_b
)

head(weight_freq)


######################################################################
# 7. CALCULAR LOS INDICADORES BASADOS EN TALLA
######################################################################

lbi_results <- lb_ind(
  data     = length_freq,
  binwidth = bin_width,
  linf     = Linf,
  lmat     = Lmat,
  mk_ratio = MK_ratio,
  weight   = weight_freq
)

# Ver la tabla completa de indicadores.
lbi_results


######################################################################
# 8. EXPORTAR LOS RESULTADOS DE LOS INDICADORES
######################################################################

write_xlsx(
  lbi_results,
  "LBI_results.xlsx"
)


######################################################################
# 9. GRAFICAR TODOS LOS INDICADORES LBI
######################################################################

# Esta función genera los grupos principales de indicadores basados
# en talla: conservación, rendimiento óptimo e indicadores de RMS.
lbi_plots <- lb_plot_all(
  data     = length_freq,
  binwidth = bin_width,
  l_units  = length_unit,
  linf     = Linf,
  lmat     = Lmat,
  mk_ratio = MK_ratio,
  weight   = weight_freq
)

lbi_plots


######################################################################
# 10. CREAR LA TABLA DE ESTATUS PARA LOS AÑOS MÁS RECIENTES
######################################################################

# La tabla semáforo (traffic light) resume el estatus del stock
# para cada indicador en los años más recientes definidos arriba.
flextable::set_flextable_defaults(font.family = "Arial")

status_table <- lb_table(
  data       = length_freq,
  binwidth   = bin_width,
  l_units    = length_unit,
  linf       = Linf,
  lmat       = Lmat,
  mk_ratio   = MK_ratio,
  weight     = weight_freq,
  last_years = recent_years
)

status_table


######################################################################
# 11. CREAR UN INFORME LBI AUTOMÁTICO
######################################################################

# El informe combina el gráfico de frecuencias, los gráficos de
# indicadores y la tabla de estatus en un documento Word.
lbi_report(
  output_file = "LBI_report.docx",
  stock.name  = species,
  lmat        = Lmat,
  linf        = Linf,
  a_val       = lw_a,
  b_val       = lw_b,
  mkratio     = MK_ratio,
  lbiplot     = lbi_plots,
  tab         = status_table,
  plot1       = p1
)


######################################################################
# FIN DEL SCRIPT
######################################################################
