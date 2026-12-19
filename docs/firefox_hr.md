# Prijava Certilia karticom u Firefoxu na macOS-u

[English version](firefox_en.md)

**Za Firefox nije potrebna aplikacija Certilia for Safari.** Firefox može izravno učitati modul PKCS#11 iz službenog paketa AKD Certilia Middleware. Ovaj vodič dopunjuje [upute za Safari, Chrome i Edge](../README.hr.md) kako bi korisnici mogli podesiti prijavu i u Firefoxu. Ako Firefox već nudi certifikat i prijava radi, možeš preskočiti podešavanje modula.

## 1. Pripremi karticu i instaliraj Middleware

1. Na Certilijinoj stranici preuzmi **Certilia Middleware** za macOS. Otvori preuzeti `.dmg`, pokreni instalacijski paket za svoj Mac i dovrši instalaciju. Ako su ponuđena dva paketa, odaberi onaj za Apple Silicon ili Intel prema procesoru svog Maca. [Službena preuzimanja AKD Certilia Middlewarea](https://www.certilia.com/preuzimanja)
2. Spoji kompatibilan čitač i umetni aktiviranu Certilia karticu s važećim identifikacijskim certifikatom.
3. Otvori **Certilia Client** i provjeri prikazuje li karticu. Pripremi identifikacijski PIN kartice.

## 2. Dodaj Certilia modul u Firefox

1. Otvori Firefox profil koji inače koristiš. U adresnu traku upiši `about:preferences#privacy` i pritisni Enter. Time se otvara stranica **Privatnost i sigurnost**.
2. U odjeljku **Sigurnost veze i softvera** klikni **Napredne postavke**. Pod **Certifikati** odaberi **Upravljaj sigurnosnim uređajima**. U starijim verzijama Firefoxa odjeljak **Certifikati** nalazi se na stranici **Privatnost i sigurnost**, a gumb se može zvati **Sigurnosni uređaji**. [Mozillin opis postavki modula PKCS#11](https://developer.mozilla.org/en-US/docs/Mozilla/Add-ons/WebExtensions/API/pkcs11#using_the_firefox_preferences_dialog_to_install_pkcs_11_modules)

   ![Gumb „Upravljaj sigurnosnim uređajima” u odjeljku „Certifikati”](screenshots/firefox-security-devices-hr.png)

3. U **Upravljaču uređaja** provjeri popis modula. Ako je modul s donje putanje već na popisu, prijeđi na provjeru prijave. Inače klikni **Učitaj**.
4. U polje **Ime modula** upiši `Certilia`. U polje **Ime datoteke modula** zalijepi cijelu putanju. [AKD-ove upute za Firefox (PDF)](https://www.certilia.com/uploads/Certilia_Middleware_Upute_za_Firefox_HR_1_3_fe6aef6974.pdf)

   ```text
   /Applications/CertiliaMiddleware.app/Contents/pkcs11/libCertiliaPkcs11.dylib
   ```

   ![Dijalog za učitavanje PKCS#11 modula s upisanim nazivom Certilia i putanjom do datoteke](screenshots/firefox-load-module-hr.png)

5. Potvrdi s **U redu**. Proširi **Certilia** na popisu i provjeri prikazuje li se čitač ili kartica. Firefox pamti modul u tom profilu.

   ![Učitani modul Certilia odabran u Upravljaču uređaja](screenshots/firefox-device-manager-hr.png)

## 3. Provjeri prijavu karticom

1. Ostavi karticu u čitaču i u Firefoxu otvori uslugu koja prihvaća prijavu Certilia karticom. U e-Građanima odaberi odgovarajuću vjerodajnicu Certilia i zatim **Certilia kartica**. Na Kosjenki odaberi **Autentikacija putem certifikata**. [gov.hr](https://gov.hr/) · [Kosjenka](https://kosjenka.srce.hr/ldap/user/zaporka-x509-form)
2. Ako Firefox ponudi izbor, odaberi **identifikacijski certifikat** s kartice. Kad dijalog sigurnosnog uređaja Certilia zatraži PIN ili lozinku, unesi **identifikacijski PIN kartice**.
3. Provjeri je li se otvorila usluga. Na Kosjenki otvaranje obrasca za novu zaporku potvrđuje da je provjera identiteta certifikatom uspjela.

## Ako zapne

- **Firefox ne učitava modul.** Provjeri nalazi li se `CertiliaMiddleware.app` u mapi **Aplikacije / Applications** i usporedi putanju modula s onom iz odjeljka **Dodaj Certilia modul u Firefox**. Nakon nadogradnje Middlewarea zatvori Firefox s **⌘Q** i ponovno ga pokreni.
- **Modul je učitan, ali kartica se ne prikazuje.** Provjeri čitač i karticu u Certilia Clientu. Ako ih Client prikazuje, zatvori ga, ponovno umetni karticu i provjeri popis uređaja u Firefoxu.
- **Kartica se prikazuje, ali usluga ne nudi certifikat.** Otvori novi privatni prozor ili ponovno pokreni Firefox. Na stranici usluge odaberi prijavu karticom i provjeri valjanost identifikacijskog certifikata u Certilia Clientu.
- **Želiš ukloniti modul ili zamijeniti stari unos.** U **Upravljaču uređaja** označi odgovarajući modul Certilia, klikni **Isključi** i potvrdi. Za zamjenu unosa zatim učitaj modul s putanje navedene u odjeljku **Dodaj Certilia modul u Firefox**.
