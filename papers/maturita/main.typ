#import "spse.typ": spse-doc, empty-par, table-width, cell-pad

#show: spse-doc.with(
  title: [NÁVRH A REALIZACE OSOBNÍ TECHNOLOGICKÉ INFRASTRUKTURY],
  kind: [MATURITNÍ PRÁCE – HARDWARE A POČÍTAČOVÉ SÍTĚ],
  date: [březen 2027],
  author: [Ondřej Kučera, 4.D],
  city: [Pardubicích],

  abstract-cs:
  [Práce byla vytvořena s cílem prokázat, že lze na vlastním či propůjčeném hardwaru sestavit moderní osobní řešení softwarových služeb, kterým mohou být v mnohých aspektech plně nahrazeny komerční cloudové služby. Komerčním řešením však nikterak není zabráněno využívat stejných principů. Klíčovým bodem bylo vytvoření silné bezpečnostní vrstvy mezi jednotlivými zařízeními, uživateli a konkrétními službami. Řešení je navrženo jako plně modulární a po zničení hardwaru může být obnoveno do původního stavu. V práci jsou podrobně popsány koncepty využité při realizaci a je předložen návod pro tvorbu obdobného řešení.],

  keywords-cs:
  [automatizace, infrastruktura, linux, mesh síť, monitoring, NixOS, server, ssh, síťové připojení, virtualizace, vzdálená plocha, vzdálený přístup, zálohování dat],

  abstract-en:
  [The thesis was created to demonstrate that a modern personal solution for software services can be built on one's own or borrowed hardware, by which commercial cloud services can be fully replaced in many aspects. Commercial solutions are, however, in no way prevented from using the same principles. The key element was the creation of a strong security layer between individual devices, users and specific services. The solution is designed to be fully modular and can be restored to its original state after the hardware is destroyed. The concepts used in the implementation are described in detail, and a guide for building a similar solution is provided.],

  keywords-en:
  [automation, data backup, infrastructure, linux, mesh network, monitoring, network connection, NixOS, remote access, remote desktop, server, ssh, virtualization]
)

#heading(numbering: none)[Úvod]

Infrastrukturou se rozumí soubor více než jednoho zařízení, která společně tvoří funkční celek.

V současné době je zcela běžné, že uživatel vlastní více než jedno elektronické zařízení zároveň. Z pohledu konzumenta takových prostředků, jakými mohou být mobilní telefon, nositelná elektronika a laptop, je běžnou praxí tendence přetrvávat u jednoho poskytovatele služeb či hardwaru, a to i po mnoho let či desetiletí. Pro uživatele je to nejsnazší cesta. Kompletní řešení nabízené technologickými firmami šetří uživatelův čas. Pro něj tak nevzniká povinnost učit se hlubší koncepty počítačových sítí, kybernetické bezpečnosti ani programovacích jazyků a porozumět jim. Pro firmy se jednotné nabízené řešení stává dobře marketingově propagovatelným (viz Apple Inc.). Za dobu prosazování konceptu centralizace si uživatelé od velkých korporací vybudovali očekávání luxusu v této kategorii. Uživatel se tak stává závislý na dodavateli služeb. Tento způsob čerpání výhod však má i svá úskalí.

Uzavřením do jednoho ekosystému se uživatel vystavuje nebezpečí nekontrolovaného nárůstu výdajů. Společnosti využívají centralizace k vytv4oření psychické iluze a emocionální vazby k produktu či ekosystému. V praxi se tak lze často setkat s tolerancí uživatele k nadsazeným cenám poskytovaných služeb a fenoménu „Nebudeš nic vlastnit. A budeš šťastný.“, tedy předpovědi Světového ekonomického fóra z roku 2016 @wef2016, jejíž důsledky pro vlastnictví kriticky rozebírají Stewart, Charles a Page @stewart2023. Rozpor mezi skutečným vlastnictvím a pouhým přístupem ke službě je přitom měřitelný. V reprezentativním experimentu s 1~299 účastníky se více než 83~% z nich po kliknutí na tlačítko „Buy Now“ považovalo za vlastníky zakoupeného digitálního obsahu, přestože jim licenční podmínky přiznávaly pouze omezené právo jej užívat @perzanowski2017.

Do jisté míry je zmíněným fenoménem zasažen každý uživatel. V západní společnosti lze za poslední dekádu pozorovat normalizaci trendu primárně u mladé generace, což si lze vysvětlit tím, že mladí lidé nemají možnost vlastnictví prožít. To je primárním důvodem, proč se tato práce zaobírá hlubšími koncepty self-hosted služeb, decentralizací a technologické nezávislosti.

V komerční sféře softwarových firem je obdobný přístup běžnou praxí.
Firmy shledávají provoz vlastních služeb nejen finančně výhodnějším @wang2021, ale i bezpečnějším a efektivnějším. V praxi k tomu využívají vlastní hardware, síťovou infrastrukturu a software. Firmám tento způsob nabízí absolutní kontrolu nad jejich fungováním. Takový přístup je však pro běžného uživatele příliš složitý a nákladný.

