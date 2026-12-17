###
# R ve fyzické geografii
# lekce 08: Rastrová a vektorová geodata a jejich interakce
# autor: O. Ledvinka
# datum: 2026-12-15
###

# Prerekvizity -----------------------------------------------------------

# pracujeme s co nejnovějšími verzemi RStudio, R a jejich balíčky
# protože budeme využívat geodata stažená z internetu, dobré připojení k internetu je zásadní
# pro další prerekvizity, jako je využívání R projektu, viz HTML učební materiál 'lekce07.html' (pro část s rastrovými geodaty)
# a také HTML učební materiál 'lekce08.html' (pro vektorová data a jejich interakce s rastrovými geodaty)

# součástí lekce budou také základy vykreslování geodat v R

# pro začátek načteme všechny balíčky, o kterých se domníváme, že je budeme potřebovat
# předpokládáme, že balíčky máme nainstalované, jinak použijeme funkci xfun::pkg_attach2()
xfun::pkg_attach(
  "tidyverse",
  "RCzechia", # bere si s sebou i balíček sf pro vektorová geodata
  "sfheaders", # nad rámec lekce ukážeme, jak rychleji konstruovat třídy vektorových geodat
  "terra", # hlavně pro rastrová geodata, ale velmi dobře zvládá i vektorová geodata
  "tmap" # state-of-the-art balíček pro kreslení tematických map v R
)


# Rastrová geodata -------------------------------------------------------

# na začátku lekce jsme si stáhl .asc soubor ze stránek projektu PERUN (https://www.perun-klima.cz/scenare/)
# soubor jsme uložili do složky 'geodata/perun' našeho R projektu
# tento rastrový soubor (ne CSV ani PNG) představuje průměrnou teplotu vzduchu za 20leté období 2021-2040
# tato data pochází z českého regionálního klimatického modelu ALADIN-CLIMATE/CZ a týkají se sdílenéhého socioekonomického scénáře SSP2-4.5

# na tyto soubory se, hlavně díky podpůrné systémové knihovně GDAL, odkazujeme funkcí rast()
# 'odkazujeme se' právě proto, že rastrová geodata jsou příliš velká a v balíčku terra se uvažuje jiná strategie než načítání do RAM
# vytvořme nový objekt r, který se bude na soubor odkazovat
# cestu k souborům lze psát jen malými písmeny, bez ohledu na velká písmena v názvu souboru apod.
r <-
  rast("geodata/perun/ssp245_t_2021-2040_year.asc") # uvedením přípony souboru se aktivuje ten který driver knihovny GDAL pro načítání

# 'rastrové' drivery knihovny GDAL a jejich vlastnosti lze studovat na stránkách https://gdal.org/en/stable/drivers/raster/index.html
# nejčastější jsou asi GeoTIFF nebo NetCDF soubory (oblíbené např. v klimatologii)

# co představuje objekt r?
class(r)

# jde o třídu SpatRaster, tedy jednu z nejzásadnějších balíčku terra (vedle třídy SpatVector pro vektorová geodata)

# zápis rastrových geodat provádíme většinou přes funkci writeRaster()
# pozor na správné umístění velkých a malých písmen
# prostudujme jejíc dokumentaci (funkce z balíčku terra, ne raster, ten je zastaralý)
?writeRaster

# jako první zadáváme rastrový objekt, pak cestu k souboru, pak rozhodujeme o přepisu existujícího souboru...
# případně lze nastavit další parametry pro zapisování, jako je datový typ apod.
# tyto další parametry slouží např. ke zmenšení velikosti výsledného souboru (nepotřebujeme např. desetinná místa, znaménka)

# zapišme (vlastně konvertujme) náš .asc soubor do GeoTIFF (.tif) souboru
writeRaster(
  r,
  "geodata/perun/TAVG_SSP2-4.5_2021-2040.tif",
  overwrite = T
)

