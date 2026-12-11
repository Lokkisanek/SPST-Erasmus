#import "template.typ": thesis

#show: body => thesis(
  name: "Webová aplikace pro správu výběrového řízení Erasmus+",
  major: "Informační technologie",
  class: "ITB4",
  year: 2026,
  author: "Matyáš Odehnal",
  abstract-cs: [
    Doplň český abstrakt.
  ],
  abstract-en: [
    Replace this with the English abstract.
  ],
  keywords-cs: [
    Webová aplikace, webový správce, Laravel, Erasmus+
  ],
  keywords-en: [
    Web application, web administrator, Laravel, Erasmus+
  ],
  acknowledgements: [
    Děkuji Ing. Ondřeji Stejskalovi za cenné připomínky a rady, které mi poskytl při vypracování maturitní práce.
  ],
  assignment: [
    Zadání maturitní práce je přílohou této práce.
  ],
  declaration: [
    Prohlašuji, že jsem tuto práci vypracoval samostatně a uvedl v ní všechny prameny, literaturu a ostatní zdroje, které jsem použil.
  ],
  date: "TODO",
  dictionary: (
    (
      key: "erasmus",
      short: "Erasmus+",
      long: "program Evropské unie pro vzdělávání, odbornou přípravu, mládež a sport",
    ),
  ),
  body: body,
)

= Úvod
Program Erasmus+ umožňuje žákům Střední průmyslové školy Třebíč (SPŠT)
absolvovat krátkodobé i dlouhodobé zahraniční stáže. Výběr účastníků se řídí
oficiálními kritérii školy (prospěch, doporučení třídního učitele, životopis a motivační
dopis v angličtině, jazykový test, termíny odevzdání). Dnes tento proces probíhá
převážně mimo jednotný systém: zájemce se hlásí u třídních učitelů, dokumenty se
posílají e-mailem, test se píše v prostředí Moodle a pořadí se sestavuje ručně. Takový
postup je náchylný k chybám v termínech, nepřehledný pro žáky i koordinátora
a obtížně auditovatelný z hlediska ochrany osobních údajů.

Cílem této maturitní práce je navrhnout a implementovat část webové aplikace, která
výběrové řízení a související komunikaci sjednotí. Aplikace je rozdělena na veřejnou
a interní (administrativní a školní) část. Veřejná část má informovat o programu,
aktuální nabídce stáží, kritériích výběru, kontaktech a později i o prezentacích
z uskutečněných výjezdů. Školní část má žákům umožnit registraci a přihlášení
výhradně pod školní e-mailovou doménou (`@`spst.eu, `@`spst.cz), podání přihlášky
na vypsanou mobilitu, sledování stavu a nahrání požadovaných dokumentů. Třídní
učitel vyplňuje doporučení a prospěch, koordinátor vypisuje termíny a destinace
a spravuje přihlášky. Součástí zadání je také e-mailový modul, hlídání termínů,
responzivní uživatelské rozhraní a odolnost vůči základním kybernetickým hrozbám.


Práce je řešena jako vícevrstvá webová aplikace. Na straně serveru je použit jazyk
PHP a framework Laravel, data jsou uložena v relační databázi MySQL a struktura
schématu je spravována migracemi. Uživatelské rozhraní tvoří šablony Blade,
kaskádové styly a JavaScript. Verzování probíhá v systému Git a na platformě GitHub.
Návrh předcházela analýza požadavků: diagram případů užití, mapa webu, cyklus
výběrového řízení a návrh entit (žák, učitel, třída, mobilita, přihláška a navazující
dokumenty).

#pagebreak()

Teoretická část práce vymezuje použité pojmy a zdůvodňuje zvolené technologie.
Zabývá se architekturou MVC, principy relační databáze a referenční integrity,
autentizací a autorizací podle rolí, zásadami ochrany osobních údajů ve školním
prostředí a základy bezpečného zpracování formulářových vstupů. Praktická část
popisuje implementaci: datový model, přihlašování, podání přihlášky, administraci
a napojení veřejného obsahu na databázi.

#pagebreak()

= 1	Teoretická část
V teoretické části se soustředím na pojmy a technologie, na kterých je aplikace pro správu stáží Erasmus+ na SPŠT postavena. Zabývám se architekturou webové aplikace, relační databází, autentizací a autorizací uživatelů, ochranou osobních údajů a použitými vývojovými nástroji. Cílem kapitoly je zdůvodnit volbu řešení ještě před popisem konkrétní implementace v praktické části. 

