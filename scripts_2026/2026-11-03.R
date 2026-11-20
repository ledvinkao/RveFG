###
# R ve fyzické geografii
# lekce 04b: Logické vektory
# autor: O. Ledvinka
# datum: 2026-11-03
###


# Prerekvizity ------------------------------------------------------------

# opět se předpokládá práce s nejnovějšími verzemi R a RStudio
# protože jsme minule nestihli dokončit téma logických vektorů, pokračujeme s HTML prezentací 'lekce04.html'
# na tento mateiál je v Classroomu odkazováno od minulé lekce
# jinak je k nalezení v GitHub repozitáři zde: https://github.com/ledvinkao/RveFG/blob/master/quarto/lekce04.html
# předpokládá se rovněž dobré internetové připojení, protože se může stát, že budeme např. instalovat chybějící balíčky atp.


# Načtení základního tidyverse --------------------------------------------

# klasicky načteme devět notoricky známých balíčků
xfun::pkg_attach( # v případě absence volíme funkci pkg_attach2()
  "tidyverse"
)


# Krok zpět k dotazům z konce poslední hodiny -----------------------------

# načteme pro demonstraci např. tabulku se stromy
# dotaz se týkal funkce mutate(), která nefungovala, když jsme jí napřed nedali vědět, z jaké tabulky má vycházet
trees <- 
  trees |> 
  as_tibble()

# když zkusíme nějakou modifikaci pomocí mutate() bez určení tabulky uvnitř závorek nebo bez specifikace tabulky nalevo od pipu,
# příkaz nebude fungovat a bude hlášena chyba o neexistenci nějakého objektu, který se očekává coby první argument funkce
trees2 <- 
  mutate(
    volume2 = cut_number( # volíme schválně funkci cut_number(), se kterou jsme se naučili pracovat minule
      Volume,
      n = 4
    )
  )

# tento objekt, který musí existovat v Globáním prostředí, můžeme vkládat přímo do funkce
# takže tole už funguje
trees2 <- 
  mutate(trees, volume2 = cut_number(Volume, n = 4))

# dobrou alternativou je pipe operátor, který vkládá do funkce existující objekt jako první argument zleva (bez nutnosti mít jej v závorkách funkce)
# takže tohle funguje stejně tak
trees3 <- 
  trees |> 
  mutate(volume2 = cut_number(Volume, n = 4))


# Logické vektory ---------------------------------------------------------

# logické vektory jsou základem pro dotazy ve funkci filter(), která je speciálním případem extrahování řádků pomocí hranatých závorek
# logické vektory mohou nabývat jen hodnot TRUE, FALSE a NA v jakémkoliv množství těchto individuálních hodnot
vek <- c(TRUE, FALSE, NA)

# namísto TRUE a FALSE lze zkráceně psát je T a F

# logické vektory vznikají např. porovnáváním pomocí znamének rovnosti, ostré a neostré nerovnosti atp.
# zde se ptáme na rovnost, kterou splňuje jen druhý prvek vektoru 'vek'
# poslední prvek je neznámý (Not Available, NA), a tak nelze rozhodnout, pročež výsledkem je opět NA
vek == FALSE

# vygenerujme aritmětickou posloupnost celých čísel od 1 do 10 s diferencí 1
vek2 <- 1:10

# je nějaký prvek vektoru roven 5?
vek2 == 5

# které prvky vektoru jsou větší než 5?
vek2 > 5

# a které menší než 5?
vek2 < 5

# zkusme neostrou nerovnost, kde se za znaky 'větší' nebo 'menší' píše ještě rovnítko
vek2 >= 5

vek2 <= 5

# vykřičník je negace a lze jej psát před rovnítko
# (před znaky 'větší' nebo 'menší' ne)
vek2 != 5


# Význam funkce near() ----------------------------------------------------

# připravme kopii vektoru 'vek2' do vektoru 'vek3'
vek3 <- vek2

