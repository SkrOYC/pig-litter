# Stock PiG platform registration

The [native workflow run](https://github.com/SkrOYC/pig-litter/actions/runs/46798823521) checked out candidate `88b5c2c62fa4eca003c752872eccd2e815d3985e` and passed all four jobs. Each uploaded artifact recorded `verify=success`, `exit_code=0`, and `cleanup_failed=0`.

Each job downloaded its archive from the [PiG 0.8.0 release](https://github.com/MichaelKinsy/PiG/releases/tag/v0.8.0). The checksum matched both the release's `SHA256SUMS` entry and the corresponding Nix pin. `pig version` reported PiG 0.8.0, Go 1.27.4, the expected native platform, and build `73585394f40cde45fd40889db265179ac3c2af99`.

| Native platform | Archive SHA-256 | Job |
| --- | --- | --- |
| linux/amd64 | `e5f4188b193b5b9722039c9cb8378b2dbd62d1aeebaeda1a62589ac1303ef23c` | [Passed](https://github.com/SkrOYC/pig-litter/actions/runs/46798823521/job/143179664872) |
| linux/arm64 | `ec7abf7cd366526cc76ce2c72f4a195e13bde748f9ec9512c5c09965a22f0e84` | [Passed](https://github.com/SkrOYC/pig-litter/actions/runs/46798823521/job/143179664586) |
| darwin/amd64 | `07de5e84dd4cb76b97aae824812b7990dff6e9dc57ac0493940c3ed012dc5881` | [Passed](https://github.com/SkrOYC/pig-litter/actions/runs/46798823521/job/143179664962) |
| darwin/arm64 | `ef01402733d4a9f342114ada300f66161a0ce23abd867e66ec67321341e6a5de` | [Passed](https://github.com/SkrOYC/pig-litter/actions/runs/46798823521/job/143179665099) |

The extension and scripts module graphs both resolved PiG and its extension SDK at `v0.8.0` without replacing either module. The workspace was off. The source runner used the released host's staged SDK with `CGO_ENABLED=0`, and its SDK files matched the Go module. The standalone and registration-probe builds used `CGO_ENABLED=1`. All three builds reported the expected native platform and used no build tags.

Source and standalone validation each registered `pig-litter` with the single command `/pig-litter`. The Piglet loaded the same source extension. Its RPC tool inventory had no Pig Litter or team tools, and its status command returned a registration-only notification. The candidate had no preview patch, source manifest, or generated workspace bridge.

The lead ran `devenv shell -- bash scripts/test-pig-litter.sh` from a clean Linux amd64 checkout of `08ba298b3128df862f41fd04efceb93a4e359aeb`. Tests, race checks, vet, and builds exited successfully. The only intervening product change repaired cleanup in the native workflow script, which that local suite does not invoke. All four jobs in the [initial run](https://github.com/SkrOYC/pig-litter/actions/runs/46797962902) registered successfully and then failed during cleanup. The passing run above verified the repair.
