# Dead Man's Switch

> An inheritance vault on Gno.land. Keep checking in, and your money stays yours.
> Stop checking in, and it goes to the people you named — not to the void.

**Live on testnet (onyx-1):**
[`gno.land/r/nym-deadswitch001/vault`](https://latest.testnets.gno.land/r/nym-deadswitch001/vault)
· [demo vault #1](https://latest.testnets.gno.land/r/nym-deadswitch001/vault:1)
— 43/43 tests green · Gnome Tavern Hackathon 2026

[Build plan](docs/PLAN.md) · [Test plan](docs/TEST-PLAN.md) ·
[Threat model](docs/THREAT-MODEL.md) · [Recorded e2e](docs/E2E.md) ·
[Toolchain notes](docs/TOOLCHAIN.md)

## What it does

Most crypto inheritance solutions are a spreadsheet and a prayer. Dead Man's Switch
makes the promise enforceable by the chain:

1. **You create a vault** and fund it with GNOT and any registered GRC20 — one pot
   per token, all paid in a single claim.
2. **You check in** — a heartbeat transaction every check-in period (default 90 days).
3. **Miss the window** and the vault ages in public: 🟠 aging → 🔴 grace, then
   💀 claimable by the heirs you registered.
4. **Guardians can confirm** your absence during grace — a quorum opens the vault
   early (after the owner's veto window). They can never move a coin.
5. **Heirs claim** their fixed shares during the claim window. Shares nobody
   claimed don't disappear — the window rolls forward instead of forfeiting.

The clock is visible, not buried in timestamps: the dashboard shows every tier
still ahead with its date and countdown, derived on read from the same state
machine the tests pin down.

## Why it's not just a timeout

- The owner can always revive, veto or withdraw while alive — one transaction.
- Guardians attest, they don't control: no guardian can claim, redirect or hold funds.
- Heirs are fixed at registration with fixed shares — an heir can't front-run another.
- Every state transition has a rejection test (43 of them).

## Repository

| Path | What it is |
|---|---|
| `vault.gno` | The state machine: ping, aging, grace, claimable, cancel |
| `heirs.gno` | Beneficiary registry and share arithmetic |
| `guardians.gno` | Guardian quorum attestation |
| `funds.gno` | GNOT custody, deposits, claims, the rolling window |
| `tokens.gno` | GRC20 rail — one pot per registered token |
| `render.gno` | The gnoweb dashboard (`Render()`) |
| `docs/PLAN.md` | Build plan and scope decisions |
| `docs/TEST-PLAN.md` | Every claim mapped to a test |
| `docs/THREAT-MODEL.md` | Who can do what, and why they can't do worse |
| `docs/E2E.md` | The recorded testnet run, tx by tx |
| `docs/TOOLCHAIN.md` | Windows + onyx-1 command reference and gotchas |

## Development

```sh
gno test .         # 43 tests, the whole state machine
gnodev .           # local chain + gnoweb at localhost:8888
```

Testnet deployment steps, including the namespace rules onyx-1 enforces, are in
[`docs/TOOLCHAIN.md`](docs/TOOLCHAIN.md).

## License

MIT