# nahraďme pomocí hranatých závorek ve vektoru 'vek3' celé číslo 5 reálným číslem 5.1
vek3[5] <- 5.1

# vidíme, že i styl tisku do konzole se změnil
vek3

# protože pracujeme na počítači, který má určitou přesnost, měli bychom se vyhnout dotazům na rovnost u čísel s desetinným rozvojem
# namísto toho bychom správněji měli aplikovat funkci near()
?near

# funkce near() může být trochu neintuitivní, protože v ní nepoužíváme znaky pro rovnost
# ale jinak vrací vektor s pravdami a nepravdami jako výsledek porovnání všech prvků původního vektoru
near(vek3, 5.1)

# lze používat i zápis s pipem
vek3 |> 
  near(5.1)


# Logické vektory a chybějící hodnoty -------------------------------------

# nahraďme některý prvek vektoru 'vek3' hodnotou NA (tj. Not Available, missing value)
vek3[10] <- NA

# raději ještě prohlédněme, co máme nyní
vek3

# na chybějící hodnoty (NA) se ptáme funkcí is.na()
is.na(vek3)

# funkce is.na() pochází z ranku funkcí, jejichž název začíná na 'is.'
# sem patří další funkce vracející logickou hodnotu, jako je is.numeric()
is.numeric(vek3)

# nebo is.character()
is.character(vek3)

is.character(c("kocka", "pes"))

# a dále třeba is.logical()
?is.logical

# nebo is.factor()
?is.factor


# Booleovská logika -------------------------------------------------------

# jak praví kniha R for Data Science (R4DS) v kap. 12, R rozeznává tyto hlavní booleovské operátory:
# & znamená 'a'
# | znamená 'nebo'
# xor znamená 'nebo' (bez průniku)
# jinak se dá kombinovat s operátorem !, což je negace

# tyto operátory spojují více dotazů a vracejí opět logické hodnoty

# ukažme nějaké kombinace
!(near(vek3, 5.1) | is.na(vek3))

near(vek3, 5.1) & is.na(vek3)

# tímto se dostáváme k významu operátoru %in%
vek2 == 5 | vek2 == 6 | vek2 == 7

# prvků, na které se ptáme, sice ještě není tolik, ale ve větším množství už to strácí efektivitu
# takže pak raději volíme operátor %in%, kde za něj vkládáme nějaký vektor hodnot
vek2 %in% c(5, 6, 7)

# porovnávat se dá i vložením funkce
# takto by mělo jít o 50 % případů (záleží ale na lichosti nebo sudosti počtu prvků)
vek2 > median(vek2)


# Další operace s logickými vektory ---------------------------------------

# na logické vektory lze aplikovat funkci sum()
# ta v takovém případě vrací počet pravd
# funguje to právě proto, že pravdu (TRUE) můžeme uvažovat jako celé číslo 1 a nepravdu (FALSE) jako celé číslo 0
sum(vek2 > median(vek2))

# takto se dostaneme k počtu chybějících hodnot ve vektoru
sum(is.na(vek3))

# suma samozřejmě funguje i pro více hodnot NA
vek3[1] <- NA

is.na(vek3) |> 
  sum()

# dokažme, že TRUE lze uvažovat jako jedničku
as.numeric(vek2 > median(vek2))

# jiná konverze logického vektoru může ústit např. v toto
as.character(vek2 > median(vek2))

# pro konverze mezi jednotlivými typy se používají funkce, jejichž název začíná na 'as.'


# Další případ hovořící pro funkci near() ---------------------------------

# vytvořme čtvercovou matici
mat <- matrix(1:9,
              ncol = 3)

# determinanty původní a transponované matice by se měly rovnat
# ale když použijeme operátor ==, není vrácena pravda
det(mat) == det(t(mat))

# když ale použijeme funkci near(), pravda již vrácena je
near(det(mat), det(t(mat)))

# je to kůli přesnosti, se kterou počítač pracuje; porovnejte
det(mat)

