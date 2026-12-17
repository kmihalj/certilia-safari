# Certilia for Safari

This independent macOS utility lets Safari use the identification certificate on a Certilia Gen2 card. It uses CryptoTokenKit and the locally installed Certilia Middleware. The private key stays on the card.

- [Upute za instalaciju i korištenje](README.hr.md)
- [Installation and use](README.en.md)
- [GitHub releases](https://github.com/kmihalj/certilia-safari/releases)

## Build from source

Use an Apple Silicon Mac with macOS 26 or later, Xcode or the Command Line Tools, and Homebrew.

```bash
brew install p11-kit pkgconf
./build.sh
```

The build prints the path to the locally signed app. Move it to Applications and open it there. To build the disk image and its SHA-256 checksum, run `./package.sh ./dist`. Certilia Middleware is required at runtime and is available separately. [Official Certilia downloads](https://www.certilia.com/preuzimanja)

## Contributing and licence

Read the [contribution guide](CONTRIBUTING.md) or [upute za doprinos](CONTRIBUTING_hr.md). Support the project through [GitHub Sponsors](https://github.com/sponsors/kmihalj).

Copyright © 2026 Krešimir Mihalj. Licensed under the [EUPL 1.2](LICENSE). The separately installed Certilia Middleware is provided by AKD under its own terms.
