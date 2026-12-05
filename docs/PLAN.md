# Dead Man's Switch — Build Plan

**Hackathon:** Gnome Tavern Hackathon | Gno.land · deadline **2026-12-18 01:00 UTC**
**Judging:** Technical quality 40% · User appeal 20% · Creativity 20% · Docs & demo 20%
**Required:** testnet deployment link · public repo · genuine Gno realm · README · demo video

## 1. The idea

An inheritance vault on Gno.land. The owner creates a vault, deposits funds, and must
periodically prove they are alive by checking in ("ping"). If the check-in window lapses,
the vault opens and the registered heirs can claim their shares. The owner can always
revive the vault or withdraw everything while alive and active.

## 2. Core design — why heartbeat + guardians

Liveness cannot be observed on-chain without an oracle, so liveness is *declared*:

1. **Heartbeat (primary).** The owner pings every `checkInPeriod` (default 90 days).
   No ping by the deadline → vault enters `Grace`.
2. **Grace window (default 14 days).** Still recoverable: the owner revives with one tx.
   This is the safety valve that makes the design defensible.
3. **Guardian quorum (secondary).** N guardians (default 3, quorum 2) may *attest*
   the owner's death during the grace window, which opens the vault immediately.
   Guardians can never move funds — they only shorten the clock. The owner can
   revoke guardians at any time while active.
4. **Claim window (default 90 days).** Heirs claim their fixed shares; unclaimed
   shares after the window return to... (design decision: see §5 open questions).

**Threat model in one line:** guardians can grief (force a grace period) but cannot
steal; heirs cannot claim before expiry; the owner cannot be locked out while pinging.

## 2b. Creativity upgrades (locked Dec 4)

The pitch: **"a liveness primitive for Gno, with powerless guardians and a
visible aging state"** — not "a timeout contract with extra steps".

1. **Liveness primitive.** Expose `CheckLiveness(addr) → bool` and aging state so
   *other realms* can subscribe to a liveness signal (a lending realm halting when
   its borrower goes dark, seats transferring, keys handing over). Feeds both the
   creativity score and the retention judging ("has anything built on top of it?").
2. **Urgency decay instead of a binary timeout.**
   `GREEN` (pinged) → `AMBER` (one cycle missed, vault visibly aging, heirs notified)
   → `RED` (grace open, guardians may attest, owner one-tx revive) → `CLAIMABLE`.
   Rendered as a colored countdown on gnoweb.
3. **Guardians that are legally powerless.** Guardians may only move the clock
   *backward* (shorten to grace) — never shares, heirs, funds or claims. Even after
   quorum the owner holds a veto window during grace. README documents this as an
   `actor × action` allow/deny table.
4. **Last words.** A farewell message written at creation, displayed when an heir
   claims. Honest caveat in the threat model: Gno realm state is publicly queryable,
   so the message is *revealed, not secret* — stated plainly, never sold as encryption.

Cut first if the schedule slips: vault policy presets (5).

```
   PINGED (GREEN)          one cycle missed          grace opens / owner revives
        │                       │                           │
        │ no ping by deadline   │                           │ guardian quorum
        ▼                       ▼                           ▼ (owner veto window)
   AGING (AMBER) ─────────► GRACE (RED) ──────────► CLAIMABLE
                                ▲                        │
                                │ Revive() (owner)       │ per-heir Claim()
        Cancel+Withdraw (owner) │                        ▼
        ◄───────────────────────┴────────────────── CLOSED
```

States: `Ping`ed → `Aging` → `Grace` → `Claimable` → `Closed` (+ owner `Cancelled`).

The timeout engine: no `Ping()` by the deadline advances the state one rung each
time. Guardians can *skip rungs* (Aging/Grace → fast-forward) but never change
shares, heirs or balances. Owner can always fall back a rung via `Revive()`
while not `Claimable`.

## 4. Repo layout

