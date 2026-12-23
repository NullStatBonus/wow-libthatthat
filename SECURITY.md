# Security Policy

## Supported versions

Only the latest minor release of `LibThatThat-1.0` (currently `1.0.20`, LibStub minor `20`) is supported. Earlier minors are not patched in place; fixes ship in a new integer minor.

## Reporting a vulnerability

Report suspected vulnerabilities through **GitHub private vulnerability reporting** on this repository's **Security** tab (`Security` → `Advisories` → `Report a vulnerability`, or <https://github.com/NullStatBonus/wow-libthatthat/security/advisories/new>).

Do **not** open a public GitHub issue for a security vulnerability.

Include:
- Affected component or file path
- Minimal reproduction steps or proof of concept
- Affected LTT minor, client version (if applicable), or tool/workflow version

This is a volunteer-maintained project; no specific response-time commitment is made.

## Scope

In scope:
- The embedded Lua library (`LibThatThat-1.0.lua`)
- Packaging, scaffolding, and verification scripts under `tools/`
- Repository CI workflows and checksum verification (`SHA256SUMS`)

Out of scope:
- Third-party host addons that embed LibThatThat
- The World of Warcraft game client itself
- Upstream third-party libraries (such as Ace3 or Foundry); report issues in those projects upstream