Cílem této práce je nabídnout uživateli možnost sestavit si vlastní infrastrukturu, která bude plně funkční a bezpečná, a to i na základě vlastního hardwaru. Práce je shrnutím autorovy cesty s deklarativními systémy včetně blíže rozvedených rozhodnutí, vyvstalých úskalí a klíčových výhod. Blíže je popsán návrh, realizace a testování.

= Analýza

Výběr technologie pro tvorbu infrastruktury se stává již zprvu nejklíčovějším rozhodnutím, protože další postup navazuje. Ačkoliv se rozdíly v technologiích nemusejí zdát velké, chyba při výběru může vést ke zdlouhavému procesu migrace dat a služeb na jiný substrát (rozumí se platformu) @oparamartins2016. Vyvarování se migraci vhodným výběrem je v praxi preferováno, protože se tím šetří náklady, ale ne úplně běžné. Technologie se ve svých vlasnostech překrývají. Architekt tak musí pochopit kladené požadavky a nároky na infrastrukturu, zpracovat je, predikovat budoucí vývoj, a občasně i tvořit kompromisy. 

Řešení je mnoho. Problém přetrvává od vzniku internetu a nepolevuje, naopak se škáluje, a to jak horizontálně (výpočetní výkon v datacentrech pokrývá větší geografickou plochu, větší počet datacenter), tak i vertikálně (jednotlivé uzly jsou výkonnější, mají rychlejší paměť i propojení) @michael2007. Přenosy dat tak mnohdy dosahují až TB/s, viz ultrazvukový skener Midjourney Medical @midjourney2026, nebo současná AI datacentra @vahdat2025 s akcelerátory TPU @jouppi2017 či NPU @liao2021. Software se musí nárokům přizpůsobit. Může se zdát, že problém je řešitelný pouze na straně síťového připojení, kde jsou kladeny extrémní nároky na přenosová média (optické kabely, metalické spoje, on-die čipové spoje#footnote[On-die spoje tvoří propojení mezi klíčovými komponenty přímo v čipu pro extrémně velký objem přenesených dat ve vyšších řádech stovek GB/s.]) @poutievski2022. Pokud se však opomene software, vyvstane problém škálovatelnosti mnohem obtížněji řešitelný.

Vytvoření systému, který by se dokázal dle potřeby a vytíženosti adaptovat @verma2015 a zároveň by byl plně deterministický @dolstra2010, je těžkým inženýrským problémem, jehož existenci potvrzuje mnoho lepších i horších odpovědí.

== Operační systémy

=== Linux Kernel

Operační systém (OS) tvoří vrstvu mezi hardwarem a aplikacemi. Úkolem OS je zajistit, aby aplikace mohly sdílet procesor (CPU), operační paměť (RAM), disk i síťové rozhraní, aniž by o sobě musely nutně vzájemně vědět. Základem systémů, kterými se tato práce zabývá, je jádro Linux (kernel). @kernelreadme.

Linux je dominantem především na serverech. Podle průzkumu běží na Linuxu 63,7~% webových stránek, u nichž je OS serveru znám @w3techslinux, a v žebříčku 500 nejvýkonnějších superpočítačů světa jej využívají všechny @top500os. Na stolních počítačích je trend opačný, Linuxu připadá jen asi 2~% provozu @statcounteros. Kernel však používá i Android @androidkernel, který je s podílem 44,6~% nejrozšířenějším operačním systémem na světě @statcounteros.

=== Distribuce OS

Samotný kernel však k provozu nestačí. Obsluhuje hardware a spouští procesy. O tom, jaké programy jsou nainstalovány, jejich konkrétní verze a jak jsou nastaveny, ale nerozhoduje. To je úkolem distribuce#footnote[Celek složený z jádra, základních nástrojů, správce balíčků a výchozí konfigurace.], jakou je například Ubuntu, nebo Fedora. Ty na kernelu staví. Rozdíly nevznikají v kernelu samotném, ale ve způsobu, jakým distribuce spravuje vše, co nad ním běží.

Nejrozšířenější je imperativní#footnote[Sekvence příkazů $p_1, ..., p_n$ aplikovaná na aktuální stav: $S_n = p_n (... p_2 (p_1 (S_0)))$. Výsledek závisí na výchozim stavu $S_0$ a na pořadí příkazů.] způsob správy distribuce. Pro demonstrační účely lze využít OS Ubuntu na nejž se aplikace a jiný software instalují a aktualizují s pomocí nástroje APT. @ubuntuapt. Každý příkaz mění soubory v systému za běhu na místě. Obdobné použití aplikuje i OS Windows: instalátory aplikací, systémové aktualizace i změny nastavení se postupně vrší. Výsledný stav počítače tak není nikde centralizovaně popsán. Je dán pouze výchozí instalací a celou historií změn, kterou uživatel v průběhu užívání uskutečnil.

=== Drift konfigurace

Problém vyvstane ve chvíli, kdy je strojů více než jeden. Dva počítače nainstalované ze stejného média se po několika měsících běžného používání téměř jistě liší, protože každý prošel jinou posloupností aktualizací, instalací a oprav. Tento jev se označuje jako drift konfigurace (z angl. _configuration drift_). Důsledkem je, že nikdo nedokáže s jistotou říct, co přesně na daném stroji je a hlavně, proč.

S tím souvisí i obnova. Pokud aktualizace neproběhne, jak se předpokládalo, imperativní systém obvykle nenabízí jednoduchou cestu zpět. Předchozí verze souborů byly přepsány. Windows tento problém částečně řeší funkcí Obnovení systému, která pracuje s body obnovy#footnote[(z angl. _snapshot_), Snímky konfigurace a nastavení systému v určitém okamžiku @windowsrestore].

Přirozenou reakcí na drift by mohl být zápis postupu do předpisu, který lze spustit na libovolném počtu strojů. Tímto směrem jdou nástroje pro správu konfigurace, z nichž nejznámější je Ansible. Základem je idempotence#footnote[Binární operace je idempotentní, pokud je výsledek jednoho jejího provedení stejný jako výsledek opakovaného provedení: $x * x = x quad forall x in S$]. Dokumentace Ansible uvádí, že uvede systém do požadovaného stavu bez ohledu na aktuální stav, místo aby uživatel musel popisovat, jak se k němu dostat @ansibleglossary. Ansible tedy není čistě imperativní. Požadovaný stav ale popisuje pouze pro ty části systému, které jsou v předpisu uvedeny. Co bylo na stroj nainstalováno mimo předpis, Ansible neodstraní, protože o tom neví.

Jiná skupina systémů řeší obnovu uchováváním předchozích stavů. Distribuce openSUSE MicroOS využívá nástroj transactional-update. Před každou aktualizací vytvoří pomocí nástroje snapper nový snímek kořenového souborového systému a aktualizaci provede v něm. Změny se projeví až po restartu a příkaz `rollback` umožňuje nastavit jako výchozí některý z předchozích snímků @transactionalupdate. Projekt bootc, na kterém staví Fedora Atomic, jde ještě o kus dál a aktualizuje celý operační systém pomocí obrazů kontejnerů ve formátu OCI @bootcreadme. Nová verze systému se připraví jako další nasazení vedle stávajícího a příkaz `bootc rollback` pouze změní pořadí položek v zavaděči, takže se při dalším startu spustí nasazení předchozí @bootc.

=== Aktualizační modely

#figure(
  include "figures/rollback.typ",
  caption: [Modely aktualizace a obnovy stavu operačního systému. Zdroj: vlastní zpracování dle @transactionalupdate, @bootc a @nixosmanual.],
) <obr-modely>

