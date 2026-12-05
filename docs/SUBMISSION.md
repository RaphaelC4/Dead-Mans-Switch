# Submission draft — DoraHacks (M6)

Form fields for [dorahacks.io/hackathon/gnome-tavern](https://dorahacks.io/hackathon/gnome-tavern).
Copy-paste blocks first, checklist last. Project name: **Dead Man's Switch**
(no "Gno" prefix, no official-connection branding — rule satisfied).

## Short description (the one-liner field)

```
An inheritance vault on Gno.land that must be kept alive: miss your check-in and it ages in public — 🟢 ping, 🟠 aging, 🔴 grace — until your heirs claim. Guardians can shorten the clock; nobody but the owner can touch the money.
```

## Longer description (README / detail field)

```
Dead Man's Switch is an inheritance vault whose clock you can see.

You create a vault, name your heirs and their shares, and deposit GNOT plus
any registered GRC20 (one pot per token, all rails paid in a single claim).
You then have to check in every 90 days. Miss it and the vault ages in public
through four tiers — ping, aging, grace, claimable — each with a date and a
countdown rendered on-chain on gnoweb. Ping again at any point before
claimable and the vault revives in one transaction.

Guardians are deliberately powerless: a quorum can only attest and shorten
the clock, never move a coin, and the owner keeps a veto window. Shares that
go unclaimed re-open the window instead of forfeiting — nobody loses an
inheritance to a missed deadline.

The realm exposes a liveness primitive (CheckLiveness, VaultStatus, Urgency)
that other realms can import — a lending realm halting when its borrower goes
dark, seats transferring, keys handing over.

Live: https://latest.testnets.gno.land/r/nym-deadswitch001/vault
Tests: 43/43 green, every transition and every rejection. The whole lifecycle
runs under an injected clock because real chains age at 1x.
```

## Links

| Field | Value |
|---|---|
| Deployment link | `https://latest.testnets.gno.land/r/nym-deadswitch001/vault` |
| Demo vault | `https://latest.testnets.gno.land/r/nym-deadswitch001/vault:1` |
| Repository | `https://github.com/RaphaelC4/Dead-Mans-Switch` (public, 24 commits) |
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
on-chain dashboard that shows every deadline ahead of you. Live on Onyx:
https://latest.testnets.gno.land/r/nym-deadswitch001/vault
```