det(t(mat)) # je to ale velmi blízko nule


# Funkce which(), any() a all() -------------------------------------------

# which() vrací číselné pořadí pro prvky vektoru, kde je nalezena pravda
which(is.na(vek3))

# funkcí any() se ptáme, zda existuje aspoň jedna hodnota splňující podmínku
is.na(vek3) |> any()

# funkcí all(), se ptáme, zda je podmínka splněna pro všechny prvky vektoru
is.na(vek3) |> all()

# když zopakujeme funkcí rep() chybějící hodnotu třeba stokrát a všechny hodnoty vektoru jsou tedy chybějící, funkce all() vrátí pravdu
rep(NA, 100) |> is.na() |> all()


# Funkce mean() jako pomůcka vracející proporci chybějících hodnot --------

# kromě funkce sum() můžeme na logický vektor aplikovat funkci mean()
# takto např. dostaneme podíl chybějících hodnot na celkovém počtu prvků vektoru v procentech
vek3 |> is.na() |> mean() * 100


# Funkce if_else() a case_when() ------------------------------------------

# tidyverse obsahuje funkci if_else() s podtržítkem
# jde o vektorizovanou funkci
# také jde o obdobu funkce KDYŽ známe z českého Excelu
# takto si můžeme nastavit nové hodnoty vektoru podle podmínky
trees <- 
  trees |> 
  mutate(volume2 = if_else(Volume > 15, NA, Volume))

trees

# vidíme, že funkce if_else se v tidyverse dobře hodí do funkce mutate()

# if_else() má také zobecněnou podobu case_when()
?case_when


# Logické vektory v akci ve funkci filter() -------------------------------

# vyberme jen řádky tabulky trees, kde sloupec volume2 obsahuje chybějící hodnoty
trees |> 
  filter(is.na(volume2))

# zkombinujme uvnitř funkce filter() nějaké podmínky
trees |> 
  filter(is.na(volume2) & Height < 80)

# namísto & lze ve funkci filter() psát pouhou čárku
trees |> 
  filter(is.na(volume2), Height < 80)

# u podmínky 'nebo' se již musíme držet operátoru |
trees |> 
  filter(is.na(volume2) | Height < 80)


# Funkce slice() také limituje řádky --------------------------------------

# jenom ale funguje s pořadím řádků namísto s logickými vektory
trees |> 
  slice(c(1, 30, 31))


# Logické vektory v pomocníku where() -------------------------------------

# pomocná funkce where() také akceptuje logické odpovědi a patří mezi tzv. tidy selektory

# přidejme do naší tabulky trees např. celočíselný vektor s pořadím řádků
trees <- 
  trees |> 
  mutate(poradi = row_number())

# nyní ve fuknci select() omezující sloupce aplikujme where s podmínkou is.integer()
# vyberou se tak jen sloupce, kde typ je 'integer'
trees |> 
  select(where(is.integer)) # pozor! zde nepíšeme závorky za is.integr()

# zopakujme tuto myšlenku výberu sloupců ještě pro jiný typ
trees <- 
  trees |> 
  mutate(logika = rep(TRUE, nrow(trees)))

trees

# resp. nějakou kombinaci typů sloupců
trees |> 
  select(where(is.logical) | where(is.integer))


# Funkce if_any() a if_all() coby pomocníci funkce filter() ---------------

# funkce if_any() a if_all() fungují ve funkci filter() podobně jako across() ve funkci mutate()
# jejich význam tedy tkví v tom, že hledají podmínku napříč více vybranými sloupci
trees |> 
  filter(if_any(everything(), is.na)) # u aplikované funkce, jako je zde is.na() zde opět nepíšeme závorky!

# zkusme pro jiný výběr sloupců
trees |> 
  filter(if_any(c(volume2, logika), is.na))

# funkce if_all() hledá řádky, kde je podmínka splněna ve všech vybraných sloupcích
