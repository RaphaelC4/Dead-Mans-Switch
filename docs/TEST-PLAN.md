# Test Plan — Dead Man's Switch

> Every row in `THREAT-MODEL.md` maps to a test here. Green tests are the
> evidence behind the technical-quality (40%) criterion.

## 1. Lifecycle transitions (must pass)

| # | Test | Given | When | Expect |
|---|---|---|---|---|
| L1 | create | fresh owner | `CreateVault(periods, heirs, guardians)` | state `Ping`, shares sum ≤ 100% |
| L2 | ping within window | `Ping` state | `Ping()` | stays `Ping`, clock resets |
| L3 | ping advances from aging | `Aging` | `Ping()` | returns to `Ping`, one-tx revive |
| L4 | aging transition | `Ping`, deadline passed | `Ping` call absent, clock reads | state `Aging` |
| L5 | grace transition | `Aging`, grace deadline passed | clock reads | state `Grace` |
| L6 | claimable transition | `Grace`, guardian quorum attested | clock reads | state `Claimable` |
| L7 | claimable by timeout | `Grace`, full grace elapses | clock reads | state `Claimable` |
| L8 | heir claims share | `Claimable`, heir has share | `Claim(heir)` | heir receives share, share zeroed |
| L9 | all heirs claim | every share claimed | repeated `Claim` | state `Closed` |
| L10 | cancel while ping | owner active | `Cancel()` | all funds back to owner, state `Cancelled` |
| L11 | rolling window | `Claimable`, no claims in window | window expires | window re-opens, shares intact |

## 2. Guardian quorum (must pass)

| # | Test | Expect |
|---|---|---|
| G1 | one guardian attests, quorum 2 | no state change |
| G2 | two guardians attest | state advances toward `Claimable` |
| G3 | same guardian attests twice | counts once (no double-vote) |
| G4 | guardian attempts `Withdraw` | rejected |
| G5 | guardian attempts `SetHeirs` | rejected |
| G6 | non-guardian attests | rejected |
| G7 | owner revokes a guardian while healthy | quorum recalculated (1 of 1 is a strict majority); set frozen once unhealthy |
| G8 | owner veto during grace after quorum | vault returns to recoverable path |

## 3. Owner privileges (must pass)

| # | Test | Expect |
|---|---|---|
| O1 | owner withdraws while `Ping` | full balance out |
| O2 | owner withdraws while `Claimable` | **rejected** (heirs protected) |
| O3 | owner cancels while `Grace` | rejected — grace is guardian/revive territory |
| O4 | owner pings while `Claimable` | rejected — too late, clock is spent |
| O5 | owner adds heir while `Grace` | rejected (composition frozen) |
| O6 | non-owner calls owner-only function | rejected |

## 4. Heir claims (must pass)

| # | Test | Expect |
|---|---|---|
| H1 | heir claims before `Claimable` | rejected, any state |
| H2 | heir claims twice | second rejected |
| H3 | heir with 0% share claims | rejected |
| H4 | stranger claims | rejected |
| H5 | share sum > 100% at registration | vault creation rejected |
| H6 | duplicate heir registration | rejected |
| H7 | claim in wrong asset (GNOT vs GRC20) | only own asset, own share |

## 5. Funds custody (must pass)

| # | Test | Expect |
|---|---|---|
| F1 | deposit GNOT | balance tracked, state unchanged |
| F2 | deposit GRC20 | balance tracked separately |
| F3 | claim pays exactly share × balance | conservation: `sum(claims) + remainder == deposits` |
| F4 | GNOT claim never touches GRC20 pot | isolation |
| F5 | claim with empty vault | rejected, no underflow/panic |
| F6 | deposit during `Claimable` | rejected (no mid-claim dilution) |

## 6. Liveness primitive (must pass)

| # | Test | Expect |
|---|---|---|
| P1 | `CheckLiveness(addr)` while `Ping` | `true` |
| P2 | `CheckLiveness(addr)` in `Grace` | `false` |
| P3 | unknown address | `false`, no panic |
| P4 | aging level query matches state | `Ping`/`Aging`/`Grace`/`Claimable` mapped 0–3 |

## 7. Time handling

Tests inject a fake clock (`TimeNow` indirection) so the full 90d/14d/90d
lifecycle runs in milliseconds. No test sleeps.

| # | Test | Expect |
|---|---|---|
| T1 | clock at deadline-1s | state unchanged |
| T2 | clock at deadline+1s | state advances |
| T3 | periods out of bounds at creation | rejected (min/max clamps) |

## Status

- [x] M1 — lifecycle (L1–L7) + time (T1–T3) ✅ *9/9 passing, `gno test`*
- [ ] M2 — guardians (G*), owner (O*), heirs (H*), funds (F*), primitive (P*)
- [ ] M3 — Render() dashboard
- [ ] M4 — testnet deployment + recorded e2e
- [ ] M5 — README, demo video
