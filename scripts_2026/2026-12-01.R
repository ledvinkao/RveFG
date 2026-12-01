###
# R ve fyzické geografii
# lekce 06: Datum a čas; další speciální konstanty; propojování tabulek
# autor: O. Ledvinka
# datum: 2026-12-01
###


# Prerekvizity ------------------------------------------------------------

# platí předpoklady uvedené v učebním materiálu 'lekce06.html', na nějž se nachází odkaz v Classroomu
# v kódu pracujeme jak s metadaty (viz lekci 06), tak s časovými řadami připojenými k lekci 06

# metadata a data (česové řady jakosti povrchových vod na území Česka) jsou Apache Parquet soubory
# proto kromě tidyverse načítáme také balíček arrow
xfun::pkg_attach(
  "tidyverse",
  "arrow"
)


# Proč umět pracovat s objekty 'datum' a 'datum a čas' --------------------

# ve fyzické geografii najdeme mnohé aplikace, kde práce s datumem a s datumem a časem upotřebíme
# z matematické geografie známe časové zóny

# když ale budeme umět správně pracovat s třídou pro datum a pro datum a čas,
# budeme mít i jednodušší život třeba při kreslení grafů ve smyslu ggplot2, kde se na osách tyto třídy vykreslují
# prostudujme např. nápovědu k následujícím funkcím,
# které akceptují různé formáty datumu
?scale_x_date

?scale_y_date # jedná se o stejnou dokumentaci (pro více funkcí)


# Textový řetězec versus datum --------------------------------------------

# textový řetězec (jeden prvek lze psát i bez funkce c())
"2026-12-01" |> class()

# základní R disponuje funkcí as.Date() pro konverzi řetězce na datum
# pokud jsou komponenty v řetězci ve standadním pořadí (podle normy ISO 8601),
# není třeba se zabývat argumentem 'format' pro specifikaci komponent v řetězci
as.Date("2026-12-01")

# při tisku se také  objevují uvozovky
# ale jde o třídu 'Date'
as.Date("2026-12-01") |> 
  class()

# uložme si dnešní datum do objektu
datum <- 
  as.Date("2026-12-01")


# Funkce format() pro extrakci komponent datumu ---------------------------

# pro označení komponent viz tabulku 17.1 v kapitole 17 knihy R4DS

# čtyřmístný rok
format(datum, "%Y")

# dvoumístný rok
format(datum, "%y")

# měsíc jako číslo
format(datum, "%m")

# den jako číslo
format(datum, "%d")

# i když vidíme čísla, jde zde ve skutečnosti o řetězce,
# což poznáme podle uvozovek při tisku

# funkce format() tedy můžeme využít ke konstrukci následujících řetězců
format(datum, "%Y-%m")

format(datum, "%Y-%m") |> 
  class()

# ve skutečnosti nastavujeme ve funkci format() také argument 'format'
"2026-01-12" |> # tento formát datumu často uvádí v USA
  as.Date(format = "%Y-%d-%m")


# Funkce pracující s datumem z balíčku lubridate --------------------------

# as_date() je obdoba as.Date()
?as_date

"2026-12-01" |> 
  as_date()

# některé funkce z lubridate dokáží dobře konvertovat i celá čísla
# tady však nastává problém, dořešíme později
20261201 |> 
  as_date()

# též nefunguje
20261201 |> 
  as_date(format = "%Y%m%d")

# tohle už pomůže, ale existuje lepší možnost
20261201 |> 
  as.character() |> 
  as_date(format = "%Y%m%d")


# Datum s časem -----------------------------------------------------------

# zde pomáhá funkce as_datetime()
"2026-12-01 08:10:00" |> 
  as_datetime(format = "%Y-%m-%d %H:%M:%S")

# uložíme do objektu
datumcas <- "2026-12-01 08:10:00" |> 
  as_datetime(format = "%Y-%m-%d %H:%M:%S")

# zeptejme se na časovou zónu
format(datumcas, format = "%Z")

# název argumentu 'format' lze vynechat
# stejně je očekáván
datumcas |> 
  format("%Z")


# Extrahování komponent ---------------------------------------------------

# následující funkce vracejí většinou namísto řetězce celé číslo
year(datumcas)

month(datumcas)

# pořadí dne v měsíci
mday(datumcas)

# pořadí dne v roce
yday(datumcas)

hour(datumcas)

minute(datumcas)

second(datumcas)

# funkce today() vrací datum
today()

# funkce now() vrací datum a čas
# včetně časové zóny převzaté z operačního systému
now()


# Jak tyto funkce pracují s daty v tabulkách ------------------------------

