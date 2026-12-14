######################################################################
#                                                                    #
# Marco de puntos de referencia MSY del ICES                         #
# Categorías de stock 3 y 4 — stocks con datos limitados             #
# Método: Length-Based Spawning Potential Ratio (LBSPR)              #
#                                                                    #
# Script tutorial reproducible en español                            #
# Adaptado de Wendell Medeiros-Leal                                  #
#                                                                    #
######################################################################


######################################################################
# 1. LIMPIAR EL ENTORNO DE TRABAJO
######################################################################

rm(list = ls())


######################################################################
# 2. CARGAR LOS PAQUETES
######################################################################

# Si algún paquete no está instalado, ejecute primero 01_install_packages.R

library(LBSPR)
library(tidyverse)
library(patchwork)


######################################################################
# 3. DEFINIR LA INFORMACIÓN DEL STOCK Y LOS PARÁMETROS BIOLÓGICOS
######################################################################

# IMPORTANTE:
# Para mantener el análisis reproducible, coloque este script en la
# misma carpeta que el archivo de datos de frecuencia de tallas.
#
# Así no es necesario usar setwd() con una ruta absoluta específica
# de su computador.
dir()
length_file <- "TAM_Freq.csv"

# Nombre de la especie
species <- "Colossoma macropomum"

# Parámetros de historia de vida
Linf <- 100    # longitud asintótica (cm, LT) — Isaac & Ruffino (1996)
L50  <- 50     # longitud de primera madurez (cm, LT)
               # Fuente: Araújo-Lima & Goulding (1998); Ruffino & Isaac (1996)
L95  <- 57     # longitud en que el 95% de los individuos están maduros (cm, LT)
               # Estimado a partir de la razón L95/L50 típica de la especie
MK   <- 2.5    # razón M/K  — Campos et al. (2015); M = 0.45, K = 0.18

# Unidad de talla
length_unit <- "cm"

# Coeficiente de variación de Linf
CVLinf <- 0.10

# SPR objetivo usado para la comparación con la estructura de tallas
# Para especies tropicales, 0.40 es un proxy común del SPR en el RMS
SPR_target <- 0.40

# Anchura de las clases de talla en los datos de entrada
bin_width <- 1

# Línea de referencia para el SPR
# SPR = 0.40 es el punto de referencia proxy de RMS utilizado aquí
SPR_reference <- 0.40

# Línea de referencia para F/M
FM_reference <- 1.00

# Línea de referencia para la selectividad
# Aquí se usa Lmat como talla mínima de referencia,
# indicando que los individuos deben capturarse a partir de la madurez.
SL_reference <- 50


######################################################################
# 4. FUNCIÓN PARA CREAR EL OBJETO DE PARÁMETROS LBSPR
######################################################################

create_lbspr_parameters <- function(species,
                                    Linf,
                                    L50,
                                    L95,
                                    MK,
                                    length_unit = "cm",
                                    CVLinf = 0.10,
                                    SPR_target = NULL,
                                    bin_width = NULL) {

  pars <- new("LB_pars", verbose = FALSE)

  pars@Species <- species
  pars@Linf    <- Linf
  pars@L50     <- L50
  pars@L95     <- L95
  pars@MK      <- MK
  pars@L_units <- length_unit
  pars@CVLinf  <- CVLinf

  if (!is.null(SPR_target)) {
    pars@SPR <- SPR_target
  }

  if (!is.null(bin_width)) {
    pars@BinWidth <- bin_width
  }

  return(pars)
}


######################################################################
# 5. FUNCIÓN PARA CARGAR LOS DATOS DE FRECUENCIA DE TALLAS
######################################################################

load_length_data <- function(pars,
                             length_file,
                             data_type = "freq",
                             header = TRUE) {

  length_data <- new(
    "LB_lengths",
    LB_pars  = pars,
    file     = length_file,
    dataType = data_type,
    header   = header
  )

  return(length_data)
}


######################################################################
# 6. FUNCIÓN PARA AJUSTAR EL MODELO LBSPR
######################################################################

run_lbspr_model <- function(pars,
                            length_data,
                            verbose = FALSE) {

  fit <- LBSPRfit(
    pars,
    length_data,
    verbose = verbose
  )

  return(fit)
}


