# Sign in with a Certilia card in Firefox on macOS

[Croatian version - Hrvatska verzija](firefox_hr.md)

**Certilia for Safari is not required for Firefox.** Firefox can load the PKCS#11 module supplied with the official AKD Certilia Middleware directly. This guide complements the [instructions for Safari, Chrome, and Edge](../README.en.md) and shows how to set up card sign-in in Firefox. If Firefox already offers your certificate and you can sign in, you can skip the module setup.

## 1. Prepare your card and install the middleware

1. Download **Certilia Middleware** for macOS from Certilia. Open the downloaded `.dmg`, run the installer for your Mac, and complete the installation. If two packages are offered, choose Apple Silicon or Intel according to your Mac's processor. [Official AKD Certilia Middleware downloads](https://www.certilia.com/preuzimanja)
2. Connect a compatible reader and insert an activated Certilia card with a valid identification certificate.
3. Open **Certilia Client** and check that it displays your card. Have the card's identification PIN ready.

## 2. Add the Certilia module to Firefox

1. Open the Firefox profile you normally use. Type `about:preferences#privacy` in the address bar and press Return. This opens **Privacy and security**.
2. Under **Connection and software security**, select **Advanced settings**. Under **Certificates**, choose **Manage security devices**. In older Firefox versions, **Certificates** is on the **Privacy & Security** page and the button may be labelled **Security Devices**. [Mozilla's guide to Firefox PKCS#11 module settings](https://developer.mozilla.org/en-US/docs/Mozilla/Add-ons/WebExtensions/API/pkcs11#using_the_firefox_preferences_dialog_to_install_pkcs_11_modules)

   ![Manage security devices button in the Certificates section](screenshots/firefox-security-devices-en.png)

3. In **Device Manager**, check the list of modules. If a module with the path below is already listed, proceed to testing sign-in. Otherwise, click **Load**.
4. Enter `Certilia` in **Module Name**. Paste the full path into **Module filename**. [AKD's Firefox manual in Croatian (PDF)](https://www.certilia.com/uploads/Certilia_Middleware_Upute_za_Firefox_HR_1_3_fe6aef6974.pdf)

   ```text
   /Applications/CertiliaMiddleware.app/Contents/pkcs11/libCertiliaPkcs11.dylib
   ```

   ![Load PKCS#11 Device Driver dialog with the Certilia module name and filename entered](screenshots/firefox-load-module-en.png)

5. Click **OK**. Expand **Certilia** in the list and check that the reader or card appears. Firefox saves the module in that profile.

   ![The loaded Certilia module selected in Device Manager](screenshots/firefox-device-manager-en.png)

## 3. Test card sign-in

1. Leave the card in the reader and open a service that accepts Certilia card sign-in. In Croatia's e-Građani system, choose the appropriate Certilia credential and then **Certilia kartica**. On Kosjenka, choose **Autentikacija putem certifikata** (Certificate authentication). [gov.hr](https://gov.hr/) · [Kosjenka](https://kosjenka.srce.hr/ldap/user/zaporka-x509-form)
2. If Firefox prompts you to choose a certificate, select the card's **identification certificate**. When the Certilia security device prompts for a PIN or password, enter the card's **identification PIN**.
3. Check that the service opens. On Kosjenka, reaching the new-password form confirms that certificate authentication succeeded.

## Troubleshooting

- **Firefox cannot load the module.** Confirm that `CertiliaMiddleware.app` is in **Applications** and compare the module path with the one in **Add the Certilia module to Firefox**. After updating the middleware, quit Firefox with **⌘Q** and reopen it.
- **The module is loaded and the card is missing.** Check the reader and card in Certilia Client. If they appear there, close the client, reinsert the card, and check Firefox's device list again.
- **The card is visible and the service offers no certificate.** Open a new private window or restart Firefox. Select the service's card sign-in option and check the identification certificate's validity in Certilia Client.
- **To remove the module or replace an old entry.** Select the relevant Certilia module in **Device Manager**, click **Unload**, and confirm. To replace the entry, load the module from the path in **Add the Certilia module to Firefox**.
