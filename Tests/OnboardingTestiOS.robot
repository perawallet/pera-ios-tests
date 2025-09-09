# *** Settings ***
# Resource    ../keywords/common_keyword.robot
# Resource    ../keywords/onboarding_keywords_ios.robot
# Resource    ../keywords/pera_cards_keywords_ios.robot
# Test Setup     Open Test Application    platform=ios
# Test Teardown  Close app

# *** Test Cases ***
# Test app launch & account creation test on Pera iOS app
#     Validate splash screen with Welcome to Pera Wallet & Create a new account texts iOS
#     Validate Create a new account in pera app iOS
# Test Importing of account via 24 and 25 words recovery passphares for Universal and Algo25 wallets iOS
#     Import an account via recovery passphrase
# Test Node change & Importing of Rekeyed account iOS
#     Import an Rekeyed account via recovery passphrase - Testnet
# Test Importing of account via QR Code iOS
#     [Tags]    QRCodeExternalDependency    ExcludeFromCI
#     Import an account via QR Code
# Test Scan for rekeyed accounts after importing an account iOS
#     Scan for rekeyed accounts
# Test Importing via Creating a watch account iOS
#     Create a watch an wallet to recover the account
# Test Importing of account via Algorand Secure Backup iOS
#     Import via Algorand Secure Backup

# Test import accounts using Universal wallet passphrases
#     # 24-word mnemonic example
#     Import An Account    ${24_WORD_MNEMONIC}
# Test import accounts using Algo25 wallet passphrases
#     # 25-word mnemonic example
#     Import An Account    ${25_WORD_MNEMONIC}
# Test PeraCard iOS
#     Pera Cards - Validate Pera Cards screen    {ADD_PERA_CARDS_24_MNEMONIC}

*** Settings ***
Resource    ../keywords/common_keyword.robot
Resource    ../keywords/onboarding_keywords_ios.robot
Resource    ../keywords/pera_cards_keywords_ios.robot
Test Setup     Open Test Application    platform=ios
Test Teardown  Close app

*** Test Cases ***
Test app launch & account creation test on Pera iOS app
    Validate splash screen with Welcome to Pera Wallet & Create a new account texts iOS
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


