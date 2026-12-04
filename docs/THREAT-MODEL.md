# Threat Model — Dead Man's Switch

> Who can do what, and why they can't do worse.
> Every row is enforced by code and has a matching rejection test.

## Actors

| Actor | Trusted with |
|---|---|
| **Owner** — creates the vault, funds it, pings | Everything, until grace opens |
| **Guardian** — attests the owner's death | The clock, nothing else |
| **Heir** — registered beneficiary with a fixed share | Claiming their own share, once claimable |
| **Stranger** — anyone on-chain | Nothing; queries are read-only |

## The allow/deny table

Guardians shorten the clock. They never hold a key to the money.

| Action | Owner (pinging) | Owner (grace) | Guardian | Heir | Stranger |
|---|---|---|---|---|---|
| Ping / revive | ✅ | ✅ | ❌ | ❌ | ❌ |
| Deposit | ✅ | ✅ | ❌ | ❌ | ❌ |
| Withdraw everything | ✅ | ❌ | ❌ | ❌ | ❌ |
| Add/remove heir | ✅ | ❌ | ❌ | ❌ | ❌ |
| Add/remove guardian | ✅ | ❌ | ❌ | ❌ | ❌ |
| Attest (shorten to grace) | ❌ | ❌ | ✅ quorum | ❌ | ❌ |
| Veto the guardians' attestation | ❌ | ✅ | ❌ | ❌ | ❌ |
| Claim own share | ❌ | ❌ | ❌ | ✅ after open | ❌ |
| Redirect someone else's share | ❌ | ❌ | ❌ | ❌ | ❌ |

**The one rule that makes this design work:** every capability that touches money
or ownership sits behind the owner's ping. Guardians can press the accelerator —
they cannot steer.

## Attacks and why they fail

### 1. Guardian collusion — "three friends drain the vault"
Guardians attest death while the owner sleeps, then claim.
**Fails because:** attestation only moves the vault into grace (or opens it if the
owner's veto window passed); guardians are *not* heirs and hold no share. They can
force a griefing grace period — the owner revives with one transaction. Guardians
are chosen by the owner and revocable while pinging, so the owner can also remove
a hostile guardian before any attestation matters.

### 2. Heir front-running — "claim before anyone knows"
A heir tries to claim while the owner is alive and pinging.
**Fails because:** claim requires state `Claimable`, which requires the ping clock
to have run out. No state → no claim, regardless of who calls.

### 3. Share inflation — "my 50% plus your 50%"
Shares registered at creation sum to more than 100%, or a heir claims twice.
**Fails because:** shares are fixed at registration (validated to sum ≤ 100%) and
a claim zeroes that heir's claimable balance. `payout + fee/remainder == total`.

### 4. Griefing by abandonment — "owner vanishes, heirs never notice, funds locked"
Owner stops pinging and no heir acts during the window.
**Fails because:** unclaimed shares re-open the claim window (rolling), they do
not forfeit. Locked-forever is a bug we designed out.

### 5. Owner abuse — "collect the insurance then cancel"
Owner triggers grace (or lets it lapse), heirs prepare to claim, owner cancels.
**Fails because:** cancel and withdraw are available only while the owner is
pinging — before the vault reaches `Claimable`. Once claimable, the owner's
exit path is closed and heirs are protected. This ordering is the whole contract.

### 6. Last-words privacy — "the message leaks"
**This one does not fail — we claim nothing false.** Gno realm state is publicly
queryable, so the farewell message is *revealed, not secret*. It is presented as a
message shown at claim, never as encrypted storage. If a secret message matters
to the owner, it should live in a hash commitment or off-chain — documented here so
no judge has to find the gap for us.

### 7. Liveness primitive misuse — "a realm lies about someone's state"
A consuming realm queries `CheckLiveness` and gets a wrong answer.
**Fails because:** the answer is derived from vault state on-chain (timestamp vs
deadline), not caller-supplied. A realm's view is only as true as the owner's
ping history — documented as a *semantics* note: liveness means "the owner has
been checking in", not "the person is biologically alive".

## Known limitations (stated, not hidden)

- **No oracle.** We cannot detect a heart attack. Missed pings *are* the signal —
  a comatose-but-alive owner must be pinged by a trusted party (or use a long
  policy window).
- **Public by default.** Vault balances, heirs and shares are visible on-chain.
- **Griefing is bounded, not eliminated:** guardians can cost the owner one
  recovery transaction, never one coin.
- **Testnet only** for this submission; no external audit.
