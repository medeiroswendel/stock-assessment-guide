######################################################################
#                                                                    #
# Estrutura de pontos de referência ICES MSY                         #
# Categorias de estoque 3 e 4 — estoques com dados limitados         #
# Método: Length-Based Spawning Potential Ratio (LBSPR)              #
#                                                                    #
# Script tutorial reproduzível em português                          #
# Adaptado de Wendell Medeiros-Leal                                  #
#                                                                    #
######################################################################


######################################################################
# 1. LIMPAR O AMBIENTE DE TRABALHO
######################################################################

rm(list = ls())


######################################################################
# 2. CARREGAR OS PACOTES
######################################################################

# Se algum pacote não estiver instalado, execute 01_install_packages.R

library(LBSPR)
library(tidyverse)
library(patchwork)


######################################################################
# 3. DEFINIR AS INFORMAÇÕES DO ESTOQUE E OS PARÂMETROS BIOLÓGICOS
######################################################################

# IMPORTANTE:
# Para manter a análise reproduzível, coloque este script na mesma
# pasta do arquivo de dados de frequência de comprimento.
#
# Assim, não é necessário usar setwd() com um caminho absoluto
# específico do seu computador.
dir()
length_file <- "TAM_Freq.csv"

# Nome da espécie
species <- "Colossoma macropomum"

# Parâmetros de história de vida
Linf <- 100    # comprimento assintótico (cm, TL) — Isaac & Ruffino (1996)
L50  <- 50     # comprimento de primeira maturação (cm, TL)
               # Fonte: Araújo-Lima & Goulding (1998); Ruffino & Isaac (1996)
L95  <- 55     # comprimento em que 95% dos indivíduos estão maduros (cm, TL)
               # Estimado com base na equação empirica: L95=L50*1.1
MK   <- 1.55    # razão M/K  

# Unidade de comprimento
length_unit <- "cm"

# Coeficiente de variação de Linf
CVLinf <- 0.10

# SPR-alvo usado para a comparação com a estrutura de tamanhos
# Para espécies tropicais, 0.30 é um proxy comum do SPR no RMS
SPR_target <- 0.30

# Largura das classes de comprimento nos dados de entrada
bin_width <- 1

# Linha de referência para o SPR
# SPR = 0.30 é o ponto de referência MSY proxy utilizado aqui
SPR_reference <- 0.30

# Linha de referência para F/M
FM_reference <- 1.00

# Linha de referência para a seletividade
# Aqui usamos Lmat como tamanho mínimo de referência,
# indicando que os indivíduos devem ser capturados a partir da maturidade.
SL_reference <- 50


######################################################################
# 4. FUNÇÃO PARA CRIAR O OBJETO DE PARÂMETROS LBSPR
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
# 5. FUNÇÃO PARA CARREGAR OS DADOS DE FREQUÊNCIA DE COMPRIMENTO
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
# 6. FUNÇÃO PARA AJUSTAR O MODELO LBSPR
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
# 7. FUNÇÃO PARA CALCULAR OS INTERVALOS DE CONFIANÇA DE 95%
######################################################################

