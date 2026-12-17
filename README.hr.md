# Certilia for Safari

Aplikacija omogućuje prijavu u Safariju identifikacijskim certifikatom s Certilia Gen2 kartice. Certilia Middleware upravlja karticom, a CryptoTokenKit izlaže identitet Safariju. Privatni ključ ostaje na kartici.

## Što je potrebno

- Mac s Apple Silicon čipom i macOS-om 26 ili novijim. Izdanje je provjereno na macOS-u 27.2.1 s Certilia Middlewareom 3.9.14.
- Aktivirana Certilia Gen2 kartica s identifikacijskim certifikatom ECDSA P-384 i odgovarajući USB čitač.
- Službeni Certilia Middleware u mapi **Aplikacije / Applications**. [Certilia preuzimanja](https://www.certilia.com/preuzimanja)

## Instalacija

1. Na GitHubu, prijavljen u svoj račun, otvori izdanje i preuzmi `Certilia-for-Safari-0.1.0-arm64.dmg`. [GitHub izdanje](https://github.com/kmihalj/certilia-safari/releases/tag/v0.1.0)
2. Otvori `.dmg` i povuci **Certilia for Safari** u **Applications**. Ako tamo već postoji probna kopija iste aplikacije, zatvori je i zamijeni pri kopiranju.
3. Otvori **Certilia for Safari** iz mape **Applications**. Ovo je razvojno izdanje s lokalnim potpisom bez Appleove notarizacije. Ako macOS blokira prvo otvaranje, a provjerio si podrijetlo preuzete datoteke, u **Postavke sustava → Privatnost i sigurnost** odobri samo tu aplikaciju preko **Svejedno otvori / Open Anyway**. [Appleove upute za pojedinačno odobrenje](https://support.apple.com/en-us/102445)
4. Spoji čitač, umetni karticu i klikni **Aktiviraj karticu**. Nakon poruke da je kartica podešena za Safari možeš zatvoriti aplikaciju. Aktivaciju ponovi kad zamijeniš karticu ili obnoviš certifikat.

## Prijava

1. Ostavi karticu u čitaču i u Safariju otvori uslugu. Na Kosjenki klikni **Autentikacija putem certifikata**. U e-Građanima odaberi odgovarajuću Certilia vjerodajnicu i opciju **Certilia kartica**. [Kosjenka](https://kosjenka.srce.hr/ldap/user/zaporka-x509-form) · [gov.hr](https://gov.hr/)
2. Ako Safari ponudi popis certifikata, odaberi Certilia identifikacijski certifikat i klikni **Nastavi**.
3. U sistemski dijalog upiši **identifikacijski PIN kartice**. Polje se može zvati **Zaporka**. Usluga može zatražiti više od jednog potpisa pa se PIN dijalog može ponoviti.
4. Na Kosjenki je za probu dovoljno da se otvori obrazac za novu zaporku.

## Ako Safari ne ponudi certifikat

- U Certilia Clientu provjeri vidi li se kartica. Ostavi umetnutu jednu podržanu karticu pa ponovno klikni **Aktiviraj karticu**.
- Pokušaj iz novog privatnog prozora Safarija. Ako aplikacija javlja da macOS nije učitao dodatak, provjeri kategoriju **Čitači pametnih kartica / Smart Card Readers** u **Postavke sustava → Općenito → Stavke prijave i proširenja**. [Appleove upute za proširenja](https://support.apple.com/en-euro/guide/mac-help/mtusr003/27/mac/27)

## Uklanjanje

U aplikaciji klikni **Ukloni karticu**, zatim zatvori aplikaciju i premjesti je u Smeće. Time se uklanja konfiguracija ovog dodatka za tvoj korisnički račun. Certilia Middleware možeš koristiti i dalje.
