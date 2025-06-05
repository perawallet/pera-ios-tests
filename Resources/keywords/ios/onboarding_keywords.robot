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
    
# Recover account
Import an account via recovery passphrase
    Wait Until Page Contains Element    ${IMPORT_ACCOUNT_BUTTON_IOS}    timeout=30s
    Click Element    ${IMPORT_ACCOUNT_BUTTON_IOS}
    Wait Until Element Is Visible    ${Recover_Account_IOS}    timeout=15
    Click Element    ${Recover_Account_IOS}
    Wait Until Page Contains Element    ${Universal_Wallet24_IOS}    timeout=15
    Click Element    ${Universal_Wallet24_IOS}
    Wait Until Element Is Visible    ${Recover_Algorand_Universal_Wallet_IOS}    timeout=15
    Click Element    ${Recover_Algorand_Universal_Wallet_IOS}
    Wait Until Page Contains Element    ${Enter_Recovery_Passphrase1_IOS}    timeout=10
    # Input the 24 words recovery passphrase
    Input Text    ${Enter_Recovery_Passphrase1_IOS}    ${24Recovery_Passphrase1_IOS}
    Input Text    ${Enter_Recovery_Passphrase2_IOS}    ${24Recovery_Passphrase2_IOS}
    Input Text    ${Enter_Recovery_Passphrase3_IOS}    ${24Recovery_Passphrase3_IOS}
    Input Text    ${Enter_Recovery_Passphrase4_IOS}    ${24Recovery_Passphrase4_IOS}
    Input Text    ${Enter_Recovery_Passphrase5_IOS}    ${24Recovery_Passphrase5_IOS}
    Input Text    ${Enter_Recovery_Passphrase6_IOS}    ${24Recovery_Passphrase6_IOS}
    Input Text    ${Enter_Recovery_Passphrase7_IOS}    ${24Recovery_Passphrase7_IOS}
    Input Text    ${Enter_Recovery_Passphrase8_IOS}    ${24Recovery_Passphrase8_IOS}
    Input Text    ${Enter_Recovery_Passphrase9_IOS}    ${24Recovery_Passphrase9_IOS}
    Input Text    ${Enter_Recovery_Passphrase10_IOS}    ${24Recovery_Passphrase10_IOS}
    Input Text    ${Enter_Recovery_Passphrase11_IOS}    ${24Recovery_Passphrase11_IOS}
    Input Text    ${Enter_Recovery_Passphrase12_IOS}    ${24Recovery_Passphrase12_IOS}
    Input Text    ${Enter_24Recovery_Passphrase13_IOS}    ${24Recovery_Passphrase13_IOS}
    Input Text    ${Enter_24Recovery_Passphrase14_IOS}    ${24Recovery_Passphrase14_IOS}
    Input Text    ${Enter_24Recovery_Passphrase15_IOS}    ${24Recovery_Passphrase15_IOS}
    Input Text    ${Enter_24Recovery_Passphrase16_IOS}    ${24Recovery_Passphrase16_IOS}
    Input Text    ${Enter_24Recovery_Passphrase17_IOS}    ${24Recovery_Passphrase17_IOS}
    Input Text    ${Enter_24Recovery_Passphrase18_IOS}    ${24Recovery_Passphrase18_IOS}
    Input Text    ${Enter_24Recovery_Passphrase19_IOS}    ${24Recovery_Passphrase19_IOS}
    Input Text    ${Enter_24Recovery_Passphrase20_IOS}    ${24Recovery_Passphrase20_IOS}
    Input Text    ${Enter_24Recovery_Passphrase21_IOS}    ${24Recovery_Passphrase21_IOS}
    Input Text    ${Enter_24Recovery_Passphrase22_IOS}    ${24Recovery_Passphrase22_IOS}
    Input Text    ${Enter_24Recovery_Passphrase23_IOS}    ${24Recovery_Passphrase23_IOS}
    Input Text    ${Enter_24Recovery_Passphrase24_IOS}    ${24Recovery_Passphrase24_IOS}
    # Recovering universal wallet account
    Wait Until Element Is Visible    ${Recover_button_after_passphrase_IOS}    timeout=10
    Click Element    ${Recover_button_after_passphrase_IOS}

    Wait Until Element Is Visible    ${Select_all_accounts_to_recover_IOS}    timeout=30s
    Click Element    ${Select_all_accounts_to_recover_IOS}
    Click Element    ${FINISH_BUTTON_IOS}
    Wait Until Element Is Visible    ${Continue_button_no_rekey_account_screen_IOS}    timeout=30s
    Click Element    ${Continue_button_no_rekey_account_screen_IOS}
    Wait Until Element Is Visible    ${Countine_button_Congratulations_screen_IOS}    timeout=10s
    Click Element    ${Countine_button_Congratulations_screen_IOS}
    Wait Until Element Is Visible    ${Allow_Notification}    timeout=10s
    Click Element    ${Allow_Notification}
    Wait Until Element Is Visible    ${Plus_button_IOS}    timeout=30s
    Click Element    ${Plus_button_IOS}
    Wait Until Element Is Visible    ${Import_wallet_IOS}    timeout=30s
    Click Element    ${Import_wallet_IOS}
    Wait Until Element Is Visible    ${Recover_Account_IOS}    timeout=15
    Click Element    ${Recover_Account_IOS}
    Wait Until Page Contains Element    ${Algo25_Wallet_IOS}    timeout=15
    Click Element    ${Algo25_Wallet_IOS}
    Wait Until Element Is Visible    ${Recover Algorand_Algo25_Wallet_IOS}    timeout=15
    Click Element    ${Recover Algorand__Algo25_Wallet_IOS}
    Wait Until Element Is Visible    ${Enter_Recovery_Passphrase1_IOS}    timeout=10
    # Input the 25 words recovery passphrase
    Input Text    ${Enter_Recovery_Passphrase1_IOS}    ${25Recovery_Passphrase1_IOS}
    Input Text    ${Enter_Recovery_Passphrase2_IOS}    ${25Recovery_Passphrase2_IOS}
    Input Text    ${Enter_Recovery_Passphrase3_IOS}    ${25Recovery_Passphrase3_IOS}
    Input Text    ${Enter_Recovery_Passphrase4_IOS}    ${25Recovery_Passphrase4_IOS}
    Input Text    ${Enter_Recovery_Passphrase5_IOS}    ${25Recovery_Passphrase5_IOS}
    Input Text    ${Enter_Recovery_Passphrase6_IOS}    ${25Recovery_Passphrase6_IOS}
    Input Text    ${Enter_Recovery_Passphrase7_IOS}    ${25Recovery_Passphrase7_IOS}
    Input Text    ${Enter_Recovery_Passphrase8_IOS}    ${25Recovery_Passphrase8_IOS}
    Input Text    ${Enter_Recovery_Passphrase9_IOS}    ${25Recovery_Passphrase9_IOS}
    Input Text    ${Enter_Recovery_Passphrase10_IOS}    ${25Recovery_Passphrase10_IOS}
    Input Text    ${Enter_Recovery_Passphrase11_IOS}    ${25Recovery_Passphrase11_IOS}
    Input Text    ${Enter_Recovery_Passphrase12_IOS}    ${25Recovery_Passphrase12_IOS}
    Input Text    ${Enter_25Recovery_Passphrase13_IOS}    ${25Recovery_Passphrase13_IOS}
    Input Text    ${Enter_25Recovery_Passphrase14_IOS}    ${25Recovery_Passphrase14_IOS}
    Input Text    ${Enter_25Recovery_Passphrase15_IOS}    ${25Recovery_Passphrase15_IOS}
    Input Text    ${Enter_25Recovery_Passphrase16_IOS}    ${25Recovery_Passphrase16_IOS}
    Input Text    ${Enter_25Recovery_Passphrase17_IOS}    ${25Recovery_Passphrase17_IOS}
    Input Text    ${Enter_25Recovery_Passphrase18_IOS}    ${25Recovery_Passphrase18_IOS}
    Input Text    ${Enter_25Recovery_Passphrase19_IOS}    ${25Recovery_Passphrase19_IOS}
    Input Text    ${Enter_25Recovery_Passphrase20_IOS}    ${25Recovery_Passphrase20_IOS}
    Input Text    ${Enter_25Recovery_Passphrase21_IOS}    ${25Recovery_Passphrase21_IOS}
    Input Text    ${Enter_25Recovery_Passphrase22_IOS}    ${25Recovery_Passphrase22_IOS}
    Input Text    ${Enter_25Recovery_Passphrase23_IOS}    ${25Recovery_Passphrase23_IOS}
    Input Text    ${Enter_25Recovery_Passphrase24_IOS}    ${25Recovery_Passphrase24_IOS}
    Input Text    ${Enter_25Recovery_Passphrase25_IOS}    ${25Recovery_Passphrase25_IOS}
    # Recovering Algo25 wallet account
    Wait Until Element Is Visible    ${Recover_button_after_passphrase_IOS}    timeout=10
    Click Element    ${Recover_button_after_passphrase_IOS}
    Wait Until Element Is Visible    ${FINISH_BUTTON_IOS}    timeout=30s
    Click Element    ${FINISH_BUTTON_IOS}
    Wait Until Element Is Visible    ${Countine_button_Congratulations_screen_IOS}    timeout=30s
    Click Element    ${Countine_button_Congratulations_screen_IOS}
    # Wait Until Element Is Visible    ${Start_Using_Pera_Wallet_button_IOS}    timeout=30s
    # Click Element    ${Start_Using_Pera_Wallet_button_IOS}
    # Wait Until Element Is Visible    ${Allow_Notification}    timeout=10s
    # Click Element    ${Allow_Notification}
    Capture Page Screenshot