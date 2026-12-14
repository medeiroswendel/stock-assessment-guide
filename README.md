# Avaliação de Estoques com Dados Limitados na Amazônia

- 🇧🇷 Cartilha de Boas Práticas para Avaliação de Estoques Pesqueiros

### Guia Prático — Indicadores Baseados em Comprimento

> Material de apoio ao curso de boas práticas em avaliação de estoques pesqueiros com dados limitados, com foco em espécies da bacia Amazônica.

---

## Sobre este repositório

Este repositório contém os scripts R, dados e funções auxiliares utilizados no curso prático de avaliação de estoques com dados limitados (*data-limited stock assessment*). Os métodos apresentados seguem a estrutura de pontos de referência MSY do ICES para estoques das categorias 3 e 4 — aqueles para os quais não há séries temporais de biomassa ou de captura por unidade de esforço suficientes para aplicar modelos analíticos convencionais.

O exemplo utilizado ao longo do curso é o **tambaqui** (*Colossoma macropomum*), a maior espécie de escamas da ordem Characiformes na Amazônia e uma das principais espécies-alvo das pescarias artesanais e comerciais da região.

---

## Métodos abordados

| Script | Método | Descrição |
|--------|--------|-----------|
| `02_LBSPR_tutorial_PT.R` | **LBSPR** | *Length-Based Spawning Potential Ratio* — estima a razão do potencial de desova (SPR) e a razão F/M a partir de composições de comprimento |
| `03_LBI_tutorial_PT.R` | **LBI** | *Length-Based Indicators* — conjunto de indicadores baseados em comprimento para diagnóstico do estado do estoque |

Ambos os métodos requerem apenas dados de frequência de comprimento e parâmetros de história de vida da espécie, tornando-os aplicáveis em contextos com monitoramento limitado.

---

## Estrutura do repositório

```
stock-assessment-guide/
│
├── README                       # Instruções gerais
├── 01_install_packages.R        # Instalação dos pacotes necessários
│
└── LBSPR/
    └── TAM_Freq.csv             # Dados simulados de frequência de comprimento
                                 # do tambaqui (Colossoma macropomum), 2016–2021
    └── 02_LBSPR_tutorial_PT.R   # Tutorial LBSPR em português
    └── 02_LBSPR_tutorial_ES.R   # Tutorial LBSPR en español
│
└── LBI/
    └── TAM_Freq.csv             # Dados simulados de frequência de comprimento
                                 # do tambaqui (Colossoma macropomum), 2016–2021
    └── 03_LBI_tutorial_PT.R     # Tutorial LBSPR em português
    └── 03_LBI_tutorial_ES.R     # Tutorial LBI en español
```

---

## Pré-requisitos

