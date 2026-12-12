###
# R ve fyzické geografii
# lekce 07: Internet jako zdroj dat; funkcionální programování; rastrová geodata
# autor: O. Ledvinka
# datum: 2026-12-08
###


# Prerekvizity ------------------------------------------------------------

# předpoklady jsou popsány v HTML výukovém materiálů 'lekce07.html'
# budeme pracovat se soubory a odkazy na internetových stránkách
# proto je dobré připojení k internetu nezbytné

# zároveň se předpokládá práce s R projektem, a tedy relativními cestami´

# práce s co nejnovějšími verzemi RStudio, R a jeho balíčků je samozřejmostí


# Data z internetu --------------------------------------------------------

# nejprve načtení důležitých balíčků
xfun::pkg_attach(
  "tidyverse",
  "rvest" # právě tento balíček dopomáhá k zisku odkazů a dat z internetu
)

# balíček rvest z velké míry využívá balíčky httr2 a xml2

# následně demonstrujme zisk tabulky z internetu pomocí funkce rvest::html_table()

# nejprve odkaz na stránku z tabulkou (tabulkami)
url <- "https://developers.google.com/earth-engine/datasets/catalog/ESA_WorldCover_v100"

# co vzniká po aplikaci rvest::html_read(), kterou čteme webovou stránku?
url |>
  read_html() |> # právě tímto načítáme stránku z url
  class()

# přečteme stránku a aplikujeme html_table() pro extrakci tabulek
# ukládáme do objektu 'tabs'
tabs <- 
  url |>
  read_html() |> 
  html_table()

# co je objekt 'tabs'
tabs |> 
  class()

# jde o seznam s nepojmenovanými prvky
names(tabs)

# jaká je délka seznamu
length(tabs)

# jména však můžeme dodat
# za předpokladu, že víme, že seznam má dva prvky
names(tabs) <- 
  c("prvni", "druha")

# prohlédneme
tabs

# nyní se lze odkazovat na jména seznamu
tabs$druha

# univerzálně můžeme použít dvojité hranaté závorky
tabs[[2]]

# pro výběr prvků seznamu existuje i funkce pluck() z balíčku purrr
tabs |> 
  pluck(2)

# zde musíme jsména prvků uvádět v uvozovkách
tabs |> 
  pluck("druha")

# výsledkem výběru druhého prvku seznamu je tabulka obsahující hexadecimální kódy barev
# v R skriptu se tyto barvy po jejich uvedení ukazují
"#006400"

"darkblue"

# zisk tabulky byl jednoduchý
# složitější bývá sestavování odkazů na soubory ke stažení

# nejprve např. základní odkaz na polská hydrologická data
url2 <- "https://danepubliczne.imgw.pl/data/arch/ost_hydro/"

# sledujte, co dělají jednotlivé části následujícího kódu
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

# co je výsledkem?
tab2

# následně bychom třeba pracovali s funkcemi download.file() pro stažení souborů
?download.file

# a/nebo unzip() pro rozbalení stažených souborů
?unzip

# pak by třeba bylo možné tvořit Apache Parquet soubory


# Hierarchická data -------------------------------------------------------

# nejprve odkaz např. na metadata vodoměrných stanic ČHMÚ
# JSON soubory jsou typickým příkladem hierarchických dat
url3 <- "https://opendata.chmi.cz/hydrology/historical/metadata/meta1.json"

# aplikací funkce jsonlite::fromJSON() převádíme data v JSON souboru na seznam
meta <- 
  jsonlite::fromJSON(url3)

# potřebujeme se dostat hluboko do seznamu, abychom získali důležitou matici
meta$data$data$values |> 
  class()

meta$data$data$values |> 
  dim()

# také nás zajímá část 'header', ze které dostaneme hlavičku
meta$data$data$header |> 
  length()

meta$data$data$header |> 
  str_split_1(",")

# ukažme, jak tohle vše pracuje dohromady
meta <- 
  meta$data$data$values |>
  as.data.frame() |>
  as_tibble() |>
  set_names( # funkce set_names() pochází z balíčku purrr
    meta$data$data$header |> 
      str_split_1(",") # tato funkce rovnou vrací vektor namísto seznamu
  ) |> 
  janitor::clean_names() # ještě uklízíme názvy sloupců

# prohlédneme
meta