# při zápisu NetCDF (.nc) souborů požíváme trochu jiný postup
# zde napřed musíme mít nainstalovaný balíček ncdf4, jinak jsme informováni, že chybí
# klimatologové si potrpí na zápis dalších informací do souboru
writeCDF(
  r,
  "geodata/perun/TAVG_SSP2-45_2021-2040.nc", # zapomněl jsem na tečku mezi 4 a 5, ale nevadí, důležitá je přípona .nc
  varname = "TAVG", # krátký název veličiny
  longname = "Average air temperature", # dlouhý název veličiny
  unit = "°C", # jednotka
  overwrite = T # jistíme se, kdyby náhodou stejnojmenný soubor již existoval
)

# některé tyto informace lze nejprve nastavit i u ostatních typů souborů před zápisem pomocí writeRaster()

# pojďme se zpátky odkázat na právě uložený NetCDF soubor
# to provádíme opět přes funkci rast()
r2 <-
  rast("geodata/perun/tavg_ssp2-45_2021-2040.nc")

# podívejme se, jak vypadá tisk hlavičky do konzole
# opět stačí napsat jen název objektu
r2

# vidíme celou řadu vlastností, na které se můžeme ptát i jednotlivě specializovanými funkcemi
nlyr(r2)
sources(r2)
ext(r2)
ncell(r2)

# vidíme také, že informace o souřadnicovém referenčním systému (crs) chybí
# což je i případ původního r objektu
r

# proto v balíčku terra existuje funkce crs() pro dotazovaní se a nastavování crs
crs(r) # skutečně není nic nastaveno

# tak nastavíme
# při práci s balíčkem terra musíme vždy zadávat řetězec ve formátu 'autorita:kód'
# ale je jedno, zda autoritu napíšeme velkými či malými písmeny
crs(r) <- "epsg:32633" # nastavujeme, co nám radí stránky https://www.perun-klima.cz/scenare/

crs(r2) <- "EPSG:32633"

# prohlédneme a vidíme, že v hlavičce se již něco objevilo
r

# samotný tisk celého tzv. WKT (well-known textu) je nepřehledný
# proto si pomáháme funkcí cat()
crs(r) |>
  cat()

# WKT lze ukládat do samostatných objektů a pak z nich dědit při nastavování nebo repojektování (viz např. funkce project())
system <- crs(r)

# schválně si u jednoho zvoleného rastru crs odstraním
crs(r2) <- NA

# skutečně crs nyní chybí
r2

# a opět jej takto nastavím
crs(r2) <- system

# crs teď skutečně zase existuje
crs(r2) |>
  cat()

r2

# k velmi důležitým parametrům, které lze zkoumat a nastavovat, patří názvy a čas
# tohle se vyplatí znát hlavně u rastrových geodat s více vrstvami (představujícími např. časové řady)
names(r) # název se při načítání vzal ze zdrojového souboru

# můžeme si ale nastavit jiný název
names(r) <- "years_2021-2040"

names(r)

# nesprávně nastavujeme začátek roku 2020, ale aspoň pochopíme, jak nastavit datum (nebo datum a čas)
# proto jsme se učili zacházet s balíčkem lubridate
time(r) <- ymd("2020-01-01")

# povšimneme si i časové jednotky
r

# zkonstruujme schválně dvouvrstvý SpatRaster
# podobně jako u vektorů a seznamů (které jsou vícevrstvým rastrům velmi blízké), používáme funkci c()
r3 <- c(r, 2 * r) # druhá vrstva bude představovat dvounásobek hodnot teploty vzduchu dané v první vrstvě

# takto můžeme nastavit datum u obou vtsvev
# jde o to, aby si počty prvků (vrstvy a datumy) odpovídaly
time(r3) <-
  c(ymd("2021-01-01"), ymd("2040-12-31"))

# jedna vrsva je odkaz na soubor, druhá na paměť (proto 'memory' anebo také otazníky u minim a maxim hodnot buněk)
r3

# takto např. postavíme názvy vrstev na bázi přiřazených datumů
# proto jsme se učili pracovat s balíčkem stringr a jeho skvělou funkcí str_glue()
names(r3) <-
  str_glue("ymd_{format(time(r3), '%Y%m%d')}")

r3

# když jsme zmínili, že na více vrsev u rastrů můžeme nahlížet jako na více prvků seznamu...
# používáme při výběru konkrétních vstev hranaté závorky
r3[[2]] # dle pořadí

r3[["ymd_20401231"]] # dle názvu (na lekci jsme se netrefili kvůli překlepu 'ydm' v názvech vrstev)

