# asdf-vacuum

asdf plugin for [vacuum](https://github.com/daveshanley/vacuum), the OpenAPI,
AsyncAPI, and JSON Schema linter.

## Install

```bash
asdf plugin add vacuum https://github.com/kokjinsam/asdf-vacuum.git
asdf install vacuum 0.29.9
```

Then select a version in `.tool-versions`:

```text
vacuum 0.29.9
```

## Commands

The plugin installs this asdf shim:

```text
vacuum
```

## Notes

The plugin downloads official release archives from
`daveshanley/vacuum` and verifies them against the upstream
`checksums.txt` file.

Supported release assets:

- macOS arm64 and x86_64
- Linux arm64, x86_64, and i386
- Windows arm64, x86_64, and i386

Required tools:

- `curl`
- `git`
- `tar`
- `sha256sum` or `shasum`
