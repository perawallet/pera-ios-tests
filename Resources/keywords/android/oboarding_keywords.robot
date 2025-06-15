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
Recover an account via passphrase
    Wait Until Page Contains Element    ${Import_Account_Android}    timeout=30s
    Click Element    ${Import_Account_Android}
    Wait Until Page Contains Element    ${Recover_Account_Android}    timeout=30s
    Click Element    ${Recover_Account_Android}
    Wait Until Page Contains Element    ${Recover_Algorand_Account_Android}    timeout=30s
    Click Element    ${Recover_Algorand_Account_Android}
    
    # Enter recovery passphrase 1 to 9
    Wait Until Page Contains Element    ${Enter_Recovery_Passphrase1_Android}    timeout=30s
    Input Text    ${Enter_Recovery_Passphrase1_Android}    advice
    Input Text    ${Enter_Recovery_Passphrase2_Android}    accuse
    Input Text    ${Enter_Recovery_Passphrase3_Android}    hill
    Input Text    ${Enter_Recovery_Passphrase4_Android}    ankle
    Input Text    ${Enter_Recovery_Passphrase5_Android}    inside
    Input Text    ${Enter_Recovery_Passphrase6_Android}    mixed
    Input Text    ${Enter_Recovery_Passphrase7_Android}    silver
    Input Text    ${Enter_Recovery_Passphrase8_Android}    sentence
    Input Text    ${Enter_Recovery_Passphrase9_Android}    spot
    # Enter recovery passphrase 14 to 15
    Input Text    ${Enter_Recovery_Passphrase14_Android}   erosion
    Input Text    ${Enter_Recovery_Passphrase15_Android}   sunset
    
    Scroll    ${Enter_Recovery_Passphrase9_Android}    ${Enter_Recovery_Passphrase21_Android}
    # Enter recovery passphrase 10
    Input Text    ${Enter_Recovery_Passphrase10_Android}   mask

    Scroll    ${Enter_Recovery_Passphrase10_Android}    ${Enter_Recovery_Passphrase21_Android}
    # Enter recovery passphrase 11 to 12
    Input Text    ${Enter_Recovery_Passphrase11_Android}   bicycle
    Input Text    ${Enter_Recovery_Passphrase12_Android}   what

    Scroll    ${Enter_Recovery_Passphrase25_Android}    ${Enter_Recovery_Passphrase21_Android}
    # Enter recovery passphrase 13
    Input Text    ${Enter_Recovery_Passphrase11_Android}   online
    # Enter recovery passphrase 16 to 25
    Input Text    ${Enter_Recovery_Passphrase14_Android}   hero
    Input Text    ${Enter_Recovery_Passphrase15_Android}   favorite
    Input Text    ${Enter_Recovery_Passphrase16_Android}   away
    Input Text    ${Enter_Recovery_Passphrase17_Android}   dance
    Input Text    ${Enter_Recovery_Passphrase18_Android}   boat
    Input Text    ${Enter_Recovery_Passphrase19_Android}   oval
    Input Text    ${Enter_Recovery_Passphrase20_Android}   large
    Input Text    ${Enter_Recovery_Passphrase21_Android}   excuse
    Input Text    ${Enter_Recovery_Passphrase22_Android}   able
    Input Text    ${Enter_Recovery_Passphrase23_Android}   crisp
    # Wait Until Page Contains Element    ${Enter_Recovery_Passphrase23_Android}    timeout=30s
    # Click Element    ${Enter_Recovery_Passphrase23_Android}
    # Input Text    ${Enter_Recovery_Passphrase17_Android}   crisp
    Wait Until Page Contains Element    ${Recover_Button_After_Passphare_Android}    timeout=30s
    Click Element    ${Recover_Button_After_Passphare_Android}
    Capture Page Screenshot
    Wait Until Page Contains Element    ${Finish_Account_Creation_Button_Android}    timeout=30s
    Click Element    ${Finish_Account_Creation_Button_Android}
    Capture Page Screenshot

Create a new account with random name
    Wait Until Page Contains Element    ${CREATE_ACCOUNT_BUTTON}    timeout=30s
    Click Element    ${CREATE_ACCOUNT_BUTTON}
    Wait Until Page Contains Element    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=10s
    Click Element    ${FINISH_BUTTON}

Change node to TestNet
    Wait Until Page Contains Element    ${CREATE_ACCOUNT_BUTTON}    timeout=30s
    Click Element    ${CREATE_ACCOUNT_BUTTON}
    Wait Until Page Contains Element    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Wait Until Page Contains Element    ${Setting_Button_Android}    timeout=30s
    Click Element    ${Setting_Button_Android}
    Log Source
    Scroll Element Into View    ${Theme_Settings_Android}     
    Scroll    ${Theme_Settings_Android}    ${Get_Help_Android}                
    Wait Until Page Contains Element    ${Developer_Settings__Android}    timeout=30s
    Click Element    ${Developer_Settings__Android}
    Wait Until Page Contains Element    ${Node_Settings_Android}    timeout=30s
    Click Element    ${Node_Settings_Android}
    Wait Until Page Contains Element    ${TestNet_Radio_Button_Android}    timeout=30s
    Click Element    ${TestNet_Radio_Button_Android}
    Capture Page Screenshot
    Click Element    ${Back_Button_Android}
    Wait Until Page Contains Element    ${Back_Button_Android}    timeout=30s
    Click Element    ${Back_Button_Android}
    Wait Until Page Contains Element    ${Home_Button_Android}    timeout=30s
    Click Element    ${Home_Button_Android}

Import Rekeyed Account
    Change node to TestNet
    Wait Until Page Contains Element    ${Plus_button_}    timeout=30s
    Click Element    ${Plus_button_}
    Wait Until Page Contains Element    ${Import_Account_Android}    timeout=30s
    Click Element    ${Import_Account_Android}
    Wait Until Page Contains Element    ${Recover_Account_Android}    timeout=30s
    Click Element    ${Recover_Account_Android}
    Wait Until Page Contains Element    ${Recover_Algorand_Wallet_Android}    timeout=30s
    Click Element    ${Recover_Algorand_Wallet_Android}    