Rozdíly mezi popsanými přístupy řešení driftu konfigurace shrnuje @obr-modely[obrázek]. Snímky i obrazy přinášejí to, co klasickým systémům chybí, to jest atomickou změnu a možnost návratu. Stále však platí, že systém nepopisují, pouze uchovávají jeho stavy. Snímek je kopií výsledku, nikoli předpisem, jak k němu dojít, a obraz systému vzniká sestavením, které samo může být imperativní.

== Deklarativní sestavování

=== Imperativnost a deklarativnost

Rozdíl mezi imperativním a deklarativním #footnote[Systém $S$ je derivován z konfigurace $K$ funkcí: $S = "sestav"(K)$. Aplikování funkce vrátí jakýkoliv výchozí stav,
  $"aplikuj"(S_0, K) = "sestav"(K) quad forall S_0$, opakovaným spuštěním se nic nezmění: $"aplikuj"("aplikuj"(S_0, K), K) = "aplikuj"(S_0, K)$.] přístupem lze shrnout jednou otázkou: popisuje předpis cestu k výsledku, nebo výsledek samotný? Imperativní předpis je posloupnost kroků (nainstaluj, uprav, restartuj), jejichž výsledek závisí na tom, v jakém stavu systém na začátku byl. Deklarativní předpis popisuje požadovaný výsledek a cestu k němu ponechává nástroji. Dokumentace Kubernetes tento rozdíl vysvětluje na příkladu termostatu: uživatel nastaví požadovanou teplotu, tedy požadovaný stav, a termostat zapíná a vypíná topení tak, aby se aktuální stav požadovanému přiblížil @k8scontroller.

#figure(
  include "figures/drift.typ",
  caption: [Imperativní a deklarativní správa více hostitelů. Zdroj: vlastní zpracování.],
) <obr-sprava>

Pro správu více strojů má tento rozdíl zásadní důsledek, který ilustruje @obr-sprava[obrázek]. Při imperativní správě je stav každého stroje dán jeho historií, a dva stroje se proto mohou lišit, i když vznikly ze stejné instalace. Při deklarativní správě je stav funkcí konfigurace: ze stejné konfigurace vznikne stejný výsledek, a pokud stroje sdílejí konfiguraci, sdílejí i stav. To ovšem platí jen za předpokladu, že je samotné sestavení reprodukovatelné.