# nejprve načteme tabulku s daty a vyseparujeme řádky s nasycením vody kyslíkem
# ze souboru s metadaty vztahujícími se k ukazatelům můžeme zjistit, že idetifikátor nasycení kyslíkem je CA0005
# k tomu se omezme jen na rok 2008, ničemu to neuškodí
nasyceni <- open_dataset("data/wq_water_data") |> 
  filter(tscon_id == "CA0005",
         year == 2008) |> 
  collect()

# prohlédneme např. časovou zónu
nasyceni |> 
  slice(1) |> 
  pull(dt) |> 
  format("%Z")

# když nevybereme první řádek, bude vrácena zóna pro všechny prvky vektoru
nasyceni |> 
  pull(dt) |> 
  format("%Z")

# extrahujme některé komponenty ze sloupce 'dt'
# přidejme je rovnou jako nové sloupce do stejné tabulky
nasyceni <- 
  nasyceni |> 
  mutate( # pomůže funkce mutate() pro přidání sloupců
    rok = year(dt),
    mesic = month(dt),
    den = mday(dt)
  )

# prohlédneme
nasyceni

# kdybychom chtěli zpátky z komponent sestavit datum,
# využijeme funkci make_date()
?make_date

# pokud dodržíme pořadí argumentů, nemusíme je jmenovat
nasyceni <- 
  nasyceni |> 
  mutate(
    datum = make_date(
      year = rok,
      month = mesic,
      day = den
    )
  )

# ještě jiný způsob zpětné konstrukce datumu
# tady přes textový řetězec
nasyceni <- 
  nasyceni |> 
  mutate(
    retezec = str_c(rok, mesic, den, sep = "-")
  )

nasyceni <- 
  nasyceni |> 
  mutate(
    datum2 = as_date(retezec)
  )

# funkcí as_date() můžeme extrahovat celé datum ze třídy s datumem a časem
nasyceni <- 
  nasyceni |> 
  mutate(
    datum3 = as_date(dt)
  )

# vedle funkce make_date() existuje také funkce make_datetime()
nasyceni <- 
  nasyceni |> 
  mutate(
    datumcas = make_datetime(
      rok,
      mesic,
      den,
      0 # ani nemusíme uvádět minuty a sekundy, chceme-li funkci dovolit nastavit nuly
    )
  )

# opět prohlédneme, máme-li dost místa napravo
nasyceni


# Zkratkovité funkce pro konstrukce datumu a datumu a času ----------------

# písmena značí počátky názvů komponent
?ymd

?ydm

?dmy

# ukažme sílu těchto funkcí
"01. 12. 2026" |> 
  dmy()

"01. Dec. 2026" |> 
  dmy()

"01. Dec. 26" |> 
  dmy()

# když chceme přidat čas
?ymd_hms

# tady se již zdržujeme s nastavením časové zóny
"2026-12-01 08:10:00" |> 
  ymd_hms(tz = "Europe/Prague")

# ani nemusíme mít všechny komponenty v řetězci
"2026-12-01 08:10" |> 
  ymd_hm(tz = "Europe/Prague")

# tohle již umí pracovat s celými čísly
20260112 |> ymd()


# Časové zóny -------------------------------------------------------------

# v počítačové praxi se spíše využívají tzv. Olsonovy názvy
# kolik jich svět obsahuje?
OlsonNames() |> 
  length()

# za pomoci regulárního výrazu si můžeme vytáhnout je Antarktidu
OlsonNames() |> 
  str_subset("^Antar")

# uložme do objektu datum a čas dnešní lekce
dnes <- "2026-12-01 08:10" |> 
  ymd_hm(tz = "Europe/Prague")

# funkce with_tz() převede na datum a čas v nové zóně
dnes |> 
  with_tz(tz = "Antarctica/McMurdo")

# funkce force_tz() změní jen označení časové zóny
# to pro případ, kdybychom předem věděli, že je přidělena špatná časová zóna
dnes |> 
  force_tz(tz = "Antarctica/McMurdo")

# dejme tomu, že se v naší zóně ocitáme v letním období
# a potřebujeme zůstat jen v 'zimním' čase bez přechodu na letní čas
dnes2 <- "2026-07-01 08:10" |> 
  ymd_hm(tz = "Europe/Prague")

# řešením je přechod na zónu, kde letní čas neexistuje a
# přičíst patřičný počet hodin
dnes2 |> 
  with_tz("UTC") +
  hours(1) # tady se dostáváme již k rozmezím, zde konkrétně k obdobím (periodám)


# Rozmezí -----------------------------------------------------------------

# zde rozlišujeme inervaly, období (periody) a trvání (durations)

# operátor pro intervaly
# %--% (procento, dva spojovníky a procento)

# díky intervalům můžeme zjistit např. počet dnů v nějakém časovém intervalu
(ymd(20260101) %--% ymd(20270101)) / days(1) # days() je podobně jako hours() funkce pro období

