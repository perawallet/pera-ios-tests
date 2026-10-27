# Pera Algo Wallet — iOS Test Automation

Robot Framework + Appium E2E automation for the Pera Algo Wallet **iOS** app, running on BrowserStack
App Automate. **35 suites / 283 cases** (222 run in CI). (Android lives in `pera-android-tests`.)

## Stack

| Component | Version |
|---|---|
| Framework | Robot Framework 7.3.2 |
| Driver | AppiumLibrary 3.2.1 (XCUITest, appiumVersion 2.6.0) |
| Cloud | browserstack-sdk 1.31.2 (BrowserStack Local tunnel) |
| Language | Python 3.9 |
| Lint/format | Robocop 8.5.0 |

> Version pins intentionally differ from Android (validated on Python 3.9) — see `requirements.txt`.
> AppiumLibrary is matched at 3.2.1 (named-arg `Swipe`) on both repos.

## Project Structure


```
.
├── .github/
│   ├── workflows/main.yml         # BrowserStack test run (schedule + dispatch + RC)
│   ├── workflows/lint.yml         # Robocop + send-address gate (push/PR)
│   ├── dependabot.yml · CODEOWNERS · PULL_REQUEST_TEMPLATE.md · ISSUE_TEMPLATE/
├── Tests/                         # 19 test suites (*.robot) — see docs/COVERAGE.md
├── Resources/
│   ├── keywords/                  # 18 keyword files (+ IOSSlowType.py) incl. iOS-specific:
│   │                              #   common_session.resource (fresh-app session)
│   │                              #   permission.resource (iOS permission prompts)
│   │                              #   funded_watch.resource · IOSSlowType.py
│   ├── locators/                  # 13 element-locator files (accessibility_id first)
│   └── variables/                 # common.resource + env_handler.py (Secrets -> Robot vars)
├── wc-harness/                    # host-side WalletConnect v1 dApp harness (Node) for WC tests
├── scripts/                       # check_send_addresses.py (send-rule gate) · report_summary.py
├── docs/                          # CLASSIFICATION.md · COVERAGE.md
├── cleanup.sh · robocop.toml · .pre-commit-config.yaml
├── browserstack.yml · requirements.txt · requirements-dev.txt
```

## Setup

```bash
python3.9 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt          # test deps
pip install -r requirements-dev.txt      # lint/format/pre-commit (optional)
pre-commit install
```

## Running tests

For a connected iPhone, start Appium, export the local variables above, then use
Robot Framework directly:

```bash
env/bin/python -m robot --outputdir results Tests/OnboardingTest.robot
```

To validate imports and keyword syntax without opening a device session:

```bash
env/bin/python -m robot --dryrun --output NONE --report NONE --log NONE Tests/
```

### Run all test suites

```bash
browserstack-sdk robot --outputdir results --exclude ExcludeFromCI Tests/   # full regression
browserstack-sdk robot --outputdir results --include rc Tests/              # RC mandatory smoke
robot --dryrun Tests/                                                       # structural check, no device
```

## Test classification & tags

Four axes — **module**, **priority** (`p0`/`p1`/`p2`), **severity**, **reliability** — plus a **reason**
tag on excluded cases and the `rc` mandatory-smoke tag. Rubric: [`docs/CLASSIFICATION.md`](docs/CLASSIFICATION.md).
Coverage: [`docs/COVERAGE.md`](docs/COVERAGE.md).

## CI/CD

`.github/workflows/main.yml`:
- **Triggers:** cron `0 0 * * 1,3,5` (**Mon/Wed/Fri 00:00 UTC**, full regression) · `workflow_dispatch`
  (`full`/`rc`) · `repository_dispatch` type `rc-build`.
- **Run:** `browserstack-sdk robot` with `--exclude ExcludeFromCI` (full) or `--include rc` (RC), on Python 3.9
  (installs `libzbar0`/`jq` for QR handling), through a BrowserStack Local tunnel.
- **Flaky recovery:** rerun-failed-once + `rebot --merge`.
- **Reporting:** GitHub step-summary + HTML report on `gh-pages/reports/<run>/` + 7-day artifact + BrowserStack
  Test Observability.
- **Slack:** run summary to `SLACK_WEBHOOK_URL` — **inert until the secret is set**.

`.github/workflows/lint.yml` runs Robocop + the send-address gate on push/PR.

## Secrets (GitHub Actions)

`BROWSERSTACK_USERNAME` · `BROWSERSTACK_ACCESS_KEY` · `MNEMONIC_24_WORD` · `MNEMONIC_25_WORD` ·
`MNEMONIC_24_REKEYED_ACCOUNT` · `SEND_TESTNET_MNEMONICS` · `SLACK_WEBHOOK_URL` *(optional)*.
`env_handler.py` reflects any `MNEMONIC_*`/`ACCOUNT_*`/`REKEYED_*`/`RESCAN_*` env var into a Robot variable.

## iOS specifics

- Fresh install shows the **notification permission dialog at launch**; `permission.resource` dismisses it.
- Mnemonic word-entry can't be automated reliably on BrowserStack real devices (clipboard blocked, typing
  mangles) — funded-import suites are parked; unfunded flows create a wallet instead.
- Test fixtures that may hold **wallet secrets** (QR-recover PNGs, ASB backup blobs) are provided out-of-band
  and are **git-ignored** — never committed.

## Safety rule

On-chain sends may only target the two known accounts (KQB4 ↔ 46BWX). `scripts/check_send_addresses.py`
enforces this (pre-commit + CI). Never commit mnemonics, wallet backups, or QR-recover images.

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md). Licensed under Apache-2.0 (`LICENSE`). Runs on BrowserStack's
open-source plan (the account, not the code license).