Projekt Reproducible Builds definuje sestavení jako reprodukovatelné, pokud může kdokoli ze stejného zdrojového kódu, stejného sestavovacího prostředí a stejných instrukcí znovu vytvořit bit po bitu identické kopie všech určených výstupů @reproduciblebuilds. Význam této vlastnosti přesahuje pohodlí správce: pokud lze výsledek sestavení nezávisle ověřit, zvyšuje se důvěryhodnost celého dodavatelského řetězce softwaru @lamb2022.

Aby bylo sestavení reprodukovatelné, nesmí jeho výsledek záviset na ničem, co není výslovně deklarováno. Tuto vlastnost označuje dokumentace nástroje Bazel jako hermetičnost: hermetický sestavovací systém při stejném vstupním kódu a stejné konfiguraci vždy vrátí stejný výstup, protože sestavení izoluje od změn hostitelského systému @bazelhermeticity. Pokud by sestavení mohlo nahlédnout do hostitelského systému (například použít knihovnu, která na něm náhodou je nainstalována), jeho výsledek by se lišil podle toho, na jakém stroji proběhlo.

Dobrým příkladem, že deklarativní vzhled ještě neznamená deklarativní chování, je Dockerfile. Na první pohled popisuje obraz kontejneru: z jakého základního obrazu vychází, jaké soubory obsahuje a jaký program se v něm spustí. Základní obraz se ale obvykle uvádí pomocí značky (angl. _tag_), která není neměnná. Dokumentace Dockeru proto doporučuje připnout obraz ke konkrétnímu otisku (angl. _digest_), protože jedině tak je zaručeno použití stále stejné verze, i když vydavatel pod stejnou značku vydá obraz nový @dockerbest. Obdobně se chovají i instrukce `RUN`, které typicky spouštějí správce balíčků (například `apt-get install`) a stahují balíčky v té verzi, která je dostupná v okamžiku sestavení. Tato druhá část je vlastní úvahou autora, nikoli tvrzením dokumentace. Dockerfile je tak ve skutečnosti spíše skriptem, jehož výsledek se ukládá po vrstvách, a stejný Dockerfile může za měsíc vytvořit jiný obraz.

Kubernetes je deklarativní v plném smyslu slova, ale na jiné úrovni. Objekty v něm lze vytvářet, aktualizovat a mazat uložením konfiguračních souborů do adresáře a jejich předáním příkazu `kubectl apply` @k8sdeclarative a takzvané kontrolery pak průběžně přibližují aktuální stav požadovanému @k8scontroller. Kubernetes však spravuje běžící kontejnery, nikoli sestavení softwaru ani operační systém strojů, na kterých kontejnery běží. Stejný princip, tedy deklarativní popis uložený ve verzovaném úložišti, který si agenti sami stahují a průběžně s ním srovnávají skutečný stav, formalizuje přístup GitOps @opengitops. K němu se autor vrátí při popisu nasazování vlastní infrastruktury.

Bazel naopak řeší právě sestavení. Izoluje ho od hostitelského systému @bazelhermeticity, operační systém ani jeho konfiguraci však nespravuje, protože to není jeho účelem.

Zda deklarativní a hermetický přístup funguje i ve velkém, zkoumala studie, která znovu sestavila 709~816 balíčků z historických snímků repozitáře nixpkgs z let 2017 až 2023. Bitově identický výsledek autoři získali v 69 až 91~% případů s rostoucím trendem a úspěšnost samotného opětovného sestavení přesáhla 99~% @malka2025. Přibližně 15~% neúspěchů přitom způsobilo pouhé vložení data sestavení do výsledku.

#figure(
  include "figures/landscape.typ",
  caption: [Role ve správě infrastruktury a nástroje, které je pokrývají. Zdroj: vlastní zpracování.],
) <tab-role>

Přehled nástrojů zmíněných v této a předchozí kapitole podává @tab-role[tabulka]. Je z ní patrné, že každý z nich pokrývá jednu roli: Ansible konfiguraci systému, Bazel a Dockerfile sestavení, Kubernetes nasazování, bootc neměnný systém. Jedinými nástroji, které tyto role spojují do jednoho modelu, jsou Nix a jemu příbuzný GNU Guix. Jejich spojení s operačním systémem se věnuje následující kapitola.

== Kombinace deklarativnosti a operačního systému

Nix vznikl na Univerzitě v Utrechtu. Jeho autoři ho v roce 2004 představili jako systém pro nasazování softwaru, který řeší dva hlavní problémy tehdejších nástrojů: nemožnost spolehlivě vynutit popis závislostí mezi komponentami a chybějící podporu pro více verzí nebo variant téže komponenty. Řešení stojí na jednoduché myšlence, totiž na použití kryptografických hashů k výpočtu jedinečné cesty pro každou instanci komponenty @dolstra2004. Celý model pak Eelco Dolstra podrobně rozpracoval ve své disertační práci @dolstra2006.

