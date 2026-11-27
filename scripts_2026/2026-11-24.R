###
# R ve fyzické geografii
# lekce 05: Textové řetězce, regulární výrazy, faktory
# autor: O. Ledvinka
# datum: 2026-11-24
###

xfun::pkg_attach(
  "tidyverse",
  "arrow"
)

stanice <- c(
  "Vraňany",
  "Kostelec"
)

``
''

'"Vraňany", "Kostelec"'

identifikatory <- c("100", "240000")

identifikatory

identifikatory <- 
  identifikatory |> 
  str_pad(
    width = 6,
    pad = "0"
  )

identifikatory

meta1 <- 
  open_dataset("metadata/wq_water_metadata1") |> 
  collect()

meta1

meta2 <- 
  open_dataset("metadata/wq_water_metadata2") |> 
  collect()

meta2

# ukažme, jak se takový textový vektor tvoří

vek <- c("Vltava", "Labe", "Morava")

# vektor s textovými řetězci poznáme tak, že slova (nebo jiné objekty) při tisku ohraničují uvozovky
vek

# v tabulkách typu tibble sice uvozovky nevidíme, ale typ sloupce je napovězen pod jeho názvem

# samozřejmostí je editace vektorů za využití hranatých závorek, jak jsme si to ukázali s vektory logickými
# takto můžeme vkládat i nové prvky
vek <- 
  c(
    vek[c(1, 2)],
    c("Úpa", "Metuje"),
    vek[3]
  )

vek

seq(0, 1000, 10)

c(T, F) |> 
  as.character()

reky <- 
  meta1 |> 
  pull(stream_name) |> 
  unique()

reky

reky2 <- 
  meta1 |> 
  distinct(stream_name) |> 
  pull()

reky <- 
  meta1 |> 
  pull(stream_name) |> 
  unique() |> 
  sort()

reky2 <- 
  meta1 |> 
  distinct(stream_name) |> 
  arrange(stream_name) |> 
  pull(stream_name)

identical(reky, reky2)

?arrange

str_glue("Moje řeka se jmenuje {vek}.")

str_glue("Moje řeka se jmenuje {vek}.") |> 
  class()

datum <- seq(
  ymd("2015-01-01"),
  ymd("2100-12-31"),
  "day"
)

datum[1:10]

proulozeni <- 
  str_glue("d:/data/documents/ALADIN/TMAX/TMAX_{format(datum, '%Y%m%d')}.tif")

proulozeni[1:10]

str_c("Moje řeka se jmenuje ", vek)

2**(0:10)

str_c("moje řeka se jmenuje ", vek) |> 
  class()

?paste

str_flatten(
  vek,
  collapse = ", " # všimněte si mezery za čárkou v uvozovkách
)

str_flatten(
  vek,
  collapse = "', '"
) |> 
  writeClipboard()

str_flatten(
  vek,
  collapse = ", ",
  last = " a "
)

meta2

meta2 |> 
  group_by(unit_id) |> 
  summarize(ukazatel = str_flatten(
    tscon_id,
    collapse = ",")
  )

vek |> 
  str_length()

tab <- 
  tibble(
    reky = reky,
    n = str_length(reky)
  )

tab |> 
  filter(n < 10)

tab2 <- 
  tibble(
    reky2 = reky2,
    n = str_length(reky2)
  )

tab2

vek |> 
  str_sub(2, 3)

vek |> 
  str_sub(-2, -1)

# nejprve četnosti prvních písmen (již provádíme jen pro první tabulku 'tab')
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

tab |> 
  group_by(
    posledni = str_sub(reky, -1, -1)
  ) |> 
  summarize(n = n()) |> 
  arrange(desc(n))

tab |> 
  group_by(
    posledni = str_sub(reky, -1, -1)
  ) |> 
  summarize(n = n()) |> 
  arrange(-n)

# řekněme, že nás zajímají jen řádky v tabulce meta1, kde se ve sloupci stream_name nachází slovo 'Labe' na kterémkoliv místě
meta1 |> 
  filter(str_detect(stream_name, "Labe"))

meta1 |> 
  filter(str_detect(stream_name, "^Labe"))

# při porovnání postupů bez kotvy a s kotvou vidíme, že v jednom řádku se slovo 'Labe' na začátku nenachází
# když se na takový řádek budeme chtít zeptat, pomůže třeba hledání slova 'Labe' na konci?
# pokud hledáme slovo na konci řetězce, existuje pro to jiná kotva, a to znak $
meta1 |> 
  filter(str_detect(stream_name, "Labe$"))

# tohle nám moc nepomohlo, protože existují i řádky s pouhým slovem 'Labe', zkusme využít toho, že funkce str_detect() nabízí také negace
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

meta2

meta2 |> 
  select(
    matches("^tscon")
  )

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

meta1 |> 
  select(
    where(is.character)
  )

# ukažme nahrazení prvního písmene 'a' v našem vektoru s menším počtem řek
# nejprve co hledáme, pak čím to chceme nahradit
vek |> 
  str_replace("a",
              "-")

vek |> 
  str_replace_all(
    "a",
    "-"
  )

vek |> 
  str_replace_all(
    "a",
    ""
  )

vek |> 
  str_remove_all(
    "a"
  )

vek2 <- "R for Data Science"

vek2 |> 
  str_to_lower()

vek2 |> 
  str_to_upper()

vek2 |> 
  str_to_title()

vek2 |> 
  str_to_sentence()

vek2 |> 
  str_to_camel()

vek2 |> 
  str_to_kebab()    

vek2 |> 
  str_to_snake()

soubory <- 
  dir(
    "metadata",
    recursive = T # díváme se i do podadresářů
  )

soubory

soubory |> 
  str_subset("metadata2")

soubory |> 
  str_subset("\\.parquet$")

soubory |> 
  str_subset("[.]parquet$")

vek |> 
  str_split("a") |> 
  class()

vek |> 
  str_split("a") |> 
  unlist()

vek2 <- c("Vltava_Vraňany",
          "Labe_Kostelec")

vek2

reky3 <- vek2 |> 
  str_split_i("_", 1)

stanice <- vek2 |> 
  str_split_i("_", 2)

reky3

stanice

tibble(
  reka = reky3,
  stanice = stanice
)

vek2 |> 
  tibble(
    roztrhni = _ # toto je tzv. placeholder, který vyžaduje, že argument pro jeho využití musí být vždy pojmenován
  ) |> 
  separate_wider_delim(
    cols = roztrhni, # proto jsme sloupec při tvorbě tabulky pojmenovali
    delim = "_", # určujeme znak pro roztržení
    names = c("tok", "stanice") # nastavíme jména nových sloupců
  )