- **R** versão 4.1 ou superior — [download](https://cran.r-project.org/)
- **RStudio** (recomendado) — [download](https://posit.co/download/rstudio-desktop/)
- Conexão à internet na primeira execução (para instalar pacotes e descarregar dados)

---

## Como usar

### 1 — Instalar os pacotes

Execute o script de instalação **uma única vez** antes das sessões práticas:

```r
source("01_install_packages.R")
```

Este script verifica quais pacotes estão em falta e instala apenas os necessários. Não é preciso repetir este passo nas sessões seguintes.

### 2 — Executar os tutoriais

Abra o script do método que deseja explorar e execute-o secção a secção:

- **LBSPR:** `02_LBSPR_tutorial_PT.R`
- **LBI:** `03_LBI_tutorial_PT.R`

Cada secção é numerada e comentada. Recomenda-se executar linha a linha ou secção a secção (em vez de selecionar tudo e executar de uma vez) para acompanhar os resultados intermediários.

---

## Dados de exemplo

O arquivo `LBI/TAM_Freq.csv` contém dados simulados de frequência de comprimento para o tambaqui, cobrindo o período de 2016 a 2021. Os dados foram gerados com base nos parâmetros de história de vida da espécie reportados na literatura para a bacia Amazônica e representam um cenário de pressão de pesca crescente seguida de leve recuperação.

**Parâmetros biológicos utilizados**

| Parâmetro | Valor | Fonte |
|-----------|-------|-------|
| L∞ | 100 cm (CT) | Isaac & Ruffino (1996) |
| K | 0,18 ano⁻¹ | Campos et al. (2015) |
| Lmat | 50 cm (CT) | Araújo-Lima & Goulding (1998) |
| M | 0,45 ano⁻¹ | Campos et al. (2015) |
| a (W = aL^b) | 0,028 | Isaac & Ruffino (1996) |
| b (W = aL^b) | 2,92 | Isaac & Ruffino (1996) |

CT = comprimento total.

---

## Referências principais

- Araujo-Lima, C., Goulding, 1997. So fruitful a fish: ecology, conservation, and aquaculture
of the Amazon’s tambaqui.
- Campos, C.P. et al. (2015). Population dynamics and stock assessment of Colossoma macropomum caught in
the Manacapuru Lake system (Amazon Basin, Brazil). Fisheries Management and Ecology
22, 400–406. https://doi.org/10.1111/fme.12139
- Isaac, V. J., Ruffino, M. l., 1996. Population dynamics of tambaqui, Colossoma macropomum
Cuvier, in the Lower Amazon, Brazil. Fisheries Management and Ecology 3, 315–333.
https://doi.org/10.1046/j.1365-2400.1996.d01-154.x
- Hordyk, A. et al. (2015).  A novel length-based empirical estimation method of spawning potential 
ratio (SPR), and tests of its performance, for small-scale, data-poor fisheries. 
ICES Journal of Marine Science, 72(1), 217-231.
- Froese, R. (2004). Keep it simple: three indicators to deal with overfishing. Fish and Fisheries.
5(1), 86-91.

---

## Créditos

Scripts desenvolvidos por **Wendell Medeiros-Leal**  
Funções LBI: [ices-tools-dev/LBIndicator_shiny](https://github.com/ices-tools-dev/LBIndicator_shiny)  
Funções auxiliares: [wmedeirosleal/data_limited_course](https://github.com/wmedeirosleal/data_limited_course)

---

*Para dúvidas ou sugestões, entre em contato:*  
[wmed@aqua.dtu.dk](mailto:wmed@aqua.dtu.dk) | [wendellmedeirosleal@gmail.com](mailto:wendellmedeirosleal@gmail.com)

---
---

# Evaluación de Stocks con Datos Limitados en la Amazonía

- 🇪🇸 Guía de Buenas Prácticas para la Evaluación de Stocks Pesqueros

### Guía Práctica — Indicadores Basados en Talla

> Material de apoyo para el curso de buenas prácticas en evaluación de stocks pesqueros con datos limitados, con énfasis en especies de la cuenca Amazónica.

---

## Acerca de este repositorio

Este repositorio contiene los scripts de R, datos y funciones auxiliares utilizados en el curso práctico de evaluación de stocks con datos limitados (*data-limited stock assessment*). Los métodos presentados siguen el marco de puntos de referencia MSY del ICES para stocks de las categorías 3 y 4 — aquellos para los cuales no existen series temporales de biomasa o de captura por unidad de esfuerzo suficientes para aplicar modelos analíticos convencionales.

El ejemplo utilizado a lo largo del curso es el **cachama** (*Colossoma macropomum*), la mayor especie de escamas del orden Characiformes en la Amazonía y una de las principales especies objetivo de las pesquerías artesanales y comerciales de la región.

---

## Métodos abordados

| Script | Método | Descripción |
|--------|--------|-------------|
| `02_LBSPR_tutorial_ES.R` | **LBSPR** | *Length-Based Spawning Potential Ratio* — estima la razón del potencial reproductivo (SPR) y la razón F/M a partir de composiciones de tallas |
| `03_LBI_tutorial_ES.R` | **LBI** | *Length-Based Indicators* — conjunto de indicadores basados en talla para el diagnóstico del estado del stock |

Ambos métodos requieren únicamente datos de frecuencia de tallas y parámetros de historia de vida de la especie, lo que los hace aplicables en contextos con monitoreo limitado.

---

## Estructura del repositorio

```
stock-assessment-guide/
│
├── README                       # Instruciones generais 
├── 01_install_packages.R        # Instalación de los paquetes necesarios
│
└── LBSPR/
    └── TAM_Freq.csv             # Datos simulados de frecuencia de tallas
                                 # del Cachama (Colossoma macropomum), 2016–2021
    └── 02_LBSPR_tutorial_PT.R   # Tutorial LBSPR en portugués
    └── 02_LBSPR_tutorial_ES.R   # Tutorial LBSPR en español
│
└── LBI/
    └── TAM_Freq.csv             # Datos simulados de frecuencia de tallas
                                 # del Cachama (Colossoma macropomum), 2016–2021
    └── 03_LBI_tutorial_PT.R     # Tutorial LBI en portugués
    └── 03_LBI_tutorial_ES.R     # Tutorial LBI en español

```

---

## Requisitos previos

- **R** versión 4.1 o superior — [descarga](https://cran.r-project.org/)
- **RStudio** (recomendado) — [descarga](https://posit.co/download/rstudio-desktop/)
- Conexión a internet en la primera ejecución (para instalar paquetes y descargar datos)

---

## Cómo usar

### 1 — Instalar los paquetes

Ejecute el script de instalación **una sola vez** antes de las sesiones prácticas:

```r
source("01_install_packages.R")
```

Este script verifica qué paquetes faltan e instala únicamente los necesarios. No es necesario repetir este paso en sesiones posteriores.

### 2 — Ejecutar los tutoriales

Abra el script del método que desea explorar y ejecútelo sección por sección:

- **LBSPR:** `02_LBSPR_tutorial_ES.R`
- **LBI:** `03_LBI_tutorial_ES.R`

Cada sección está numerada y comentada. Se recomienda ejecutar línea a línea o sección a sección (en lugar de seleccionar todo y ejecutar de una vez) para revisar los resultados intermedios.

---

## Datos de ejemplo

El archivo `LBI/TAM_Freq.csv` contiene datos simulados de frecuencia de tallas para el Cachama, cubriendo el período 2016–2021. Los datos fueron generados a partir de los parámetros de historia de vida reportados en la literatura para la cuenca Amazónica y representan un escenario de presión de pesca creciente seguida de una leve recuperación.

**Parámetros biológicos utilizados**

| Parámetro | Valor | Fuente |
|-----------|-------|--------|
| L∞ | 100 cm (LT) | Isaac & Ruffino (1996) |
| K | 0,18 año⁻¹ | Campos et al. (2015) |
| Lmat | 50 cm (LT) | Araújo-Lima & Goulding (1998) |
| M | 0,45 año⁻¹ | Campos et al. (2015) |
| a (W = aL^b) | 0,028 | Isaac & Ruffino (1996) |
| b (W = aL^b) | 2,92 | Isaac & Ruffino (1996) |

LT = longitud total.

---

## Referencias principales

- Araujo-Lima, C., Goulding, 1997. So fruitful a fish: ecology, conservation, and aquaculture
of the Amazon’s tambaqui.
- Campos, C.P. et al. (2015). Population dynamics and stock assessment of Colossoma macropomum caught in
the Manacapuru Lake system (Amazon Basin, Brazil). Fisheries Management and Ecology
22, 400–406. https://doi.org/10.1111/fme.12139
- Isaac, V. J., Ruffino, M. l., 1996. Population dynamics of tambaqui, Colossoma macropomum
Cuvier, in the Lower Amazon, Brazil. Fisheries Management and Ecology 3, 315–333.
https://doi.org/10.1046/j.1365-2400.1996.d01-154.x
- Hordyk, A. et al. (2015).  A novel length-based empirical estimation method of spawning potential 
ratio (SPR), and tests of its performance, for small-scale, data-poor fisheries. 
ICES Journal of Marine Science, 72(1), 217-231.
- Froese, R. (2004). Keep it simple: three indicators to deal with overfishing. Fish and Fisheries.
5(1), 86-91.

---

## Créditos

Scripts desarrollados por **Wendell Medeiros-Leal**  
Funciones LBI: [ices-tools-dev/LBIndicator_shiny](https://github.com/ices-tools-dev/LBIndicator_shiny)  
Funciones auxiliares: [wmedeirosleal/data_limited_course](https://github.com/wmedeirosleal/data_limited_course)

---

*Para preguntas o sugerencias, contactar a:*  
[wmed@aqua.dtu.dk](mailto:wmed@aqua.dtu.dk) | [wendellmedeirosleal@gmail.com](mailto:wendellmedeirosleal@gmail.com)

