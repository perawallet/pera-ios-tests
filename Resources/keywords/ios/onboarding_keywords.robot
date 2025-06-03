*** Settings ***
Library    AppiumLibrary
Resource    ../../locators/ios/oboarding_locators.robot
# Library    OperatingSystem

*** Keywords ***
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
    # Wait Until Element Is Visible    ${Plus_button_IOS}    timeout=10s
    # Click Element    ${Plus_button_IOS}
    # Wait Until Page Contains Element    ${Cross_icon_ios}    timeout=30s
    # Click Element    ${Cross_icon_ios}
    