######################################################################
# 7. FUNCIÓN PARA CALCULAR LOS INTERVALOS DE CONFIANZA DEL 95%
######################################################################

calculate_lbspr_ci95 <- function(fit) {

  # Matriz con los principales indicadores estimados por el modelo
  estimates <- matrix(
    c(
      fit@SL50,
      fit@SL95,
      fit@FM,
      fit@SPR
    ),
    ncol  = 4,
    byrow = FALSE
  )

  colnames(estimates) <- c("SL50", "SL95", "FM", "SPR")

  # Intervalos de confianza aproximados usando 1.96 * error estándar
  ci_lower <- estimates - 1.96 * sqrt(fit@Vars)
  ci_upper <- estimates + 1.96 * sqrt(fit@Vars)

  # Reemplazar valores no finitos por cero
  ci_lower[!is.finite(ci_lower)] <- 0
  ci_upper[!is.finite(ci_upper)] <- 0

  # Corregir límites inferiores negativos
  ci_lower[ci_lower < 0] <- 0
  ci_upper[ci_upper < 0] <- 0

  # Aplicar límites de los parámetros
  # F/M no puede ser negativo
  ci_lower[ci_lower[, "FM"] < 0, "FM"] <- 0

  # SPR debe estar entre 0 y 1
  ci_lower[ci_lower[, "SPR"] < 0, "SPR"] <- 0
  ci_upper[ci_upper[, "SPR"] > 1, "SPR"] <- 1

  # Redondear los límites del IC
  ci_lower <- round(ci_lower, 2)
  ci_upper <- round(ci_upper, 2)

  # Organizar la tabla final de resultados
  ci95_table <- data.frame(
    year = fit@Years,

    SPR       = round(fit@SPR, 2),
    SPR_lower = ci_lower[, "SPR"],
    SPR_upper = ci_upper[, "SPR"],

    SL50       = round(fit@SL50, 2),
    SL50_lower = ci_lower[, "SL50"],
    SL50_upper = ci_upper[, "SL50"],

    SL95       = round(fit@SL95, 2),
    SL95_lower = ci_lower[, "SL95"],
    SL95_upper = ci_upper[, "SL95"],

    FM       = round(fit@FM, 2),
    FM_lower = ci_lower[, "FM"],
    FM_upper = ci_upper[, "FM"]
  )

  return(ci95_table)
}


######################################################################
# 8. FUNCIÓN PARA CONVERTIR LOS RESULTADOS A FORMATO LARGO
######################################################################

reshape_lbspr_results <- function(ci95_table) {

  results_long <- ci95_table %>%
    pivot_longer(
      cols      = -year,
      names_to  = "variable",
      values_to = "value"
    ) %>%
    mutate(
      indicator = case_when(
        str_detect(variable, "_lower$") ~ str_remove(variable, "_lower$"),
        str_detect(variable, "_upper$") ~ str_remove(variable, "_upper$"),
        TRUE ~ variable
      ),
      statistic = case_when(
        str_detect(variable, "_lower$") ~ "lower",
        str_detect(variable, "_upper$") ~ "upper",
        TRUE ~ "estimate"
      )
    ) %>%
    select(-variable) %>%
    pivot_wider(
      names_from  = statistic,
      values_from = value
    ) %>%
    select(year, indicator, estimate, lower, upper)

  return(results_long)
}


######################################################################
# 9. TEMA GRÁFICO ESTÁNDAR
######################################################################

lbspr_theme <- function() {

  theme_bw() +
    theme(
      legend.position  = "none",
      panel.spacing    = unit(0.1, "lines"),
      strip.text.x     = element_text(size = 10),
      axis.text        = element_text(colour = "black", size = 9),
      axis.text.x      = element_text(hjust = 0.5, size = rel(1)),
      axis.text.y      = element_text(hjust = 1,   size = rel(1.2)),
      axis.title.x     = element_text(
        face   = "bold",
        size   = rel(1.2),
        margin = margin(t = 6)
      ),
      axis.title.y     = element_text(
        face   = "bold",
        size   = rel(1.3),
        margin = margin(r = 6)
      ),
      panel.background = element_rect(fill = "white", colour = "black")
    )
}


######################################################################
# 10. FUNCIÓN PARA GRAFICAR INDICADORES CON IC DEL 95%
######################################################################

