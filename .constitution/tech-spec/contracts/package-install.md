# Source package installation

Use a PiG Package at the repository root. Its `package.json` file names `extensions/pig-litter` under `pi.extensions`. The first load builds the Go extension with PiG's toolchain support. [PiG 0.8.0 packages](https://github.com/MichaelKinsy/PiG/blob/v0.8.0/docs/site/docs/packages.md) [PiG 0.8.0 toolchain setup](https://github.com/MichaelKinsy/PiG/blob/v0.8.0/docs/site/docs/install-troubleshooting.md)

For a pull request, set `PACKAGE_DIR` and `PACKAGE_SOURCE` to the exact local candidate checkout. For release installation, set `PACKAGE_DIR` to the checked-out release revision and `PACKAGE_SOURCE` to its immutable Git tag. Run `pig package validate PACKAGE_DIR` and `pig install PACKAGE_SOURCE --validate-only --json` in an isolated profile. Install that same source with `pig install PACKAGE_SOURCE` and start a separate session. Record the candidate commit, source, host build, and tool and command registration. [PiG 0.8.0 command line](https://github.com/MichaelKinsy/PiG/blob/v0.8.0/docs/site/docs/cli.md)

Add `package.json` to the constitution's checked surface globs when creating the manifest. Verify that the glossary check finds the file. [Constitution surface globs](../../constitution.yaml#L8-L14)