Každý výsledek sestavení se ukládá do adresáře `/nix/store` pod cestou, jejíž součástí je zmíněný hash. Změní-li se vstup, vznikne nová cesta a ta původní zůstane nedotčena. Díky tomu lze mít nainstalováno více verzí nebo variant téhož balíčku současně, a protože Nix stávající balíčky nikdy nepřepisuje, ale pouze přidává nové verze do jiných cest, jsou jeho operace atomické a lze se vrátit k verzi předchozí @nixmanual. Pokud už výsledek existuje v binární cache, tedy na webovém serveru s předem sestavenými balíčky, Nix ho místo sestavování stáhne @nixmanual, přičemž stažený obsah musí být podepsán důvěryhodným klíčem @nixconf.

Pokud výsledek v cache není, Nix ho sestaví sám. Sestavení přitom probíhá v izolovaném prostředí (angl. _sandbox_), ve kterém vidí pouze své závislosti v `/nix/store`, dočasný adresář pro sestavení a soukromé verze několika systémových adresářů. Na Linuxu navíc běží ve vlastních jmenných prostorech, mimo jiné i v síťovém, a k síti tak nemá přístup. Výjimkou jsou pouze derivace s pevně daným výstupem, typicky stažení zdrojového kódu @nixconf. Celý proces od deklarace po hotový výsledek znázorňuje @obr-nix[obrázek].

#figure(
  include "figures/nix-pipeline.typ",
  caption: [Cesta od deklarace k nové generaci systému v Nix. Zdroj: vlastní zpracování dle @dolstra2006.],
) <obr-nix>

Pro opakovatelnost je klíčové, aby se neměnily ani samotné vstupy, například repozitář nixpkgs s definicemi balíčků. K tomu slouží takzvané flakes: Nix pro zajištění reprodukovatelnosti automaticky vytváří a používá soubor `flake.lock`, do kterého zapíše uzamčené specifikace všech vstupů @nixflake. Aktualizace pak znamená vědomou změnu tohoto souboru, kterou lze, stejně jako jakoukoli jinou změnu v repozitáři, kdykoli vrátit. Je ovšem třeba zmínit, že příkaz `nix flake` je dosud označen jako experimentální a jeho rozhraní se může měnit @nixflake.

NixOS přenáší stejný princip z jednotlivých balíčků na celý operační systém. Jeho autoři vycházejí z toho, že stávající nástroje pro správu balíčků a konfigurace trpí imperativním modelem, ve kterém akce správce destruktivně mění stav systému. To vede k problémům, jako je nemožnost snadno vrátit změny, provozovat více verzí balíčku vedle sebe, deterministicky zopakovat konfiguraci na jiném stroji nebo spolehlivě aktualizovat systém. NixOS proto všechny statické části systému, tedy balíčky, konfigurační soubory i spouštěcí skripty, sestavuje čistými funkcemi a ukládá je jako neměnné @dolstra2010.

Výsledkem je, že každá sestavená konfigurace je samostatnou generací systému. Do předchozí konfigurace se lze přepnout za běhu příkazem `nixos-rebuild switch --rollback`, případně ji vybrat v nabídce zavaděče při startu a příkazem `switch-to-configuration boot` ji nastavit jako výchozí @nixosmanual. NixOS tak spojuje obě vlastnosti, které se v předchozích kapitolách vyskytovaly odděleně: systém je popsán deklarací (jako u Kubernetes, nebo při disciplinovaném použití u Ansible) a zároveň lze kdykoli atomicky přejít na jinou verzi (jako u snímků nebo obrazů v @obr-modely[obrázku]).

Stejný model přebírá i GNU Guix, čistě funkcionální správce balíčků určený pro celou distribuci GNU/Linux. Staví na nízkoúrovňové vrstvě pro sestavování a nasazování ze systému Nix a jako programovací rozhraní používá jazyk Scheme @courtes2013. Transakčním aktualizacím a návratu podléhá i celková konfigurace systému Guix @guixmanual.

K Nixu se ale autor nedostal systematickým srovnáním všech výše popsaných možností. Doporučil mu ho kolega a k celému přístupu se tak dostal spíše náhodou. Výhody popsané v této kapitole zjišťoval až postupně, při jeho používání a v září 2026 také na konferenci NixCon v Krakově, setkání uživatelů a vývojářů Nixu (příloha 2). Analýzu v této kapitole proto nelze číst jako zdůvodnění rozhodnutí, které předcházelo realizaci. Je spíše zpětným ověřením, že volba, ke které autor dospěl zčásti náhodou, obstojí i ve srovnání s alternativami.

Pro úplnost je třeba zmínit i nevýhody. Jazyk Nix a celý model vyžadují nemalé úsilí, než jim člověk porozumí. Rozhraní flakes je, jak bylo zmíněno, stále experimentální @nixflake. A konečně, neměnné jsou podle autorů NixOS statické části systému @dolstra2010. Data, která systém vytváří za běhu (například databáze nebo soubory uživatelů), generace nepokrývají a vyžadují vlastní řešení. Jak autor tyto principy využívá při stavbě vlastní infrastruktury, včetně síťového propojení jednotlivých strojů a zálohování dat, popisují následující kapitoly.

= Použité technologie

