*** Settings ***
Library         AppiumLibrary
Variables       ../variables/config.py


*** Variables ***
# Terms & Conditions acceptance gate (PERA-4468) — bottom sheet shown after tapping Create/Import
# on a fresh install. Defined here (not in onboarding locators) so every suite that reaches a
# wallet via common setup keywords can resolve it. testID -> name/label on iOS.
${TERMS_AGREE_BUTTON}       xpath=//*[@name='terms_agree_button' or @label='terms_agree_button' or @name='I Agree' or @label='I Agree']


*** Keywords ***
Handle Terms Gate If Present
    [Documentation]    PERA-4468: tapping Create/Import on a fresh install opens a Terms &
    ...                Conditions bottom sheet that must be accepted before the flow proceeds.
    ...                Tolerant no-op once the current terms version is already accepted.
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${TERMS_AGREE_BUTTON}    timeout=8s
    IF    ${shown}
        Click Element    ${TERMS_AGREE_BUTTON}
        Sleep    1s
    END

Close app
    [Documentation]    Closes the current application session.
    Close Application

Open Test Application
    [Documentation]    Opens the app and creates/navigates to an account for non-onboarding tests.
    Open Application    ${BROWSERSTACK_URL}
    Sleep    5s
    Dismiss App Launch Notification Prompt
    Ensure Account Exists

Open Test Application For Onboarding
    [Documentation]    Opens the app for onboarding tests — no account setup, lands on welcome or home screen.
    Open Application    ${BROWSERSTACK_URL}
    Sleep    5s
    Dismiss App Launch Notification Prompt

Dismiss App Launch Notification Prompt
    [Documentation]    Dismisses the system notification permission dialog if shown at launch.
    ${allow_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible
    ...    xpath=//XCUIElementTypeButton[@name="Allow"]
    ...    timeout=8s
    IF    ${allow_visible}
        Click Element    xpath=//XCUIElementTypeButton[@name="Allow"]
        Sleep    2s
    END

Ensure Account Exists
    [Documentation]    If the welcome screen is showing, creates a wallet so non-onboarding tests have an account to work with.
    ${welcome_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible
    ...    accessibility_id=onboarding_create_wallet_button
    ...    timeout=10s
    IF    ${welcome_visible}    Create Quick Test Wallet

Create Quick Test Wallet
    [Documentation]    Creates a wallet with the default auto-generated name for test setup purposes.
    Click Element    accessibility_id=onboarding_create_wallet_button
    Handle Terms Gate If Present
    Wait Until Element Is Visible    accessibility_id=name_account_finish_button    timeout=30s
    Click Element    accessibility_id=name_account_finish_button
    Dismiss PIN Prompt If Showing
    Dismiss Banners Carousel Modal If Present
    Wait Until Page Contains Element    accessibility_id=account_selection_button    timeout=30s

Dismiss PIN Prompt If Showing
    [Documentation]    Dismisses the PIN security prompt that appears after first wallet creation in new app builds.
    ${pin_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible
    ...    accessibility_id=pin_security_prompt_not_now_button
    ...    timeout=8s
    IF    ${pin_visible}
        Click Element    accessibility_id=pin_security_prompt_not_now_button
        Sleep    2s
    END

Dismiss Banners Carousel Modal If Present
    [Documentation]    v7.0.1 shows a promo "banners carousel" modal over Home after the first wallet
    ...                creation; it occludes account_selection_button so a Wait-Until-Visible on Home
    ...                fails. Close it if present. No-op on later launches / when absent.
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible
    ...    accessibility_id=banners_carousel_modal_close
    ...    timeout=8s
    IF    ${shown}
        Click Element    accessibility_id=banners_carousel_modal_close
        Sleep    1s
    END
