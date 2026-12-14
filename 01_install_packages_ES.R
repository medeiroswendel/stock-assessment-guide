######################################################################
# CONFIGURACIÓN DEL CURSO: INSTALAR LOS PAQUETES R NECESARIOS
# LBSPR e Indicadores Basados en Talla (LBI)
#
# Ejecute este script una vez antes de la sesión práctica.
# NO es necesario reinstalar los paquetes cada vez que use R.
######################################################################

# Lista de paquetes utilizados por los scripts de tutorial LBSPR y LBI.
required_packages <- c(
  # Análisis LBSPR
  "LBSPR",
  "tidyverse",
  "patchwork",

  # Análisis LBI y generación de informes
  "readxl",
  "reshape2",
  "writexl",
  "ggplot2",
  "gridExtra",
  "gdtools",    # medición de fuentes — necesario para flextable
  "flextable",
  "officer",
  "rmarkdown",
  "knitr",
  "dplyr",
  "tidyr"
)

# Verificar qué paquetes aún no están instalados.
installed_packages  <- rownames(installed.packages())
packages_to_install <- setdiff(required_packages, installed_packages)

# Instalar solo los paquetes que faltan.
if (length(packages_to_install) > 0) {
  message("Instalando paquetes faltantes: ", paste(packages_to_install, collapse = ", "))
  install.packages(packages_to_install, dependencies = TRUE)
} else {
  message("Todos los paquetes necesarios ya están instalados.")
}

# Verificación opcional: cargar cada paquete para confirmar la instalación.
invisible(
  lapply(required_packages, function(pkg) {
    suppressPackageStartupMessages(
      library(pkg, character.only = TRUE)
    )
  })
)

# El informe Word automático del LBI se genera con R Markdown y requiere Pandoc.
# RStudio normalmente incluye Pandoc. Esta verificación avisa a los estudiantes
# si no está disponible.
if (requireNamespace("rmarkdown", quietly = TRUE)) {
  if (rmarkdown::pandoc_available()) {
    message("Pandoc encontrado: la generación automática del informe Word debería funcionar.")
  } else {
    warning(
      "Pandoc no fue encontrado. El análisis LBI funcionará normalmente, ",
      "pero el informe Word automático puede no crearse. ",
      "Usar RStudio es la solución más sencilla para la mayoría de los estudiantes."
    )
  }
}

message("Configuración completada. Ya puede ejecutar los scripts de tutorial LBSPR y LBI.")
