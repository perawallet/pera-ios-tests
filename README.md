# Pera iOS Test Automation

Robot Framework + Appium + BrowserStack test suite for the **Pera Algo Wallet** iOS app.

---

## Repository Structure

```
pera-ios-test/
├── .github/workflows/
│   └── ci-cd.yml               # GitHub Actions CI pipeline
├── Tests/
│   ├── OnboardingTestiOS.robot  # 23 onboarding tests (fresh + existing user flows)
│   ├── SendReceiveTest.robot    # Send & receive flow tests
│   ├── SettingsTest.robot       # Settings screen tests
│   └── StakeTest.robot          # Staking screen tests
├── keywords/
│   ├── common_keyword.robot     # App launch, session setup/teardown
│   ├── onboarding_keywords_ios.robot  # Wallet creation, import, account management
│   ├── send_receive_keywords.robot
│   ├── settings_keywords.robot
│   └── stake_keywords.robot
├── locators/
│   ├── onboarding_locators_ios.robot  # All onboarding testID/xpath locators
│   ├── send_receive_locators.robot
│   ├── settings_locators.robot
│   └── stake_locators.robot
├── utils_and_variables/
│   ├── common_vars.robot        # Shared delay constants and mnemonic variable aliases
│   └── variables.py             # BrowserStack URL constants
├── test_data/
│   ├── backups/                 # ASB backup files for import tests
│   └── qr_codes/                # QR code images for scanner tests
├── env_handler.py               # Loads MNEMONIC_/ACCOUNT_/REKEYED_/RESCAN_ env vars
├── browserstack.yml             # BrowserStack device/app configuration
├── requirements.txt             # Python dependencies
└── cleanup.sh                   # Removes build artifacts locally
```

---

## Test Tags

| Tag             | Meaning                                                           |
|-----------------|-------------------------------------------------------------------|
| `mnemonic`      | Requires `MNEMONIC_*` env vars — excluded from CI by default     |
| `ExcludeFromCI` | Feature not yet stable in CI (e.g. ASB file picker)              |

---

## Prerequisites

- Python 3.9+
- BrowserStack account with App Automate access
- The IPA uploaded to BrowserStack (update `app:` in `browserstack.yml`)

---

## Setup

```bash
git clone https://github.com/perawallet/pera-ios-test.git
cd pera-ios-test

python3 -m venv env
source env/bin/activate

pip install -r requirements.txt
```

---

## Configuration

### BrowserStack app ID

Upload the IPA once, then paste the returned `bs://` URL into [browserstack.yml](browserstack.yml):

```yaml
app: bs://your-app-hash-here
```

### Secrets

Export these before running locally (or add as GitHub Secrets for CI):

```bash
export BROWSERSTACK_USERNAME=your_username
export BROWSERSTACK_ACCESS_KEY=your_access_key

# Required only for mnemonic-tagged tests:
export MNEMONIC_24_WORD="word1 word2 ... word24"
export MNEMONIC_25_WORD="word1 word2 ... word25"
export MNEMONIC_24_REKEYED_ACCOUNT="word1 word2 ... word24"
export RESCAN_ACCOUNT_CHECK_MNEMONIC="word1 word2 ... word24"  # optional
```

---

## Running Tests

### Run all non-mnemonic onboarding tests on BrowserStack

```bash
browserstack-sdk robot \
  --outputdir results \
  --exclude mnemonic \
  --exclude ExcludeFromCI \
  Tests/OnboardingTestiOS.robot
```

### Run a single test

```bash
browserstack-sdk robot \
  --outputdir results \
  --test "Test UI should prompt the user to either \"Create a new wallet\" and \"Import an account\"" \
  Tests/OnboardingTestiOS.robot
```

### Run all test suites

```bash
browserstack-sdk robot \
  --outputdir results \
  --exclude mnemonic \
  --exclude ExcludeFromCI \
  Tests/
```

### Run mnemonic tests (requires env vars)

```bash
browserstack-sdk robot \
  --outputdir results \
  --include mnemonic \
  Tests/OnboardingTestiOS.robot
```

---

## Onboarding Test Coverage

### Fresh User (no accounts)
| Test | Description |
|------|-------------|
| Welcome screen elements | Both "Create a new wallet" and "Import an account" buttons visible |
| Create + name wallet | Create wallet, set custom name, finish |
| Confetti / home screen | Second account creation shows animation or portfolio home |
| Import options visible | All 5 import options accessible via testID |
| Recover via passphrase | 24-word Universal wallet recovery (`mnemonic`) |
| Import Universal wallet | 24-word passphrase import (`mnemonic`) |
| Import Algo25 wallet | 25-word passphrase import (`mnemonic`) |
| Import both wallet types | 24-word then 25-word in one session (`mnemonic`) |
| Watch address | Add watch account via direct Algorand address |
| All import testIDs | Each of the 5 import buttons reachable by testID |
| ASB import | Algorand Secure Backup file import (`ExcludeFromCI`) |

### Existing User (account present)
| Test | Description |
|------|-------------|
| Add account option visible | Bottom sheet shows "Add Account" after wallet creation |
| Add HD account | Add second account from same HD seed |
| Create Algo25 via Other Options | "See Other Options" → Algo25 creation |
| See Other Options toggle | Watch and Algo25 buttons appear after toggle |
| Close AddAccount screen | Close button returns to home screen |
| Watch address (testID) | Watch account via testID-stable locators |
| Node change to Testnet | Developer settings → switch to TestNet |
| Rekeyed account import | Import account with rekeyed accounts attached (`mnemonic`) |
| Rekeyed accounts rescan | Rescan after skipping rekeyed accounts (`mnemonic`) |
| Post-import home content | Portfolio Value visible after wallet import (`mnemonic`) |

---

## Key Architecture Notes

### New app build locator strategy (IPA: `bs://109b53566bc3c5578d6bbe0b31e5acec71c0abb6`)

All interactive elements use `testID`-based `accessibility_id` locators:

```robot
# Welcome screen
accessibility_id=onboarding_create_wallet_button
accessibility_id=onboarding_import_account_button

# AddAccount navigation (two-step)
accessibility_id=account_selection_button       # opens bottom sheet
accessibility_id=account_menu_add_account_button  # opens AddAccount screen

# New account PIN prompt (appears after first wallet creation)
accessibility_id=pin_security_prompt_not_now_button
```

### Notification permission

The new app build shows the iOS notification permission dialog **at launch** (before the welcome screen), not after wallet creation. It is dismissed by `Open Test Application For Onboarding` via `Dismiss iOS Notification Prompt If Present`.

### Post-wallet creation flow

`Finish` → PIN security prompt → Home screen (old builds: Finish → Notification → Home)

---

## CI/CD

The GitHub Actions workflow (`.github/workflows/ci-cd.yml`) runs on push/PR to `main` and `dev`, automatically excluding `mnemonic` and `ExcludeFromCI` tagged tests. Required secrets:

- `BROWSERSTACK_USERNAME`
- `BROWSERSTACK_ACCESS_KEY`
- `MNEMONIC_24_WORD`
- `MNEMONIC_25_WORD`
- `MNEMONIC_24_REKEYED_ACCOUNT`
- `RESCAN_ACCOUNT_CHECK_MNEMONIC` *(optional)*

---

Tested with BrowserStack (open source license).