plot_indicator_ci95 <- function(data,
                                selected_indicator,
                                y_label,
                                reference_line   = NULL,
                                y_limits         = NULL,
                                reference_colour = "red") {

  plot <- data %>%
    filter(indicator == selected_indicator) %>%
    ggplot(aes(x = year, y = estimate)) +
    geom_errorbar(
      aes(ymin = lower, ymax = upper),
      width  = 0.2,
      colour = "black"
    ) +
    geom_point(size = 1.8) +
    scale_x_continuous(
      breaks = sort(unique(data$year))
    ) +
    labs(x = "", y = y_label) +
    lbspr_theme()

  if (!is.null(reference_line)) {
    plot <- plot +
      geom_hline(
        yintercept = reference_line,
        colour     = reference_colour,
        linetype   = "dashed",
        linewidth  = 0.5
      )
  }

  if (!is.null(y_limits)) {
    plot <- plot +
      scale_y_continuous(limits = y_limits)
  }

  return(plot)
}


######################################################################
# 11. FUNCIÓN PARA GRAFICAR LA SELECTIVIDAD SL50 Y SL95 CON IC 95%
######################################################################

plot_selectivity_ci95 <- function(data,
                                  reference_line = NULL) {

  pos <- position_dodge(width = 0.25)

  plot <- data %>%
    filter(indicator %in% c("SL50", "SL95")) %>%
    mutate(
      indicator = fct_relevel(indicator, "SL50", "SL95")
    ) %>%
    ggplot(
      aes(
        x      = year,
        y      = estimate,
        group  = indicator,
        colour = indicator,
        shape  = indicator
      )
    ) +
    geom_errorbar(
      aes(ymin = lower, ymax = upper),
      width    = 0.3,
      colour   = "black",
      position = pos
    ) +
    geom_point(size = 2, position = pos) +
    scale_colour_manual(
      name   = "",
      values = c("SL50" = "#000000", "SL95" = "#E69F00")
    ) +
    scale_shape_manual(
      name   = "",
      values = c("SL50" = 16, "SL95" = 17)
    ) +
    scale_x_continuous(
      breaks = sort(unique(data$year))
    ) +
    labs(
      x = "Año",
      y = expression(bold(Selectividad~SL[50]~y~SL[95]))
    ) +
    theme_bw() +
    theme(
      legend.position      = c(1, 1),
      legend.justification = c("right", "top"),
      legend.box.just      = "right",
      legend.margin        = margin(10, 10, 10, 10),
      legend.text          = element_text(size = 11),
      legend.key.size      = unit(6, "mm"),
      legend.background    = element_blank(),
      panel.spacing        = unit(0.1, "lines"),
      strip.text.x         = element_text(size = 10),
      axis.text            = element_text(colour = "black", size = 9),
      axis.text.x          = element_text(hjust = 0.5, size = rel(1)),
      axis.text.y          = element_text(hjust = 1,   size = rel(1.2)),
      axis.title.x         = element_text(
        face   = "bold",
        size   = rel(1.2),
        margin = margin(t = 6)
      ),
      axis.title.y         = element_text(
        face   = "bold",
        size   = rel(1.3),
        margin = margin(r = 6)
      ),
      panel.background     = element_rect(fill = "white", colour = "black")
    )

  if (!is.null(reference_line)) {
    plot <- plot +
      geom_hline(
        yintercept = reference_line,
        colour     = "red",
        linetype   = "dashed",
        linewidth  = 0.5
      )
  }

  return(plot)
}


######################################################################
# 12. CREAR EL OBJETO DE PARÁMETROS LBSPR
######################################################################

pars <- create_lbspr_parameters(
  species     = species,
  Linf        = Linf,
  L50         = L50,
  L95         = L95,
  MK          = MK,
  length_unit = length_unit,
  CVLinf      = CVLinf
)


######################################################################
# 13. CARGAR LOS DATOS DE FRECUENCIA DE TALLAS
######################################################################

length_data <- load_length_data(
  pars        = pars,
  length_file = length_file,
  data_type   = "freq",
  header      = TRUE
)


######################################################################
# 14. INSPECCIÓN INICIAL DE LAS COMPOSICIONES DE TALLAS
######################################################################

