*** Settings ***
Library    AppiumLibrary
#Resource    ../utils_and_variables/common_vars.robot
Variables    ../utils_and_variables/variables.py

*** Keywords ***
Close app
    [Documentation]    Closes the current application session.
    Close Application

Open Test Application
    [Arguments]    ${platform}=ios
    [Documentation]    Opens the application with BrowserStack capabilities.
    Log To Console    Attempting to open app for platform: ${platform}
    Open Application    ${BROWSERSTACK_URL}
    Sleep    3s    # Wait for app to fully load
    Setup Test Account    # Create/import test account and navigate to account screen

Setup Test Account
    [Arguments]    ${account_type}=create    # Options: create, import
    [Documentation]    Creates or imports a test account and navigates to account screen
    Log To Console    Setting up test account with type: ${account_type} (iOS)...
    # Check if we're on welcome screen or already have an account
    ${welcome_visible}=    Run Keyword And Return Status    Wait Until Page Contains Element    accessibility_id=create_wallet_button    timeout=10s
    Run Keyword If    ${welcome_visible} and '${account_type}' == 'create'    Create New Test Account
    Run Keyword If    ${welcome_visible} and '${account_type}' == 'import'    Import Test Account
    Run Keyword If    not ${welcome_visible}    Navigate To Account Screen
    Log To Console    Test account setup completed (iOS).

Create New Test Account
    [Documentation]    Creates a new test wallet account
    Wait Until Page Contains Element    accessibility_id=create_wallet_button    timeout=30s
    Click Element    accessibility_id=create_wallet_button
    Wait Until Page Contains Element    accessibility_id=account_name_input    timeout=30s
    Input Text    accessibility_id=account_name_input    Test Account
    Wait Until Page Contains Element    accessibility_id=finish_button    timeout=30s
    Click Element    accessibility_id=finish_button
    Wait Until Page Contains Element    accessibility_id=account_screen    timeout=30s
    Log To Console    New test account created successfully.

Navigate To Account Screen
    [Documentation]    Navigates to the main account screen
    Wait Until Page Contains Element    accessibility_id=account_screen    timeout=30s
    Log To Console    Already on account screen or navigated successfully.

Open Test Application For Onboarding
    [Arguments]    ${platform}=ios
    [Documentation]    Opens the application for onboarding tests (without account setup).
    Log To Console    Attempting to open app for onboarding tests: ${platform}
    Open Application    ${BROWSERSTACK_URL}
    Sleep    5s
    Dismiss iOS Notification Prompt If Present
    Log To Console    App opened for onboarding tests - no account setup performed.

Dismiss iOS Notification Prompt If Present
    [Documentation]    Dismisses the iOS system notification permission dialog if it appears before the welcome screen
    ${allow_visible}=    Run Keyword And Return Status    Wait Until Element Is Visible    xpath=//XCUIElementTypeButton[@name="Allow"]    timeout=8s
    IF    ${allow_visible}
        Click Element    xpath=//XCUIElementTypeButton[@name="Allow"]
        Sleep    2s
    END

Import Test Account
    [Documentation]    Imports a test account using mnemonic from .env file (iOS version)
    Log To Console    Importing test account using mnemonic (iOS)...
    # Use the existing iOS import functionality from onboarding_keywords_ios.robot
    Import An Account    ${24_WORD_MNEMONIC}
    Wait Until Page Contains Element    accessibility_id=account_screen    timeout=30s
    Log To Console    Test account imported successfully (iOS).
