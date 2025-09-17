*** Settings ***
Resource    ../keywords/common_keyword.robot
Resource    ../keywords/onboarding_keywords_ios.robot
Resource    ../keywords/pera_cards_keywords_ios.robot
Test Setup     Open Test Application    platform=ios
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
    Importing a Wallet with Rekeyed account- Testnet

Test app launch & account creation test on Pera iOS app
    Validate app launch and 1st screen with text "Welcome to Pera Wallet", and options of "Create a new wallet" and "Import an account" 
    Validate Create a new account in pera app iOS

Test Importing of account via 24 and 25 words recovery passphares for Universal and Algo25 wallets iOS
    Import an account via recovery passphrase

Test Node change & Importing of Rekeyed account iOS
    Import an Rekeyed account via recovery passphrase - Testnet

Test Importing of account via QR Code iOS
    [Tags]    QRCodeExternalDependency    ExcludeFromCI
    Import an account via QR Code

Test Scan for rekeyed accounts after importing an account iOS
    Scan for rekeyed accounts

Test Importing via Creating a watch account iOS
    Create a watch an wallet to recover the account

Test Importing of account via Algorand Secure Backup iOS
    Import via Algorand Secure Backup

Test import accounts using Universal wallet passphrases
    Import An Account    ${24_WORD_MNEMONIC}

Test import accounts using Algo25 wallet passphrases
    Import An Account    ${25_WORD_MNEMONIC}

Test PeraCard iOS
    Pera Cards - Validate Pera Cards screen    {ADD_PERA_CARDS_24_MNEMONIC}


