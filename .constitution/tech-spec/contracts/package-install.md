# Source package installation

Use a PiG Package at the repository root. Its `package.json` file names `extensions/pig-litter` under `pi.extensions`. Run `pig package validate PACKAGE_DIR` in verification, with `PACKAGE_DIR` set to the local checkout of the candidate. Install with `pig install PACKAGE_SOURCE`, where `PACKAGE_SOURCE` is the tagged Git source. The first load builds the Go extension with PiG's toolchain support. [PiG 0.8.0 packages](https://github.com/MichaelKinsy/PiG/blob/v0.8.0/docs/site/docs/packages.md) [PiG 0.8.0 toolchain setup](https://github.com/MichaelKinsy/PiG/blob/v0.8.0/docs/site/docs/install-troubleshooting.md)

Use `pig install PACKAGE_SOURCE --validate-only --json` to check build and registration in an isolated profile. Install the same source into that profile and start a separate session to check the installed entry point. Record the tag, host build, tool registration, and command registration.
