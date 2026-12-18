# Contributing

[Hrvatska verzija](CONTRIBUTING_hr.md)

Bug reports, documentation fixes, translations, and focused code changes are welcome.

## Before you start

- Check for an existing report. For a larger change, open an issue to discuss its scope. [GitHub issues](https://github.com/kmihalj/certilia-safari/issues)
- For card or Safari issues, include the macOS and Certilia Middleware versions, reader model, and the step where the problem occurs. Redact personal data from logs and screenshots. Keep PINs, OIBs, and card certificates out of public issues and pull requests.

## Prepare and test a change

1. Fork the repository, branch from `main`, and keep the change focused.
2. Update the English and Croatian guides or interface strings affected by the change.
3. Build the app. If you changed the installer or packaging, build the DMG as well. [Build instructions](README.en.md#build-from-source)

   ```bash
   ./build.sh
   ./package.sh ./dist
   ```

4. For changes to card sign-in, use a test Mac and a card you are authorised to use. Check **Enable Card Sign-In**, client certificate selection in a supported browser, and **Disable Card Sign-In**. Describe which steps you could test and include screenshots for visible changes.

Submit only work you have the right to contribute. Accepted contributions are distributed under the project's [EUPL 1.2 licence](LICENSE).
