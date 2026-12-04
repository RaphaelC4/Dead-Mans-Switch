# Toolchain notes

How this project is built on Windows, and the one patch it needed.

## Installed

| Tool | Version | Path |
|---|---|---|
| Go | 1.27.4 | `C:\Program Files\Go` |
| `gno` | develop (built from source) | `%USERPROFILE%\go\bin` |
| `gnokey` | develop (built from source) | `%USERPROFILE%\go\bin` |
| `gnodev` | develop (built from source) | `%USERPROFILE%\go\bin` |
| `gnoweb` | built from source | `%USERPROFILE%\go\bin` |

Source checkout: `%USERPROFILE%\.gno\src\gno` (shallow clone of `gnolang/gno`).

The official one-line installer (`misc/install.sh`) supports Linux and macOS only;
on Windows the documented alternative is WSL. We build from source instead:

```powershell
git clone --depth 1 https://github.com/gnolang/gno.git $env:USERPROFILE\.gno\src\gno
cd $env:USERPROFILE\.gno\src\gno
go install ./gnovm/cmd/gno ./gno.land/cmd/gnokey ./gno.land/cmd/gnoweb
cd contribs\gnodev ; go install .
```

## The Windows path patch

`gno mod download` failed on Windows with:

```
get rpc url for pkg path "gno.land\\p\\nt\\avl\\v0": bad pkg path
```

**Cause:** `gnovm/pkg/packages/load_matches.go` derived the package path from the
module cache directory with `filepath.Rel`, which returns *backslash-separated*
paths on Windows, then handed it to a fetcher that splits on `/`.

**Fix applied locally** (file: `~\.gno\src\gno\gnovm\pkg\packages\load_matches.go`):

```go
pkgPath, err := filepath.Rel(modCachePath, pkg.Dir)
// ...
pkgPath = filepath.ToSlash(pkgPath)   // <- added
pkg.ImportPath = pkgPath
```

Then rebuild: `go install ./gnovm/cmd/gno`.

This is an upstream bug, not project code — worth reporting to
`gnolang/gno` as a Windows issue after the hackathon.

## Dependencies

`gno.land/p/...` packages are fetched over RPC (`rpc.gno.land:443`) into
`%APPDATA%\gno\pkg\mod\`. The fetch is DNS-flaky behind some networks, so
retry `gno mod download` — it resumes, and cached packages are marked under
`pkg\mod\.markers\`.

## Commands

```powershell
$env:Path = "C:\Program Files\Go\bin;$env:USERPROFILE\go\bin;$env:Path"
gno test -v .     # run the realm test suite
gnodev .          # local chain + gnoweb at localhost:8888
```
