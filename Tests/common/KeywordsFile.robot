*** Settings ***
Library    AppiumLibrary
# Library    OperatingSystem

*** Variables ***
${BROWSERSTACK_USERNAME}    ashishsharma_WR6DdO
${BROWSERSTACK_ACCESS_KEY}  BTaJ8qK7fxhzTTs6MEwc

# Android elements
${CREATE_ACCOUNT_BUTTON}    xpath=//android.widget.TextView[@text="Create a new account"]
${ACCOUNT_NAME_FIELD}       xpath=//android.widget.EditText[@resource-id="com.algorand.android:id/textInputEditText"]
${FINISH_BUTTON}           xpath=//android.widget.Button[@resource-id="com.algorand.android:id/nextButton"]
${TEST_ACCOUNT_NAME}       Ashish
${Plus_button_}        xpath=//android.widget.Button[@resource-id="com.algorand.android:id/secondaryButton"]

# iOS elements
${CREATE_ACCOUNT_BUTTON_IOS}    accessibility_id=Create a new wallet
${IMPORT_ACCOUNT_BUTTON_IOS}    accessibility_id=Import an account
${Clear_Text_IOS}       accessibility_id=Clear text
${Skip_button_IOS}       xpath=//XCUIElementTypeStaticText[@name="Skip for now"]
${ACCOUNT_NAME_FIELD_IOS}       xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeTextField[2]
${FINISH_BUTTON_IOS}           xpath=//XCUIElementTypeStaticText[@name="Finish Account Creation"]
${TEST_ACCOUNT_NAME_IOS}       Ashish
${Pin_Not_Now_button_IOS}        xpath=//XCUIElementTypeStaticText[@name="Not now"]
${Start_Using_Pera_Wallet}        xpath=//XCUIElementTypeButton[@name="Start Using Pera Wallet"]
${Allow_Notification}        xpath=//XCUIElementTypeButton[@name="Allow"]
${Plus_button_IOS}        xpath=//XCUIElementTypeButton[@name="icon management add"]
${Cross_icon_ios}        xpath=//XCUIElementTypeButton[@name="icon close"]


*** Keywords ***

Close app
    Close Application
# Android app test case
Validate splash screen with Welcome to Pera Wallet & Create a new account texts
    Wait Until Keyword Succeeds    3x    15s    Page Should Contain Element    ${CREATE_ACCOUNT_BUTTON}
    Capture Page Screenshot
    ${source}=    Get Source
    Log    ${source}

Validate Create a new account in pera app
    Wait Until Page Contains Element    ${CREATE_ACCOUNT_BUTTON}    timeout=30s
    Click Element    ${CREATE_ACCOUNT_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_NAME_FIELD}    timeout=15s
    Input Text    ${ACCOUNT_NAME_FIELD}    ${TEST_ACCOUNT_NAME}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=10s
    Click Element    ${FINISH_BUTTON}

Add Another Account with Predefined/random account name
    Wait Until Page Contains Element    ${Plus_button_}    timeout=30s
    Click Element    ${Plus_button_}
    Wait Until Page Contains Element    ${CREATE_ACCOUNT_BUTTON}    timeout=30s
    Click Element    ${CREATE_ACCOUNT_BUTTON}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=10s
    Click Element    ${FINISH_BUTTON}
# iOS app test case
Validate splash screen with Welcome to Pera Wallet & Create a new account texts iOS
    Wait Until Keyword Succeeds    3x    15s    Page Should Contain Element    ${CREATE_ACCOUNT_BUTTON_IOS}
    Wait Until Keyword Succeeds    3x    15s    Page Should Contain Element    ${IMPORT_ACCOUNT_BUTTON_IOS}
    Capture Page Screenshot
    ${source}=    Get Source
    Log    ${source}

