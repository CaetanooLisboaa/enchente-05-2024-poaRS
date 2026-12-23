# =============================================================================
# populacao_atingida.R — População atingida pela enchente de maio de 2024
# em Porto Alegre, por bairro
#
# Método: interpolação por área em duas etapas.
#   1. Cada setor censitário (Censo 2022) é recortado pelos 94 bairros; a
#      população de cada pedaço é proporcional à sua área.
#   2. Cada pedaço é recortado pela mancha de inundação observada em
#      6/5/2024; a população atingida é proporcional à área alagada do pedaço.
# Supõe-se que a população se distribui por igual dentro de cada setor.
#
# Entradas (pasta data/):
#   - setores_poa_2022.gpkg   setores censitários com a população (v0001)
#   - bairros_poa.gpkg        94 bairros oficiais (Lei nº 12.112/2016)
#   - enchente.kmz            mapa "Cheias em Porto Alegre" (IPH/UFRGS e
#                             parceiros). Não está no repositório: ver README.
#
# Saídas:
#   - resultados/populacao_atingida_por_bairro.csv
#   - figuras/mapa_populacao_atingida.png
#   - docs/index.html (mapa interativo, se o pacote leaflet estiver instalado)
# =============================================================================

if (!require(pacman)) install.packages("pacman")
pacman::p_load(dplyr, readr, ggplot2, sf)

dir.create("resultados", showWarnings = FALSE)
dir.create("figuras", showWarnings = FALSE)

# Camada da mancha usada no cálculo. O arquivo .kmz tem 9 camadas; a primeira
# é uma inundação SIMULADA de 5,5 m. Sem o argumento layer, st_read() leria
# essa camada, e não a inundação observada.
CAMADA_ENCHENTE <- "Inundação em 6 de Maio de 2024"

# Projeção métrica (SIRGAS 2000 / UTM 22S), para calcular áreas em m²
CRS_METRICO <- 31982

# --- 1. Dados -------------------------------------------------------------------
setores <- st_read("data/setores_poa_2022.gpkg", quiet = TRUE) |>
  select(CD_SETOR, v0001) |>
  st_transform(CRS_METRICO)

bairros <- st_read("data/bairros_poa.gpkg", quiet = TRUE) |>
  select(NOME) |>
  st_transform(CRS_METRICO)

kml <- unzip("data/enchente.kmz", exdir = tempdir())
kml <- kml[grepl("\\.kml$", kml)][1]
enchente <- st_read(kml, layer = CAMADA_ENCHENTE, quiet = TRUE) |>
  st_zm() |>
  st_transform(CRS_METRICO) |>
  st_make_valid()
enchente_uniao <- st_union(enchente)   # evita contar duas vezes áreas sobrepostas

# --- 2. População por pedaço setor x bairro -------------------------------------
setores <- setores |> mutate(area_setor = as.numeric(st_area(geom)))

pedacos <- st_intersection(setores, bairros) |>
  mutate(
    id_pedaco   = row_number(),
    area_pedaco = as.numeric(st_area(geom)),
    populacao   = as.numeric(v0001) * area_pedaco / area_setor
  )

# --- 3. Área alagada de cada pedaço ---------------------------------------------
alagado <- st_intersection(pedacos, enchente_uniao) |>
  mutate(area_alagada = as.numeric(st_area(geom))) |>
  st_drop_geometry() |>
  group_by(id_pedaco) |>
  summarise(area_alagada = sum(area_alagada), .groups = "drop")

# Setores a retirar do cálculo da área atingida, se algum distorcer o resultado
# (a população deles continua no total do bairro). Use diagnostico_bairro().
setores_excluir <- c()

pedacos <- pedacos |>
  left_join(alagado, by = "id_pedaco") |>
  mutate(
    area_alagada        = coalesce(area_alagada, 0),
    proporcao_alagada   = pmin(area_alagada / area_pedaco, 1),
    populacao_atingida  = if_else(CD_SETOR %in% setores_excluir, 0,
                                  populacao * proporcao_alagada)
  )

# --- 4. Resultado por bairro ----------------------------------------------------
por_bairro <- pedacos |>
  st_drop_geometry() |>
  group_by(bairro = NOME) |>
  summarise(populacao = sum(populacao),
            populacao_atingida = sum(populacao_atingida), .groups = "drop") |>
  mutate(pct_atingida = 100 * populacao_atingida / populacao) |>
  arrange(desc(populacao_atingida))

