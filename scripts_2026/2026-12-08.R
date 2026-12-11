###
# R ve fyzické geografii
# lekce 07: Internet jako zdroj dat; funkcionální programování; rastrová geodata
# autor: O. Ledvinka
# datum: 2026-12-08
###

xfun::pkg_attach(
  "tidyverse",
  "rvest"
)

url <- "https://developers.google.com/earth-engine/datasets/catalog/ESA_WorldCover_v100"

url |>
  read_html() |> 
  class()

tabs <- 
  url |>
  read_html() |> # načítáme stránku z url
  html_table()

tabs |> 
  class()

names(tabs) <- 
  c("prvni", "druha")

tabs

tabs$druha

tabs[[2]]

tabs |> 
  pluck(2)

"#006400"

"darkblue"

url2 <- "https://danepubliczne.imgw.pl/data/arch/ost_hydro/"

tab2 <- 
  tibble(
    path1 = str_c(url2,
                  url2 |>
                    read_html() |>
                    html_elements("a") |> # odkazy často hledáme u HTML znaku 'a'
                    html_text() |> # sebereme odkazy jako text
                    str_subset("^[0-9]") # regulárním výrazem se zaměříme jen na řetězce, které začínají číslem
    )
  ) |> 
  mutate(
    path_final = map( # funkci map() vysvětlíme vzápětí
      path1,
      \(x) {
        str_c(x,
              x |>
                read_html() |>
                html_elements("a") |>
                html_text() |>
                str_subset("\\.zip$") # regulární výrazem se zaměříme jen na řetězce končící na '.zip$'; dvě zpětná lomítka jsou escape
        )
      }
    )
  ) |> 
  unnest(path_final) |> # zahnízděná data v seznamu odhnízdíme
  select(-path1)

tab2

?download.file

?unzip


# Hierarchická data -------------------------------------------------------

url3 <- "https://opendata.chmi.cz/hydrology/historical/metadata/meta1.json"

meta <- 
  jsonlite::fromJSON(url3)

meta$data$data$values |> 
  class()

meta$data$data$values |> 
  dim()

meta$data$data$header |> 
  length()

meta$data$data$header |> # funkce set_names() pochází z balíčku purrr
  str_split_1(",")

meta <- 
  meta$data$data$values |>
  as.data.frame() |>
  as_tibble() |>
  set_names(
    meta$data$data$header |> # funkce set_names() pochází z balíčku purrr
      str_split_1(",") # tato funkce rovnou vrací vektor namísto seznamu
  ) |> 
  janitor::clean_names()

meta

?as.numeric

meta |> 
  colnames()

numericke <- 
  c("geogr1",
    "geogr2",
    "dryh",
    "spa1h",
    "spa2h",
    "spa3h",
    "spa4h",
    "dryq",
    "spa1q",
    "spa2q",
    "spa3q",
    "spa4q",
    "plo_sta"
    )

meta

meta <- 
  meta |> 
  mutate(across(any_of(numericke), as.numeric))

meta

names(tabs) <- c("prvni", "druhy")

tabs <- 
  tabs |> 
  set_names(c("prvni", "druhy"))

?pluck

tab2 <- 
  tibble(
    nazev = c("prvni", "druhy"),
  ) |> 
  mutate(tabulky = tabs)

tab2 <- 
  tab2 |> 
  mutate(
    nazev2 = map(
      nazev,
      \(x) {
        str_remove(x, "r")
      }
    )
  )

tab2 |> 
  pluck("nazev2", 1)

tab2 <- 
  tab2 |> 
  mutate(
    nazev3 = map_chr(
      nazev,
      \(x) {
        str_replace(x, "r", "i")
      }
    )
  )

tab2

tab2 <- 
  tab2 |> 
  mutate(
    nazev4 = str_replace(nazev, "r", "i")
  )

tab2

meta

# zde rovnou ukážeme i kombinaci s funkcí mutate()
meta <- 
  meta |> 
  mutate( # protože si přejeme přidat nový sloupec
    spojeno = map2( # mapujeme přes dva sloupce
      station_name, # první sloupec (v mapované funkci jako x)
      stream_name, # druhý sloupec (v mapované funkci jako y)
      \(x, y) { # ale zástupné proměnné můžeme nazvat i jinak
        str_c(x, y, sep = "_") # ve složených závorkách je pak mapovaná funkce
      }
    )
  )

# prohlédneme zájmovou část tabulky
meta |> 
  select(
    obj_id:stream_name,
    spojeno
  )

# nový sloupec je seznam, který můžeme tzv. odhnízdit funkcí unnest()
meta |> 
  select(
    obj_id:stream_name,
    spojeno
  ) |> 
  unnest(spojeno) # současné verze R chtějí vědět, který sloupec chceme odhnízdit

meta |> 
  select(
    obj_id:stream_name,
    spojeno
  ) |> 
  unnest(spojeno) |> 
  nest(data = -dbc)

parallel::detectCores()
