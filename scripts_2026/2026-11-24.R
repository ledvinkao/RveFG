###
# R ve fyzické geografii
# lekce 05: Textové řetězce, regulární výrazy, faktory
# autor: O. Ledvinka
# datum: 2026-11-24
###


# Prerekvizity ------------------------------------------------------------

# platí stejné prerekvizity jako v učebním materiálu 'lekce05.html'

# budeme pracovat s metadaty, které máme v Classroomu připojené k lekci 02
# tato metadata jsou Apache Parquet soubory,
# a proto také načítáme kromě tidyverse balíček arrow
xfun::pkg_attach(
  "tidyverse",
  "arrow"
)


# Stavba vektorů textových řetezců ----------------------------------------

# vektory s textovými řetězci se konstruují podobně jako vektory s čísly nebo s logickými hodnotami
# rozdíl je jen v tom, že řetězce uvádíme do uvozovek,
# a to buď dvojitých, nebo jednoduchých
stanice <- c( # funkce c() spojuje textové řetězce (oddělené čírkami) do vektoru
  "Vraňany",
  "Kostelec"
)

# jednoduché uvozovky do R kódu dostaneme tak, že píšeme apostrof
# v R Studio se většinou automaticky objeví i druhá, uzavírající uvozovka
''

# pozor! zpětné uvozovky (backticks), které na české klávesnici vkládáme kombinalcí pravého AltGr a nenumerické klávesy 3, se používají na něco jiného
# např. do nich vkládáme nestandardní názvy sloupců (se znaky, které standardně v názvech sloupců být nemají)
``

# jednoduché a dvojité uvozovky je možné kombinovat
# nastávají chvíle, kdy to potřebujeme a také tuto situaci potkáme
# podívejme se co dělá následující
c('"Vraňany", "Kostelec"')

# jdná se pouze o jednoprvkový vektor
c('"Vraňany", "Kostelec"') |> 
  length()


# Zkoušíme funkce balíčku stringr -----------------------------------------

# pomocí str_pad() můžeme přidat vodící nuly
# jde o případ, kdy např. načteme Excel soubor s odstraněnými vodícími nulami v identifikátorech vodoměrných stanic
# identifikátory českých vodoměrných stanic mají správně mít 6 cifer

# sestavme vektor ukázkových identifikátorů
# první je interpretován špatně, druhý správně (nemá se zde co odseknout)
identifikatory <- c("100", "240000")

identifikatory

# doplňme vodící nuly
identifikatory <- 
  identifikatory |> 
  str_pad(
    width = 6, # argument určuje počet znaků řetězce
    pad = "0" # argument určuje čím se má řetězec doplnit
  )

identifikatory

# dalšími argumenty bychom např. určili směr doplňování apod.


# Načtení metadatových souborů --------------------------------------------

meta1 <- 
  open_dataset("metadata/wq_water_metadata1") |> 
  collect()

# některé sloupce jsou sestaveny z textových řetězců
# poznáme to podle toho, že je pod jejich názvy v objektech typu tibble uvedeno <chr>
meta1

meta2 <- 
  open_dataset("metadata/wq_water_metadata2") |> 
  collect()

# zde jsou všechny sloupce textové
meta2


# Editace vektorů ---------------------------------------------------------

# uložme si nějaký textový vektor do objektu 'vek', ať s ním můžeme pracovat dále
vek <- c("Vltava", "Labe", "Morava")

vek

# pomocí hranatých závorek můžeme prvky vektoru vybírat
# a klidně celý vektor editovat tak, že do něj vložíme ještě další prvky
vek <- 
  c(
    vek[c(1, 2)],
    c("Úpa", "Metuje"),
    vek[3]
  )

vek


# Odbočka k tvorbě sekvencí -----------------------------------------------

# po dotazu jsme si ukázali, jak bychom mohli vybírat každý desátý prvek vektoru
# pomůže tvorba aritmetických posloupností (celých čísel) s nastavenou diferencí jinou, než je 1
seq(0, 1000, 10)

# první číslo znamená 'od', druhé 'do' a třetí právě diferenci

# ukažme v akci
# nejprve generujeme posloupnost čísel od 1 do 1000 s diferencí 1
# v hranatých závorkách pak tvoříme posloupnost čísel, které nám pomáhají prvky vektoru vybírat
(1:1000)[seq(0, 1000, 10)]

# samozřejmostí je výběr pomocí logického vektoru
# zde dochází k recyklaci, i když uvnitř hranaté závorky tvoříme 9x FALSE a 1x TRUE
(1:1000)[c(rep(F, 9), T)]


# Konverze a unikátní hodnoty ---------------------------------------------

