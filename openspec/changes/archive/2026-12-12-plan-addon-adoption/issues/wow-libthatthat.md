# Release LibThatThat-1.0 and track independent addon adoption

Give each addon session an immutable dependency and a visible acceptance target. KeepThat leads with settings. The diagnostics-only pilot did not change settings.

## Release prerequisites
- [ ] Confirm the canonical repository and owner-approved redistribution terms for the original code. Document LibStub provenance and preserve credits. No distribution until terms are settled.
- [ ] Review the minor 2 candidate. Record release tag, full Git commit, SHA-256 per shipped file, license and changelog. Publish the tag, checksums, embedding instructions, preview.html and RETROFIT.md with permanent links here. A LibStub minor alone cannot identify the source commit.
- [ ] Ship embedded Lua only. Load LibStub first, then LibThatThat-1.0, then consumer code. Demonstrate independent Vanilla and Camelot installs with direct TOCs and XML, mixed revisions in both orders, live upgrades and separate majors. Preserve compatible APIs within major 1.
- [ ] Document ApplySurface, NewMove and NewCopyWindow including failure paths. Keep settings, data, profiles, commands, game behavior and rendering decisions in each host. Promote only repeated, measured needs after reviewing KeepThat.
- [ ] Require About and diagnostic exports to distinguish embedded and active LibThatThat and Ace3 module versions, status and known revision. Verify with an older embed and a newer active minor.
- [ ] Attach OpenSpec validation, standard tests, packaging checks, offline fixture results when available and independent Conftest mutation evidence. Record live client gaps separately.

## Adoption
Track KeepThat first, then Closest Vendor, Don’t Do That and SellThat. Each addon gets an independent PR and release. Record the adopted pin, screenshots, tests, net host code change, package overhead and rollback result per PR. CheckThat stays deferred.
