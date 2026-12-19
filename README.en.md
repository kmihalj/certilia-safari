# Certilia for Safari

[Croatian version - Hrvatska verzija](README.hr.md)

Use the identification certificate on a Certilia Gen2 card to sign in to websites on macOS in **Safari, Google Chrome, and Microsoft Edge**. Certilia Middleware communicates with the card, and CryptoTokenKit makes the identity available through macOS. Enable card sign-in once for all three browsers. The private key stays on the card.

**Firefox** can use the official AKD Certilia Middleware directly. Certilia for Safari is not required. [Card sign-in in Firefox – step by step](docs/firefox_en.md)

## Latest release

[Certilia for Safari 0.1.5](https://github.com/kmihalj/certilia-safari/releases/tag/v0.1.5) · [Download the DMG for Apple Silicon](https://github.com/kmihalj/certilia-safari/releases/download/v0.1.5/Certilia-for-Safari-0.1.5-arm64.dmg)

![Certilia for Safari About window](docs/screenshots/about-en.png)

## Requirements

- An Apple Silicon Mac with macOS 26 or later. This release was tested on macOS 27.2.1 with Certilia Middleware 3.9.14.
- An activated Certilia Gen2 card with an ECDSA P-384 identification certificate and a compatible USB card reader.
- The official Certilia Middleware installed in **Applications**. [Certilia downloads](https://www.certilia.com/preuzimanja)

## Installation

**First launch.** This preview is ad hoc signed, without an Apple Developer ID signature or notarization. If macOS blocks first launch, verify that you downloaded the DMG from this project's release page. Then approve the app in **System Settings → Privacy & Security → Open Anyway**. [Apple's instructions for approving one app](https://support.apple.com/en-us/102445)

1. Download the DMG from the [Latest release](#latest-release) section.
2. If you are updating an installed copy, first choose **Quit Certilia for Safari** from the app menu or the card icon's menu. Then open the `.dmg`, drag **Certilia for Safari** into **Applications**, and choose **Replace**.
3. Open **Certilia for Safari** from **Applications**. The app checks whether it can load AKD Certilia Middleware. You can leave the Certilia Client window closed.
4. Connect your reader, insert your card and click **Enable Card Sign-In**. Once the app confirms the card is ready for sign-in, you can close the window. Repeat this step if you replace the card or renew its certificate.

## Menu bar

While the app is running, the card icon in the macOS menu bar offers **Open Window**, **Enable Card Sign-In**, **Disable Card Sign-In**, **About**, and **Quit Certilia for Safari**. Closing the window leaves the app available from the icon. Choosing **Quit Certilia for Safari** exits the app and preserves your card configuration.

If Finder reports that an older copy is in use, finish any sign-in currently underway and quit the app with **⌘Q**. If Finder still reports that the copy is in use, stop the `CertiliaCTK` process in **Activity Monitor**, then retry replacing the app from the DMG.

## App language

The app follows the Croatian or English language preference in macOS. To set the language for this app alone, add **Certilia for Safari** under **System Settings → General → Language & Region → Applications**, choose a language, and reopen the app. [Apple's instructions for choosing an app language](https://support.apple.com/guide/mac-help/change-the-system-language-mh26684/mac)

## Signing in

1. Keep the card inserted and open the service in Safari, Chrome, or Edge. On Kosjenka, click **Autentikacija putem certifikata**. In Croatia's e-Građani system, select the appropriate Certilia credential and then **Certilia kartica**. [Kosjenka](https://kosjenka.srce.hr/ldap/user/zaporka-x509-form) · [gov.hr](https://gov.hr/)
2. When the browser asks for a certificate, choose the Certilia identification certificate and confirm your choice.
3. Enter the card's **identification PIN** in the macOS dialog. The field may be labelled **Password**. The service may request more than one signature, in which case macOS can prompt more than once.
4. On Kosjenka, reaching the new-password form confirms that certificate authentication worked.

## If the browser does not offer a certificate

- Check that Certilia Client can see the card. Leave one supported card inserted and click **Enable Card Sign-In** again.
- Try a fresh private window or quit and reopen the browser. If the app says macOS has not loaded the extension, check **Smart Card Readers** under **System Settings → General → Login Items & Extensions**. [Apple's extension settings guide](https://support.apple.com/en-euro/guide/mac-help/mtusr003/27/mac/27)

## Uninstalling

Click **Disable Card Sign-In** in the app, quit it and move it to Trash. This removes the extension's configuration for your macOS user account. You can continue to use Certilia Middleware.

## Build from source

Use an Apple Silicon Mac with macOS 26 or later, Xcode, and Homebrew.

```bash
brew install p11-kit pkgconf
./build.sh
```

The build prints the path to the locally signed app. Move it to Applications and open it there. To build the disk image and its SHA-256 checksum, run `./package.sh ./dist`.

## Contributing and licence

Read the [contribution guide](CONTRIBUTING.md) or support the project through [GitHub Sponsors](https://github.com/sponsors/kmihalj).

Copyright © 2026 Krešimir Mihalj. Licensed under the [EUPL 1.2](LICENSE). AKD distributes Certilia Middleware under its own terms.
