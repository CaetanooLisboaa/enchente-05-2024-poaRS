# População atingida pela enchente de maio de 2024 em Porto Alegre

Quantas pessoas moravam na área alagada pela enchente de maio de 2024 em Porto Alegre, e em quais bairros? Este projeto cruza a população dos setores censitários do Censo 2022 com os 94 bairros oficiais da cidade e com a mancha de inundação observada em 6 de maio de 2024. Também compara o resultado com outras estimativas e explica por que elas diferem.

![Mapa da população atingida por bairro](figuras/mapa_populacao_atingida.png)

## Principais resultados

- Com a mancha observada por satélite, cerca de **141 mil pessoas** (10,6% da população de Porto Alegre) moravam na área alagada em 6 de maio de 2024.
- Outras estimativas chegam a até **160 mil pessoas**. A diferença vem sobretudo de como cada uma define a área atingida (ver a seção [Formas de estimar](#formas-de-estimar-a-população-atingida)).
- Os bairros com mais pessoas atingidas são **Sarandi** (26,8 mil, 52% do bairro), **Menino Deus** (19,2 mil, 69%), **Farrapos** (17,5 mil) e **Humaitá** (12,7 mil). Nesses dois últimos, praticamente toda a população morava em área alagada. Esses números são quase iguais em todas as estimativas.
- A tabela completa por bairro está em [`resultados/populacao_atingida_por_bairro.csv`](resultados/populacao_atingida_por_bairro.csv).

## Método deste projeto

A estimativa usa **interpolação por área** em duas etapas:

1. Cada setor censitário é recortado pelos limites dos bairros. A população de cada pedaço é proporcional à sua área.
2. Cada pedaço é recortado pela mancha de inundação observada em 6/5/2024. A população atingida é proporcional à área alagada do pedaço.

Como o cálculo é feito por pedaço de setor, e não por bairro inteiro, a suposição de população distribuída por igual vale só dentro de cada setor, que é uma área pequena. As áreas são calculadas em projeção métrica (SIRGAS 2000 / UTM 22S).

## Formas de estimar a população atingida

Toda estimativa de "população atingida" depende de duas escolhas: **qual é a área atingida** e **como a população é distribuída dentro dela**. Diferentes instituições fizeram escolhas diferentes, e os números mudam conforme a escolha.

### 1. Como definir a área atingida

| Definição | O que é | Tende a |
|---|---|---|
| **Mancha observada** (usada aqui) | Área alagada identificada em imagens de satélite de 6/5/2024 pela equipe da UFRGS | Subestimar: não enxerga água sob árvores, entre prédios ou sob nuvens |
| **Mancha simulada por nível** | Área que seria alagada se o Guaíba chegasse a 5,0 m ou 5,5 m, simulada pela equipe da UFRGS | Variar com o nível escolhido; serve como cenário |
| **Cota topográfica** | Toda a área da cidade abaixo de 5,35 m de altitude, o pico do Guaíba em 5/5/2024 (método da Prefeitura) | Incluir áreas baixas alagadas pelo refluxo da drenagem, mas também pontos que podem não ter alagado |

### 2. Como distribuir a população

| Forma | O que é | Limitação |
|---|---|---|
| **Setor inteiro** | Conta toda a população dos setores tocados pela mancha | Superestima quando só parte do setor alagou |
| **Interpolação por área** (usada aqui) | Divide a população do setor pela fração da área alagada | Supõe população espalhada por igual no setor, inclusive em parques e áreas vazias |
| **Por endereço** | Conta os endereços residenciais dentro da mancha, com as coordenadas do Cadastro Nacional de Endereços (CNEFE 2022) do IBGE | A mais precisa; não está implementada aqui (ver Próximos passos) |

### 3. Resultados de cada combinação

| Estimativa | Área atingida | População | Pessoas atingidas |
|---|---|---|---|
| Este projeto | Mancha observada em 6/5/2024 | Interpolação por área | **141.139** |
| Este projeto (cenário) | Mancha simulada de 5,0 m | Interpolação por área | 145.002 |
| [IPH/UFRGS](https://www.brasildefato.com.br/staging-bdf/2024/05/12/pesquisadores-da-ufrgs-lancam-repositorio-de-mapas-que-dimensiona-a-tragedia-das-enchentes-no-rs) | Mancha observada | Setores do Censo 2022 | cerca de 151 mil |
| [Prefeitura de Porto Alegre](https://gis-smamus.portoalegre.rs.gov.br/portal/apps/dashboards/cc9a1fcb70ac404aa577989354c31b5c) | Cota de 5,35 m | Censo 2022 | 160.210 |
| Este projeto (cenário) | Mancha simulada de 5,5 m | Interpolação por área | 163.250 |

A leitura mais segura é um **intervalo de cerca de 141 mil a 160 mil pessoas**.

### 4. Onde as estimativas divergem

Nos bairros no centro da enchente, os números quase coincidem. As diferenças aparecem em bairros onde a água chegou pelo refluxo da drenagem ou pela orla sul, que a cota capta e o satélite não:

| Bairro | Este projeto (mancha observada) | Prefeitura (cota 5,35 m) |
|---|---|---|
| Sarandi | 26.830 | 26.042 |
| Farrapos | 17.523 | 17.522 |
| Humaitá | 12.725 | 12.617 |
| Cidade Baixa | 5.296 | 9.338 |
| Ponta Grossa | 736 | 6.631 |
| Santana | 0 | 3.719 |
| Belém Novo | 594 | 3.299 |
| Hípica | 0 | 1.668 |

A base de população também difere um pouco. No Arquipélago, a Prefeitura conta 6.411 atingidos, mais que a população total do bairro nos dados preliminares do Censo usados aqui (3.930). Isso sugere que a Prefeitura usou os dados definitivos do Censo ou outra forma de alocar a população.

## Outros impactos

A população é só uma dimensão do desastre. Outras estimativas públicas medem impactos que este projeto ainda não cobre:

- **Edificações, escolas, saúde e empresas:** o [painel da Prefeitura](https://gis-smamus.portoalegre.rs.gov.br/portal/apps/dashboards/cc9a1fcb70ac404aa577989354c31b5c) conta, dentro da cota de 5,35 m, edificações, escolas (municipais, estaduais e particulares), unidades de saúde, equipamentos públicos, quilômetros de vias e empresas por setor econômico.
- **Empresas e empregos:** o [Ipea](https://repositorio.ipea.gov.br/bitstreams/f29f56c0-600c-45c2-9654-bcde81d7ec2f/download) estimou que pelo menos 27% dos estabelecimentos e 38% dos postos de trabalho formais de Porto Alegre foram diretamente atingidos.
- **Endereços por tipo:** o CNEFE 2022 do IBGE tem as coordenadas de todos os endereços do país, classificados em domicílios, estabelecimentos de ensino, de saúde, religiosos e de outras finalidades (comércio e serviços). Cruzado com a mancha, permite contar cada tipo de estrutura atingida.

## Limitações

- **Distribuição uniforme dentro do setor:** em setores com áreas vazias (parques, áreas industriais), a população atingida pode ser super ou subestimada.
- **Morar na área alagada não é o mesmo que ficar desalojado:** a estimativa mede quem tinha a residência dentro da mancha, não quem saiu de casa.
- **Dados preliminares do Censo:** os setores e a população vêm da malha preliminar do Censo 2022. O IBGE já publicou a versão definitiva, que deve substituir esta numa próxima versão.

## Fontes

| Dado | Fonte |
|---|---|
| Setores censitários e população (`data/setores_poa_2022.gpkg`) | IBGE, malha preliminar do Censo Demográfico 2022 |
| Bairros (`data/bairros_poa.gpkg`) | Prefeitura de Porto Alegre, Secretaria Municipal de Urbanismo, 94 bairros oficiais (Lei nº 12.112/2016) |
| Mancha de inundação (`enchente.kmz`, não incluída) | Mapa "Cheias em Porto Alegre" (atualizado em 27/5/2024), IPH/UFRGS, IGEO/UFRGS, FAU/UFRGS, PPG em Políticas Públicas e PPG em Sociologia da UFRGS e voluntários. [Storymap do projeto](https://storymaps.arcgis.com/stories/a81d69f4bccf42989609e3fe64d8ef48) |
| Estimativa da Prefeitura (cota 5,35 m) | [Painel "Áreas Afetadas - Porto Alegre"](https://gis-smamus.portoalegre.rs.gov.br/portal/apps/dashboards/cc9a1fcb70ac404aa577989354c31b5c), Secretaria Municipal de Meio Ambiente, Urbanismo e Sustentabilidade (Smamus) |

O arquivo da mancha não está neste repositório porque foi produzido pela equipe da UFRGS. Para reproduzir, baixe o mapa "Cheias em Porto Alegre" pelo storymap e salve como `data/enchente.kmz`.

## Como reproduzir

Requisitos: R (4.3 ou mais recente) com os pacotes `sf`, `dplyr`, `readr` e `ggplot2`. O mapa interativo também usa `leaflet` e `htmlwidgets`.

```r
source("R/populacao_atingida.R")
```

O script gera a tabela em `resultados/`, o mapa estático em `figuras/` e, se o `leaflet` estiver instalado, o mapa interativo em `docs/index.html`. Para testar as manchas simuladas, troque o valor de `CAMADA_ENCHENTE` no início do script.

## Próximos passos

- Rodar o mesmo método sobre a camada de cota 5,35 m da Prefeitura, para separar quanto da diferença vem da mancha e quanto vem da base de população.
- Contar escolas, unidades de saúde e estabelecimentos comerciais atingidos, com o CNEFE 2022 e as camadas da Prefeitura.
- Atualizar para a malha e os dados definitivos do Censo 2022.
- Publicar o mapa interativo pelo GitHub Pages.

## Autor

**Caetano Lisboa Garcia**, sociólogo e mestrando em Sociologia (UFRGS). [GitHub](https://github.com/CaetanooLisboaa)
