# Support

## Where to get help

- **Documentation**: Start with the [Documentation Hub](docs/index.md), [Getting Started](docs/guide/getting-started.md), and [Troubleshooting](docs/TOOLING.md#troubleshooting).
- **Bugs and feature requests**: Open an issue on [GitHub Issues](https://github.com/NullStatBonus/wow-libthatthat/issues). For bugs, include the output of `lib.VersionReport(ns.LibThatThatPins)` so both embedded and active library versions are clear.
- **Security vulnerabilities**: Follow [SECURITY.md](SECURITY.md) and use GitHub private vulnerability reporting instead of a public issue.

## Compatibility policy

- **Minor versions**: Integer minors on `LibThatThat-1.0` only add compatible capabilities. Existing dot calls, return values, and active controllers keep working.
- **Breaking changes**: Breaking API changes require a new major version.
- **Supported game clients**: Classic Era (`11509`) and WoW Forever (`16001`).
- **LibStub version resolution**: Across all enabled addons, the highest integer minor wins in `LibStub`. When two addons ship the same minor, the first loaded wins. Resolve capabilities at use time with `ns.LTTProvider(minMinor, ...)` and degrade safely if an older copy is active.
