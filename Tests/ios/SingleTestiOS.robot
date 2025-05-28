*** Settings ***
Resource    ../common/KeywordsFile.robot
Test Setup     Open Test Application    platform=ios
Test Teardown  Close app

*** Test Cases ***
Launch test on Pera iOS app
    Validate splash screen with Welcome to Pera Wallet & Create a new account texts iOS
    Validate Create a new account in pera app iOS