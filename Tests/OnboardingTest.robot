*** Settings ***
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/onboarding.resource

Test Setup          Open Test Application For Onboarding
Test Teardown       Close app


*** Test Cases ***
Test UI should prompt the user to either "Create a new wallet" and "Import an account"
    [Documentation]    Verify the welcome screen shows both entry-point options
    Validate app launch and 1st screen with text "Welcome to Pera Wallet", and options of "Create a new wallet" and "Import an account"

Test User should be able to create a new wallet and name the new wallet
    [Documentation]    Fresh user can create a wallet and set a custom account name
    Create a new wallet and name the new wallet

Test After a successful wallet creation there should be a confetti animation or Portfolio Value home screen
    [Documentation]    After first wallet creation, adding a 2nd account should show confetti or portfolio home
    After a successful wallet creation there should be a confetti animation or Portfolio Value home screen

Test If the user has an existing wallet, the UI should indicate that and give an option to add a new account to the existing wallet
    [Documentation]    Once an HD wallet exists, the account selection bottom sheet must show the "Add Account" option
    If the user has an existing wallet, the UI should indicate that and give an option to add a new account to the existing wallet

Test User should be able to choose from different ways to import an existing wallet
    [Documentation]    All 5 import options (recover, QR, Ledger, Pera Web, ASB) must be visible on the import screen
    User should be able to choose from different ways to import an existing wallet

Test User should be able to recover a Wallet by entering the Passphrase
    [Documentation]    Fresh user can recover a 24-word Universal wallet by entering the full passphrase
    [Tags]    mnemonic
    User should be able to recover a Wallet by entering the Passphrase

Test importing a wallet with rekeyed account
    [Documentation]    When importing an account that has rekeyed accounts, the UI should prompt to import those too
    [Tags]    mnemonic
    Importing a Wallet with Rekeyed account    ${REKEYED_ACCOUNT_24_WORD_MNEMONIC}

Test scan for rekeyed accounts after importing an account
    [Documentation]    After import, the user can manually trigger a rescan to find rekeyed accounts
    [Tags]    mnemonic
    Scan for rekeyed accounts after importing an account

Test Scan for rekeyed accounts when earlier user has skipped rekeyed account import
    [Documentation]    If the user skipped rekeyed accounts during import, they can still rescan later
    [Tags]    mnemonic
    Scan for rekeyed accounts when earlier user has skipped rekeyed account import

Test After a successful wallet import verify the home content
    [Documentation]    After importing a 24-word wallet, Portfolio Value element must be visible on the home screen
    [Tags]    mnemonic
    After a successful wallet import verify the home screen UI element

Test User should be able to recover a Wallet by Create Watch Address
    [Documentation]    User can add a watch-only account by entering a raw Algorand address
    Recovering a wallet by creating a watch address

Test User should be able to recover a Wallet by Importing via Algorand Secure Back Up
    [Documentation]    User can restore accounts from an Algorand Secure Backup (.asb) file
    [Tags]    ExcludeFromCI
    Import via Algorand Secure Backup

Test app launch and account creation test on Pera app
    [Documentation]    Smoke test: welcome screen visible, create wallet, add second account via HD flow
    Validate app launch and 1st screen with text "Welcome to Pera Wallet", and options of "Create a new wallet" and "Import an account"
    Validate Create a new account in pera app

Test Importing of account via 24 and 25 word recovery passphrases for Universal and Algo25 wallets
    [Documentation]    Import a 24-word Universal wallet then a 25-word Algo25 wallet in the same session
    [Tags]    mnemonic
    Import an account via recovery passphrase

Test Node change to Testnet
    [Documentation]    After creating a wallet, user can navigate to Developer Settings and switch to TestNet
    Changing Node to Testnet after creating a new wallet

Test import accounts using Universal wallet passphrases
    [Documentation]    Fresh user can import a Universal wallet using a 24-word passphrase
    [Tags]    mnemonic
    Import accounts using Universal wallet passphrases

Test import accounts using Algo25 wallet passphrases
    [Documentation]    Fresh user can import an Algo25 wallet using a 25-word passphrase
    [Tags]    mnemonic
    Import accounts using Algo25 wallet passphrases

Test Add new account to existing HD wallet
    [Documentation]    After first HD wallet creation, "Add Account" should add a 2nd account from the same seed
    Add New Account To Existing HD Wallet

Test Create Algo25 account for existing user via Other Options
    [Documentation]    "See Other Options" on AddAccount screen should reveal and allow creation of an Algo25 account
    Create Algo25 Account For Existing User

Test See Other Options toggle reveals Watch and Algo25 options
    [Documentation]    Tapping "See Other Options" on the AddAccount screen must reveal Watch Address and Algo25 buttons
    Verify See Other Options Toggle Shows Additional Options

Test Close AddAccount screen returns to home screen
    [Documentation]    Tapping the close button on the AddAccount screen must return user to Portfolio Value home
    Close AddAccount Screen Returns To Home Screen

Test Watch address using testID locators and direct Algorand address
    [Documentation]    Watch account added via direct Algorand address using testID-stable locators (bypasses NFD)
    Watch Address Using TestID Locators

Test All import option buttons accessible via testID
    [Documentation]    All 5 import options on ImportAccountOptions screen must be reachable by testID accessibility identifier
    Verify All Import Options Accessible Via TestID
