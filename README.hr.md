# Certilia for Safari

[English version](README.en.md)

Aplikacija omogućuje prijavu na macOS-u identifikacijskim certifikatom s Certilia Gen2 kartice u **Safariju, Google Chromeu i Microsoft Edgeu**. Certilia Middleware upravlja karticom, a CryptoTokenKit čini identitet dostupnim preglednicima kroz macOS. Dovoljno je jednom omogućiti prijavu za sva tri preglednika. Privatni ključ ostaje na kartici.

Za **Firefox** aplikacija Certilia for Safari nije potrebna. Za prijavu karticom Firefox može izravno koristiti službeni AKD Certilia Middleware. [Prijava karticom u Firefoxu – korak po korak](docs/firefox_hr.md)

## Zadnje izdanje

[Certilia for Safari 0.1.5](https://github.com/kmihalj/certilia-safari/releases/tag/v0.1.5) · [Preuzmi DMG za Apple Silicon](https://github.com/kmihalj/certilia-safari/releases/download/v0.1.5/Certilia-for-Safari-0.1.5-arm64.dmg)

![Prozor „O programu” u aplikaciji Certilia for Safari](docs/screenshots/about-hr.png)

## Što je potrebno

- Mac s Apple Silicon čipom i macOS-om 26 ili novijim. Izdanje je provjereno na macOS-u 27.2.1 s Certilia Middlewareom 3.9.14.
- Aktivirana Certilia Gen2 kartica s identifikacijskim certifikatom ECDSA P-384 i odgovarajući USB čitač.
- Službeni Certilia Middleware u mapi **Aplikacije / Applications**. [Certilia preuzimanja](https://www.certilia.com/preuzimanja)

## Instalacija

**Prvo pokretanje.** Izdanje ima ad hoc potpis, bez Apple Developer ID potpisa i ovjere (notarizacije). Ako macOS blokira prvo otvaranje, provjeri da je DMG preuzet sa službene stranice izdanja ovog projekta. Zatim u **Postavke sustava → Privatnost i sigurnost** odobri aplikaciju preko **Otvori svejedno / Open Anyway**. [Appleove upute za pojedinačno odobrenje](https://support.apple.com/hr-hr/102445)

1. Preuzmi DMG iz odjeljka [Zadnje izdanje](#zadnje-izdanje).
2. Ako nadograđuješ postojeću kopiju, najprije odaberi **Zatvori Certilia for Safari** u izborniku aplikacije ili u izborniku ikone kartice. Zatim otvori `.dmg`, povuci **Certilia for Safari** u **Applications** i potvrdi zamjenu.
3. Otvori **Certilia for Safari** iz mape **Applications**. Aplikacija provjerava može li učitati AKD Certilia Middleware. Prozor Certilia Clienta može ostati zatvoren.
4. Spoji čitač, umetni karticu i klikni **Omogući prijavu karticom**. Kad aplikacija potvrdi da je kartica spremna za prijavu, možeš zatvoriti prozor. Ponovi taj korak kad zamijeniš karticu ili obnoviš certifikat.

## Traka izbornika

Dok je aplikacija pokrenuta, ikona kartice u macOS traci izbornika nudi **Otvori prozor**, **Omogući prijavu karticom**, **Isključi prijavu karticom**, **O programu** i **Zatvori Certilia for Safari**. Ako samo zatvoriš prozor, aplikacija ostaje dostupna preko ikone. Odabirom **Zatvori Certilia for Safari** izlaziš iz aplikacije uz zadržavanje podešene kartice.

Ako Finder pri nadogradnji kaže da je stara aplikacija još u uporabi, dovrši prijavu koja je u tijeku i izađi iz aplikacije s **⌘Q**. Ako Finder i dalje prijavljuje zauzetost, u **Monitoru aktivnosti** zaustavi proces `CertiliaCTK`, pa ponovno potvrdi zamjenu iz DMG-a.

## Jezik aplikacije

Aplikacija se prikazuje na hrvatskom ili engleskom prema jezičnim postavkama macOS-a. Za promjenu jezika samo ove aplikacije dodaj **Certilia for Safari** u **Postavke sustava → Općenito → Jezik i regija → Aplikacije**, odaberi jezik i ponovno je otvori. [Appleove upute za izbor jezika](https://support.apple.com/hr-hr/guide/mac-help/change-the-system-language-mh26684/mac)

## Prijava

1. Ostavi karticu u čitaču i otvori uslugu u Safariju, Chromeu ili Edgeu. Na Kosjenki klikni **Autentikacija putem certifikata**. U e-Građanima odaberi odgovarajuću Certilia vjerodajnicu i opciju **Certilia kartica**. [Kosjenka](https://kosjenka.srce.hr/ldap/user/zaporka-x509-form) · [gov.hr](https://gov.hr/)
2. Kad preglednik zatraži certifikat, odaberi Certilia identifikacijski certifikat i potvrdi odabir.
3. U sistemski dijalog upiši **identifikacijski PIN kartice**. Polje se može zvati **Zaporka**. Usluga može zatražiti više od jednog potpisa pa se PIN dijalog može ponoviti.
4. Na Kosjenki je za probu dovoljno da se otvori obrazac za novu zaporku.

## Ako preglednik ne ponudi certifikat

- U Certilia Clientu provjeri vidi li se kartica. Ostavi umetnutu jednu podržanu karticu pa ponovno klikni **Omogući prijavu karticom**.
- Otvori novi privatni prozor ili zatvori pa ponovno pokreni preglednik. Ako aplikacija javlja da macOS nije učitao dodatak, provjeri kategoriju **Čitači pametnih kartica / Smart Card Readers** u **Postavke sustava → Općenito → Stavke prijave i proširenja**. [Appleove upute za proširenja](https://support.apple.com/hr-hr/guide/mac-help/mtusr003/mac)

## Uklanjanje

U aplikaciji klikni **Isključi prijavu karticom**, zatim zatvori aplikaciju i premjesti je u Smeće. Time se uklanja konfiguracija ovog dodatka za tvoj korisnički račun. Certilia Middleware možeš koristiti i dalje.