Validate Create a new account in pera app iOS
    Wait Until Page Contains Element    ${CREATE_ACCOUNT_BUTTON_IOS}    timeout=30s
    Click Element    ${CREATE_ACCOUNT_BUTTON_IOS}
    # Wait Until Element Is Visible    ${Skip_button_IOS}    timeout=15s
    # Click Element    ${Skip_button_IOS}
    Wait Until Element Is Visible    ${ACCOUNT_NAME_FIELD_IOS}    timeout=15s
    Input Text    ${ACCOUNT_NAME_FIELD_IOS}    ${TEST_ACCOUNT_NAME_IOS}
    Wait Until Element Is Visible    ${FINISH_BUTTON_IOS}    timeout=10s
    Click Element    ${FINISH_BUTTON_IOS}
    # Wait Until Element Is Visible    ${Pin_Not_Now_button_IOS}    timeout=10s
    # Click Element    ${Pin_Not_Now_button_IOS}
    # Wait Until Element Is Visible    ${Start_Using_Pera_Wallet}    timeout=10s
    # Click Element    ${Start_Using_Pera_Wallet}
    Wait Until Element Is Visible    ${Allow_Notification}    timeout=10s
    Click Element    ${Allow_Notification}
    Wait Until Element Is Visible    ${Plus_button_IOS}    timeout=10s
    Click Element    ${Plus_button_IOS}
    Wait Until Page Contains Element    ${CREATE_ACCOUNT_BUTTON_IOS}    timeout=30s
    Click Element    ${CREATE_ACCOUNT_BUTTON_IOS}
    Wait Until Element Is Visible    ${FINISH_BUTTON_IOS}    timeout=10s
    Click Element    ${FINISH_BUTTON_IOS}
    Wait Until Element Is Visible    ${Plus_button_IOS}    timeout=10s
    Click Element    ${Plus_button_IOS}
    Wait Until Page Contains Element    ${Cross_icon_ios}    timeout=30s
    Click Element    ${Cross_icon_ios}

# New platform handling keywords
Open Test Application
    [Arguments]    ${platform}=ios    # Default to iOS if not specified
    Run Keyword If    '${platform.lower()}' == 'ios'    Open iOS Application
    ...    ELSE    Open Android Application

Open iOS Application
    ${caps}=    Create Dictionary
    ...    platformName=ios
    ...    platformVersion=16
    ...    deviceName=iPhone 14 Pro
    ...    app=bs://724bc7ab6e2485e11ac6c5e9bafeb2a27ecb7ed0
    ...    automationName=XCUITest
    ...    autoGrantPermissions=true
    ...    projectName=Pera Algo Wallet iOS
    ...    buildName=PERA iOS - #7174
    Open Application    http://${BROWSERSTACK_USERNAME}:${BROWSERSTACK_ACCESS_KEY}@hub-cloud.browserstack.com/wd/hub    &{caps}

Open Android Application
    ${caps}=    Create Dictionary
    ...    platformName=android
    ...    platformVersion=12.0
    ...    deviceName=Samsung Galaxy S22 Ultra
    ...    app=bs://022fbabc7c692f2ccd73287a7402925d431e988b
    ...    automationName=UiAutomator2
    ...    autoGrantPermissions=true
    Open Application    http://${BROWSERSTACK_USERNAME}:${BROWSERSTACK_ACCESS_KEY}@hub-cloud.browserstack.com/wd/hub    &{caps}


# Library    AppiumLibrary
# # Library    BuiltIn

# *** Variables ***
# # BrowserStack credentials
# ${BROWSERSTACK_USERNAME}    ashishsharma_WR6DdO
# ${BROWSERSTACK_ACCESS_KEY}  BTaJ8qK7fxhzTTs6MEwc

# # Android elements
# ${CREATE_ACCOUNT_BUTTON}    xpath=//android.widget.TextView[@text="Create a new account"]
# ${ACCOUNT_NAME_FIELD}       xpath=//android.widget.EditText[@resource-id="com.algorand.android:id/textInputEditText"]
# ${FINISH_BUTTON}           xpath=//android.widget.Button[@resource-id="com.algorand.android:id/nextButton"]
# ${TEST_ACCOUNT_NAME}       Ashish
# # After account creation
# ${Plus_button_}        xpath=//android.widget.Button[@resource-id="com.algorand.android:id/secondaryButton"]