== 1.1 Použité technologie
Podkapitola popisuje prostředky, kterými se tvoří obsah stránek, jejich vzhled, serverová logika a ukládání dat. Základ aplikace tvoří jazyky HTML, CSS, JavaScript a PHP. Protože jde o systém s přihlášením a více rolemi, je PHP rozšířeno o framework Laravel a pro ukládání dat je využita relační databáze MySQL.

=== 1.1.1 HTML
HTML (HyperText Markup Language) je značkovací jazyk, který popisuje obsah
webové stránky. Pomocí značek se vyznačují nadpisy, odstavce, odkazy, obrázky
a formuláře. Prohlížeč podle nich sestaví stránku, kterou uživatel vidí. Avšak samotné
HTML neurčuje barvy, formát ani tomu podobné formátování stránky. K tomu slouží
CSS. @html-prirucka

Každý dokument má pevné části. Deklarace `<!DOCTYPE html>` prohlížeči říká, že jde
o HTML. Značka `<html>` obaluje celý dokument. V části `<head>` jsou údaje, které se
nevykreslují přímo do plochy stránky, například znaková sada a titulek v záložce.
V části `<body>` je viditelný obsah. @html-prirucka2

#figure(
  image("assets/html.png"),
  caption: "Struktura HTML dokumentu, vlastní zpracování",
)



Dnes se používá verze HTML5. Přidává sémantické značky, které pojmenovávají část
stránky podle jejího účelu. `<header>` je záhlaví, `<nav>` je menu, `<main>` je hlavní obsah stránky a `<footer>` je patička stránky. @html-prirucka2

Pro média slouží `<audio>` a `<video>`, takže zvuk a video jdou vložit bez doplňků do
prohlížeče. Formuláře mají nové typy rolí, například e-mail, datum nebo číslo, a umí
označit povinou položku. @html-audio-video

=== 1.1.2 CSS
CSS (Cascading Style Sheets) je jazyk, který určuje vzhled webové stránky. Popisuje barvy, písmo, velikosti, mezery a rozmístění prvků. Prohlížeč podle těchto pravidel naformátuje obsah, který je vyznačený v HTML. Samotné CSS obsah stránky nevytváří. Spolupracuje se značkami HTML a říká, jak se mají zobrazit. @CSS-prirucka
#pagebreak()
Pravidlo se skládá ze selektoru, vlastnosti a hodnoty. Selektor vybere prvek, například
nadpis nebo odstavec. Vlastnost určí, co se mění, a hodnota určí, jak. Zápis~h1~{~color:~navy;~}

#figure(
  image("assets/css.png"),
  caption: "Struktura CSS souboru, vlastní zpracování", //zeptat se jestk muze stranka zacinat obrazkem. 
)

tedy obarví nadpis první úrovně. Styly lze zapsat přímo ke značce, do části `<head>`, nebo do samostatného souboru s příponou .css. Oddělený soubor se na stránku napojí značkou `<link>` a stejný vzhled pak mohou sdílet všechny stránky webu. @CSS-prirucka2


#figure(
  image("assets/css-napojeni.png"),
  caption: "Napojení CSS na HTML, vlastní zpracování",
)
#pagebreak()
Dnes se používá CSS3. Přidává nástroje pro rozložení stránky. Flexbox řadí prvky do řádku nebo sloupce a přizpůsobuje mezery mezi nimi. Grid skládá stránku do mřížky sloupců a řádků. @CSS-prirucka3 Media queries mění vzhled podle šířky okna, takže stejná stránka funguje na monitoru i na telefonu. @CSS-prirucka4

=== 1.1.3 JavaScript
JavaScript je programovací jazyk, který webové stránce přidává chování. Reaguje na akce uživatele, kontroluje údaje ve formuláři a mění část stránky bez jejího nového načtení. Program se spouští v prohlížeči. @JS-prirucka

#figure(
  image("assets/javascript.png"),
  caption: "Ukázka JavaScriptu vypsání hello world, vlastní zpracování",
)

Soubor má příponu `.js`. Do stránky se vkládá značkou `<script>`. Značka patří na konec části `<body>`, aby prohlížeč nejdřív sestavil HTML a skript už měl prvky, se kterými pracuje. Stejný soubor lze připojit k více stránkám. @JS-prirucka2

