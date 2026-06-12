*** Settings ***
Resource    ../keywords/common_keyword.robot
Resource    ../keywords/onboarding_keywords_ios.robot
Resource    ../keywords/pera_cards_keywords_ios.robot
Test Setup     Open Test Application For Onboarding
Test Teardown  Close app

*** Test Cases ***
Test UI should prompt the user to either "Create a new wallet" and "Import an account"
    Validate app launch and 1st screen with text "Welcome to Pera Wallet", and options of "Create a new wallet" and "Import an account" 
    
Test User should be to create a new wallet and name the new wallet
    Create a new wallet and name the new wallet

Test After a successful wallet creation there should be a confetti animation or Portfolio Value home screen
    After a successful wallet creation there should be a confetti animation or Portfolio Value home screen

Test If the user has an existing wallet, the UI should indicate that and give an option to add a new account to the existing wallet
    If the user has an existing wallet, the UI should indicate that and give an option to add a new account to the existing wallet

Test User should be able to choose from different ways to import an existing wallet
    User should be able to choose from different ways to import an existing wallet

Test User should be able to recover a Wallet by entering the Passphrase
    User should be able to recover a Wallet by entering the Passphrase

Test importing a wallet with rekeyed account
    [Documentation]   If there are any accounts rekeyed to the accounts which is being imported, this should be displayed accordingly and the user should have the chance to import those rekeyed accounts as well
    Importing a Wallet with Rekeyed account    ${REKEYED_ACCOUNT_24_WORD_MNEMONIC}

Test scan for rekeyed accounts after importing an account
    [Documentation]   Once the account has been imported, the user should have a chance to scan for rekeyed accounts at any time and import those accounts
    Scan for rekeyed accounts after importing an account
    
Test Scan for rekeyed accounts when earlier user has skipped rekeyed account import
    [Documentation]   Once the account has been imported, the user should have a chance to scan for rekeyed accounts at any time and import those accounts
    Scan for rekeyed accounts when earlier user has skipped rekeyed account import

Test After a successful wallet import verify the home content
    [Documentation]   After a successful wallet import verify any of the following the home content like portfolio value, accounts listed confetti animation etc
    After a successful wallet import verify the home screen UI element

Test User should be able to recover a Wallet by Create Watch Address
    Recovering a wallet by creating a watch address

Test User should be able to recover a Wallet by Importing via Algorand Secure Back Up
    [Tags]    FeatureNewVersion    ExcludeFromCI
    Import via Algorand Secure Backup

Test app launch & account creation test on Pera iOS app
    Validate app launch and 1st screen with text "Welcome to Pera Wallet", and options of "Create a new wallet" and "Import an account" 
    Validate Create a new account in pera app iOS

Test Importing of account via 24 and 25 words recovery passphares for Universal and Algo25 wallets iOS
    Import an account via recovery passphrase

Test Node change to Testnet
    Changing Node to Testnet after creating a new wallet


Test import accounts using Universal wallet passphrases
    [Documentation]   Importing an universal wallet only after fresh app launch
    Import accounts using Universal wallet passphrases
    

Test import accounts using Algo25 wallet passphrases
    [Documentation]   Importing an Algo25 wallet only after fresh app launch
    Import accounts using Algo25 wallet passphrases

Test Add new account to existing HD wallet
    [Documentation]    After creating the first HD wallet, the "Add Account" button should appear on the AddAccount screen and create a second account in the same HD wallet
    Add New Account To Existing HD Wallet

Test Create Algo25 account for existing user via Other Options
    [Documentation]    From the AddAccount screen, tapping "See Other Options" reveals Algo25; tapping it creates a new Algo25 account
    Create Algo25 Account For Existing User

Test See Other Options toggle reveals Watch and Algo25 options
    [Documentation]    Tapping "See Other Options" on the AddAccount screen should reveal Watch Address and Create Algo25 buttons
    Verify See Other Options Toggle Shows Additional Options

Test Close AddAccount screen returns to home screen
    [Documentation]    Tapping the X/close button on the AddAccount screen should dismiss it and return to the Portfolio Value home screen
    Close AddAccount Screen Returns To Home Screen

Test Watch address using testID locators and direct Algorand address
    [Documentation]    Adds a watch account by entering a direct Algorand address using testID-stable locators (not NFD)
    Watch Address Using TestID Locators

Test All import option buttons accessible via testID
    [Documentation]    All 5 import options on the ImportAccountOptions screen should be accessible via their testID accessibility identifiers
    Verify All Import Options Accessible Via TestID