```
hackathon-2026/
└── dead-mans-switch/
    ├── gnomod.toml
    ├── vault.gno          # state machine: ping / aging / grace / claimable / cancel
    │                      #   + last words, derived deadlines, liveness query
    ├── heirs.gno          # beneficiary registry + share math
    ├── guardians.gno      # quorum attestation (clock only, never funds)
    ├── funds.gno          # GNOT custody, deposits, claims, rolling claim window
    ├── tokens.gno         # GRC20 rail — one pot per registered token
    ├── render.gno         # Render() → gnoweb dashboard: tally, countdown, timeline
    ├── *_test.gno         # 43 tests: every transition + every rejection + the page
    ├── docs/
    │   ├── PLAN.md          # this file
    │   ├── TEST-PLAN.md     # every threat-model row mapped to a test
    │   ├── THREAT-MODEL.md  # actor × action allow/deny table
    │   ├── E2E.md           # recorded testnet run, tx by tx
    │   └── TOOLCHAIN.md     # Windows + onyx-1 command reference
    ├── frontend/          # optional static UI (only after core is solid)
    └── README.md          # submission README (scored 20%)
```

## 5. Milestones (14 days: Dec 4 → Dec 18)

| # | Days | Deliverable |
|---|------|-------------|
| M0 | Dec 4 | Go + gno toolchain installed, repo scaffolded, first commit ✅ |
| M1 | Dec 5–6 | Core realm: vault lifecycle, ping/grace/claimable, unit tests green ✅ |
| M2 | Dec 7–8 | Heirs + guardians + funds, full state-machine test matrix ✅ |
| M3 | Dec 9–10 | `Render()` dashboard on gnoweb, local e2e via gnodev ✅ |
| M4 | Dec 11–12 | **Testnet deployment**, faucet run, recorded e2e run ✅ *live at `gno.land/r/nym-deadswitch001/vault`, record in `docs/E2E.md`* |
| M5 | Dec 13–14 | Polish, README + threat model, demo video shot |
| M6 | Dec 15–16 | Buffer, submission written, submit (2 days early) |

Custom static frontend is M5+ only if M1–M4 land on schedule.

## 6. Scope decisions (made Dec 4)

- **Vault holds GNOT + any registered GRC20.** GNOT is the primary rail; the
  token rail is generic — one pot per registered token — and the tests register
  two of them to prove the rails stay separate.
- **Guardians in v1.** Quorum attestation is the creativity differentiator —
  guardians shorten the clock, never touch funds.
- **Unclaimed shares extend.** A claim window that expires with unclaimed shares
  re-opens (rolls forward) rather than forfeiting — no one loses an inheritance
  to a missed deadline.
- **Namespace:** `gno.land/r/nym-deadswitch001/vault`

  onyx-1 only deploys to namespaces the creator is authorized for: their own
  address, or a name they registered through `r/sys/namereg/v0`, whose format is
  fixed at `nym-[a-z]{5,13}<3 digits>`. `gno.land/r/dead-mans-switch/*` would
  need a GovDAO namespace grant, which cannot be relied on inside the deadline,
  so the realm is registered as a nym (free, one transaction, ours).
  See `docs/TOOLCHAIN.md` for the error and the rule.

  Two onyx-1 constraints shape the final link. A non-private package is
  **immutable** (`package already exists` on redeploy), so the deployable copy
  must contain the final code — and the first attempt
  (`nym-deadman001`, with a display-only timeline-label bug found afterwards)
  cannot be overwritten. A nym also cannot be renamed by its owner
  (`UpdateName` is DAO-only), so the final nym lives on a fresh deployer
  address: **`nym-deadswitch001`** → `gno.land/r/nym-deadswitch001/vault`,
  deployed by key `dmsdeploy`. The `nym-deadman001` realm stays live as the
  artifact of the first attempt.
- **Defaults:** 90d check-in / 14d grace / 90d claim window, overridable at creation
  within hard bounds. Tests need injectable time (`TimeNow` indirection) so the
  full lifecycle runs in seconds.
