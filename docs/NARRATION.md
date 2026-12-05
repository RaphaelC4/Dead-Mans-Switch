# The demo video — narration text (M5)

The video is watched once, sound optional, by judges who have 12 builds to
review. So every scene follows three rules:

1. **Claim card first** — one big plain sentence on screen before any command
   or output appears. A judge watching muted still gets the point.
2. **One idea per scene**, said like a human. No term without its translation:
   heartbeat → *check-in*, GRC20 → *any token*, `qeval` → *asking the chain
   directly*, quorum → *a majority of guardians agree*.
3. **Every claim points at something real on screen** — a live page, a real
   transaction, a real query result, a real test run. Nothing staged.

Target length: **3½–4 minutes**.

> **Subtitles:** this text is also the subtitle source. `docs/media/deadmanswitch-demo.srt`
> (and `.vtt`) hold 40 English cues — one per sentence — timed against the real
> narration pauses (silence detection on the scene WAVs), and the same cues are
> **burned into the mp4** (Segoe UI white on an opaque `#0d1117` box, bottom
> center), so they show on any player. Reattach the `.srt` on upload for
> toggleable CC.

---

## Scene 1 — Hook (0:00–0:12)

**Card:** `An inheritance vault that must be kept alive.`

> This is an inheritance vault on Gno dot land. Check in every ninety days
> and your money stays yours. Stop checking in, and it goes to the people
> you chose — enforced by the chain, not by a company.

## Scene 2 — The dashboard is the product (0:12–1:00)

**Card:** `Everything about a vault is public: state, deadline, balance.`

> This is the vault's home page, rendered by the blockchain itself — there is
> no server, no account system, no admin panel to hack. Every vault in one
> list, with a color for how it's doing and a countdown to its next deadline.
>
> Open one and you see the whole situation at a glance: when the owner last
> checked in, what's inside, who inherits what — sixty forty — and the three
> dates ahead: aging, grace, claimable. Those dates aren't a guess. The chain
> already committed to them the moment the vault was created.
>
> One more thing to notice: guardians. They can help close the clock early if
> the owner disappears — and they cannot move a single coin.

## Scene 3 — Building one, live (1:00–2:05)

**Card:** `A vault, built on chain, four transactions.`

> Let's build one, live, on the testnet. First the last words — written into
> the vault at creation, not editable later. Then the two heirs and their
> shares. Then money — five GNOT. Then the check-in that starts the clock.
>
> Every step is a signed transaction, confirmed by the network. Refresh the
> page, and the new vault is there: state, deadline, balance — all computed
> on chain from those transactions alone.

## Scene 4 — The rejection (2:05–2:30)

**Card:** `Only the owner can touch the clock.`

> Now watch what happens when an account that is not the owner tries to
> check in on their behalf: rejected — by the chain itself. This isn't a
> permissions screen. The node refuses the transaction and says why.

## Scene 5 — Ask the chain directly (2:30–3:00)

**Card:** `Other apps can ask one question: is this person still alive?`

> We can also ask the chain directly, no web page involved. Is this owner
> alive? True. How much is in the vault? Twenty GNOT. That's the piece
> other projects can import: lending that stops when a borrower goes dark,
> seats and keys that transfer on their own — one function call.

## Scene 6 — Proving the rest (3:00–3:45)

**Card:** `43 tests run the entire 90-day life cycle in one second.`

> A real chain ages one day per day, so I can't show you ninety days in a
> four-minute video — and I won't fake a state. What I can show you: the full
> test suite. It runs the entire life cycle — check-in, aging, grace,
> claimable, closed — under an injected clock, plus every refusal: wrong
> signer, too early, guardians can't take money, late heirs never forfeit.
> Forty-three tests, all green.

## Scene 7 — Recap (3:45–4:05)

**Card:**

```
One vault, four colored states, every deadline public.
The owner alone starts the clock — guardians only shorten it.
Heirs claim once, all tokens, one transaction — late is fine.
43 tests. Live on Onyx testnet.
```

> Dead Man's Switch: your money waits for you — and if you disappear, it
> waits for your heirs, on a clock everyone can see. Live on the Gno testnet,
> forty-three tests green. The code is the documentation.

---

## Honesty line (spoken in Scene 6, kept verbatim)

> A real chain ages at one times speed — the clock in these tests is
> injected, so the full ninety-day life cycle runs in milliseconds. The
> claim you'd wait ninety days to see on chain is proven here.

## What never appears on camera

- Seed phrases, passphrases, mnemonics — nothing secret, ever.
- A claimable/closed state shown as if it happened live on testnet — it
  can't happen for 90 days, and judges can check. The timeline shows the
  committed dates; the tests show the transitions.
- Edited terminal output. Splices are fine; invented output never.