r3[[names(r3) %in% c("ymd_20210101", "ymd_20401231")]] # tady jsme de facto vybrali obě vrstvy

r3[[time(r3) == ymd("2040-12-31")]] # dá se vybírat i dle datumu (výhodné u časových řad)

# jinak také existuje funkce select() z balíčku tidyterra
library(tidyterra)

# chová se podobně jako dplyr::select()
# tedy akceptuje čísla (pořadí) nebo názvy vrstev
r3 |>
  select(2)

# u názvů lze alternativně využít uvozovky, ale nejsou zapotřebí
r3 |>
  select(ymd_20210101) # opět na lekci nefungovalo kvůli překlepu v názvech vrstev

# i pomocníci fungují
r3 |>
  select(ends_with("31"))

# při větším množství vrstev však již ucítíme pomalost funkce
# proto se při výběru vrstev upřednostňuje postup s hranatými závorkami
r3[[year(time(r3)) == 2040]]

# hranaté závorky jsou dobrou alernativou k funkci subset()
subset(r3, "ymd_20401231")

# balíček terra má svoji funkci plot() pro kreslení pro kreslení SpatRaster objektů
r3[[1]] |> # chceme kreslit jen první vrstvu
  plot() # podle třídy se pozná, kterou funkci plot() chceme aktivovat


# Interakce rastrových geodata s vektorovými geodaty ---------------------

# tuto odbočku jsme provedli kvůli kreslení rastrových vrstvev
# a také kvůli dotazům na rozsah rastrových hodnot

# pro názornost jsme si vzali vektorová geodata z balíčku RCzechia
# chtěli jsme se dostat k polygonu města Prahy
praha <-
  kraje() # můžeme tedy uvažovat okresy i kraje

# zaměříme se na řádek s Prahou
praha <-
  praha |>
  filter(KOD_KRAJ == "3018")

# nakreslíme situaci pomocí funkcí balíčku tmap
# pro detaily o balíčku viz https://r-tmap.github.io/tmap/, kde je i odkaz na knihu a viněty
tm_shape(praha) + # tm_shape uvozuje jakoukoliv vrstvu - vektorovou i rastrovou (nejde tedy jen o shapefile)
  tm_borders() # pak se rozhodujeme, jak vrstvu chceme kreslit; tm_borders() kreslí hranici polygonu, zatímco tm_polygon() i vnitřek (zde tedy např. musíme určit i barvu vnitřku)

# při kreslení můžeme (ale nemusíme) transformovat na stejný crs
# když netransformujeme, automaticky se kreslí v crs hlavní vrstvy, kterou je ta první, pokud neurčíme jinak
praha_t <-
  praha |>
  st_transform(system) # toto je funkce z balíčku sf

# takto se na crs ptáme v řeči balíčku sf (podobně jako funkcí crs() balíčku terra)
st_crs(praha_t)

# ukažme nejdříve vykreslení rastru teploty vzduchu pro období 2021-2040
tavg_cropped <-
  crop(r[[1]], praha_t) # můžeme se omezit na jednu vrstvu (zde zbytečné, protože v objektu r je jen jedna vrstva), ale crop() funguje i pro více vrstev najednou

# omezili jsme se jen na bounding box polygonu Prahy
# po balíček tmap od jeho verze 4 (cca začátek roku 2025) jsou typické pomocné funkce
tm_shape(tavg_cropped) +
  tm_raster(col.scale = tm_scale_continuous(values = "brewer.reds")) + # tady třeba nastavujeme barevnou paletu pro spojitou veličinu
  tm_shape(praha_t) + # nezapomeneme definovat novou vrstvu
  tm_borders()

# ještě ukažme situaci i s maskováním
tavg_cropped_masked <-
  mask(tavg_cropped, praha_t)

# funkce mask() jen zamaskuje hodnoty buněk vně polygonu, ale můžeme nastavit i opak
# znamená to, že extent rastru zůstává stejný
tm_shape(tavg_cropped_masked) +
  tm_raster(col.scale = tm_scale_continuous(values = "brewer.reds")) +
  tm_shape(praha_t) +
  tm_borders()

