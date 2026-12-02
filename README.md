# Pig Litter

Pig Litter is a Go extension for stock PiG 0.8.0. This checkout provides one status command, `/pig-litter`, and registers zero agent tools.

## Set up the development environment

Install Nix and devenv, then run the commands in this guide from the repository root. The development environment supplies the PiG 0.8.0 release binary and Go 1.27.4 with C interoperability (cgo) enabled. The extension uses the matching PiG Go SDK 0.8.0. [PiG 0.8.0 release notes](https://github.com/MichaelKinsy/PiG/releases/tag/v0.8.0)

To check the host and Go versions, run the following commands.

```sh
devenv shell -- pig version
devenv shell -- go version
```

## Load Pig Litter

Use one of the following methods to start PiG with Pig Litter. In the PiG prompt, enter `/pig-litter`. PiG displays a notification that Pig Litter is loaded.

### Load the source extension

PiG builds the extension on first load using the dependencies pinned in the extension's Go module.

```sh
devenv shell -- pig -e ./extensions/pig-litter
```

### Load the Piglet

The repository Piglet selects the same source extension. [Piglet manifest](piglet.yaml)

```sh
devenv shell -- pig --piglet ./piglet.yaml
```

### Build and load the standalone extension

The build script writes the executable to `extensions/pig-litter/dist/pig-litter`. PiG starts this executable when you select it with `-e`.

```sh
devenv shell -- bash scripts/build-pig-litter.sh
devenv shell -- pig -e ./extensions/pig-litter/dist/pig-litter
```

## Verify the checkout

To run the Go tests, race checks, vet, and builds for both repository modules, run the test script.

```sh
devenv shell -- bash scripts/test-pig-litter.sh
```

To check registration against the released host, run the registration check. It uses an isolated PiG profile and needs no provider credentials. It validates the source and standalone forms, then loads the Piglet and invokes `/pig-litter`.

```sh
devenv shell -- bash scripts/check-pig-extension.sh --registration-only
```

The native platform workflow runs the registration check on Linux and macOS, each on x64 and arm64. [Collaboration verification](docs/collaboration-parity.md)

## License

Licensed under the [Apache License 2.0](LICENSE).