# Este gráfico es generado por el propio paquete LBSPR.
# Úselo para inspeccionar visualmente la composición de tallas por año.

plotSize(length_data)


######################################################################
# 15. AJUSTAR EL MODELO LBSPR
######################################################################

lbspr_fit <- run_lbspr_model(
  pars        = pars,
  length_data = length_data,
  verbose     = FALSE
)


######################################################################
# 16. EXAMINAR LOS RESULTADOS DEL MODELO
######################################################################

# Tabla interna con las estimaciones del modelo
lbspr_fit@Ests

# Gráficos diagnósticos del paquete LBSPR
plotSize(lbspr_fit)
plotMat(lbspr_fit)
plotEsts(lbspr_fit)


######################################################################
# 17. COMPARAR CON LA ESTRUCTURA DE TALLAS OBJETIVO
######################################################################

# Crear un nuevo objeto de parámetros para el gráfico de objetivo

target_pars <- create_lbspr_parameters(
  species     = species,
  Linf        = Linf,
  L50         = L50,
  L95         = L95,
  MK          = MK,
  length_unit = length_unit,
  CVLinf      = CVLinf,
  SPR_target  = SPR_target,
  bin_width   = bin_width
)

target_length_data <- load_length_data(
  pars        = target_pars,
  length_file = length_file,
  data_type   = "freq",
  header      = TRUE
)

target_fit <- run_lbspr_model(
  pars        = target_pars,
  length_data = target_length_data,
  verbose     = FALSE
)

# Elegir el año que se usará en el gráfico de comparación con el objetivo.
# Cambie este valor si es necesario.
target_year <- 3

target_pars@SL50 <- target_fit@SL50[target_year]
target_pars@SL95 <- target_fit@SL95[target_year]

plotTarg(
  target_pars,
  target_length_data,
  yr = target_year
)


######################################################################
# 18. CALCULAR LOS INTERVALOS DE CONFIANZA DEL 95%
######################################################################

results_ci95 <- calculate_lbspr_ci95(lbspr_fit)

print(results_ci95)


######################################################################
# 19. GUARDAR LA TABLA DE RESULTADOS
######################################################################

write_csv(
  results_ci95,
  "LBSPR_resultados_IC95.csv"
)


######################################################################
# 20. CONVERTIR LOS RESULTADOS A FORMATO LARGO
######################################################################

results_long <- reshape_lbspr_results(results_ci95)

print(results_long)


######################################################################
# 21. CREAR LOS GRÁFICOS FINALES
######################################################################

# 21.1 Razón del Potencial Reproductivo — SPR

plot_SPR <- plot_indicator_ci95(
  data               = results_long,
  selected_indicator = "SPR",
  y_label            = "Razón del Potencial\nReproductivo (SPR)",
  reference_line     = SPR_reference,
  y_limits           = c(0, 1)
)

plot_SPR


# 21.2 Razón entre mortalidad por pesca y mortalidad natural — F/M

plot_FM <- plot_indicator_ci95(
  data               = results_long,
  selected_indicator = "FM",
  y_label            = "F/M",
  reference_line     = FM_reference,
  y_limits           = NULL
)

plot_FM


# 21.3 Selectividad — SL50 y SL95

plot_SL <- plot_selectivity_ci95(
  data           = results_long,
  reference_line = SL_reference
)

plot_SL


######################################################################
# 22. COMBINAR LOS GRÁFICOS EN UN ÚNICO PANEL CON PATCHWORK
######################################################################

final_panel <-
  (plot_SL / plot_FM / plot_SPR) +
  plot_annotation(
    title    = paste("Indicadores LBSPR —", species),
    theme    = theme(
      plot.title    = element_text(face = "bold", size = 14),
      plot.subtitle = element_text(size = 11)
    )
  )

final_panel


######################################################################
# 23. GUARDAR LA FIGURA FINAL
######################################################################

ggsave(
  filename = "LBSPR_panel_indicadores_IC95.png",
  plot     = final_panel,
  width    = 8,
  height   = 12,
  dpi      = 300
)

ggsave(
  filename = "LBSPR_panel_indicadores_IC95.pdf",
  plot     = final_panel,
  width    = 8,
  height   = 12
)


######################################################################
# FIN DEL SCRIPT
######################################################################
