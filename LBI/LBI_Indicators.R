###############################################################################
#                                                                             #
#              ICES MSY Reference Points Framework                            #
#                  Length-Based Indicators (LBI)                              #
#                                                                             #
# Adaptado de: Wendell Medeiros-Leal                                          #
# GitHub: https://github.com/ices-tools-dev/LBIndicator_shiny                 #
# GitHub: https://github.com/wmedeirosleal/data_limited_course                #                                                                            #
###############################################################################

#==============================================================================
# 1. Limpar ambiente
#==============================================================================

rm(list = ls())

#==============================================================================
# 2. Diretório de trabalho
#==============================================================================

# Defina o diretório onde estão os arquivos do projeto
setwd("CAMINHO/DO/SEU/PROJETO")

#==============================================================================
# 3. Carregar pacotes
#==============================================================================


library(readxl)
library(flextable)
library(dplyr)
library(officer)
library(reshape2)
library(readr)

#==============================================================================
# 4. Carregar funções do ICES LBI e para construir a tabela de resultados
#==============================================================================

source("https://raw.githubusercontent.com/ices-tools-dev/LBIndicator_shiny/master/utilities.R")
source("https://raw.githubusercontent.com/wmedeirosleal/data_limited_course/main/LBI/lbi_table.R")
source("https://raw.githubusercontent.com/wmedeirosleal/data_limited_course/main/LBI/lbi_plot.R")


#==============================================================================
# 5. Parâmetros do estudo
#==============================================================================

# Espécie
species <- "Colossoma macropomum"

# Arquivo de entrada

# Relação peso-comprimento (W = aL^b)
a <- 0.028
b <- 2.91

# Parâmetros biológicos
binwidth <- 1
Linf     <- 100
Lmat     <- 50
MK_ratio <- 1.55

# Arquivo de saída
output_file <- "TAM_Results_LBI.csv"

#==============================================================================
# 6. Importar dados
#==============================================================================

TAM_Freq  <- read.csv("TAM_Freq.csv")


#==============================================================================
# 7. Converter frequência em biomassa
#==============================================================================

freq_to_weight <- function(df, a, b){
  
  weight <- a * (df$Length ^ b)
  
  df[-1] <- sweep(df[-1], 1, weight, "*")
  
  return(df)
}

TAM_Wal <- freq_to_weight(
  TAM_Freq,
  a = a,
  b = b
)

head(TAM_Wal)

#==============================================================================
# 8. Calcular os indicadores LBI
#==============================================================================

LBI_results <- lb_ind(
  data     = TAM_Freq,
  binwidth = binwidth,
  linf     = Linf,
  lmat     = Lmat,
  mk_ratio = MK_ratio,
  TAM_Wal
)



#==============================================================================
# 9. Plotar os indicadores LBI
#==============================================================================


pdf("LBI_plot.pdf", width = 10, height = 12)


lb_plot_all(
  data = TAM_Freq,
  binwidth = binwidth,
  l_units = "cm",
  linf = Linf,
  lmat = Lmat,
  mk_ratio = MK_ratio,
  weight = TAM_Wal
)

dev.off()



#==============================================================================
# 10. Tabela (traffic ligth) os indicadores LBI
#==============================================================================

Tabela <- lb_table(
  data = TAM_Freq,
  binwidth = binwidth,
  l_units = "cm",
  linf = Linf,
  lmat = Lmat,
  mk_ratio = MK_ratio,
  weight = TAM_Wal
)

Tabela # Para visualizar a tabela 

doc <- read_docx()

doc <- body_add_flextable(doc, Tabela)

print(doc, target = "LBI_Table.docx")



#==============================================================================
# 11. Exportar resultados
#==============================================================================

write_excel_csv(
  LBI_results,
  output_file,
  delim = ","
)

#==============================================================================
# 12. Criação de um Relatório dos dados como output 
#==============================================================================
lbi_report(
  output_file = "LBI_report.docx",
  stock.name = species,
  plot.freq = p1,
  plot.LBI = plot.LBI,
  tab = status_table
)

#==============================================================================
# 13. Fim
#==============================================================================

message("Análise concluída com sucesso!")
