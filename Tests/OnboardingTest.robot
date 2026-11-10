*** Settings ***
Documentation       Onboarding suite - iOS.
...
...                 KNOWN PARITY GAP, recorded here so it is not mistaken for an oversight: three
...                 Android onboarding cases have no counterpart in this file —
...                 "Reimporting A Wallet Already In Pera Says So", "Nothing Left To Import Offers
...                 Go To Wallet Instead" and "Two Wallets Make The App Ask Which One To Derive
...                 From". All three need a seed to be IMPORTED, and iOS mnemonic entry is not
...                 automatable on BrowserStack real devices: Fill Mnemonic Word Fields documents
...                 the four paths that were tried and why each failed, and Skips unconditionally.
...                 Writing the cases here anyway would add three permanent skippers that read as
...                 coverage and assert nothing, which is the failure this repo has been clearing
...                 out. They land the day the app exposes a way to inject a full mnemonic.

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/onboarding.resource

Test Setup          Open Test Application For Onboarding
Test Teardown       Close app


*** Test Cases ***
Test UI should prompt the user to either "Create a new wallet" and "Import an account"
    [Documentation]    Verify the welcome screen shows both entry-point options
    [Tags]    p1    severity:blocker    reliability:stable
    Validate app launch and 1st screen with text "Welcome to Pera Wallet", and options of "Create a new wallet" and "Import an account"

Test User should be able to create a new wallet and name the new wallet
    [Documentation]    Fresh user can create a wallet and set a custom account name
    [Tags]    p1    severity:blocker    reliability:stable
    Create a new wallet and name the new wallet

Test After a successful wallet creation there should be a confetti animation or Portfolio Value home screen
    [Documentation]    After first wallet creation, adding a 2nd account should show confetti or portfolio home
    [Tags]    p2    severity:blocker    reliability:stable
    After a successful wallet creation there should be a confetti animation or Portfolio Value home screen

Test If the user has an existing wallet, the UI should indicate that and give an option to add a new account to the existing wallet
    [Documentation]    Once an HD wallet exists, the account selection bottom sheet must show the "Add Account" option
    [Tags]    p1    severity:blocker    reliability:stable
    If the user has an existing wallet, the UI should indicate that and give an option to add a new account to the existing wallet

Test User should be able to choose from different ways to import an existing wallet
    [Documentation]    All 5 import options (recover, QR, Ledger, Pera Web, ASB) must be visible on the import screen
    [Tags]    p1    severity:blocker    reliability:stable
    User should be able to choose from different ways to import an existing wallet

Test User should be able to recover a Wallet by entering the Passphrase
    [Documentation]    Fresh user can recover a 24-word Universal wallet by entering the full passphrase
    [Tags]    mnemonic    p1    severity:blocker    reliability:stable
    User should be able to recover a Wallet by entering the Passphrase

Test importing a wallet with rekeyed account
    [Documentation]    When importing an account that has rekeyed accounts, the UI should prompt to import those too
    [Tags]    mnemonic    p1    severity:blocker    reliability:stable
    Importing a Wallet with Rekeyed account    ${REKEYED_ACCOUNT_24_WORD_MNEMONIC}

Test scan for rekeyed accounts after importing an account
    [Documentation]    After import, the user can manually trigger a rescan to find rekeyed accounts
    [Tags]    mnemonic    p1    severity:blocker    reliability:stable
    Scan for rekeyed accounts after importing an account

Test Scan for rekeyed accounts when earlier user has skipped rekeyed account import
    [Documentation]    If the user skipped rekeyed accounts during import, they can still rescan later
    [Tags]    mnemonic    p1    severity:blocker    reliability:stable
    Scan for rekeyed accounts when earlier user has skipped rekeyed account import

Test After a successful wallet import verify the home content
    [Documentation]    After importing a 24-word wallet, Portfolio Value element must be visible on the home screen
    [Tags]    mnemonic    p1    severity:blocker    reliability:stable
    After a successful wallet import verify the home screen UI element

Test User should be able to recover a Wallet by Create Watch Address
    [Documentation]    User can add a watch-only account by entering a raw Algorand address
    [Tags]    p1    severity:blocker    reliability:stable
    Recovering a wallet by creating a watch address

Test User should be able to recover a Wallet by Importing via Algorand Secure Back Up
    [Documentation]    User can restore accounts from an Algorand Secure Backup (.asb) file
    [Tags]    ExcludeFromCI    p1    severity:blocker    reliability:stable    needs-testid
    Import via Algorand Secure Backup

Test app launch and account creation test on Pera app
    [Documentation]    Release gate: welcome screen visible, create a wallet, and reach Home.
    ...                Scoped to launch+create+home only (no second-account add — that taps the
    ...                overlay-blocked switcher, PERA-4851, which is a regression concern not a launch gate).
    # release-gate: the single case the RN release pipeline blocks on. Keep it
    # the only one carrying that tag — a gate with more than one reason to be
    # red stops being read as "the app is broken". rc/smoke added because no
    # onboarding case was in the iOS RC set, so an RC run never proved the app
    # could get past the welcome screen.
    [Tags]    release-gate    smoke    rc    p1    severity:blocker    reliability:stable
    Validate app launch and 1st screen with text "Welcome to Pera Wallet", and options of "Create a new wallet" and "Import an account"
    Validate Create a new account in pera app

