*** Settings ***
Library    AppiumLibrary
Library    BuiltIn

*** Variables ***
# BrowserStack credentials
${BROWSERSTACK_USERNAME}    ashishsharma_WR6DdO
${BROWSERSTACK_ACCESS_KEY}  BTaJ8qK7fxhzTTs6MEwc
# Create account Using UiSelector format from Appium Inspector
${CREATE_ACCOUNT_BUTTON}    xpath=//android.widget.TextView[@text="Create a new account"]
${ACCOUNT_NAME_FIELD}       xpath=//android.widget.EditText[@resource-id="com.algorand.android:id/textInputEditText"]
${FINISH_BUTTON}           xpath=//android.widget.Button[@resource-id="com.algorand.android:id/nextButton"]
${TEST_ACCOUNT_NAME}       Ashish
# After account creation
${Plus_button_}        xpath=//android.widget.Button[@resource-id="com.algorand.android:id/secondaryButton"]


*** Keywords ***
Close app
    Close Application

Validate splash screen with Welcome to Pera Wallet & Create a new account texts
    # Wait with retries and debugging
    Wait Until Keyword Succeeds    3x    15s    Page Should Contain Element    ${CREATE_ACCOUNT_BUTTON}
    
    # Debugging info
    Capture Page Screenshot
    ${source}=    Get Source
    Log    ${source}

Validate Create a new account in pera app
    # Recorded steps from Appium Inspector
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
    # Click the finish button to complete account creation
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=10s
    Click Element    ${FINISH_BUTTON}