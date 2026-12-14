######################################################################
# CONFIGURAÇÃO DO CURSO: INSTALAR OS PACOTES R NECESSÁRIOS
# LBSPR e Indicadores Baseados em Comprimento (LBI)
#
# Execute este script uma vez antes da sessão prática.
# NÃO é necessário reinstalar os pacotes toda vez que usar o R.
######################################################################

# Lista de pacotes utilizados pelos scripts de tutorial LBSPR e LBI.
required_packages <- c(
  # Análise LBSPR
  "LBSPR",
  "tidyverse",
  "patchwork",

  # Análise LBI e geração de relatórios
  "readxl",
  "reshape2",
  "writexl",
  "ggplot2",
  "gridExtra",
  "gdtools",    # medição de fontes — necessário para o flextable
  "flextable",
  "officer",
  "rmarkdown",
  "knitr",
  "dplyr",
  "tidyr"
)

# Verificar quais pacotes ainda não estão instalados.
installed_packages  <- rownames(installed.packages())
packages_to_install <- setdiff(required_packages, installed_packages)

# Instalar apenas os pacotes que estão faltando.
if (length(packages_to_install) > 0) {
  message("Instalando pacotes ausentes: ", paste(packages_to_install, collapse = ", "))
  install.packages(packages_to_install, dependencies = TRUE)
} else {
  message("Todos os pacotes necessários já estão instalados.")
}

# Verificação opcional: carregar cada pacote para confirmar a instalação.
invisible(
  lapply(required_packages, function(pkg) {
    suppressPackageStartupMessages(
      library(pkg, character.only = TRUE)
    )
  })
)

# O relatório Word automático do LBI é gerado com R Markdown e requer o Pandoc.
# O RStudio normalmente já inclui o Pandoc. Esta verificação avisa os alunos
# caso ele não esteja disponível.
if (requireNamespace("rmarkdown", quietly = TRUE)) {
  if (rmarkdown::pandoc_available()) {
    message("Pandoc encontrado: a geração automática do relatório Word deve funcionar.")
  } else {
    warning(
      "Pandoc não foi encontrado. A análise LBI funcionará normalmente, ",
      "mas o relatório Word automático pode não ser criado. ",
      "Usar o RStudio é a solução mais simples para a maioria dos alunos."
    )
  }
}

message("Configuração concluída. Você já pode executar os scripts de tutorial LBSPR e LBI.")
