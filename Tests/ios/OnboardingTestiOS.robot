*** Settings ***
Resource    ../../Resources/keywords/common_keyword.robot
Resource    ../../Resources/keywords/ios/onboarding_keywords.robot
Test Setup     Open Test Application    platform=ios
Test Teardown  Close app

*** Test Cases ***
Test app launch & account creation test on Pera iOS app
    Validate splash screen with Welcome to Pera Wallet & Create a new account texts iOS
    Validate Create a new account in pera app iOS
Test Importing of acount via 24 and 25 words recovery passphares for Universal and Algo25 wallets
    Import an account via recovery passphrase    