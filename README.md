- 🇧🇷 Cartilha de Boas Práticas para Avaliação de Estoques Pesqueiros

# Avaliação de Estoques com Dados Limitados na Amazônia

### Guia Prático — Indicadores Baseados em Comprimento

> Material de apoio ao curso de boas práticas em avaliação de estoques pesqueiros com dados limitados, com foco em espécies da bacia Amazônica.

------------------------------------------------------------------------

## Sobre este repositório

Este repositório contém os scripts R, dados e funções auxiliares utilizados no curso prático de avaliação de estoques com dados limitados (*data-limited stock assessment*). Os métodos apresentados seguem a estrutura de pontos de referência MSY do ICES para estoques das categorias 3 e 4 — aqueles para os quais não há séries temporias de biomassa ou de captura por unidade de esforço suficientes para aplicar modelos analíticos convencionais.

O exemplo utilizado ao longo do curso é o **tambaqui** (*Colossoma macropomum*), a maior espécie de escamas da ordem Characiformes na Amazônia e uma das principais espécies-alvo das pescarias artesanais e comerciais da região.

------------------------------------------------------------------------

## Métodos abordados

| Script | Método | Descrição |
|----------------------|----------------------|-----------------------------|
| `02_LBSPR_tutorial_PT.R` | **LBSPR** | *Length-Based Spawning Potential Ratio* — estima a razão do potencial de desova (SPR) e a razão F/M a partir de composições de comprimento |
| `03_LBI_tutorial_PT.R` | **LBI** | *Length-Based Indicators* — conjunto de indicadores baseados em comprimento para diagnóstico do estado do estoque |

Ambos os métodos requerem apenas dados de frequência de comprimento e parâmetros de história de vida da espécie, tornando-os aplicáveis em contextos com monitoramento limitado.

------------------------------------------------------------------------

## Estrutura do repositório

```         
stock-assessment-guide/
│
├── 01_install_packages.R        # Instalação dos pacotes necessários
├── 02_LBSPR_tutorial_PT.R       # Tutorial LBSPR em português
├── 02_LBSPR_tutorial_ES.R       # Tutorial LBSPR em espanhol
├── 03_LBI_tutorial_PT.R         # Tutorial LBI em português
├── 03_LBI_tutorial_ES.R         # Tutorial LBI em espanhol
│
└── LBI/
    └── TAM_Freq.csv             # Dados simulados de frequência de comprimento
                                 # do tambaqui (Colossoma macropomum), 2016–2021
```

------------------------------------------------------------------------

## Pré-requisitos

-   **R** versão 4.1 ou superior — [download](https://cran.r-project.org/)
-   **RStudio** (recomendado) — [download](https://posit.co/download/rstudio-desktop/)
-   Conexão à internet na primeira execução (para instalar pacotes e descarregar dados)

------------------------------------------------------------------------

## Como usar

### 1 — Instalar os pacotes

Execute o script de instalação **uma única vez** antes das sessões práticas:

``` r
source("01_install_packages.R")
```

Este script verifica quais pacotes estão em falta e instala apenas os necessários. Não é preciso repetir este passo nas sessões seguintes.

### 2 — Executar os tutoriais

Abra o script do método que deseja explorar e execute-o secção a secção:

-   **LBSPR:** `02_LBSPR_tutorial_PT.R`
-   **LBI:** `03_LBI_tutorial_PT.R`

Cada secção é numerada e comentada. Recomenda-se executar linha a linha ou secção a secção (em vez de selecionar tudo e executar de uma vez) para acompanhar os resultados intermediários.

------------------------------------------------------------------------

## Dados de exemplo

O arquivo `LBI/TAM_Freq.csv` contém dados simulados de frequência de comprimento para o tambaqui, cobrindo o período de 2016 a 2021. Os dados foram gerados com base nos parâmetros de história de vida da espécie reportados na literatura para a bacia Amazônica e representam um cenário de pressão de pesca crescente seguida de leve recuperação.

**Parâmetros biológicos utilizados**

| Parâmetro     | Valor       | Fonte                         |
|---------------|-------------|-------------------------------|
| L∞            | 100 cm (CT) | Isaac & Ruffino (1996)        |
| K             | 0,18 ano⁻¹  | Campos et al. (2015)          |
| Lmat          | 50 cm (CT)  | Araújo-Lima & Goulding (1998) |
| M             | 0,45 ano⁻¹  | Campos et al. (2015)          |
| a (W = aL\^b) | 0,028       | Isaac & Ruffino (1996)        |
| b (W = aL\^b) | 2,92        | Isaac & Ruffino (1996)        |

CT = comprimento total.

------------------------------------------------------------------------

## Referências principais

-   Araújo-Lima, C. & Goulding, M. (1998). *So Fruitful a Fish: Ecology, Conservation, and Aquaculture of the Amazon's Tambaqui.* Columbia University Press.
-   Campos, C.P. et al. (2015). Growth and mortality of tambaqui. *Fisheries Research.*
-   Isaac, V.J. & Ruffino, M.L. (1996). Population dynamics of tambaqui in the lower Amazon. *Naga, The ICLARM Quarterly.*
-   Hordyk, A. et al. (2015). A novel length-based empirical estimation method (LBSPR) for assessing the spawning potential ratio. *Fish and Fisheries.*
-   ICES (2022). ICES fisheries overviews. Length-based indicators methodology.

------------------------------------------------------------------------

## Créditos

Scripts desenvolvidos por **Wendell Medeiros-Leal**
Funções LBI: [ices-tools-dev/LBIndicator_shiny](https://github.com/ices-tools-dev/LBIndicator_shiny)\
Funções auxiliares: [wmedeirosleal/data_limited_course](https://github.com/wmedeirosleal/data_limited_course)

------------------------------------------------------------------------

*Para dúvidas ou sugestões, enviar um email para:* 
Contato: [wmed\@aqua.dtu.dk](mailto:wmed@aqua.dtu.dk){.email} or [wendellmedeirosleal\@gmail.com](mailto:wendellmedeirosleal@gmail.com){.email}


- 🇪🇸 Guía de Buenas Prácticas para la Evaluación de Stocks Pesqueros