#figure(
  image("assets/napojeni-js.png"),
  caption: "Napojení JavaScriptu na HTML, vlastní zpracování",
)


=== 1.1.4 PHP
PHP (PHP: Hypertext Preprocessor) je programovací jazyk, který běží na serveru. Prohlížeč pošle požadavek, server skript spustí a zpět odešle hotové HTML. JavaScript pracuje až v prohlížeči. PHP stránku připraví dřív, než k uživateli dorazí, a proto může pracovat s přihlášením, formulářem a databází. @PHP-prirucka //netusim kdo je autor

Soubor má příponu `.php`. Kód se píše mezi značky `<?php` a `?>`. Proměnná začíná znakem `$`. Příkaz `echo` vypíše text, který se stane součástí stránky. 

#figure(
  image("assets/php-ukazka2.png"),
  caption: "Ukázka PHP kódu, vlastní zpracování",
)

Část stránky, která se opakuje, lze uložit do samostatného souboru. Příkaz `include` ho vloží na zvolené místo. Úprava v tomto souboru se pak projeví na každé stránce, která ho používá. @PHP-prirucka2

#figure(
  image("assets/include.png"),
  caption: "Vložení společného souboru, vlastní zpracování",
)

=== 1.1.5 Laravel
Laravel je framework nad PHP. Dodává projektu pevné rozdělení a hotová řešení pro adresy, šablony a práci s databází. Aplikace se skládá z modelu, šablony a controlleru. Model pracuje s uloženými údaji, šablona popisuje stránku a controller přijme požadavek a vybere, co se zobrazí. @Laravel-prirucka

#figure(
  image("assets/laravel-routa.png"),
  caption: "Routa přihlášky v Laravelu, vlastní zpracování",
)


Adresa stránky se zapíše jako routa. Ta určí, který kód požadavek vyřídí. Otevření adresy `/prihlaska` Laravel předá controlleru a ten vrátí příslušnou stránku.


=== 1.1.6 Blade

Blade je šablonovací systém Laravelu. Soubor má příponu `.blade.php`. V šabloně zůstává HTML a do něj se vkládají příkazy, které server zpracuje dřív, než stránku odešle prohlížeči. Výsledek je obyčejné HTML. @Laravel-blade

Hodnotu proměnné vypíše zápis `{{ $nadpis }}`. Laravel text před výpisem upraví tak, aby se ve stránce nezobrazil jako spustitelný kód. Šablona tedy popisuje vzhled stránky a controller jí předá konkrétní údaje. @Laravel-blade

#figure(
  image("assets/blade-vypis.png"),
  caption: "Výpis hodnoty v šabloně Blade, vlastní zpracování",
)

Opakované části řídí direktivy. `@if` vybere větev podle podmínky. `@foreach` projde seznam a pro každou položku vypíše blok HTML. Společné záhlaví a patičku drží layout; stránka do něj vloží jen svůj obsah. @Laravel-blade


#figure(
  image("assets/blade-foreach.png"),
  caption: "Cyklus v šabloně Blade, vlastní zpracování",
)

=== 1.1.7 MySQL

== 1.2 Architektura webové aplikace

=== 1.2.1 Vícevrstvá architektura
=== 1.2.2 MVC
== 1.3 Relační databáze
=== 1.3.1 Principy relační databáze
=== 1.3.2 Entity a vztahy
=== 1.3.3 Referenční integrita
=== 1.3.4 Migrace
== 1.4 Autentizace a autorizace
=== 1.4.1 Přihlášení / registrace
=== 1.4.2 Role a oprávnění
=== 1.4.3 Omezení přístupu  podle role
== 1.5 Ochrana osobních údajů
=== 1.5.1 GDPR ve školním prostředí
=== 1.5.2 Práce se školními e-maily a dokumenty
== 1.6 Bezpečnost webové aplikace
=== 1.6.1 Bezpečné zpracování formulářů
=== 1.6.2 Základní hrozby 
=== 1.6.3 Ochrana proti nim
== 1.7 Vývojové nástroje
=== 1.7.1 Git
=== 1.7.2 GitHub
=== 1.7.3 Typst
=== 1.7.4 Figma
=== 1.7.5 Carbon
=== 1.7.6 Visual studio Code
=== 1.7.7 Draw.io
=== 1.7.8 Trello
