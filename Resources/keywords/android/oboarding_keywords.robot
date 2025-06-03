*** Settings ***
Library    AppiumLibrary
Resource    ../../locators/android/onboarding_locators.robot
# Library    OperatingSystem

*** Keywords ***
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