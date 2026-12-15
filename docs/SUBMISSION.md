# Submission draft — DoraHacks (M6)

Form fields for [dorahacks.io/hackathon/gnome-tavern](https://dorahacks.io/hackathon/gnome-tavern).
Copy-paste blocks first, checklist last. Project name: **Dead Man's Switch**
(no "Gno" prefix, no official-connection branding — rule satisfied).

## Short description (the one-liner field)

```
An inheritance vault on Gno.land that must be kept alive: miss your check-in and it ages in public — 🟢 ping, 🟠 aging, 🔴 grace — until your heirs claim. Guardians can shorten the clock; nobody but the owner can touch the money.
```

## Longer description (README / detail field)

### The problem

Self-custody solved "not your keys, not your coins" — and created
"not your keys, not your inheritance." The person holding life-changing money
in a wallet only they can access can die, disappear, or lose capacity at any
moment, and everyone downstream is helpless: heirs have no key, no on-chain
way in, and no company to call. Existing fixes all fail somehow — custodial
wills hand a third party your keys, written seed instructions leak and go
stale, and DIY dead-man contracts are silent binary timeouts: one missed
deadline and everything is gone, with no visibility and no revocation.

Dead Man's Switch makes the owner's *absence* the trigger — enforced by the
chain, not by a company.

### How it works (the approach, concisely)

One realm, one visible clock. You create a vault, name your heirs and their
shares, and fund it with GNOT plus any registered GRC20 (one isolated pot per
token). From then on you check in — a heartbeat transaction every 90 days.
Miss it and the vault ages in public through four tiers the chain committed
to at creation — 🟢 ping → 🟠 aging → 🔴 grace → 💀 claimable — each with a
date and a countdown rendered on-chain. Ping at any point and the vault
revives in one transaction. When the window opens, heirs claim their fixed
share in one transaction, every token rail at once.

Two properties are structural, not policy: **guardians can attest your
absence and shorten the clock, but can never move a coin** (the owner keeps a
veto window first), and **unclaimed shares re-open the window instead of
forfeiting** — nobody loses an inheritance to a missed deadline. There is no
server and no admin panel: the dashboard is rendered by the realm itself,
and every state can be queried straight from the chain.

### Key features — what users can do

- **Create a vault** with their own check-in, aging, grace, and claim windows
- **Name heirs** with fixed percentage shares (basis points, enforced at claim)
- **Fund it** with GNOT and any on-chain-registered GRC20 — one isolated pot
  per token, conservation checked per rail
- **Ping / revive** from any pre-terminal state in a single transaction
- **Cancel and withdraw everything** while alive — no lock-in, ever
- **Watch a public dashboard**: state dot, human countdowns, the full deadline
  timeline, guardian attestations, heir shares — all rendered on-chain
- **Guardians attest by quorum**: power over the clock, zero over the money
- **Heirs claim once**: all tokens, one transaction — late is fine
- **Builders import the liveness primitive** (`CheckLiveness`, `VaultStatus`,
  `Urgency`): lending that halts when a borrower goes dark, seats and keys
  that transfer on their own — one function call
- **Anyone can verify without a frontend**: ask the chain directly via
  `vm/qeval` — no server, no account system, nothing to hack

Tests: 43/43 green, every transition and every rejection. The whole lifecycle
runs under an injected clock because real chains age at 1x — and the video
says that out loud instead of faking a state.

## Links

| Field | Value |
|---|---|
| **Mainnet deployment link** | `https://gno.land/r/nym-deadswitch001/vault` |
| **Mainnet realm path** | `gno.land/r/nym-deadswitch001/vault` |
| Mainnet demo vault | `https://gno.land/r/nym-deadswitch001/vault:1` (8 GNOT, ping until 2027-03-15) |
| Testnet deployment link | `https://latest.testnets.gno.land/r/nym-deadswitch001/vault` |
| Testnet demo vault | `https://latest.testnets.gno.land/r/nym-deadswitch001/vault:1` |
| Repository | `https://github.com/RaphaelC4/Dead-Mans-Switch` (public) |
| Demo video | `https://youtu.be/27-fGSGdQ_Y` (3:09, uploaded 2026-12-05; English subtitles burned in + attached CC) |

## How this maps to the judging criteria

- **Technical quality (40%):** 43/43 tests covering every transition and
  rejection (`TEST-PLAN.md` maps each threat-model row to a test); immutable
  on-chain package at a registered namespace; GNOT + GRC20 rails with
  per-pot conservation.
- **User appeal (20%):** the gnoweb dashboard — state dots, human countdowns,
  an honest tier timeline, guardian attestation marks, heir shares — plus the
  demo video (`DEMO.md`).
- **Creativity (20%):** the liveness primitive other realms can import,
  legally-powerless guardians with a quorum + veto design, a rolling claim
  window that never forfeits, and a publicly visible aging state instead of a
  binary timeout.
- **Docs & demo (20%):** README, PLAN (scope decisions, including the namespace
  workaround), THREAT-MODEL (actor × action table), TEST-PLAN (43-case matrix),
  E2E (recorded tx-by-tx run), TOOLCHAIN (reproducible onyx-1 commands),
  DEMO (shot list).

## Checklist before clicking Submit

- [x] **Live on Gno.land mainnet (gnoland-1)** — `gno.land/r/nym-deadswitch001/vault`
      enabled 2026-12-15 02:04 UTC after passing GPAS; demo vault #1 seeded
      and verified (state `ping`, 8 GNOT, liveness `true`)
- [x] Live on Gno.land testnet (onyx-1), deployment link works
- [x] Genuine Gno component (realm, 6 source files + 6 test files)
- [x] README explains what it does and how to use it
- [x] Short description written (above)
- [x] **Public repository** — `https://github.com/RaphaelC4/Dead-Mans-Switch`
      pushed 2026-12-05 (default branch `master`, public, every commit
      pushed, remote HEAD verified identical to local HEAD)
- [x] **Demo video** recorded: `docs/media/deadmanswitch-demo.mp4`
      (3:09, 1080p, narrated, 7 scenes, every on-chain claim real)
      — **subtitles burned into every frame** (always visible, opaque
      box in the video's own palette) plus sidecar
      `deadmanswitch-demo.srt` / `.vtt` (40 cues, timed from the real
      narration pauses via silence detection). Attach the SRT on upload
      for toggleable CC — with burned-in text, viewers who enable CC
      can turn it off again instead of seeing it twice.
- [x] **Video uploaded** — `https://youtu.be/27-fGSGdQ_Y`
      (verified live 2026-12-05; the repo file above is the master copy)
- [x] Name check: no "Gno" prefix ✓ · no official-connection branding ✓
- [x] Final read-through of README as it will appear on GitHub (2026-12-05:
      mermaid state diagram valid syntax, all 9 doc links resolve,
      video + narration + vault #3 linked)

## One-paragraph pitch (for chat/Discord when sharing)

```
Built Dead Man's Switch for Gnome Tavern — an inheritance vault on Gno that
must be kept alive. Ping every 90 days or it visibly ages through four tiers
until your heirs can claim; guardians can only shorten the clock, never touch
a coin, and unclaimed shares re-open the window instead of forfeiting. Ships
with a liveness primitive other realms can import, 43 green tests, and an
on-chain dashboard that shows every deadline ahead of you. Live on mainnet:
https://gno.land/r/nym-deadswitch001/vault
```