# i logický vektor lze konvertovat na textový
c(T, F) |> 
  as.character() # funkce začínající na 'as.' konvertují i na jiné typy (třídy) podle dalšího slovíčka

# i konverzí tedy lze získat textový vektor

# pokud chceme získat unikátní hodnoty, využijeme unique() hodící se na vektory
# nebo distinct() hodící se na sloupce tabulek
reky <- 
  meta1 |> 
  pull(stream_name) |> 
  unique()

reky

reky2 <- 
  meta1 |> 
  distinct(stream_name) |> 
  pull()

reky2

# kdybychom ale ještě chtěli prvky seřadit, tak sort() se chová jinak než arrange()
reky <- 
  meta1 |> 
  pull(stream_name) |> 
  unique() |> 
  sort()

reky2 <- 
  meta1 |> 
  distinct(stream_name) |> 
  arrange(stream_name) |> # sem
  pull(stream_name) # ani sem zřejme nemusíme nic vkládat (po aplikaci distinct() zůstává jen jeden sloupec a je jasné podle čeho řadit a co extrahovat)

# zeptejme se, zda jsou vektory 'reky' a 'reky2' stejné
identical(reky, reky2)

# arrange totiž používá jiné locale (podobá se US English) než sort()
# sort() si bere locale z operačního systému a čeština pak řadí písmeno 'ch' jinam, než je tomu v angličtině
# viz také nápovědu k arrange()
?arrange


# Lepení textových řetězců ------------------------------------------------

# pro slepování řetězců (i za využití jiných typů dat) slouží funkce str_c() a str_glue()

# str_glue() nás nenutí psát tolik čárek a uvozovek
# namísto toho pokračujeme v psaní řetězce v jedněch uvozovkých s tím, 
# že objekty, které již existují v Globálním prostředí vkládáme do složených závorek
str_glue("Moje řeka se jmenuje {vek}.")

# dochází zde k recyklaci první části věty, aby odpovídala pěti prvkům ve vektoru 'vek'

# str_glue() má také svoji třídu 'glue' a i tisk do konzole je trochu jiný
str_glue("Moje řeka se jmenuje {vek}.") |> 
  class()

# ukažme si str_glue() v akci, ke které se opravdu hodí
# zde na příkladu tvorby názvů, nebo dokonce celých cest, do kterých bychom potenciálně ukládali GeoTIFF soubory
# názvy souborů budeme třeva odlišovat datumem, ke kterému se vážou
datum <- seq( # funkce seq() může tvořit i časové vektory s nějakou zvolenou diferencí
  ymd("2015-01-01"), # funkce typu ymd() probereme na lekci 06
  ymd("2100-12-31"),
  "day"
)

# prohlédneme prvních 10 prvků vektoru s datumy
datum[1:10]

# uvnitř řetězce v str_glue() se nyní náramně hodí kombinace dvojitých a jednoduchých uvozovek
# vidíme také, že kromě objektů můžeme vkládat do složených závorek i funkce (jako je tady format())
proulozeni <- 
  str_glue("d:/data/documents/ALADIN/TMAX/TMAX_{format(datum, '%Y%m%d')}.tif")

# stranou ještě jiná ukázka recyklace
2**(0:10) # dvě hvězdičky píšeme, když se nám nechce mačkat více kláves pro vložení znaku pro mocnění ^

# opět do konzole vytiskneme jen prvních 10 prvků, vlastně už cest k souborům
proulozeni[1:10]

# na druhou stranu zde máme funkci str_c(), která vyžaduje textový řetězec ukončit a psát čárku, než napojíme existující objekt
str_c("Moje řeka se jmenuje ", vek)

# str_c() pracuje jen s třídou 'character'
str_c("moje řeka se jmenuje ", vek) |> 
  class()

# všimněme si také, že výše jsme psali mezeru před uzavřením uvozovek
# to proto, že str_c() má standardí separátor nastaven na prázdný řetezec
# jinak lze v str_c() používat argument 'sep', podobně jako v základní funkci pro lepení řetězců paste()
?paste

# obdobou str_c() je zde pak funkce paste0(), která ale nemá možnost nastavit separátor


# Význam funkce str_flatten() ---------------------------------------------

# zde se tvoří jednoprvkový vektor, uvnitř kterého máme znaky vkládané pomocí argumentu 'collapse'
str_flatten(
  vek,
  collapse = ", " # všimněme si opět mezery za čárkou v uvozovkách
)

# funkce str_flatten() se může hodit při vkládání dlouhého řetězce (např. seznamu identifikátorů) do jiného softwaru (např. SQL query aplikovaný na atributovou tabulku v ArcGIS)
str_flatten(
  vek,
  collapse = "', '"
) |> 
  writeClipboard() # funkce writeClipboard() vkládá řetězec do tzv. schránky