write_csv(por_bairro |> mutate(across(c(populacao, populacao_atingida), round),
                               pct_atingida = round(pct_atingida, 1)),
          "resultados/populacao_atingida_por_bairro.csv")

total_pop      <- sum(por_bairro$populacao)
total_atingida <- sum(por_bairro$populacao_atingida)
fmt <- function(x) format(round(x), big.mark = ".", decimal.mark = ",", scientific = FALSE)
cat("População de Porto Alegre:", fmt(total_pop), "\n")
cat("População atingida:", fmt(total_atingida),
    paste0("(", format(round(100 * total_atingida / total_pop, 1), decimal.mark = ","), "%)"), "\n")

# Diagnóstico: setores de um bairro, do que mais contribui com atingidos para o que menos
diagnostico_bairro <- function(nome_bairro) {
  pedacos |>
    st_drop_geometry() |>
    filter(NOME == nome_bairro) |>
    transmute(CD_SETOR, populacao_setor = as.numeric(v0001),
              populacao_no_bairro = round(populacao),
              pct_alagada = round(100 * proporcao_alagada, 1),
              populacao_atingida = round(populacao_atingida)) |>
    arrange(desc(populacao_atingida))
}
# diagnostico_bairro("SARANDI")

# --- 5. Mapa estático -----------------------------------------------------------
bairros_mapa <- bairros |> left_join(por_bairro, by = c("NOME" = "bairro"))
# A mancha cobre a Região Metropolitana; no mapa, só a parte dentro da cidade
mancha_poa <- st_intersection(enchente_uniao, st_union(bairros))
pct_br <- function(x) format(round(x, 1), nsmall = 1, decimal.mark = ",")

g <- ggplot() +
  geom_sf(data = bairros_mapa, aes(fill = pct_atingida), color = "white", linewidth = 0.2) +
  geom_sf(data = mancha_poa, fill = NA, color = "#c0392b", linewidth = 0.3) +
  scale_fill_distiller(palette = "Blues", direction = 1, limits = c(0, 100),
                       name = "% da população\natingida") +
  labs(title = "População atingida pela enchente de maio de 2024, por bairro",
       subtitle = paste0("Porto Alegre: ", fmt(total_atingida), " pessoas (",
                         pct_br(100 * total_atingida / total_pop),
                         "% da população).\nContorno vermelho: mancha observada em 6/5/2024."),
       caption = "Fontes: IBGE (Censo 2022), Prefeitura de Porto Alegre, IPH/UFRGS. Elaboração própria.") +
  theme_void(base_size = 11)
ggsave("figuras/mapa_populacao_atingida.png", g, width = 8, height = 9, dpi = 200, bg = "white")

# --- 6. Mapa interativo (opcional) ----------------------------------------------
if (requireNamespace("leaflet", quietly = TRUE) && requireNamespace("htmlwidgets", quietly = TRUE)) {
  library(leaflet)
  b4326 <- st_transform(bairros_mapa, 4326) |> st_simplify(dTolerance = 0.0001)
  e4326 <- st_transform(mancha_poa, 4326)

  rotulos <- sprintf(
    "<strong>%s</strong><br>População: %s<br>Atingida: %s (%.1f%%)",
    b4326$NOME, fmt(b4326$populacao), fmt(b4326$populacao_atingida), b4326$pct_atingida
  ) |> lapply(htmltools::HTML)

  caixa <- sprintf(
    "<div style='background:white;padding:8px;border:1px solid #333;font-size:14px'>
     <b>Porto Alegre</b><br>População: %s<br>Atingida: %s</div>",
    fmt(total_pop), fmt(total_atingida))

  mapa <- leaflet(options = leafletOptions(minZoom = 11)) |>
    addTiles(
      urlTemplate = "https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{z}/{y}/{x}",
      attribution = "Tiles &copy; Esri", options = tileOptions(maxNativeZoom = 16)) |>
    addPolygons(data = e4326, fillColor = "red", color = "darkred", weight = 1, fillOpacity = 0.5) |>
    addPolygons(data = b4326, fillColor = "transparent", color = "gray", weight = 1,
                label = rotulos, labelOptions = labelOptions(textsize = "14px")) |>
    addControl(html = htmltools::HTML(caixa), position = "topleft")

  dir.create("docs", showWarnings = FALSE)
  htmlwidgets::saveWidget(mapa, file.path(normalizePath("docs"), "index.html"), selfcontained = TRUE)
}
