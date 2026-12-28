# pontoneer

[![CodeQL](https://github.com/winding-lines/pontoneer/workflows/CodeQL/badge.svg)](https://github.com/winding-lines/pontoneer/actions/workflows/codeql.yml) [![mojoshelf](https://mojoshelf.org/badge/pontoneer.svg)](https://mojoshelf.org/tins/pontoneer) [![mojo nightly](https://mojoshelf.org/badge/pontoneer/nightly.svg)](https://mojoshelf.org/tins/pontoneer)

Mojo library providing mapping, sequence, number protocol and rich comparison
extensions for Python extension modules.

**Full documentation:** https://pontoneer.dev


## Installation

pontoneer is on [Mojo Forge](https://forge.mojolang.org) for macOS (Apple
silicon) and Linux (x86-64 and arm64). It needs Mojo 1.3 and Python 3.14:

```bash
pixi init app -c conda-forge -c https://conda.modular.com/max -c https://forge.mojolang.org && cd app
pixi add "mojo-compiler==1.3.0" "https://forge.mojolang.org::pontoneer"
```

Then build your extension module; Mojo finds pontoneer on its own:

```bash
pixi run mojo build --emit shared-lib my_module.mojo -o my_module.so
```

The [documentation](https://pontoneer.dev/#installation) has the other ways to
install it.

## Development

### Release scripts

**`tools/bump-mojo.sh`** — updates the Mojo compiler version across all entries in `pixi.toml`.

```bash
# Fetch the latest nightly version automatically via pixi search
./tools/bump-mojo.sh

# Or pin to a specific version
./tools/bump-mojo.sh 0.26.3.0.dev2026041020
```

**`tools/tag-release.sh`** — creates and pushes a versioned git tag combining the pontoneer version and the Mojo dev stamp (e.g. `v0.6.4-dev2026041020`). Reads both versions from `pixi.toml` and `pixi.lock` automatically.

```bash
./tools/tag-release.sh
```

Pushing the tag publishes the package to Mojo Forge. The macOS CI jobs wait for
a maintainer's Mac to be started.

## License

Apache License v2.0 with LLVM Exceptilons — see [LICENSE](LICENSE).