# # iOS elements
# ${CREATE_ACCOUNT_BUTTON_IOS}    xpath=//XCUIElementTypeStaticText[@name="Create a new account"]
# ${Skip_button_IOS}       xpath=//XCUIElementTypeStaticText[@name="Skip for now"]
# ${ACCOUNT_NAME_FIELD_IOS}       xpath=//XCUIElementTypeTextField[@value="MQVRTR...S7N76E"]
# ${FINISH_BUTTON_IOS}           xpath=//XCUIElementTypeStaticText[@name="Finish Account Creation"]
# ${TEST_ACCOUNT_NAME_IOS}       Ashish
# ${Pin_Not_Now_button_IOS}        xpath=//XCUIElementTypeStaticText[@name="Not now"]
# ${Start_Using_Pera_Wallet}        xpath=//XCUIElementTypeButton[@name="Start Using Pera Wallet"]
# ${Allow_Notification}        xpath=//XCUIElementTypeButton[@name="Allow"]
# ${Plus_button_IOS}        xpath=//XCUIElementTypeButton[@name="icon management add"]
# ${Cross_icon_ios}    accessibilityid=icon close



# *** Keywords ***
# Close app
#     Close Application

# #Android app test case
# Validate splash screen with Welcome to Pera Wallet & Create a new account texts
#     # Wait with retries and debugging
#     Wait Until Keyword Succeeds    3x    15s    Page Should Contain Element    ${CREATE_ACCOUNT_BUTTON}
    
#     # Debugging info
#     Capture Page Screenshot
#     ${source}=    Get Source
#     Log    ${source}

# Validate Create a new account in pera app
#     # Recorded steps from Appium Inspector
#     Wait Until Page Contains Element    ${CREATE_ACCOUNT_BUTTON}    timeout=30s
#     Click Element    ${CREATE_ACCOUNT_BUTTON}
    
#     Wait Until Element Is Visible    ${ACCOUNT_NAME_FIELD}    timeout=15s
#     Input Text    ${ACCOUNT_NAME_FIELD}    ${TEST_ACCOUNT_NAME}
    
#     Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=10s
#     Click Element    ${FINISH_BUTTON}

# Add Another Account with Predefined/random account name
#     Wait Until Page Contains Element    ${Plus_button_}    timeout=30s
#     Click Element    ${Plus_button_}
#     Wait Until Page Contains Element    ${CREATE_ACCOUNT_BUTTON}    timeout=30s
#     Click Element    ${CREATE_ACCOUNT_BUTTON}
#     # Click the finish button to complete account creation
#     Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=10s
#     Click Element    ${FINISH_BUTTON}

# # iOS app test case
# Validate splash screen with Welcome to Pera Wallet & Create a new account texts iOS
#     # Wait with retries and debugging
#     Wait Until Keyword Succeeds    3x    15s    Page Should Contain Element    ${CREATE_ACCOUNT_BUTTON_IOS}
    
#     # Debugging info
#     Capture Page Screenshot
#     ${source}=    Get Source
#     Log    ${source}
# Validate Create a new account in pera app iOS
#     # Recorded steps from Appium Inspector
#     Wait Until Page Contains Element    ${CREATE_ACCOUNT_BUTTON_IOS}    timeout=30s
#     Click Element    ${CREATE_ACCOUNT_BUTTON_IOS}
    
#     Wait Until Element Is Visible    ${Skip_button_IOS}    timeout=15s
#     Click Element    ${Skip_button_IOS}
    
#     Wait Until Element Is Visible    ${ACCOUNT_NAME_FIELD_IOS}    timeout=15s
#     Input Text    ${ACCOUNT_NAME_FIELD_IOS}    ${TEST_ACCOUNT_NAME_IOS}
    
#     Wait Until Element Is Visible    ${FINISH_BUTTON_IOS}    timeout=10s
#     Click Element    ${FINISH_BUTTON_IOS}
#     Wait Until Element Is Visible    ${Pin_Not_Now_button_IOS}    timeout=10s
#     Click Element    ${Pin_Not_Now_button_IOS}
#     Wait Until Element Is Visible    ${Start_Using_Pera_Wallet}    timeout=10s
#     Click Element    ${Start_Using_Pera_Wallet}
#     Wait Until Element Is Visible    ${Allow_Notification}    timeout=10s
#     Click Element    ${Allow_Notification}
#     Wait Until Element Is Visible    ${Plus_button_IOS}    timeout=10s
#     Click Element    ${Plus_button_IOS}
#     Wait Until Page Contains Element    ${Cross_icon_ios}    timeout=30s
#     Click Element    ${Cross_icon_ios}

        