Kapitola shrnuje programy, služby a zařízení, které byly využity při tvorbě práce, a u každého z nich uvádí, k čemu byl skutečně používán. Základu celé infrastruktury, tedy Nixu a NixOS, je věnován závěr předchozí kapitoly, a proto zde není znovu rozebírán. Podrobný popis nasazených služeb a důvody jejich výběru jsou součástí kapitol o realizaci.

== Software

=== Neovim a LazyVim

Konfigurace všech strojů i text této práce byly psány v editoru Neovim, který běží v terminálu a ovládá se převážně klávesnicí. Samotný Neovim obsahuje jen základní funkce, proto je nad ním použita sada LazyVim. Ta přidává předpřipravené nastavení, mimo jiné doplňování kódu, vyhledávání v souborech a zobrazení změn oproti poslední verzi v Gitu.

Editor je stejně jako zbytek systému popsán v Nixu. Rozšíření si nestahuje sám z internetu, ale dostává je hotová z repozitáře nixpkgs, takže je jejich verze na všech počítačích, kde je editor používán, shodná. Pro jazyk Nix je k němu připojen jazykový server nixd, který při psaní upozorňuje na chyby. Editor s otevřeným repozitářem projektu zachycuje @obr-neovim[obrázek]. Vlevo je strom souborů, vpravo konfigurace binární cache Harmonia.

#figure(
  image("figures/img/neovim.png", width: 100%),
  placement: auto,
  caption: [Editor Neovim s otevřeným repozitářem projektu. Zdroj: vlastní snímek obrazovky.],
) <obr-neovim>

=== Git a Gitea

Veškerá konfigurace, skripty i text této práce jsou uloženy v jednom repozitáři systému pro správu verzí Git. Každá změna je tak dohledatelná a lze ji vrátit. U deklarativní konfigurace to znamená návrat k celé předchozí podobě infrastruktury, nejen k jednomu souboru.

Konfigurace se však neobejde bez hesel, klíčů a přístupových tokenů. Ty jsou uloženy v samostatném soukromém repozitáři a šifrovány nástrojem sops-nix, takže se v Gitu nachází pouze jejich zašifrovaná podoba. Každý stroj má v tomto repozitáři vlastní seznam tajemství, která potřebuje, a dešifrována jsou až na něm samotném jeho vlastním klíčem.

Repozitář není uložen na GitHubu, ale na vlastní instanci Gitea, která běží na domácím serveru. Její součástí je systém Gitea Actions pro automatické spouštění úloh. Úlohy se spouštějí přímo na domácím serveru.

Po každém nahrání změn do hlavní větve se spustí úloha `deploy` (@obr-sestaveni[obrázek] vlevo). Ta nejprve ověří, že je nahraná změna (angl. _commit_) platně podepsána, potom sestaví konfigurace všech strojů a spustí testy. Pokud vše projde, posune změnu do větve `deploy`, odkud si ji stroje samy stáhnou. Výsledek běhu se zapíše do Grafany a při chybě je na Telegram odeslána zpráva. Odkaz na detail sestavení je na snímku rozmazán, protože obsahuje přístupový token.

#figure(
  grid(
    columns: 2,
    gutter: 0.5cm,
    align: bottom,
    image("figures/img/gitea-deploy.png", height: 10.5cm),
    image("figures/img/nixbuild-build.png", height: 10.5cm),
  ),
  placement: auto,
  caption: [Průběh sestavení v Gitea Actions a na nixbuild.net. Zdroj: vlastní snímky obrazovky.],
) <obr-sestaveni>

=== nixbuild.net

Domácí server má úsporný procesor Intel N100 a na sestavování konfigurací všech strojů mu nestačí výkon ani operační paměť. Při delších sestaveních se několikrát zahltil natolik, že přestal reagovat. Sestavování je proto přesunuto na nixbuild.net, placenou službu, která sestavuje balíčky Nix na svých serverech.

Nix s takovým použitím počítá. V konfiguraci serveru stačí službu uvést jako vzdálený stroj pro sestavování (angl. _remote builder_), ke kterému se připojuje přes SSH. Domácí server pak úlohy jen předává a hotové výsledky stahuje zpět. Služba podporuje i virtualizaci KVM, takže na ní běží i testy, které spouštějí celé systémy ve virtuálních strojích. Každé sestavení má na webu služby vlastní stránku se spotřebou prostředků (@obr-sestaveni[obrázek] vpravo). Zachycené sestavení trvalo se čtyřmi přidělenými procesory 33~sekund.

Hotové výsledky sestavení pak domácí server nabízí ostatním strojům přes vlastní binární cache Harmonia, jejíž konfigurace je otevřena na @obr-neovim[obrázku]. Stroje si tak novou verzi systému pouze stáhnou z domácího serveru a nemusejí ji sestavovat znovu.

=== comin

Nové verze systému nejsou na jednotlivé stroje nasazovány ručně. Každý z hlavních strojů má službu comin, která pravidelně kontroluje větev `deploy` v repozitáři. Jakmile v ní najde novou verzi, sestaví ji a přepne systém na novou generaci. Po dokončení pošle do chatu na Telegramu krátkou zprávu s názvem stroje a popisem změny (@obr-telegram[obrázek]), takže je informace o každém nasazení k dispozici i bez přístupu k počítači. Pro ruční nasazení, například ve chvíli, kdy domácí server s Gitea není dostupný, slouží nástroj deploy-rs, který novou verzi nahraje na zvolený stroj přes SSH přímo z notebooku.

