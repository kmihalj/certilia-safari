# Certilia for Safari

[English version](README.en.md)

Aplikacija omogućuje prijavu na macOS-u identifikacijskim certifikatom s Certilia Gen2 kartice u **Safariju, Google Chromeu i Microsoft Edgeu**. Koristi CryptoTokenKit i službeni Certilia Middleware instaliran na Macu. Dovoljno je jednom omogućiti prijavu za sva tri preglednika. Privatni ključ ostaje na kartici.

Za **Firefox** aplikacija Certilia for Safari nije potrebna. Za prijavu karticom Firefox može izravno koristiti službeni AKD Certilia Middleware. [Prijava karticom u Firefoxu – korak po korak](docs/firefox_hr.md)

## Zadnje izdanje

[Certilia for Safari 0.1.5](https://github.com/kmihalj/certilia-safari/releases/tag/v0.1.5) · [Preuzmi DMG za Apple Silicon](https://github.com/kmihalj/certilia-safari/releases/download/v0.1.5/Certilia-for-Safari-0.1.5-arm64.dmg)

- [Upute za instalaciju i korištenje](README.hr.md)
- [Sva izdanja](https://github.com/kmihalj/certilia-safari/releases)
- [Upute za doprinos projektu](CONTRIBUTING_hr.md)

![Prozor „O programu” u aplikaciji Certilia for Safari](docs/screenshots/about-hr.png)

## Izgradnja iz izvornog koda

Potreban je Apple Silicon Mac s macOS-om 26 ili novijim, Xcode i Homebrew.

```bash
brew install p11-kit pkgconf
./build.sh
```

Skripta ispisuje put do lokalno potpisane aplikacije. Premjesti je u mapu Aplikacije i otvori je odande. Za izradu DMG-a i njegove SHA-256 kontrolne sume pokreni `./package.sh ./dist`. [Službena preuzimanja Certilia Middlewarea](https://www.certilia.com/preuzimanja)

## Podrška i licencija

Projekt možeš podržati putem [GitHub Sponsorsa](https://github.com/sponsors/kmihalj).

Autorsko pravo © 2026 Krešimir Mihalj. Aplikacija je dostupna pod [licencijom EUPL 1.2](LICENSE). Certilia Middleware distribuira AKD pod vlastitim uvjetima.