(ymd(20260101) %--% ymd(20270101)) / days(7)

# znalost počtů dnů ve za nějaké období se může hodit
# i způsob s konstrukcí sekvence (posloupnosti) funguje
seq(ymd(20150101), ymd(21001231), "day") |> 
  length()

# dostaneme se ke stejnému počtu i tímto způsobem?
(ymd(20150101) %--% ymd(21010101)) / days(1)

# naopak sekvence se mohou hodit ke konstruki úplných (pravidelných) řad,
# když je vložíme do funkce complete()
?complete

# ukažme, jak to funguje
# sestavme tabulku o 10 řádcích a uměle nastavme hodnoty teploty
tab <- 
  tibble(
    datum = seq(ymd(20261201), length.out = 10, by = "day")
  )

tab <- 
  tab |> 
  mutate(
    teplota = rnorm(10) # rnorm() generuje náhodná čísla z Gaussova rozdělení
  )

tab

# nastavme si někde u teploty chybějící hodnotu
tab <- 
  tab |> 
  mutate(teplota = if_else(datum == ymd(20261205), NA, teplota))

tab

# záměrně odstraňme řádek s chybějící teplotou
# zmizí tím i datum v pravidelné řadě
tab <- 
  tab |> 
  filter(!is.na(teplota))

tab

# zkonstruujme pravidelnou řadu zpět
# a to za pomoci sekvence
tab <- 
  tab |> 
  complete(
    datum = seq(ymd(20261201), ymd(20261210), "day")
  )

tab

# dále řekněme, že nás bude zajímat, jak stará je Univerzita Karlova
uk_age <- today() - ymd(13480407)

# výsledek se ukazuje ve dnech
uk_age

# více nám napoví třída trvání
uk_age |> 
  as.duration()

# kolik roků ještě zbývá do 700. výročí Univerzity Karlovy?
dyears(700) - (uk_age |> as.duration())

# rozlišujme mezi funkcemi
# některé mají názvy v množných číslech
# názvy jiných začínají písmenem 'd'
?years

?year

?dyears


# Zaokrouhlování ve smyslu datumu a času ----------------------------------

# demonstrujme na tabulce s časovými řadami
# zaokrouhleme naše první datum na první den v měsíci a pak na poslední den v měsíci
nasyceni <- nasyceni |> 
  mutate(zacatek = floor_date(datum,
                              "month"), # musíme zadat časovou jednotku
         konec = ceiling_date(datum,
                              "month"))

# prohlédneme
# a všimneme si, že funkce ceiling_date() ve skutečnosti zaokrouhluje na začátek následujícího měsíce
# v následující části si ukážeme, jak tento problém řešit
nasyceni |> 
  select(obj_id,
         datum,
         zacatek,
         konec)

# problém se dá řešit odebráním jednoho dne
nasyceni <- 
  nasyceni |> 
  mutate(
    konec2 = konec - days(1)
  )

nasyceni |> 
  select(
    obj_id,
    datum,
    zacatek,
    konec,
    konec2
  )


# Některé další konstanty v R ---------------------------------------------

# -Inf (minus nekonečno) a Inf (nekonečno) jsou také čísla
# můžeme je tedy porovnávat
-Inf < 0

# klasika je číslo pí
pi

# základ přirozeného logaritmu (Eulerovo číslo)
exp(1)

# rozdílná je ale Eulerova konstanta
-digamma(1)


# Propojování tabulek -----------------------------------------------------

# nejčastější jsou tzv. mutating joiny
# v nápovědě k funkci left_join() najdeme i další varianty
?left_join

# napřed se musíme odkázat na potřebná metadata
# ale můžeme se znovu odkázat i na časové řady
# ukážeme, že propojování tabulek funguje i před sbíráním dat do paměti
# což velká výhoda Apache Parquet souborů
meta2 <- open_dataset("metadata/wq_water_metadata2")

rady <- open_dataset("data/wq_water_data")

# demonstrujme připojení metadat zleva
# a rovnou také hledání řádků podle popisu ukazatele
rady2 <- rady |> 
  filter(year == 2008) |> # ať je to jednodušší na méně datech
  left_join(meta2, # používáme left_join(), protože máme delší tabulku nalevo
            join_by(tscon_id)) |> # funkce join_by(), kterou vkládáme do argumentu 'by' určuje, podle jakých klíčů (sloupců) chceme tabulky propojit (toto je případ se stejnými názvy, ale tak to nemusí být)
  filter(str_detect(tscon_ds, "^nasycení")) |> 
  collect()

# prohlédneme výsledek
rady2

# prostudute dokumentaci funkce join_by(), která umožňuje i jiné vztahy mezi klíči
?join_by
