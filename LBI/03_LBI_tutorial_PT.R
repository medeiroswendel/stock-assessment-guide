######################################################################
# INDICADORES BASEADOS EM COMPRIMENTO (LBI)
# Script tutorial para avaliações de estoques com dados limitados
#
# Espécie exemplo: Tambaqui (Colossoma macropomum)
#
# Este script:
#   1. Carrega os pacotes e as funções LBI
#   2. Define os parâmetros biológicos da espécie
#   3. Carrega os dados de frequência de comprimentos
#   4. Converte as frequências de comprimento em frequências em peso
#   5. Calcula os indicadores LBI
#   6. Gera gráficos e uma tabela de status
#   7. Exporta os resultados e cria um relatório automático
######################################################################


######################################################################
# 1. LIMPAR O AMBIENTE DE TRABALHO
######################################################################

rm(list = ls())


######################################################################
# 2. CARREGAR OS PACOTES
######################################################################

# Se algum pacote estiver ausente, execute o script 01_install_packages.R
library(dplyr)
library(reshape2)
library(writexl)
library(gdtools)

######################################################################
# 3. CARREGAR AS FUNÇÕES LBI
######################################################################

# O primeiro script contém as funções principais dos Indicadores
# Baseados em Comprimento, desenvolvidas pelo ICES.
source(
  "https://raw.githubusercontent.com/ices-tools-dev/LBIndicator_shiny/master/utilities.R"
)

# O segundo script contém funções auxiliares para gráficos,
# tabelas de status e geração do relatório neste prático.
source(
  "https://raw.githubusercontent.com/wmedeirosleal/data_limited_course/main/R/lbi_toolbox.R"
)


######################################################################
# 4. DEFINIR AS INFORMAÇÕES DO ESTOQUE E OS PARÂMETROS BIOLÓGICOS
######################################################################

# Nome da espécie
species <- "Colossoma macropomum"

# Unidade de comprimento
length_unit <- "cm"

# Relação peso-comprimento:
#
#   W = a * L^b
#
# onde W é o peso (g) e L é o comprimento total (cm).
# Fonte: Isaac & Ruffino (1996)
lw_a <- 0.028
lw_b <- 2.92

# Largura das classes de comprimento nos dados de entrada
bin_width <- 1

# Comprimento assintótico (Linf) — Campos et al. (2015)
Linf <- 100

# Comprimento de primeira maturação (Lmat)
# Fonte: Araújo-Lima & Goulding (1998); Ruffino & Isaac (1996)
Lmat <- 50

# Razão entre a mortalidade natural (M) e a taxa de crescimento
# de von Bertalanffy (K)  — Campos et al. (2015)
MK_ratio <- 2.5

# Número de anos recentes exibidos na tabela de status
recent_years <- 10


######################################################################
# 5. CARREGAR OS DADOS DE FREQUÊNCIA DE COMPRIMENTOS
######################################################################

# Os dados de exemplo são carregados a partir de um arquivo CSV local.
# Para usar seus próprios dados, substitua o caminho abaixo pelo
# caminho do seu arquivo, por exemplo: data_source <- "meus_dados.csv"
data_source <- paste0(
  "https://raw.githubusercontent.com/medeiroswendel/",
  "stock-assessment-guide/main/LBI/TAM_Freq.csv"
)

length_freq <- read.csv(
  data_source,
  header = TRUE
)

# Inspecionar as primeiras linhas do conjunto de dados.
head(length_freq)

# Estrutura esperada:
#   - primeira coluna : classe de comprimento (cm)
#   - colunas restantes: frequência por ano

# Gráfico de distribuição de frequências de comprimento por ano
p1 <- lb_plot_freq(length_freq)
p1


######################################################################
# 6. CONVERTER FREQUÊNCIAS DE COMPRIMENTO EM FREQUÊNCIAS EM PESO
######################################################################

# Alguns cálculos dos LBI requerem as frequências expressas em peso.
# A conversão utiliza a relação peso-comprimento definida acima.
weight_freq <- freq_to_weight(
  length_freq,
  lw_a,
  lw_b
)

head(weight_freq)


######################################################################
# 7. CALCULAR OS INDICADORES BASEADOS EM COMPRIMENTO
######################################################################

lbi_results <- lb_ind(
  data     = length_freq,
  binwidth = bin_width,
  linf     = Linf,
  lmat     = Lmat,
  mk_ratio = MK_ratio,
  weight   = weight_freq
)

# Visualizar a tabela completa de indicadores.
lbi_results


######################################################################
# 8. EXPORTAR OS RESULTADOS DOS INDICADORES
######################################################################

write_xlsx(
  lbi_results,
  "LBI_results.xlsx"
)


######################################################################
# 9. PLOTAR TODOS OS INDICADORES LBI
######################################################################

# Esta função gera os grupos principais de indicadores baseados em
# comprimento: conservação, rendimento ótimo e indicadores de RMS.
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
# 10. CRIAR A TABELA DE STATUS PARA OS ANOS MAIS RECENTES
######################################################################

# A tabela de semáforo (traffic light) resume o status do estoque
# para cada indicador nos anos mais recentes definidos acima.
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
# 11. CRIAR UM RELATÓRIO LBI AUTOMÁTICO
######################################################################

# O relatório combina o gráfico de frequências, os gráficos de
# indicadores e a tabela de status em um documento Word.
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
# FIM DO SCRIPT
######################################################################
