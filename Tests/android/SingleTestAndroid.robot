# *** Settings ***
# Library    AppiumLibrary
# Library    OperatingSystem
# Resource   ../common/KeywordsFile.robot

# Test Setup     Open app
# Test Teardown  Close app

# *** Variables ***
# ${REMOTE_URL}    http://${BROWSERSTACK_USERNAME}:${BROWSERSTACK_ACCESS_KEY}@hub-cloud.browserstack.com/wd/hub
# ${APP_ID}       bs://022fbabc7c692f2ccd73287a7402925d431e988b

# *** Keywords ***
# Open app
#     ${caps}=    Create Dictionary
#     ...    platformName=android
#     ...    platformVersion=%{BROWSERSTACK_PLATFORM_VERSION=12.0}
#     ...    deviceName=%{BROWSERSTACK_DEVICE_NAME=Samsung Galaxy S22 Ultra}
#     ...    app=${APP_ID}
#     ...    autoGrantPermissions=true
#     ...    browserstack.debug=true
#     ...    browserstack.networkLogs=true
#     ...    browserstack.idleTimeout=300
#     ...    browserstack.percy.enabled=true
#     ...    browserstack.percy.captureMode=auto
#     ...    buildName=stage-android
#     ...    projectName=Pera Algo Wallet
#     ...    browserstack.local=true
    
#     Open Application    ${REMOTE_URL}    &{caps}
#     Set Appium Timeout    30 seconds

# *** Test Cases ***
# Launch test on Pera app
#     Validate splash screen with Welcome to Pera Wallet & Create a new account texts
#     Validate Create a new account in pera app
#     Add Another Account with Predefined/random account name

*** Settings ***
Library    AppiumLibrary
Resource   ../common/KeywordsFile.robot

Test Setup     Open app
Test Teardown  Close app

*** Keywords ***
Open app
    Open Application    http://${BROWSERSTACK_USERNAME}:${BROWSERSTACK_ACCESS_KEY}@hub-cloud.browserstack.com/wd/hub
    Set Appium Timeout    30 seconds
    Sleep    5s
    Capture Page Screenshot    app_launched_android.png

*** Test Cases ***
Launch test on Pera app
    Validate splash screen with Welcome to Pera Wallet & Create a new account texts
    Validate Create a new account in pera app
    Add Another Account with Predefined/random account name