# ještě můžeme z některých textových vektorů získat číselné
?as.numeric

# jak vypadají názvy sloupců teď a co tedy můžeme převést na 'numeric'?
meta |> 
  colnames()

# můžeme vytvořit vektor názvů sloupců
numericke <- 
  c("geogr1", # zeměpisná šířka
    "geogr2", # zeměpisná délka
    "dryh", # hranice sucha ve stavech
    "spa1h", # stupně povodňové aktivity ve stavech
    "spa2h",
    "spa3h",
    "spa4h",
    "dryq", # hranice sucha v průtocích
    "spa1q", # stupně povodňové aktivity v průtocích
    "spa2q",
    "spa3q",
    "spa4q",
    "plo_sta" # plocha povodí nad stanicí
  )

# ještě jednou prohlédneme metadata
meta

# vloženou funkcí across() ve funkci mutate() můžeme konvertovat více sloupců najednou
meta <- 
  meta |> 
  mutate(
    across(any_of(numericke), # máme-li k dispozici vektor názvů sloupců, musíme při výběru tento vektor uzavřít do funkce any_of()
           as.numeric)
  )

# jak se nám metadata změnila?
meta


# Funkcionální programování a balíček purrr -------------------------------

# balíček purrr obsahuje funkce pro mapování funkcí - pojmenovaných i anonymních
# ale obsahuje také funkce, které usnadňují aplikace pipe operátoru

# např. toto klasické nastavování názvů sloupců si s pipy moc nesedne
names(tabs) <- 
  c("prvni", "druhy")

tabs <- 
  tabs |> 
  set_names(c("prvni", "druhy"))

# s funkcí pluck() už jsme se také setkali, ale má i příbuznou funkci chuck()
# jaký je mezi nimi rozdíl?
?pluck

# při funkcionálním programování mapujeme funkci přes prvky vektoru, seznamu, nebo kombinace obojího
# přitom tabulky typu tibble jsou ideální
# jejich sloupce mohou tvořit nejen vektory, ale i seznamy
tab2 <- 
  tibble(
    nazev = c("prvni", "druhy"),
  ) |> 
  mutate(tabulky = tabs)

# prohlédneme
# kdybychom neměli prvky seznamu ve druhém sloupci pojmenované, neukazovalo by se slovo 'named'
tab2

# demonstrujme výzman mapovacích funkcí
# lze je vkládat i do mutate()
tab2 <- 
  tab2 |> 
  mutate(
    nazev2 = map(
      nazev, # nejprve sloupec, přes jehož prvky se mapuje
      \(x) { # můžeme mapovat anonymní funkci
        str_remove(x, "r") # všimněte si, jak zástupná proměnná vystupuje v mapované funkci str_remove()
      }
    )
  )

# prohlédneme jeden prvek nového seznamu
tab2 |> 
  pluck("nazev2", 1)

# je-li to logicky možné, můžeme rovnou nechat vrátit vektor namísto seznamu
tab2 <- 
  tab2 |> 
  mutate(
    nazev3 = map_chr( # toto je jedna z mapujících funkcí vracejících vektory
      nazev,
      \(x) {
        str_replace(x, "r", "i")
      }
    )
  )

# prohlédneme, co doposud máme
tab2

# v případech, které jsme si ukázali, lze jednodušeji využívat recyklaci bez mapování
# ale najdou se mnohé případy, kde se mapování funkcí velmi hodí
tab2 <- 
  tab2 |> 
  mutate(
    nazev4 = str_replace(nazev, "r", "i")
  )

tab2

# demonstrujme také význam funkce map2()
# a to na metadatech vodoměrných stanic
meta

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

# když existuje funkce unnest(), existuje i funkce nest()
meta |> 
  select(
    obj_id:stream_name,
    spojeno
  ) |> 
  unnest(spojeno) |> 
  nest(data = -dbc)

# funkce nest() může situaci zpřehlednit
# představte si např. že na jednu stranu máme metadata stanic, ale na druhou stranu potřebujeme mít ve stejné tabulce časové řady

# vložení mapované funkce do funkce in_parallel() využíváme tehdy, když chceme urychlit proces zpracování paralelizací (na více logických jádrech)

# takto zjistíme, kolik logických jader je na stroji
# lze pak v kódu programaticky i nastavovat počet tzv. démonů
parallel::detectCores()
