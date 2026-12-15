# Recorded e2e — onyx-1 (M4)

Everything below was executed against the live testnet, not simulated. Commands
use the local keybase; every RPC call needs a DNS retry (see `TOOLCHAIN.md`).

| Fact | Value |
|---|---|
| chain-id | `onyx-1` |
| RPC | `https://rpc.latest.testnets.gno.land` |
| gnoweb | `https://latest.testnets.gno.land` |
| **Canonical realm** | **[`gno.land/r/nym-deadswitch001/vault`](https://latest.testnets.gno.land/r/nym-deadswitch001/vault)** |
| Demo vault | [`…/vault:1`](https://latest.testnets.gno.land/r/nym-deadswitch001/vault:1) |
| Deployer / owner key | `dmsdeploy` — `g1ku5vp2fayf2mdz509decnlq09fsphnwl4ka7xa` |
| Funder key | `test1` (the well-known gno test key; funding hop only) |
| Deploy height | **1632365**, tx `iYOVdcU8RZt+ht0/FAFU2b5i480acw7iCmnWf3YhBXs=`, gas used 120,086,655 |

## Sequence

1. **Fund the deployer** — `test1` → `dmsdeploy`, 120 GNOT, height 1632285.
2. **Register the namespace** — `gno.land/r/sys/namereg/v0.Register("nym-deadswitch001")`,
   signed by `dmsdeploy`, height 1632288 (gas used 31,518,873; total tx cost
   3,804,500 ugnot: gas fee + 100 ugnot/byte storage). Free registration —
   `registerPrice` is 0 unless governance raised it.
3. **Deploy the package** —

   ```sh
   gnokey maketx addpkg -pkgdir . \
     -pkgpath gno.land/r/nym-deadswitch001/vault \
     -chainid onyx-1 -remote https://rpc.latest.testnets.gno.land \
     -gas-fee 5000000ugnot -gas-wanted 150000000 \
     -insecure-password-stdin dmsdeploy
   ```

   OK at height **1632365**. Home page renders immediately: title, honest
   `No vaults yet`.
4. **Seed the demo vault** — six transactions, all `OK!`, all signed by
   `dmsdeploy` (the vault owner):

   | # | Call | Args | Result |
   |---|---|---|---|
   | 1 | `CreateDefaultVault` | last words | vault id **1** |
   | 2 | `AddHeir` | `1, g1d8u8jz…646xnh, 6000` | 60.00% |
   | 3 | `AddHeir` | `1, g16pyx20…6vxww, 4000` | 40.00% |
   | 4 | `AddGuardian` | `1, g1stawe4…63f4` | quorum 1 of 1 |
   | 5 | `Deposit` | `1` + `20000000ugnot` | balance 20000000 |
   | 6 | `Ping` | `1` | next ping reset to now+90d |

5. **Verify the pages** (fetched as text, not assumed):

   - Home: `**1 vault** — 🟢 1 ping · 🟠 0 aging · 🔴 0 grace · 💀 0 claimable`
     with a row linking `:1`, the owner address, `next ping due in 89d 23h`,
     `20000000 ugnot`.
   - Detail: state 🟢 ping, clock (created/last ping 2026-12-05, next deadline
     2027-03-05), timeline rows bound to their own deadlines (aging 2027-03-05 =
     ping deadline, grace 2027-03-12, claimable 2027-03-19), funds rail,
     guardian pending, both heirs with shares and `waiting` marks.

## Mainnet (gnoland-1) — 2026-12-15

The same package on Gno.land mainnet, deployed 2026-12-14. GPAS passed
23:05:22Z; the package approver oracle enables packages in hourly
**alphabetical batches**, so the realm sat `inert` (gnoweb showed "Not Yet
Enabled") until its queue position was reached — **enabled 2026-12-15
02:04:38 UTC**, verified by both `vm/qpkgmeta_json` and the rendered page.

| Fact | Value |
|---|---|
| chain-id | `gnoland-1` |
| RPC | `https://rpc.gno.land:443` |
| gnoweb | `https://gno.land` |
| **Canonical realm** | **[`gno.land/r/nym-deadswitch001/vault`](https://gno.land/r/nym-deadswitch001/vault)** |
| Demo vault | [`…/vault:1`](https://gno.land/r/nym-deadswitch001/vault:1) |
| Deployer / owner key | `dmsdeploy` — `g1ku5vp2fayf2mdz509decnlq09fsphnwl4ka7xa` |
| Enable height | 2026-12-15 02:04:38 UTC (oracle batch 3) |

Seed sequence, all signed by `dmsdeploy` (balance 38.04 → 2.63 GNOT; the
8 GNOT deposit sits in the vault, not spent):

| # | Call | Height | Result |
|---|---|---|---|
| 1 | `CreateDefaultVault` | 2293492 | vault id **1**, storage 7,345 B |
| 2 | `AddHeir` `1, g1d8u8jz…646xnh, 6000` | 2293499 | 60.00% |
| 3 | `AddHeir` `1, g16pyx20…6vxww, 4000` | 2293500 | 40.00% |
| 4 | `AddGuardian` `1, g1stawe4…63f4` | 2293501 | quorum 1 of 1 |
| 5 | `Deposit` `1` + `8000000ugnot` | 2293529 | balance 8000000 |
| 6 | `Ping` `1` | 2293503 | next ping 2027-03-15 |

Honest artifact: the first `Deposit` attempt (20 GNOT, testnet-style
`-gas-wanted 100000000 -gas-fee 5000000ugnot`) was rejected with
`insufficient coins` — flat fees had already consumed ~26 GNOT, leaving
11.63 GNOT. Retried at 8 GNOT with tighter gas (`-gas-wanted 10000000
-gas-fee 1000000ugnot`) and succeeded. Fee lesson: each call costs ~5.2 GNOT
at testnet-style params on mainnet; the deposit's tighter params cost ~1.1.

Verified after seeding, fetched as text, not assumed:

- `vm/qeval`: `VaultStatus(1)` → `0 (StatePing)`, `GnotBalance(1)` →
  `8000000`, `CheckLiveness(dmsdeploy)` → `true`
- Home: `1 vault — 🟢 1 ping · 🟠 0 aging · 🔴 0 grace · 💀 0 claimable`,
  row `#1 · ping · next ping due in 89d 23h · 8000000 ugnot`
- Detail: clock (created/last ping 2026-12-15 02:08 UTC, next deadline
  2027-03-15), timeline rows bound to their deadlines (aging 2027-03-15,
  grace 2027-03-22, claimable 2027-03-29), funds 8 GNOT, guardian pending,
  both heirs with shares and `waiting` marks

## The first attempt (artifact)

`gno.land/r/nym-deadman001/vault` — deployed at height 1632024 and seeded the
same way. It carries a display-only timeline-label bug (rows shifted one stage),
found by reading the live page, and a non-private package is **immutable**, so
it could not be overwritten. Its nym also could not be renamed (`UpdateName` is
DAO-gated), which is why the canonical deploy lives on a fresh address under
`nym-deadswitch001`. Both realms stay live; only the second one is canonical.

## Reproducing locally

The same six calls run against `gnodev .` (chain-id `dev`,
`-remote 127.0.0.1:26657`) with any key — this is how the flow was proven
before spending testnet gas. Real chains age at 1×: the vault's next ping is
90 days out, so the tiers ahead are read from the **timeline**, not waited for.