# pokud jde o výběr barevných palet, dnešní tmap si je bere z balíčku cols4all
# podívejme se, které všechny palety od americké kartografky Brewer lze zde využít pro spojitou veličinu
cols4all::c4a_palettes(
  type = "seq"
) |>
  str_subset("brewer")

# palety lze také studovat interaktivně pomocí následující funkce
cols4all::c4a_gui()


# Výpočty s rastry -------------------------------------------------------

# následující část jsme překopírovali z učebního textu 'lekce07.html', abychom se rychle dostali k výsledné dlouhodobé teplotě vzduchu v Česku a okolí (2021-2100)
# pozor! některé objekty, které načítáme bez stahování a rozbalování (viz také https://gdal.org/en/stable/user/virtual_file_systems.html), pojmenováváme stejně, takže si přepisujeme ty staré!

# pro demonstraci vybereme pouze teplotu vzduchu a pouze scénář SSP2-4.5
# víme, že na odkaze https://www.perun-klima.cz/scenare/data/SSP245_T_year_asc.zip najdeme ZIP soubor se čtyřmi rastrovými soubory (v ASC formátu)
# názvy souborů můžeme zjistit po stažení a nahlédnutí do ZIP souboru
# využijeme tzv. GDAL řetízky a načteme si soubory programaticky
r1 <- rast(
  "/vsizip/vsicurl/https://www.perun-klima.cz/scenare/data/SSP245_T_year_asc.zip/SSP245_T_2021-2040_year.asc"
)

r2 <- rast(
  "/vsizip/vsicurl/https://www.perun-klima.cz/scenare/data/SSP245_T_year_asc.zip/SSP245_T_2041-2060_year.asc"
)

r3 <- rast(
  "/vsizip/vsicurl/https://www.perun-klima.cz/scenare/data/SSP245_T_year_asc.zip/SSP245_T_2061-2080_year.asc"
)

r4 <- rast(
  "/vsizip/vsicurl/https://www.perun-klima.cz/scenare/data/SSP245_T_year_asc.zip/SSP245_T_2081-2100_year.asc"
)

# funkcí c() můžeme vrstvy spojit, jako bychom tvořili vektor nebo seznam
r <- c(r1, r2, r3, r4)

# podíváme se jak vypadá hlavička objektu při tisku do konzole
r

crs(r) <- "epsg:32633"

r

# správně bychom měli počítat vážené průměry, kde vahami by měly počty dnů v jednotlivých obdobích
# váhy již získat umíme, zaměstnejme např. intervaly
vahy <- c(
  ymd(20210101) %--% ymd(20410101),
  ymd(20410101) %--% ymd(20610101),
  ymd(20610101) %--% ymd(20810101),
  ymd(20810101) %--% ymd(21010101)
) /
  days(1)

vahy

# nyní můžeme váhy využít pro výpočet váženého průměru rastrových vrstev (počítá se napříč všemi vrstvami, tj. pro každou buňku dostaneme časový průměr)
# k tomuto dobře poslouží funkce terra::weighted.mean()
tavg <- weighted.mean(r, w = vahy) |>
  round(1) # zaokrouhlujeme, protože nemá smysl uvádět teplotu na více jak jedno desetinné místo

# prohlédněme hlavičku
# je zde skutečně už jenom jedna vrstva
tavg

# wighted.mean() je speciálním případem funkce app()
# důležité je uvědomit si význam výpočetních funkcí typu app(), které jsou obdobou funkcí základního R jako apply()
# tyto funkce počítají napříč vrstvami, každá oblast reprezentovaná buňkou rastru má tedy svůj vektor
# funkce app() a jí podobné tedy akceptují v argumentu 'fun' funkce (i anonymní), které počítají s vektorem
# vrácena může být jedna vrstva, ale i více vrstev, to podle charakteru funkce v argumentu 'fun'
?app

?tapp # tato funkce se velmi hodí při agregacích do časových jednotek (viz její argument 'index')

?lapp # může pracovat s objekty typu SpatRasterDataset (jednotlivé prvky se chovají podobně jako prvky seznamu)

?sapp

# postavme nějaký SpatRasterDataset pomocí funkce sds()
tavg_sds <-
  sds(
    c(tavg, 2 * tavg),
    c(tavg * 3, round(tavg / 2, 1))
  )