#figure(
  image("figures/img/telegram-comin.png", width: 60%),
  placement: auto,
  caption: [Oznámení o úspěšném nasazení téže verze na domácí server a notebook. Zdroj: vlastní snímek obrazovky.],
) <obr-telegram>

=== Grafana a Beszel

Pro dohled nad infrastrukturou jsou využívány dva nástroje. Prvním je Grafana na domácím serveru. Zobrazuje metriky, které sbírá Prometheus, a systémové záznamy uložené v systému Loki. Nejčastěji je využíván přehled dostupnosti webových služeb (@obr-grafana[obrázek]). U každé adresy ukazuje, zda odpovídá, jaký vrací stavový kód, jak rychle odpověděla a za kolik dní vyprší její certifikát.

#figure(
  image("figures/img/grafana-endpoints.png", width: 85%),
  placement: auto,
  caption: [Přehled dostupnosti služeb v Grafaně. Zdroj: vlastní snímek obrazovky.],
) <obr-grafana>

Druhým nástrojem je Beszel, jednoduchý monitoring složený z centrální aplikace a malého agenta na každém stroji. Na rozdíl od Grafany v něm není nutné sestavovat žádné přehledy a na jedné stránce je zobrazeno vytížení procesoru, paměti a disku, teplota i počet běžících služeb všech strojů (@obr-beszel[obrázek]). Centrální část běží na veřejném serveru, takže funguje i ve chvíli, kdy domácí server neodpovídá.

#figure(
  image("figures/img/beszel.png", width: 85%),
  placement: auto,
  caption: [Přehled stavu strojů v aplikaci Beszel. Zdroj: vlastní snímek obrazovky.],
) <obr-beszel>

=== nixdiag

Aby měla infrastruktura vždy aktuální dokumentaci, byl v jazyce Rust vytvořen vlastní nástroj nixdiag, který je volně dostupný na GitHubu#footnote[#link("https://github.com/kucendro/nixdiag")]. Načte konfigurace všech strojů z repozitáře a vygeneruje z nich webovou dokumentaci s diagramy síťových toků, stromem modulů a přehledem obsahu jednotlivých systémů (@obr-nixdiag[obrázek]). Protože dokumentace vzniká přímo z konfigurace, není nutné ji udržovat ručně a odpovídá vždy aktuální verzi repozitáře.

#figure(
  [
    #image("figures/img/nixdiag-nas.svg", width: 85%)
    #let sw(c) = box(width: 0.8em, height: 0.8em, fill: rgb(c), baseline: 0.1em)
    #text(size: 0.85em)[
      #sw("#7fa7e8") společné všem strojům #h(0.8em)
      #sw("#d9995a") sdílené některými #h(0.8em)
      #sw("#2ecc71") jedinečné pro tento stroj #h(0.8em)
      #sw("#8b949e") ostatní menší balíčky
    ]
  ],
  placement: auto,
  caption: [Velikost balíčků v systému domácího serveru nas vygenerovaná nástrojem nixdiag. Zdroj: vlastní zpracování.],
) <obr-nixdiag>

=== Typst

Tato dokumentace je sázena v systému Typst. Text se píše do obyčejného textového souboru s jednoduchými značkami a překládá se do PDF. Dokumentace tak leží ve stejném repozitáři jako konfigurace, její změny lze sledovat v Gitu a PDF se sestaví jedním příkazem. Schémata v práci jsou zapsána přímo v Typstu jako kód.

== Inference

Inferencí se rozumí spouštění již natrénovaného jazykového modelu. V této práci byly jazykové modely využívány primárně k ladění (angl. _debugging_).

=== Anthropic

Využívány byly modely Claude od společnosti Anthropic. Inference probíhá na jejích serverech, nikoli na vlastní infrastruktuře, což je vědomou výjimkou z principu, na kterém práce stojí.

=== Claude Code

Modely byly využívány přes program Claude Code, který pracuje v terminálu přímo nad repozitářem. Kromě ladění pomáhal s konfigurací, rešerší a vizualizacemi. Změny konfigurace, na kterých se podílel, procházejí stejnými testy jako všechny ostatní.

== Zařízení

=== Počítače

Infrastruktura se skládá z těchto strojů:

- *nas*: domácí server s procesorem Intel N100 bez monitoru. Běží na něm mimo jiné Gitea, Grafana a Home Assistant.
- *edge*: virtuální server pronajatý u společnosti Hetzner s veřejnou IP adresou, přes který jsou vybrané služby dostupné z internetu. Běží na něm i centrální část Beszelu.
- *nixbook*: notebook ASUS Zenbook s procesorem AMD, klientská stanice s grafickým prostředím.
- *mac*: MacBook se systémem macOS, jehož nastavení je spravováno nástrojem nix-darwin.