Test Importing of account via 24 and 25 word recovery passphrases for Universal and Algo25 wallets
    [Documentation]    Import a 24-word Universal wallet then a 25-word Algo25 wallet in the same session
    [Tags]    mnemonic    p1    severity:blocker    reliability:stable
    Import an account via recovery passphrase

Test Node change to Testnet
    [Documentation]    After creating a wallet, user can navigate to Developer Settings and switch to TestNet
    [Tags]    p1    severity:blocker    reliability:stable
    Changing Node to Testnet after creating a new wallet

Test import accounts using Universal wallet passphrases
    [Documentation]    Fresh user can import a Universal wallet using a 24-word passphrase
    [Tags]    mnemonic    p1    severity:blocker    reliability:stable
    Import accounts using Universal wallet passphrases

Test import accounts using Algo25 wallet passphrases
    [Documentation]    Fresh user can import an Algo25 wallet using a 25-word passphrase
    [Tags]    mnemonic    p1    severity:blocker    reliability:stable
    Import accounts using Algo25 wallet passphrases

Test Add new account to existing HD wallet
    [Documentation]    After first HD wallet creation, "Add Account" should add a 2nd account from the same seed
    [Tags]    p1    severity:blocker    reliability:stable
    Add New Account To Existing HD Wallet

Test Create Algo25 account for existing user via Other Options
    [Documentation]    "See Other Options" on AddAccount screen should reveal and allow creation of an Algo25 account
    [Tags]    p1    severity:blocker    reliability:stable
    Create Algo25 Account For Existing User

Test See Other Options toggle reveals Watch and Algo25 options
    [Documentation]    Tapping "See Other Options" on the AddAccount screen must reveal Watch Address and Algo25 buttons
    [Tags]    p1    severity:blocker    reliability:stable
    Verify See Other Options Toggle Shows Additional Options

Test Close AddAccount screen returns to home screen
    [Documentation]    Tapping the close button on the AddAccount screen must return user to Portfolio Value home
    [Tags]    p2    severity:blocker    reliability:stable
    Close AddAccount Screen Returns To Home Screen

Test Watch address using testID locators and direct Algorand address
    [Documentation]    Watch account added via direct Algorand address using testID-stable locators (bypasses NFD)
    [Tags]    p1    severity:blocker    reliability:stable
    Watch Address Using TestID Locators

Test All import option buttons accessible via testID
    [Documentation]    All 5 import options on ImportAccountOptions screen must be reachable by testID accessibility identifier
    [Tags]    p1    severity:blocker    reliability:stable
    Verify All Import Options Accessible Via TestID

Test A second account cannot take a name the wallet already uses
    [Documentation]    The app shows the name-taken error and keeps Finish disabled, then releases
    ...                both once a free name is typed.
    ...
    ...                PARKED: ExcludeFromCI until a build newer than the duplicate-name gate. The
    ...                naming screen in the build this suite runs against passes neither
    ...                errorMessage nor isDisabled to NameAccountForm, so Finish is never disabled
    ...                and no error can appear. Drop ExcludeFromCI once the suite runs a build
    ...                whose onboarding NameAccountScreen computes isNameTaken.
    [Tags]    p1    severity:major    reliability:unverified    ExcludeFromCI
    Open Naming Screen For A Second Account
    Account Name Should Be Refused As Taken    ${TEST_ACCOUNT_NAME}
    Account Name Should Be Accepted    ${SECOND_ACCOUNT_NAME}

Test The duplicate-name check ignores case and padding
    [Documentation]    The clash is on the normalised name, so a differently-cased, space-padded
    ...                copy is refused too. Without this a user types " ashish " and gets a second
    ...                account that reads as identical everywhere the name is shown.
    ...
    ...                PARKED for the same reason as the case above.
    [Tags]    p2    severity:major    reliability:unverified    ExcludeFromCI
    Open Naming Screen For A Second Account
    Account Name Should Be Refused As Taken    ${SPACE}${SPACE}ashish${SPACE}${SPACE}

Test The clear icon empties the account name and blocks Finish
    [Documentation]    The clear icon empties the name field and Finish goes back to disabled, so
    ...                an account cannot be created nameless.
    ...
    ...                PARKED: the clear icon itself is old, but Finish disabling on an empty name
    ...                arrived with the same change as the duplicate-name gate, so this cannot pass
    ...                on an older build either. Un-park with the two cases above.
    [Tags]    p2    severity:minor    reliability:unverified    ExcludeFromCI
    Open Naming Screen For A Second Account
    Type Account Name    ${SECOND_ACCOUNT_NAME}
    Wait Until Page Contains Element    ${ACCOUNT_NAME_CLEAR_BUTTON}    timeout=15s
    Click Element    ${ACCOUNT_NAME_CLEAR_BUTTON}
    # The clear icon is rendered only while the field has a value, so its disappearance is the
    # app's own statement that the field is now empty.
    Wait Until Page Does Not Contain Element    ${ACCOUNT_NAME_CLEAR_BUTTON}    timeout=10s
    Expect Element    ${FINISH_BUTTON}    disabled    timeout=10s    retry_interval=1s