tavg_sds

# naproti tomu funkce global() počítá statistiky (na bázi vložených funkcí do argumentu 'fun') napříč všemi buňkami individuální vrstvy
# vracena je tabulka typu data.frame, kterou lze konvertovat do tabulky typu tibble
global(
  tavg,
  # funkce může být samozřejmě anonymní
  fun = \(i) {
    mean(i, na.rm = T) |> # raději se jistíme a odstraňujeme případné chybějící hodnoty
      round(1)
  }
)

global(
  c(tavg, tavg * 2),
  fun = \(i) {
    mean(i, na.rm = T) |>
      round(1)
  }
) |>
  as_tibble() # dále bychom mohli přidávat do sloupců pořadí řádků apod. (viz rowid_to_column())


# Vektorová geodata ------------------------------------------------------

# budeme převážně pracovat s funkcemi balíčku sf
# i když jednotlivé třídy vektorových geodat lze stavět rychleji funkcemi balíčku sfheaders

# vytvořme bod z vektoru souřadnic
# nejpre zadáváme souřadnici související se zeměpisnou délkou
# pak teprve souřadnici související se zeměpisnou šířkou
bod <- st_point(c(15, 50)) # schválně vymýšlíme něco jednoduchého aniž bychom přemýšleli o složitějších crs

# co teď máme za třídu?
bod |>
  class()

# vytiskneme do konzole
bod

# jde jen o 'simple feature geometry' (sfg)
# ještě nelze přidat crs, to až ve vyšších třídách

# funkce st_sfc() staví z geometrie tzv. 'simple feature column' (sfc)
bod <-
  bod |>
  st_sfc(
    crs = 4326 # již lze přidat crs
  )

bod |>
  class()

# v konzoli se ukazuje již i typická hlavička
bod

# teď postavíme nejvyšší třídu 'simple feature collection' (sf)
bod <-
  bod |>
  st_sf()

# sloupec s geometrií převzal automatický název
bod

# ten můžeme změnit
# funkce, které mají v názvu '_set_' vyhovují zápisu s pipe operátorem
bod <-
  bod |>
  st_set_geometry("geometry") # funkce 'přepíná' podle toho, co jí dáme do argumentu (v případě textu přejmenovává)

bod

# odstraňme crs a ukažme, jak jej opět nastavit
bod <-
  bod |>
  st_set_crs(NA_crs_) # jde o speciální konstantu 'missing value' pro crs

# skutečně se crs ztratil
bod

# funkce balíčku sf akceptují i jen číselný kód (předpokládá se, že jde o autoritu EPSG)
# ale crs lze nastavovat obdobně jako u balíčku terra pomocí textu
bod <-
  bod |>
  st_set_crs("EPSG:4326")

# máme třídu sf, ale tabulka není tibble
bod |>
  class()

# převeďme na tibble
bod <-
  bod |>
  as_tibble()

# ztácí se typická hlavička
# teď lze i geometrický sloupec lépe odstraňovat funkcí select()
bod

# ale geometrie pořád ve funkci existuje
# takže lze aplikovat funkci st_sf() pro opětovnou stavbu simple feature
bod <-
  bod |>
  st_sf()

bod |>
  class()

# do tabulky simple feature lze přidávat nové sloupce (tedy atributy)
bod <-
  bod |>
  mutate(
    nm = "Kouřim",
    typ = "astronomický střed Evropy"
  )

# prohlédneme
bod

# a kresleme
tm_shape(bod) +
  tm_dots() +
  tm_shape(praha) +
  tm_borders()

# nastavením argumentu is.main = TRUE nastavíme, na co se má kreslení přiblížit
# jinak se první vrstva bere automaticky jako hlavní
tm_shape(bod) +
  tm_dots() +
  tm_shape(praha, is.main = T) +
  tm_borders()

# dodejme, že za pomoci funkcí balíčku sfheaders můžeme simple feature stavět rychleji
sf_point(c(15, 50)) |>
  st_set_crs(4326) |>
  mutate(
    nm = "Kouřim",
    typ = "astronomický střed Evropy"
  ) |>
  as_tibble() |>
  st_sf()