Oba notebooky zachycuje @obr-pocitace[obrázek], vlevo MacBook, vpravo nixbook s otevřeným terminálem.

#figure(
  grid(
    columns: 2,
    gutter: 0.4cm,
    image("figures/img/pracoviste.jpg", height: 6cm),
    image("figures/img/nixbook.jpg", height: 6cm),
  ),
  caption: [Notebooky mac a nixbook. Zdroj: vlastní fotografie.],
) <obr-pocitace>

=== Mobilní telefon

Všechny fotografie v této práci byly pořízeny mobilním telefonem HONOR. Do práce byly převzaty z vlastní fotogalerie Immich, která běží na domácím serveru a nahrazuje komerční cloudové fotogalerie. Telefon slouží i k prohlížení dokumentace infrastruktury, ze které pochází @obr-nixdiag[obrázek].

=== Home Assistant Connect ZBT-2

K domácímu serveru je přes USB připojen adaptér Home Assistant Connect ZBT-2 s rádiem pro bezdrátové sítě Zigbee nebo Thread. Využíván je pro síť Thread. Server s ním funguje jako hraniční směrovač (angl. _border router_), který propojuje zařízení v síti Thread s domácí sítí, a Home Assistant přes něj může ovládat zařízení se standardem Matter.

=== 3D tiskárna Bambu Lab P1P

Na 3D tiskárně Bambu Lab P1P, která tiskne z plastové struny, byly vytištěny díly pro domácí server.

#heading(numbering: none)[Závěr]

Popište význam projektu, zdůvodněte problémy při řešení daného tématu a~odchylky od zadání, popište využití maturitní práce a plány do budoucna.


#heading(numbering: none)[Seznam použité literatury a zdrojů informací]

#[
  #set par(justify: false, first-line-indent: 0pt)
  #bibliography("refs.bib", title: none, style: "iso690-numeric-brackets-cs.csl")
]

#heading(numbering: none)[Seznam použitých zkratek]

#let zkratky = (
  AI:  [Artificial Intelligence – umělá inteligence],
  NPU: [Neural Processing Unit – neuronová procesorová jednotka, procesor specializovaný na výpočty neuronových sítí],
  TPU: [Tensor Processing Unit – tenzorová procesorová jednotka, specializovaný čip společnosti Google pro urychlení výpočtů AI],
  APT: [Advanced Package Tool – pokročilý balíčkový nástroj, užívaný distribucí Ubuntu],
  OS:  [Operační systém],
  RAM: [Random Access Memory – operační paměť],
  CPU: [Central Processing Unit – procesor],
  OCI: [Open Container Initiative – otevřená kontejnerová iniciativa, soubor standardů pro kontejnerizaci systémů a aplikací],
  GB: [Gigabyte – jednotka dat: $1 "GB" = 10^9 "B"$ ],
  TB: [Terabyte – jednotka dat: $1 "TB" = 10^12 "B"$],
  PDF: [Portable Document Format – přenositelný formát dokumentů],
  SSH: [Secure Shell – protokol pro zabezpečené vzdálené připojení],
  USB: [Universal Serial Bus – univerzální sériová sběrnice],
  KVM: [Kernel-based Virtual Machine – virtualizace zabudovaná v jádře Linux],
  IP:  [Internet Protocol – internetový protokol]
)
#[
  #set par(justify: false, first-line-indent: 0pt)
  #grid(
    columns: (4em, 1fr),
    row-gutter: 0.8em,
    ..zkratky
      .pairs()
      .sorted(key: p => p.first())
      .map(((k, v)) => ([#k], v))
      .flatten()
  )
]

#heading(numbering: none)[Seznam obrázků, tabulek, grafů]

#outline(title: none, target: figure)

#heading(numbering: none)[Přílohy]

#[
  #set par(first-line-indent: 0pt)
  + Use case diagram
  + Fotografie z konference NixCon 2026
]

#pagebreak()

#heading(level: 2, numbering: none, outlined: false)[Příloha 2: Fotografie z konference NixCon 2026]

V září 2026 byla navštívena konference NixCon v Krakově, setkání uživatelů a vývojářů Nixu. Horní snímek na @obr-nixcon[obrázku] zachycuje sál během prezentace služby nixbuild.net, která je v této práci využívána pro vzdálené sestavování. Dolní snímky pocházejí z přednášek, které ukazovaly, jak Nix používají firmy v praxi: vlevo z přednášky o jeho kombinaci s nástrojem Bazel, kterému se věnuje analýza, vpravo z přednášky o tom, jak poskytovatel hostingu Flying Circus staví fyzickou síť pro své servery.

#figure(
  grid(
    columns: 2,
    gutter: 0.3cm,
    grid.cell(colspan: 2, align: center, image("figures/img/nixcon-sal.jpg", width: 75%)),
    image("figures/img/nixcon-bazel.jpg", width: 100%),
    image("figures/img/nixcon-flyingcircus.jpg", width: 100%),
  ),
  caption: [Konference NixCon 2026. Zdroj: vlastní fotografie.],
) <obr-nixcon>