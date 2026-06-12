*** Settings ***
Library    AppiumLibrary
Variables    ../utils_and_variables/variables.py

*** Keywords ***
Close app
    [Documentation]    Closes the current application session.
    Close Application

Open Test Application
    [Arguments]    ${platform}=ios
    [Documentation]    Opens the app and creates/navigates to an account for non-onboarding tests.
    Open Application    ${BROWSERSTACK_URL}
    Sleep    5s
    Dismiss iOS Notification Prompt If Present
    Ensure Account Exists

Open Test Application For Onboarding
    [Arguments]    ${platform}=ios
    [Documentation]    Opens the app for onboarding tests — no account setup, lands on welcome or home screen.
    Open Application    ${BROWSERSTACK_URL}
    Sleep    5s
    Dismiss iOS Notification Prompt If Present

Dismiss iOS Notification Prompt If Present
    [Documentation]    Dismisses the iOS system notification permission dialog if shown at launch.
    ${allow_visible}=    Run Keyword And Return Status    Wait Until Element Is Visible    xpath=//XCUIElementTypeButton[@name="Allow"]    timeout=8s
    IF    ${allow_visible}
        Click Element    xpath=//XCUIElementTypeButton[@name="Allow"]
        Sleep    2s
    END

Ensure Account Exists
    [Documentation]    If the welcome screen is showing, creates a wallet so non-onboarding tests have an account to work with.
    ${welcome_visible}=    Run Keyword And Return Status    Wait Until Element Is Visible    accessibility_id=onboarding_create_wallet_button    timeout=10s
    IF    ${welcome_visible}
        Create Quick Test Wallet
    END

Create Quick Test Wallet
    [Documentation]    Creates a wallet with the default auto-generated name for test setup purposes.
    Click Element    accessibility_id=onboarding_create_wallet_button
    Wait Until Element Is Visible    accessibility_id=name_account_finish_button    timeout=30s
    Click Element    accessibility_id=name_account_finish_button
    Dismiss PIN Prompt If Showing
    Wait Until Element Is Visible    accessibility_id=account_selection_button    timeout=30s

Dismiss PIN Prompt If Showing
    [Documentation]    Dismisses the PIN security prompt that appears after first wallet creation in new app builds.
    ${pin_visible}=    Run Keyword And Return Status    Wait Until Element Is Visible    accessibility_id=pin_security_prompt_not_now_button    timeout=8s
    IF    ${pin_visible}
        Click Element    accessibility_id=pin_security_prompt_not_now_button
        Sleep    2s
    END
