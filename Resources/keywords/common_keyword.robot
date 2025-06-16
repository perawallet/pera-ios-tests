*** Settings ***
Library    AppiumLibrary
Resource    ../utils_and_variables/common_vars.robot
Variables    ../utils_and_variables/variables.py
# Library    OperatingSystem
Library    ../utils_and_variables/variables.py    WITH NAME    VarsUtil


*** Keywords ***

Close app
    Close Application

Open Test Application
    [Arguments]    ${platform}=ios

    Log To Console    Attempting to open app for platform: ${platform}

    ${platform_caps}=    VarsUtil.Get Platform Capabilities    ${platform}

    ${bstack_options}=    Create Dictionary
    ...    userName=${BROWSERSTACK_USERNAME}
    ...    accessKey=${BROWSERSTACK_ACCESS_KEY}
    ...    projectName=${PROJECT_NAME}
    ...    buildName=${BUILD_NAME}
    ...    sessionName=${TEST_SESSION_NAME_PREFIX} (${platform})
    ...    local=false
    ...    idleTimeout=300

    ${desired_caps}=    Create Dictionary
    ...    platformName=${platform_caps}[platformName]
    ...    platformVersion=${platform_caps}[platformVersion]
    ...    deviceName=${platform_caps}[deviceName]
    ...    app=${platform_caps}[app]
    ...    automationName=${platform_caps}[automationName]
    ...    autoGrantPermissions=${platform_caps}[autoGrantPermissions]
    ...    bstack:options=${bstack_options}

    Log To Console    Opening App with Capabilities: ${desired_caps}

    Open Application    ${BROWSERSTACK_URL}    &{desired_caps}



# Open Test Application
#     [Arguments]    ${platform}=ios    # Default to iOS if not specified
#     Run Keyword If    '${platform.lower()}' == 'ios'    Open iOS Application
#     ...    ELSE    Open Android Application

# Open iOS Application
#     ${iOS_caps}=    Create Dictionary
#     ...    platformName=ios
#     ...    platformVersion=16
#     ...    deviceName=iPhone 14 Pro
#     ...    app=bs://724bc7ab6e2485e11ac6c5e9bafeb2a27ecb7ed0
#     ...    automationName=XCUITest
#     ...    autoGrantPermissions=true
#     ...    projectName=Pera Algo Wallet iOS
#     ...    buildName=PERA iOS - #7174
#     Open Application    ${REMOTE_URL}    &{iOS_caps}

# Open Android Application
#     ${Android_caps}=    Create Dictionary
#     ...    platformName=android
#     ...    platformVersion=14.0
#     ...    deviceName=Samsung Galaxy S24 Ultra
#     ...    app=bs://022fbabc7c692f2ccd73287a7402925d431e988b
#     ...    automationName=UiAutomator2
#     ...    autoGrantPermissions=true
#     ...    projectName=Pera Algo Wallet Android
#     ...    buildName=PERA Android - #0000
#     Open Application    ${REMOTE_URL}    &{Android_caps}