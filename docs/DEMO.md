# Demo video — shot list (M5)

> **Status: RECORDED 2026-12-05.** Final cut: `docs/media/deadmanswitch-demo.mp4`
> — uploaded: `https://youtu.be/27-fGSGdQ_Y`
> (3:09, 1080p30, 7 scenes, narrated, **subtitles burned in** (40 cues; the
> `.srt`/`.vtt` sit beside it)). The shot list below is what was shot;
> `docs/NARRATION.md` is the spoken text, frame for frame. What follows is also
> the recipe for a re-shoot.

**Target length:** 3½–4½ minutes. **Audience:** judges scoring Technical 40% ·
User appeal 20% · Creativity 20% · Docs & demo 20%. Every scene should be
traceable to one of those four.

**The honesty rule for this video:** the chain ages at 1× (minimum check-in is
7 days), so *no state is ever faked*. Green states are shown live on testnet;
the tiers ahead are shown through the on-chain **timeline** (real deadlines,
already committed by the state machine); the transitions themselves are shown
through the **test suite** running with an injected clock. Say that out loud in
the voice-over — it reads as rigor, not as a gap.

---

## Pre-flight (do this the same day, before recording)

- [ ] `gno test -v .` → **43/43 green** (run it right before; don't record a red suite)
- [ ] Both pages load (retry if DNS flakes — it does):
  - `https://latest.testnets.gno.land/r/nym-deadswitch001/vault`
  - `https://latest.testnets.gno.land/r/nym-deadswitch001/vault:1`
- [ ] Keys present in keybase: `dmsowner2` (`g170g4rsmaggeeqgqyrjvug5j3vv4er6p2k3steh`
  — built vault #3 on camera, **must not already own a live vault**, see the
  rule below), `dmsdemo` (funded, *not* the owner of vault #1 — the rejection
  shot). Passphrase `pass`.
- [ ] Balance check: `dmsowner2` should hold **≥ 30 GNOT** (a vault creation +
  2 heirs + deposit + ping ≈ 26 GNOT). If low, fund it from `dmsdemo`
  (`gnokey maketx send -send 35000000ugnot -to <addr> … dmsdemo`).
  Note `test1` only holds ~29 GNOT since the deployer was seeded with 120.
- [ ] Windows: browser at **150% zoom**, clean profile (no personal tabs),
  terminal with large font on dark background. **Never show seed phrases or
  passphrases on camera.**
- [ ] Recorder: OBS Studio or Xbox Game Bar (Win+G). Record system + mic if
  narrating; desk-mic or text-to-speech both fine.
- [ ] Dry-run each gnokey command once so DNS retries don't eat takes.

---

## Scene 1 — Hook (0:00–0:15)

Screen: the live home page, slow scroll.

> "An inheritance vault on Gno.land. Keep checking in, your money stays yours.
> Stop checking in, and it goes to the people you named — not to the void."

Title card / first frame: **Dead Man's Switch** + the two live links.

*Serves: user appeal, docs & demo.*

## Scene 2 — The dashboard is the product (0:15–1:15)

1. Home page: tally line (**`1 vault — 🟢 1 ping · 🟠 0 aging · …`**), the row
   with state dot, owner, countdown, balance. Hover the `:1` link, click it.
2. Detail page, top to bottom, pausing at each block:
   - **Clock** — created / last ping / next deadline with human countdown
   - **Timeline** — the three tiers ahead with dates + countdowns. Voice-over:
     *"these aren't predictions — every row is a deadline the state machine
     already committed to."*
   - **Funds** — 20 GNOT, "no GRC20 deposits" (honest empty rail)
   - **Guardians** — quorum 1 of 1, "they move the clock, never the money"
   - **Heirs** — 60/40 shares, `waiting` marks, last words quote

*Serves: user appeal (the whole 20% lives here).*

## Scene 3 — Build a vault live, on chain (1:15–2:45)

> **The rule that shapes this scene:** the realm allows **one live vault per
> owner** (it fired on camera first, as `one live vault per owner` — see
> `docs/TOOLCHAIN.md`). So the builder key must not own a vault yet. The shoot
> used `dmsowner2`, fresh, funded 35 GNOT from `dmsdemo`, and the vault it
> built is **#3**.

Terminal, real txs on onyx-1, each one's `OK! / HEIGHT` kept in frame, then
Alt-Tab to refresh the dashboard:

```sh
# 1. create — the last words are written at creation
gnokey maketx call -pkgpath gno.land/r/nym-deadswitch001/vault \
  -func CreateDefaultVault \
  -args "Everything I have is yours now. Take care of each other." \
  -chainid onyx-1 -remote https://rpc.latest.testnets.gno.land \
  -gas-wanted 100000000 -gas-fee 5000000ugnot -insecure-password-stdin dmsowner2

# 2. name the heirs (basis points, must sum ≤ 100%)
gnokey maketx call … -func AddHeir -args 3 -args g1d8u8jz…646xnh -args 6000 …
gnokey maketx call … -func AddHeir -args 3 -args g16pyx20…6vxww -args 4000 …

# 3. fund it (GNOT rail)
gnokey maketx call … -func Deposit -args 3 -send 5000000ugnot …

# 4. the heartbeat
gnokey maketx call … -func Ping -args 3 …
```

After each: refresh home → the tally and the new `#3` row appear. End on
**`3 vaults`** (as recorded: heights 1646872–1646876).

*(Full working invocations, including DNS retry loops, are in
`docs/E2E.md` §Sequence — copy from there while recording.)*

## Scene 4 — The rejection is the proof (2:45–3:10)

Same terminal, a *different but funded* key tries to ping vault #1 —
`dmsdemo` owns nothing there (the owner is `dmsdeploy`):

```sh
gnokey maketx call -pkgpath gno.land/r/nym-deadswitch001/vault \
  -func Ping -args 1 -chainid onyx-1 -remote https://rpc.latest.testnets.gno.land \
  -gas-wanted 10000000 -gas-fee 2000000ugnot -insecure-password-stdin dmsdemo
```

Expected on-chain output (verified live 2026-12-05, costs only the flat fee):

```
Data: only the vault owner
    0  /gnoroot/tm2/pkg/std/errors.go:… - VM panic: only the vault owner
panic: only the vault owner
```

Narrate: *"an account that isn't the owner can't touch the clock, let alone
the money — enforced by the chain, not by me."*

*Serves: technical quality — a live, unedited rejection.*

## Scene 5 — The liveness primitive (3:10–3:35)

Queries against the live chain, not rendered output:

```sh
gnokey query vm/qeval \
  -data 'gno.land/r/nym-deadswitch001/vault.CheckLiveness(\"g1ku5vp2fayf2mdz509decnlq09fsphnwl4ka7xa\")' \
  -remote https://rpc.latest.testnets.gno.land
# → data: (true bool)

gnokey query vm/qeval -data 'gno.land/r/nym-deadswitch001/vault.GnotBalance(1)' …
# → data: (20000000 int64)
```

> *"This is the part other realms can import: `CheckLiveness`, `VaultStatus`,
> `Urgency` — a lending realm can halt when its borrower goes dark."*

PowerShell quirk: inner quotes must be backslash-escaped (`\"`) or they get
stripped before gnokey sees them.

*Serves: creativity — the liveness primitive pitch.*

## Scene 6 — Every transition, proven (3:35–4:15)

`gno test -v .` scrolled in terminal, with narration over the passing names:

- `TestLifecycleTransitionsAdvanceWithTheClock` — **ping → aging → grace → claimable → closed**, the whole state machine under an injected clock
- `TestClaimsPayExactlyEachShare` / `TestClaimIsRefusedBeforeTheVaultIsClaimable`
- `TestGuardianCannotTouchTheMoney` / `TestOwnerVetoRetiresTheGuardianPath`
- `TestUnclaimedSharesNeverForfeit` — the rolling window

End on: **`43/43 green`**. Say plainly: *"a real chain ages at 1× — the clock
in these tests is injected so the full 90-day lifecycle runs in milliseconds.
The claim you'd wait 90 days to see on-chain is proven here."*

*Serves: technical quality + honesty about what the testnet can show today.*

## Scene 7 — Close (4:15–4:30)

Home page again, both links on screen, repo link when public:

> "Live on Onyx testnet. 43 tests. The code is the documentation — read it."

*Serves: docs & demo.*

---

## What NOT to do

- Don't claim a claim/claimable state was shown live on testnet — it wasn't,
  and judges can check.
- Don't edit the terminal output (splices are fine, re-typing results aren't).
- Don't show the passphrase prompt contents, mnemonics, or `test1`'s recovery
  phrase.
- Don't run `Cancel` on vault #1 — it's the showcase vault for the gallery.

## After recording

- Upload (unlisted is fine), paste the link into the DoraHacks submission's
  demo-video field, plus the one-liner description.
- Check off M5 in `docs/TEST-PLAN.md` and reference the video URL in README.