# funkce readClipboard() naopak obsah schránky přečte
readClipboard()

# str_flatten() disponuje také argumentem 'last'
str_flatten(
  vek,
  collapse = ", ",
  last = " a " # tento argument je určen ke vkládání znaku před poslední prvek původního vektoru
)

# ukažme lsi ještě jinou situaci, kde se str_flatten() hodí
# prohlédněme znovu druhá metadata
# zde máme ukazatele jakosti povrchových vod a také jednotky
meta2

# řekněme, že k jednotkám budeme chtít přiřadit identifikátory všech ukazatelů, které jsou v těchto jednotách uváděny
meta2 |> 
  group_by(unit_id) |> 
  summarize(ukazatel = str_flatten(
    tscon_id,
    collapse = ",")
  )


# Počet znaků -------------------------------------------------------------

# pro určení počtu znaků zde máme funkci str_length()
vek |> 
  str_length()

# když za pomoci vložíme do tabulky sloupec,
# můžeme podle počtu znaků i filtrovat
tab <- 
  tibble(
    reky = reky,
    n = str_length(reky)
  )

tab |> 
  filter(n < 10)

# co vlastně vzniklo?
tab2 <- 
  tibble(
    reky2 = reky2,
    n = str_length(reky2)
  )

tab2


# Extrahování částí řetezců -----------------------------------------------

# zde pracujeme s funkcí str_sub()
vek |> 
  str_sub(2, 3)

# ta akceptuje i záporná pořadí
vek |> 
  str_sub(-2, -1)

# takto dostaneme četnosti prvních písmen (již provádíme jen pro první tabulku 'tab')
tab |> 
  count(
    prvni = str_sub(reky, 1, 1),
    sort = T # argument 'sort' zde řadí podle četnosti sestupně
  )

# poté totéž pro poslední znaky (opět jen pro tabulku 'tab')
tab |> 
  count(
    posledni = str_sub(reky, -1, -1),
    sort = T
  )

# funkce count() je vlastně kombinací funkcí group_by() a summarize()
# musíme tedy využít vícero funkcí pro získání toho, co jsme viděli dříve
tab |> 
  group_by(
    posledni = str_sub(reky, -1, -1) # ve funkci group_by můžeme tvořit nový grupijící sloupec z již existujících (tj. bez aplikace funkce mutate())
  ) |> 
  summarize(n = n()) |> # funkce n() vrací četnost jednotlivých skupin
  arrange(desc(n)) # funguje u minus před proměnnou n, ale schválně aplikujeme pomocníka desc(), který pracuje s nečíselnými třídami

# dává aplikace s minus v poslední řádce totéž?
tab |> 
  group_by(
    posledni = str_sub(reky, -1, -1)
  ) |> 
  summarize(n = n()) |> 
  arrange(-n) 


# Regulární výrazy --------------------------------------------------------

# řekněme, že nás zajímají jen řádky v tabulce 'meta1', kde se ve sloupci 'stream_name' nachází slovo 'Labe' na kterémkoliv místě
meta1 |> 
  filter(str_detect(stream_name, "Labe"))

# takto se práme na řádky, kde je 'Labe' na začátku řetězce
meta1 |> 
  filter(str_detect(stream_name, "^Labe"))

# při porovnání postupů bez kotvy a s kotvou vidíme, že v jednom řádku se slovo 'Labe' na začátku nenachází
# když se na takový řádek budeme chtít zeptat, pomůže třeba hledání slova 'Labe' na konci?
# pokud hledáme slovo na konci řetězce, existuje pro to jiná kotva, a to znak $
meta1 |> 
  filter(str_detect(stream_name, "Labe$"))

# tohle nám ale moc nepomohlo, protože existují i řádky s pouhým slovem 'Labe', zkusme využít toho, že funkce str_detect() nabízí také negace
meta1 |> 
  filter(
    str_detect(
      stream_name, 
      "^Labe",
      negate = T
    ), # lze se ptát i kombinacemi (zde čárka namísto operátoru &)
    str_detect(
      stream_name, 
      "Labe"
    )
  )

# i tohle pomůže, způsobů zřejmě existuje více
meta1 |> 
  filter(
    str_detect(
      stream_name, 
      ".+Labe$" # pro rozklíčování regulárního výrazu konzultujte kap. 14 v knize R4DS
    )
  )


# Regulární výrazy jako pomocníci při hledání sloupců ---------------------

# řekněme, že budeme chtít extrahovat jen sloupce, jejichž název začíná na 'tscon'
meta2

