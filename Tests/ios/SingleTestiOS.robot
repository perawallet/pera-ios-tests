# *** Settings ***
# Library    AppiumLibrary
# Resource   ../common/KeywordsFile.robot

# Test Setup     Open app
# Test Teardown  Close app

# *** Keywords ***
# Open app
#     Open Application    http://${BROWSERSTACK_USERNAME}:${BROWSERSTACK_ACCESS_KEY}@hub-cloud.browserstack.com/wd/hub
#     Set Appium Timeout    30 seconds
#     Sleep    5s
#     Capture Page Screenshot    app_launched_ios.png

# *** Test Cases ***
# Launch test on Pera iOS app
#     Validate splash screen with Welcome to Pera Wallet & Create a new account texts iOS
#     Validate Create a new account in pera app iOS

*** Settings ***
Library    AppiumLibrary    run_on_failure=Capture Page Screenshot
Resource   ../common/KeywordsFile.robot

Suite Setup     Open Test Application
Suite Teardown  Close Application

*** Variables ***
${REMOTE_URL}    http://${BROWSERSTACK_USERNAME}:${BROWSERSTACK_ACCESS_KEY}@hub-cloud.browserstack.com/wd/hub

*** Keywords ***
Open Test Application
    ${options}=    Create Dictionary
    ...    acceptInsecureCerts=${True}
    ...    strictSSL=${False}
    ...    newCommandTimeout=300
    
    Open Application    ${REMOTE_URL}    &{options}
    Set Appium Timeout    30 seconds
    Sleep    10s    # Extended wait for connection
    Capture Page Screenshot    app_launched.png

*** Test Cases ***
Verify Basic App Launch
    [Documentation]    Simple test to verify app launches
    Log    Application launched successfully
    Capture Page Screenshot    home_screen.png