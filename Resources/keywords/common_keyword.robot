*** Settings ***
Library    AppiumLibrary
Resource    ../utils_and_variables/common_vars.robot
# Library    OperatingSystem


*** Keywords ***

Close app
    Close Application

# platform handling keywords
Open Test Application
    [Arguments]    ${platform}=ios    # Default to iOS if not specified
    Run Keyword If    '${platform.lower()}' == 'ios'    Open iOS Application
    ...    ELSE    Open Android Application

Open iOS Application
    ${iOS_caps}=    Create Dictionary
    ...    platformName=ios
    ...    platformVersion=16
    ...    deviceName=iPhone 14 Pro
    ...    app=bs://724bc7ab6e2485e11ac6c5e9bafeb2a27ecb7ed0
    ...    automationName=XCUITest
    ...    autoGrantPermissions=true
    ...    projectName=Pera Algo Wallet iOS
    ...    buildName=PERA iOS - #7174
    Open Application    ${REMOTE_URL}    &{iOS_caps}

Open Android Application
    ${Android_caps}=    Create Dictionary
    ...    platformName=android
    ...    platformVersion=14.0
    ...    deviceName=Samsung Galaxy S24 Ultra
    ...    app=bs://022fbabc7c692f2ccd73287a7402925d431e988b
    ...    automationName=UiAutomator2
    ...    autoGrantPermissions=true
    ...    projectName=Pera Algo Wallet Android
    ...    buildName=PERA Android - #0000
    Open Application    ${REMOTE_URL}    &{Android_caps}