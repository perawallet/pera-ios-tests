# Coverage Matrix — iOS

Generated from the suite tags (`docs/CLASSIFICATION.md`). **19 suites · 182 cases · 154 run in CI · 15 in the RC mandatory set.**

| Suite | Total | p0 | p1 | p2 | rc | In CI |
|---|---:|---:|---:|---:|---:|---:|
| AccountsExecutionTest | 6 | 6 | 0 | 0 | 0 | 0 |
| AccountsTest | 13 | 5 | 8 | 0 | 4 | 8 |
| AssetsTest | 9 | 2 | 7 | 0 | 1 | 2 |
| ContactsTest | 13 | 0 | 5 | 8 | 0 | 13 |
| DiscoverTest | 3 | 1 | 2 | 0 | 1 | 3 |
| MultisigPhase2Test | 7 | 1 | 1 | 5 | 1 | 7 |
| MultisigPhase3Test | 3 | 0 | 3 | 0 | 0 | 3 |
| MultisigPhase4Test | 6 | 0 | 4 | 2 | 0 | 6 |
| MultisigPhase5Test | 1 | 0 | 1 | 0 | 0 | 1 |
| MultisigTest | 18 | 2 | 11 | 5 | 2 | 18 |
| OnboardingTest | 23 | 0 | 21 | 2 | 0 | 22 |
| OnrampTest | 3 | 1 | 2 | 0 | 1 | 3 |
| RekeyTest | 2 | 0 | 2 | 0 | 0 | 2 |
| SendReceiveTest | 3 | 1 | 2 | 0 | 1 | 3 |
| SettingsTest | 20 | 0 | 12 | 8 | 0 | 20 |
| StakeTest | 6 | 0 | 1 | 5 | 0 | 6 |
| SwapTest | 33 | 2 | 17 | 14 | 2 | 33 |
| TransactionsTest | 5 | 3 | 2 | 0 | 2 | 4 |
| WalletConnectTest | 8 | 1 | 7 | 0 | 0 | 0 |
| **Total** | **182** | | | | **15** | **154** |

## Excluded-from-CI by reason

| Reason | Count | Meaning |
|---|---:|---|
| `needs-testid` | 12 | blocked on app testIDs (PERA-4686) |
| `needs-harness` | 4 | needs the local wc-harness bridge |
| `needs-funded` | 2 | needs a funded account / on-chain fees |
| `env-limited` | 2 | BrowserStack automation artifact (not an app bug) |
| `wip` | 8 | coverage not finished |

## Traceability

Test-case → Jira links live in each case's `[Documentation]` (e.g. PERA-4686 app-testID work, PERA-4441/4442 swap, PERA-4740/4741 WalletConnect, PERA-4786 rekey). App-testID PRs auto-sync to PERA-4686; QA-automation suite stories are logged on the Pera QA board.
