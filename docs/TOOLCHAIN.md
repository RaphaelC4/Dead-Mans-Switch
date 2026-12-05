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

## Probing what is deployed on a network

`gno mod download` fetches a package's **source** from a chain over RPC, which
is also the fastest way to ask "does this exist on testnet?":

```powershell
gno mod download -remote-overrides "gno.land=https://rpc.latest.testnets.gno.land"
```

Three outcomes: exit 0 (live), `package ... is not available` (not on that
chain), or a transient DNS/TLS error worth retrying. Note the mod cache is
keyed by package path only, **not** by network — whichever RPC answers first
wins. For a testnet submission, warm the cache from the testnet RPC first.

Findings for this project (2026-12-05):

| Package | testnet | note |
|---|---|---|
| `gno.land/r/nt/grc20reg/v0` | ✅ | the GRC20 registry the vault's token rail uses |
| `gno.land/r/gnoland/wugnot` | ✅ | wrapped GNOT, exposes `Approve`/`Transfer` — the demo token |
| `gno.land/r/tests/vm/test20` | ❌ | not deployed anywhere; unit tests register their own |
| `gno.land/r/demo/defi/foo20` | ❌ | not deployed to `latest.testnets` |

The GRC20 registry listing is itself a live page —
`https://latest.testnets.gno.land/r/nt/grc20reg/v0` lists every registered
token, which is the authoritative answer to "what can a demo use?".

## Gno gotchas hit in this build

| Symptom | Cause | Fix |
|---|---|---|
| `only the first realm type argument of a crossing function may have name \`cur\`` | `*testing.T` counts as a realm type argument | put `cur realm` first: `func f(cur realm, t *testing.T, ...)` |
| `gno test` reports `runtime error: invalid memory address or nil pointer dereference` at **0:0** with `0 build errors` | passing an `address` where a `string` is wanted — the Gno front end crashes instead of reporting a type error | convert explicitly: `string(addr)` (there is no `.String()`) |
| `ufmt.Sprintf("%d.%02d%%", ...)` prints `40.0%` | `ufmt` drops zero-padding flags (`02`) | pad by hand: `if frac < 10 { "%d.0%d%%" }` |
| an assertion message prints `…%!(NOVERB)` | `uassert` formats its message strings | never let a literal `%` reach a message — assert on `what`, or concatenate `"60" + "0%"` |
| `uassert.Equal` refuses to compare | it can't compare `time.Duration` | compare `int64(d)` |
| PowerShell reports the wrong exit code for `gno test` | `2>&1` alone fakes exit 1 | `$out = gno test . 2>&1 \| Out-String; $LASTEXITCODE` |
| `VM panic: one live vault per owner` on a second `CreateDefaultVault` | realm rule: exactly one *live* vault per owner (deliberate) | build the next demo vault with a fresh key (`dmsowner2` for vault #3) |
| `flag provided but not defined: -send` on `maketx bank send` | this gnokey has **no `bank` level** under `maketx` | `gnokey maketx send -send <amt> -to <addr> … <fromkey>` |
| `flag provided but not defined: -showaddr` | `gnokey show` has no `-showaddr` flag | parse `gnokey list` (`… addr: g1…`) or the `add` output |
| `insufficient account funds; 28931400ugnot < 40000000ugnot` | `test1` holds only ~29 GNOT after the 120 GNOT deployer seed | fund from `dmsdemo` (53.8) or another treasury key |
| `Join-Path : A drive with the name 'gnokey ' does not exist` | PowerShell variables are **case-insensitive** — a local `$out` shadows script-scope `$OUT` | distinct names (`$res`, `$script:OutDir`) |
| PS 5.1 reads a no-BOM UTF-8 `.ps1` as ANSI: smart quotes/`·` garble into parse errors | no BOM on written files | keep `.ps1` files pure ASCII |

## Deploying to onyx-1 (the current testnet)

| Fact | Value |
|---|---|
| chain-id | `onyx-1` |
| RPC | `https://rpc.latest.testnets.gno.land` (the `-remote` flag needs the scheme) |
| gnoweb | `https://latest.testnets.gno.land/r/<ns>/<pkg>` |
| balance query | `gnokey query bank/balances/<addr> -remote https://rpc.latest.testnets.gno.land` (address in the *path*, not `-data`) |

**Namespace authorization is enforced.** Deploying `gno.land/r/dead-mans-switch/vault`
from an unrelated address fails with

```
g1mpg... is not authorized to deploy packages to namespace `dead-mans-switch`
```

Only two shapes are deployable by a normal address:

1. **Personal-address** — `gno.land/r/<your bech32 address>/*`, no registration needed.
2. **Registered name** — `gno.land/r/<name>/*`, where `<name>` is a name *you*
   registered through `gno.land/r/sys/namereg/v0` (`Register(cur, username)`),
   free by default. The verifier (`r/sys/names`) resolves the name through
   `r/sys/users` and requires it to be your **current** name.

namereg's format is fixed: `nym-` + 5–13 lowercase letters + exactly 3 digits,
so a product-named namespace such as `dead-mans-switch` needs a GovDAO grant.
This project registers **`nym-deadswitch001`** and deploys to
`gno.land/r/nym-deadswitch001/vault`.

**A non-private package is immutable.** Redeploying over an existing path fails
with `package already exists: <path>` — only `private = true` realms are
updatable, and privacy would stop other realms from importing this one. So the
*first* deploy must already contain the final code; a fix costs a new path.

**A name cannot be renamed by its owner.** `namereg.Register` refuses a second
name for one address (`username for this address already registered`), and
`r/sys/users.UpdateName` is gated to whitelisted controllers (a GovDAO
proposal). A "fresh nym" therefore means a fresh deployer *address*: create a
new key, fund it, register the name from it. The final realm is deployed by
key `dmsdeploy` (`g1ku5vp2fayf2mdz509decnlq09fsphnwl4ka7xa`), which registered
`nym-deadswitch001` and paid for the package.

**Gas is simulated before broadcast**, and a too-small `-gas-wanted` fails the
*simulation* with `out of gas ... during operation: simulation` even though the
output still prints the events it would have emitted. Size it from the suggested
value the node prints (call it `gas used + 5%`); a first write to a realm costs
tens of millions of gas. Storage fee is separate: **100 ugnot per byte**, added
to `-gas-fee` for the total tx cost.

DNS for `rpc.latest.testnets.gno.land` is intermittently unreachable from this
machine — every command here is worth a retry loop.

## Commands

```powershell
$env:Path = "C:\Program Files\Go\bin;$env:USERPROFILE\go\bin;$env:Path"
gno test -v .     # run the realm test suite
gnodev .          # local chain + gnoweb at localhost:8888
```
