# Un-park checklist — pera-ios-tests

The exact flips to make the moment CI runs a **current** staging build (and, for Tier B, a
**multichain-enabled** one). Pre-staged so un-parking is mechanical, not a scramble.

Tracking: **PER-3019** (current build) · **PER-3040** (multichain build).

**Why most parked suites are NOT here:** they are blocked by an *independent* reason (funds, a
Ledger, a Baanx sandbox, a dApp harness, a feature flag, an iOS-import wall, a device-verify gap, or
`wip`) that a new build does not change. Those stay parked — see "STAYS PARKED" below.

iOS carries fewer build-gated un-parks than Android: there is no iOS Quantum/Rekey whole-suite build
park (iOS RekeyPart2 cases are all `needs-ledger`/`needs-funded`/`wip`).

---

## Tier A — un-park on a current build that carries the testIDs

### OnboardingTest.robot  (per-case)
Drop `ExcludeFromCI` on the three cases parked "until a build newer than the duplicate-name gate"
(≈ lines 155 / 166 / 177, `reliability:unverified`). Their docs say drop it once the suite runs a build
newer than the dup-name gate. The `needs-testid` case (≈ line 80) un-parks only if the build carries
that testID.

### AccountsTest.robot  (per-case)
**ACC-P2-1** (`needs-testid` + `wip`) and **ACC-P2-2** (`needs-testid`) — "Needs the Phase-2 build."
Un-park when the build carries the Phase-2 testIDs (`account_switcher_row_<addr>`, the remove/backup
testIDs). For ACC-P2-1, also drop `wip` only once it is device-verified, not before.

⚠️ **Not device-verified on iOS yet** (no iOS device path for these — see memory). Un-parking into CI
means CI is the first real run; prefer a device run first where possible.

---

## Tier B — un-park ADDITIONALLY if the build is multichain-enabled (`chains.enabled` incl. `ethereum`)

### EvmMultichainTest.robot  (whole suite)
`Force Tags    Evm    Multichain    ExcludeFromCI    needs-evm-ci-build`  →  `Force Tags    Evm    Multichain`
(Dry-run clean, `reliability:unverified` — the Android mirror is device-verified; iOS needs the
multichain build to run at all.)

### SwapMultichainTest.robot  (per-case)
Drop `ExcludeFromCI    needs-evm-ci-build` on the EVM AssetSelection cases. The `needs-device-verify`
and `needs-funded-swap` cases STAY (one needs a device run, the other needs funds).

**NOT Tier B:** EvmMultichainPart2Test is `wip`, not build-gated — stays until its own work lands.

---

## After un-parking (do NOT skip)
Run the FULL suite against the new build with `--exclude ExcludeFromCI` and fix any cascade /
`reliability:stable` fallout before declaring done. Record the device run so the stable-claim gate
(`scripts/stable_claims_baseline.txt`) credits them; drop their baseline lines. Never record against a
build that predates the app change a case targets (e.g. the Oct-21 contacts-QR rewrite).

---

## STAYS PARKED — a new build alone does NOT unblock these
| Suite(s) | Reason |
|---|---|
| SwapFunded, Backup, TX-D1, AST-03, RekeyPart2 (standard) | `needs-funded` (funds / on-chain) |
| RekeyPart2 (ledger) | `needs-ledger` (hardware) |
| PeraCard, PeraCardMoney, PeraCardDashboard | `needs-sandbox` (Baanx) |
| WalletConnect, EvmDappReview | `needs-harness` (dApp bridge) |
| SwapProviderHistory | `needs-swap-history` (feature flag) |
| AccountsExecution | `testnet-exec` + `wip` (funded + in progress) |
| SwapMultichain (confirmation / asset-select) | `needs-funded-swap` / `needs-device-verify` |
| EvmMultichainPart2, RekeyPart2 (undo) | `wip` |
