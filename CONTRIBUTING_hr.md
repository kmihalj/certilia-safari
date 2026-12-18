# Doprinos projektu

[Engleska verzija](CONTRIBUTING.md)

Dobrodošle su prijave grešaka, ispravci dokumentacije, prijevodi i usmjerene izmjene koda.

## Prije početka

- Potraži postojeću prijavu. Za veću izmjenu otvori prijavu kako bismo dogovorili opseg. [Prijave na GitHubu](https://github.com/kmihalj/certilia-safari/issues)
- Za probleme s karticom ili Safarijem navedi verzije macOS-a i Certilia Middlewarea, model čitača i korak na kojem se javlja problem. Iz zapisa i snimaka zaslona ukloni osobne podatke. PIN, OIB i certifikat kartice zadrži izvan javnih prijava i zahtjeva za izmjenu.

## Priprema i provjera izmjene

1. Napravi vlastitu kopiju repozitorija, otvori granu iz `main` i zadrži izmjenu usmjerenom na jedan problem.
2. Ažuriraj hrvatske i engleske upute ili tekstove sučelja na koje izmjena utječe.
3. Izgradi aplikaciju. Ako mijenjaš instalaciju ili pakiranje, izgradi i DMG. [Upute za izgradnju](README.md#izgradnja-iz-izvornog-koda)

   ```bash
   ./build.sh
   ./package.sh ./dist
   ```

4. Izmjene prijave karticom provjeri na testnom Macu s karticom koju smiješ koristiti. Provjeri naredbe **Omogući prijavu karticom** i **Isključi prijavu karticom** te odabir klijentskog certifikata u podržanom pregledniku. Opiši koje si korake provjerio i priloži snimke zaslona za vidljive izmjene.

Šalji samo rad za koji imaš pravo dati doprinos. Prihvaćeni doprinosi distribuiraju se pod [licencijom EUPL 1.2](LICENSE).