# právě funkce matches() akceptuje regulární výrazy
# je tedy z pomocníků nejobecnější
meta2 |> 
  select(
    matches("^tscon")
  )

# pokud se někdo nebude chtít trápit s regulárními výrazy,
# můžeme využít i jiné pomocníky
meta2 |> 
  select(
    starts_with("tscon")
  )

meta2 |> 
  select(
    ends_with("ds")
  )

meta2 |> 
  select(
    matches("ds$")
  )

meta2 |> 
  select(
    contains("ds")
  )


# Jiné zaměření se na sloupce s textem ------------------------------------

# podobně, jako máme as.character() pro konverzi, existuje i is.character() pro dotazy
meta1 |> 
  select(
    where(is.character) # do funkce where() však nevkládáme funkci se závorkami
  )


# Nahrazování a odstraňování znaků ----------------------------------------

# ukažme nahrazení prvního písmene 'a' v našem vektoru s menším počtem řek
# nejprve co hledáme, pak čím to chceme nahradit
vek |> 
  str_replace("a",
              "-")

# abychom nahradili všechny dané znaky, musíme použít trochu jinou funkci
vek |> 
  str_replace_all(
    "a",
    "-"
  )

# pro odstranění funguje samozřejmě postup s prázdným znakem
vek |> 
  str_replace_all(
    "a",
    ""
  )

# ale existuje i zkratka
vek |> 
  str_remove_all(
    "a"
  )

# k nahrazování můžeme počítat i změny typu psaní
# patří sem práce s velikostí písmen, ale i prokládání spojovníky či podtržítky apod.
vek2 <- "R for Data Science"

vek2 |> 
  str_to_lower()

vek2 |> 
  str_to_upper()

# např. pro práci s referencemi (název knihy)
vek2 |> 
  str_to_title()

# opět např. pro práci s referencemi (název článku)
vek2 |> 
  str_to_sentence()

# hodí se třeba pro Google Earth Engine objekty
vek2 |> 
  str_to_camel()

# hodí se třeba na GitHub
vek2 |> 
  str_to_kebab()    

# hodí se třeba pro sloupce tabulky s více slovy
vek2 |> 
  str_to_snake()


# Funkce str_subset() -----------------------------------------------------

# akceptuje regulární výrazy
# nepleteme si s str_sub()

# vyzvořme vektor cest k souborům
soubory <- 
  dir(
    "metadata",
    recursive = T # díváme se i do podadresářů
  )

soubory

# aplikujme str_subset()
soubory |> 
  str_subset("metadata2")

# tečka je jeden z rezervovaných znaků v regulárních výrazech
# proto se musíme zdržovat  tzv. escapingem
# a to buď pomocí dvojitých zpětných lomítek,
soubory |> 
  str_subset("\\.parquet$")

# nebo pomocí hranatých závorek
soubory |> 
  str_subset("[.]parquet$")

# takto se vlastně můžeme zaměřit na soubory s danou příponou
# proto se nedoporučuje míchat velikosti písma v příponách souborů


# Trhání řetězců ----------------------------------------------------------

# záklaem je zde str_split()
vek |> 
  str_split("a")

# který ale vrací seznam o tolika prvcích, kolik jich měl původní vektor  
vek |> 
  str_split("a") |> 
  class()

# ze seznamu můžeme dostat obyčejný vektor pomocí funkce unlist()
vek |> 
  str_split("a") |> 
  unlist()

# ukažme varianty str_list() v akci
# přepisujeme starý vektor 'vek2' novým vektorem, kde máme nápadné řetezce s řekou a stanicí oddělené vždy podtržítkem
vek2 <- c("Vltava_Vraňany",
          "Labe_Kostelec")

vek2

# když budeme chtít dostat řeky a stanice do separátních sloupců tabulky,
# lze využít str_split_i()
reky3 <- vek2 |> 
  str_split_i("_", 1) # specifikujeme separátor a pozici chtěného řetězce

stanice <- vek2 |> 
  str_split_i("_", 2)

reky3

stanice

# teď z vektorů můžeme sestavit tabulku
tibble(
  reka = reky3,
  stanice = stanice
)

# existují však i jiné postupy
# funkce separate_wider_delim() je experimentální funkce z balíčku tidyr
vek2 |> 
  tibble(
    roztrhni = _ # toto je tzv. placeholder, který vyžaduje, že argument pro jeho využití musí být vždy pojmenován
  ) |> 
  separate_wider_delim(
    cols = roztrhni, # proto jsme sloupec při tvorbě tabulky pojmenovali
    delim = "_", # určujeme znak pro roztržení
    names = c("tok", "stanice") # nastavíme jména nových sloupců
  )

# na faktory bohužel musíme využít samostudium
