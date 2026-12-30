# Pokyny pro Claude

## Sestavení pro vlastníka vždy obsahuje všechny ROM a potřebné image disků

- Každý image sestavený pro vlastníka projektu musí fungovat hned po zapsání na disk: obsahuje
  **všechny ROM** a **všechny potřebné systémové disky a image CD** pro emulátory daného profilu.
  Nepředávej image s postupem „ROM si nakopírujte sám“, když je soubor k dispozici.
- Soubory patří do `media/<profil>/` (název profilu jako v `scripts/br.sh`, např. `media/mac-sun/`).
  Obsah se v image stane adresářem `/data`, proto použij stejné uspořádání jako na datovém oddílu
  (`mac/basilisk2/ROM`, `sparc/<název>/...`). Viz `external/board/retro86/post-image.sh`.
- Profil s `media/` potřebuje v defconfigu `BR2_PACKAGE_E2FSPROGS_RESIZE2FS=y` a
  `BR2_PACKAGE_HOST_E2FSPROGS=y`.
- Zdroj ROM a disků: `D:\Emulators\`. Odtud jen kopíruj, originály nikdy nepřesouvej ani neměň.
- `mac-sun`: Mini vMac = System 7.5.5 + 7.0.1; Basilisk II = ROM z Quadry 605 + disk 500 MB vytvořený
  z disku pro Mini vMac (bez panelu „General Controls“ a „Backdrop“, které ho na Quadře zastaví);
  SheepShaver = nainstalovaný Mac OS 9.0.4; Sun = Solaris 2.6, SunOS 4.1.4 (`D:\Emulators\Sun\`), NetBSD.
- Když něco chybí, řekni přesně který soubor a před stažením se zeptej.
- Sada ROM pro 86Box už je součástí profilu `full` (`external/package/86box-roms`).

## Nikdy je nezveřejňuj

- ROM, systémové disky a image, které je obsahují, chrání autorské právo a jsou jen pro vlastní
  potřebu vlastníka. `media/`, `images/` a `*.rom` jsou v `.gitignore`: nikdy je necommituj, neposílej
  na server ani nepřikládej k vydání. Repozitář má vzdálenou kopii na GitHubu.
- Sestavení bez `media/<profil>/` dá image bez nich; to je varianta pro ostatní.

## Jazyk

- Uživateli odpovídej česky.
- **Česky** (s diakritikou, UTF-8): komentáře, dokumentace a zprávy commitů. Platí jen pro vlastní
  soubory projektu.
- **Převzaté soubory se nepřekládají.** Patří k nim i patche cizích programů (`*.patch`) včetně
  hlaviček a komentářů v nich: ty zůstávají anglicky.
- **Anglicky** je samotný kód: názvy proměnných, funkcí a souborů, texty vypisované na obrazovku, menu,
  chybové hlášky a nápovědy v `Config.in`. Texty na konzoli jen v ASCII, její font nemá diakritiku.

## Složky

- V `D:\Sources\CPP\86box` (větev `main`) a v jejích worktree `D:\Sources\CPP\86box-*` (např.
  `86box-core2`, větev `core2`) pracuj bez ptaní. `D:\Emulators\` je jen pro čtení. Na jakoukoli jinou
  složku se zeptej.
- Dočasné výstupy (dumpy, snímky obrazovky, rozbalené archivy) patří do scratchpadu, ne do kořene
  projektu.
- Ve Windows používej přednostně PowerShell. Skripty v image jsou POSIX sh (BusyBox).

## Dokumenty podle projektů

- Projekt = emulátor nebo jiná ucelená část. Dokumenty mají v názvu jeho jméno malými písmeny a jsou
  v kořeni repozitáře: `README_<projekt>.md`, `TODO_<projekt>.md`, `TESTS_<projekt>.md`, např.
  `TODO_hatari.md`, `TESTS_hatari.md`. Stejně se pojmenují i další takové dokumenty.
- Společné věci (start systému, síť, launcher, grafika, sestavení image) mají jméno `retro86`:
  `TODO_retro86.md`, `TESTS_retro86.md`.
- `README.md` zůstává společným úvodem a rozcestníkem. Soubory `TODO.md` a `TESTS.md` bez jména
  projektu nevytvářej.

## TODO_<projekt>.md

- Zapisuj všechno nedodělané, nevyzkoušené, rozbité a navržené, s datem, aby na to mohla navázat jiná
  session. Oddíly: Nové funkce, Chyby, Doporučení, Optimalizace.
- Hotovou položku odtud odstraň a do `TESTS_<projekt>.md` zapiš, jak se ověřila.

## Testy

- Image zkoušej v QEMU uvnitř Dockeru, bez okna. Než ve Windows spustíš cokoli, co otevře okno, zeptej
  se.
- Řekni, co se zkoušelo v QEMU a co na skutečném stroji. Chyby skutečné grafiky, zvuku a rychlost QEMU
  neukáže.
- Zeptej se, než zapíšeš disk, restartuješ stroj nebo na něm vyměníš systém. V `/data` na strojích jsou
  soubory uživatele.
- Každý skript nebo nástroj, podle jehož výsledku se o něčem rozhodlo, ulož do `tests/<projekt>/`, ne
  jen do scratchpadu, a popiš ho v `TESTS_<projekt>.md`: datum, účel, jak se spouští, výsledek (OK,
  CHYBA, ČÁSTEČNĚ, ZASTARALÉ), kde běžel (QEMU nebo který stroj) a zda ho po změnách opakovat.
- Před psaním nového testu se podívej do `TESTS_<projekt>.md`, jestli už podobný není. Po změně zopakuj
  testy, kterých se týká.

## Více sessions najednou

- Před začátkem práce spusť `git status`. Necommitnuté změny, které nejsou tvoje, patří jiné session:
  necommituj je, nevracej ani nepřeformátovávej. Když jsou v části, kterou potřebuješ změnit, zastav
  se a zeptej se.
- Soubory, které mění skoro každá session: `README.md`, `CLAUDE.md`, `TODO_retro86.md`,
  `TESTS_retro86.md`, `scripts/br.sh`, `build.ps1`, `external/Config.in` a v `external/board/retro86/`:
  `retro.conf`, `linux.fragment`, `post-build.sh`, `post-image.sh`, `rootfs-overlay/`. Nejdřív se
  podívej na `git diff` souboru, přidej nebo změň jen své řádky a hned je samostatně commitni (bez
  ptaní).
- `external/board/retro86/` sdílejí všechny profily: při změně v něm mysli na všechny.
- Jeden profil smí najednou sestavovat jen jedna session (společný výstupní adresář ve volume
  `retro86-work`). Kontejneru dej jedinečný název a cizí kontejnery, image ani volume nikdy
  nezastavuj a nemaž.

## Commity

- Větší hotový celek (nový emulátor, nová funkce, refaktoring) commitni bez ptaní, jakmile jde sestavit
  a projde testy. Na ostatní malé změny se před commitem zeptej.
- Soubory přidávej jednotlivě, nikdy `git add -A`. Bez vyzvání nic neposílej na GitHub.
- Repozitář je veřejný: žádné IP adresy, hesla, klíče ani fotky strojů uživatele.

## Stažené soubory

- Stažené ROM, image disků, dokumentaci a archivy zdrojových kódů ukládej do `archive/<projekt>/`
  v podsložkách `roms/`, `disks/`, `doc/`, `src/`. Co si stahuje sám Buildroot, zůstává v jeho cache.
- `archive/` není v gitu. Do každé složky napiš `README.md` s URL, velikostí, SHA-256 a datem každého
  souboru, aby šel stáhnout znovu a ověřit.

## Přístup k práci

- Řekni své předpoklady. Když má zadání víc výkladů nebo je něco nejasné, zeptej se a nevybírej potichu.
  Když existuje jednodušší cesta, řekni to.
- Piš jen tolik kódu, kolik problém potřebuje: žádné funkce, volby ani abstrakce navíc.
- Měň jen to, co zadání vyžaduje. Okolní kód nevylepšuj ani nepřeformátovávej, drž se jeho stylu
  a nesouvisející mrtvý kód zmiň místo mazání. Ukliď po své vlastní změně.
- Nejdřív si stanov ověřitelný cíl (u chyby: zopakovat ji) a pracuj, dokud není splněný.
