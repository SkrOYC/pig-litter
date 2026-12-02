# Collaboration verification

This checkout verifies that Pig Litter registers on stock PiG 0.8.0. The check validates the source extension and standalone executable, then loads the source through the Piglet. It confirms that the extension registers one status command and zero agent tools.

To reproduce the registration check locally, follow the verification steps in the README. [Verify the checkout](../README.md#verify-the-checkout)

The native platform results cover registration on Linux and macOS, each on x64 and arm64. The record includes the host build, archive checksums, and SDK versions. [Stock PiG platform registration](../.constitution/evidence/PL-A003/registration.md)

The architecture flow describes the collaboration design. [Run a constrained tree on an unmodified host](../.constitution/architecture/flows/run-constrained-orchestration.md)