calculate_lbspr_ci95 <- function(fit) {

  # Matriz com os principais indicadores estimados pelo modelo
  estimates <- matrix(
    c(
      fit@SL50,
      fit@SL95,
      fit@FM,
      fit@SPR
    ),
    ncol    = 4,
    byrow   = FALSE
  )

  colnames(estimates) <- c("SL50", "SL95", "FM", "SPR")

  # Intervalos de confiança aproximados usando 1.96 * erro padrão
  ci_lower <- estimates - 1.96 * sqrt(fit@Vars)
  ci_upper <- estimates + 1.96 * sqrt(fit@Vars)

  # Substituir valores não finitos por zero
  ci_lower[!is.finite(ci_lower)] <- 0
  ci_upper[!is.finite(ci_upper)] <- 0

  # Corrigir limites inferiores negativos
  ci_lower[ci_lower < 0] <- 0
  ci_upper[ci_upper < 0] <- 0

  # Aplicar limites dos parâmetros
  # F/M não pode ser negativo
  ci_lower[ci_lower[, "FM"] < 0, "FM"] <- 0

  # SPR deve estar entre 0 e 1
  ci_lower[ci_lower[, "SPR"] < 0, "SPR"] <- 0
  ci_upper[ci_upper[, "SPR"] > 1, "SPR"] <- 1

  # Arredondar os limites do IC
  ci_lower <- round(ci_lower, 2)
  ci_upper <- round(ci_upper, 2)

  # Organizar a tabela final de resultados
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
# 8. FUNÇÃO PARA CONVERTER OS RESULTADOS PARA FORMATO LONGO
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
# 9. TEMA GRÁFICO PADRÃO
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
# 10. FUNÇÃO PARA PLOTAR INDICADORES COM IC DE 95%
######################################################################

plot_indicator_ci95 <- function(data,
                                selected_indicator,
                                y_label,
                                reference_line  = NULL,
                                y_limits        = NULL,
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
# 11. FUNÇÃO PARA PLOTAR A SELETIVIDADE SL50 E SL95 COM IC DE 95%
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
      x = "Ano",
      y = expression(bold(Seletividade~SL[50]~e~SL[95]))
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
# 12. CRIAR O OBJETO DE PARÂMETROS LBSPR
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
# 13. CARREGAR OS DADOS DE FREQUÊNCIA DE COMPRIMENTO
######################################################################

length_data <- load_length_data(
  pars        = pars,
  length_file = length_file,
  data_type   = "freq",
  header      = TRUE
)


######################################################################
# 14. INSPEÇÃO INICIAL DAS COMPOSIÇÕES DE COMPRIMENTO
######################################################################

# Este gráfico é gerado pelo próprio pacote LBSPR.
# Use-o para inspecionar visualmente a composição de comprimentos por ano.

plotSize(length_data)


######################################################################
# 15. AJUSTAR O MODELO LBSPR
######################################################################

lbspr_fit <- run_lbspr_model(
  pars        = pars,
  length_data = length_data,
  verbose     = FALSE
)


######################################################################
# 16. EXAMINAR OS RESULTADOS DO MODELO
######################################################################

# Tabela interna com as estimativas do modelo
lbspr_fit@Ests

# Gráficos diagnósticos fornecidos pelo pacote LBSPR
plotSize(lbspr_fit)
plotMat(lbspr_fit)
plotEsts(lbspr_fit)


######################################################################
# 17. COMPARAR COM A ESTRUTURA DE TAMANHOS-ALVO
######################################################################

# Criar um novo objeto de parâmetros para o gráfico de alvo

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

# Escolher o ano que será utilizado no gráfico de comparação com o alvo.
# Altere este valor se necessário.
target_year <- 3

target_pars@SL50 <- target_fit@SL50[target_year]
target_pars@SL95 <- target_fit@SL95[target_year]

plotTarg(
  target_pars,
  target_length_data,
  yr = target_year
)


######################################################################
# 18. CALCULAR OS INTERVALOS DE CONFIANÇA DE 95%
######################################################################

results_ci95 <- calculate_lbspr_ci95(lbspr_fit)

print(results_ci95)


######################################################################
# 19. SALVAR A TABELA DE RESULTADOS
######################################################################

write_csv(
  results_ci95,
  "LBSPR_resultados_IC95.csv"
)


######################################################################
# 20. CONVERTER OS RESULTADOS PARA FORMATO LONGO
######################################################################

results_long <- reshape_lbspr_results(results_ci95)

print(results_long)


######################################################################
# 21. CRIAR OS GRÁFICOS FINAIS
######################################################################

# 21.1 Razão do Potencial de Desova — SPR

plot_SPR <- plot_indicator_ci95(
  data               = results_long,
  selected_indicator = "SPR",
  y_label            = "Razão do Potencial\nde Desova (SPR)",
  reference_line     = SPR_reference,
  y_limits           = c(0, 1)
)

plot_SPR


# 21.2 Razão entre mortalidade por pesca e mortalidade natural — F/M

plot_FM <- plot_indicator_ci95(
  data               = results_long,
  selected_indicator = "FM",
  y_label            = "F/M",
  reference_line     = FM_reference,
  y_limits           = NULL
)

plot_FM


# 21.3 Seletividade — SL50 e SL95

plot_SL <- plot_selectivity_ci95(
  data           = results_long,
  reference_line = SL_reference
)

plot_SL


######################################################################
# 22. COMBINAR OS GRÁFICOS EM UM ÚNICO PAINEL COM PATCHWORK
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
# 23. SALVAR A FIGURA FINAL
######################################################################

ggsave(
  filename = "LBSPR_painel_indicadores_IC95.png",
  plot     = final_panel,
  width    = 8,
  height   = 12,
  dpi      = 300
)

ggsave(
  filename = "LBSPR_painel_indicadores_IC95.pdf",
  plot     = final_panel,
  width    = 8,
  height   = 12
)


######################################################################
# FIM DO SCRIPT
######################################################################
