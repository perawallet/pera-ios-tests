*** Settings ***
Library    AppiumLibrary
Library    CSVLibrary
Library    OperatingSystem
Resource    ../../locators/ios/onboarding_locators_ios.robot
Library    ../../utils_and_variables/QrCodeScanner.py
#Library    AppiumLibrary    autoGrantPermissions=true
Library    Collections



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
    Wait Until Page Contains Element    ${Enter_Recovery_Passphrase1_IOS}    timeout=30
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
    Wait Until Element Is Visible    ${Recover_button_after_passphrase_IOS}    timeout=30
    Click Element    ${Recover_button_after_passphrase_IOS}

    Wait Until Element Is Visible    ${Select_all_accounts_to_recover_IOS}    timeout=30s
    Click Element    ${Select_all_accounts_to_recover_IOS}
    Click Element    ${FINISH_BUTTON_IOS}
    Wait Until Element Is Visible    ${Continue_button_no_rekey_account_screen_IOS}    timeout=30s
    Click Element    ${Continue_button_no_rekey_account_screen_IOS}
    Wait Until Element Is Visible    ${Countine_button_Congratulations_screen_IOS}    timeout=30s
    Click Element    ${Countine_button_Congratulations_screen_IOS}
    Wait Until Element Is Visible    ${Allow_Notification}    timeout=10s
    Click Element    ${Allow_Notification}
    Wait Until Element Is Visible    ${Plus_button_IOS}    timeout=30s
    Click Element    ${Plus_button_IOS}
    Wait Until Element Is Visible    ${Import_wallet_IOS}    timeout=60s
    Click Element    ${Import_wallet_IOS}
    Wait Until Element Is Visible    ${Recover_Account_IOS}    timeout=15
    Click Element    ${Recover_Account_IOS}
    Wait Until Page Contains Element    ${Algo25_Wallet_IOS}    timeout=15
    Click Element    ${Algo25_Wallet_IOS}
    Wait Until Element Is Visible    ${Recover Algorand_Algo25_Wallet_IOS}    timeout=15
    Click Element    ${Recover Algorand__Algo25_Wallet_IOS}
    Wait Until Element Is Visible    ${Enter_Recovery_Passphrase1_IOS}    timeout=30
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
    Wait Until Element Is Visible    ${Recover_button_after_passphrase_IOS}    timeout=30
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

Change Node to Testnet from Mainnet
    Wait Until Page Contains Element    ${CREATE_ACCOUNT_BUTTON_IOS}    timeout=30s
    Click Element    ${CREATE_ACCOUNT_BUTTON_IOS}
    Wait Until Element Is Visible    ${FINISH_BUTTON_IOS}    timeout=10s
    Click Element    ${FINISH_BUTTON_IOS}
    Wait Until Element Is Visible    ${Allow_Notification}    timeout=10s
    Click Element    ${Allow_Notification}
    Wait Until Element Is Visible    ${Setting_button_IOS}    timeout=10s
    Click Element    ${Setting_button_IOS}
    Scroll Down    ${Get_Help_IOS}
    Wait Until Element Is Visible    ${Developer_Settings_IOS}    timeout=30s
    Click Element    ${Developer_Settings_IOS}
    Wait Until Element Is Visible    ${Node_Settings_IOS}    timeout=30s
    Click Element    ${Node_Settings_IOS}
    Wait Until Element Is Visible    ${TestNet_IOS}    timeout=10s
    Click Element    ${TestNet_IOS}
    Wait Until Element Is Visible    ${Back_button_IOS}    timeout=10s
    Click Element    ${Back_button_IOS}
    Wait Until Element Is Visible    ${Back_button_IOS}    timeout=10s
    Click Element    ${Back_button_IOS}
    Wait Until Element Is Visible    ${Home_IOS}    timeout=10s
    Click Element    ${Home_IOS}

Import an Rekeyed account via recovery passphrase - Testnet
    Change Node to Testnet from Mainnet
    Wait Until Element Is Visible    ${Plus_button_IOS}    timeout=10s
    Click Element    ${Plus_button_IOS}
    Wait Until Element Is Visible    ${Import_wallet_IOS}    timeout=10s
    Click Element    ${Import_wallet_IOS}
    Wait Until Element Is Visible    ${Recover_Account_IOS}    timeout=15
    Click Element    ${Recover_Account_IOS}
    Wait Until Page Contains Element    ${Universal_Wallet24_IOS}    timeout=15
    Click Element    ${Universal_Wallet24_IOS}
    Wait Until Element Is Visible    ${Recover_Algorand_Universal_Wallet_IOS}    timeout=15
    Click Element    ${Recover_Algorand_Universal_Wallet_IOS}
    Wait Until Page Contains Element    ${Enter_Recovery_Passphrase1_IOS}    timeout=30
    # Input the 24 words recovery passphrase
    Input Text    ${Enter_Recovery_Passphrase1_IOS}     ${Recovery_Passphrase1}
    Input Text    ${Enter_Recovery_Passphrase2_IOS}     ${Recovery_Passphrase2}
    Input Text    ${Enter_Recovery_Passphrase3_IOS}     ${Recovery_Passphrase3}
    Input Text    ${Enter_Recovery_Passphrase4_IOS}     ${Recovery_Passphrase4}
    Input Text    ${Enter_Recovery_Passphrase5_IOS}     ${Recovery_Passphrase5}
    Input Text    ${Enter_Recovery_Passphrase6_IOS}     ${Recovery_Passphrase6}
    Input Text    ${Enter_Recovery_Passphrase7_IOS}     ${Recovery_Passphrase7}
    Input Text    ${Enter_Recovery_Passphrase8_IOS}     ${Recovery_Passphrase8}
    Input Text    ${Enter_Recovery_Passphrase9_IOS}     ${Recovery_Passphrase9}
    Input Text    ${Enter_Recovery_Passphrase10_IOS}    ${Recovery_Passphrase10}
    Input Text    ${Enter_Recovery_Passphrase11_IOS}    ${Recovery_Passphrase11}
    Input Text    ${Enter_Recovery_Passphrase12_IOS}    ${Recovery_Passphrase12}
    Input Text    ${Enter_24Recovery_Passphrase13_IOS}    ${Recovery_Passphrase13}
    Input Text    ${Enter_24Recovery_Passphrase14_IOS}    ${Recovery_Passphrase14}
    Input Text    ${Enter_24Recovery_Passphrase15_IOS}    ${Recovery_Passphrase15}
    Input Text    ${Enter_24Recovery_Passphrase16_IOS}    ${Recovery_Passphrase16}
    Input Text    ${Enter_24Recovery_Passphrase17_IOS}    ${Recovery_Passphrase17}
    Input Text    ${Enter_24Recovery_Passphrase18_IOS}    ${Recovery_Passphrase18}
    Input Text    ${Enter_24Recovery_Passphrase19_IOS}    ${Recovery_Passphrase19}
    Input Text    ${Enter_24Recovery_Passphrase20_IOS}    ${Recovery_Passphrase20}
    Input Text    ${Enter_24Recovery_Passphrase21_IOS}    ${Recovery_Passphrase21}
    Input Text    ${Enter_24Recovery_Passphrase22_IOS}    ${Recovery_Passphrase22}
    Input Text    ${Enter_24Recovery_Passphrase23_IOS}    ${Recovery_Passphrase23}
    Input Text    ${Enter_24Recovery_Passphrase24_IOS}    ${Recovery_Passphrase24}
    Wait Until Element Is Visible    ${Recover_button_after_passphrase_IOS}    timeout=10
    Click Element    ${Recover_button_after_passphrase_IOS}
    Wait Until Element Is Visible    ${Select_all_accounts_to_recover_IOS}    timeout=30s
    Click Element    ${Select_all_accounts_to_recover_IOS}
    Wait Until Element Is Visible    ${FINISH_BUTTON_IOS}    timeout=30s
    Click Element    ${FINISH_BUTTON_IOS}
    Wait Until Element Is Visible    ${Select_Rekey_Accounts_IOS}    timeout=30s
    Click Element    ${Select_Rekey_Accounts_IOS}
    Wait Until Element Is Visible    ${Choose_Rekeyed_Account_IOS}    timeout=30s
    Click Element    ${Choose_Rekeyed_Account_IOS}
    Wait Until Element Is Visible    ${Countine_button_Congratulations_screen_IOS}    timeout=30s
    Click Element    ${Countine_button_Congratulations_screen_IOS}
    # Wait Until Element Is Visible    ${Portfolio_Value_Home_IOS}    timeout=10s
    # ${Home_Portfolio}    Get Text    ${Portfolio_Value_Home_IOS}
    # Log To Console    ${Home_Portfolio}
    # Element Should Contain Text    ${Portfolio_Value_Home_IOS}  Portfolio Value
    Capture Page Screenshot

    #Scan for Rekey account
Scan for rekeyed accounts  
    Wait Until Page Contains Element    ${IMPORT_ACCOUNT_BUTTON_IOS}    timeout=30s
    Click Element    ${IMPORT_ACCOUNT_BUTTON_IOS}
    Wait Until Element Is Visible    ${Recover_Account_IOS}    timeout=15
    Click Element    ${Recover_Account_IOS}
    Wait Until Page Contains Element    ${Universal_Wallet24_IOS}    timeout=15
    Click Element    ${Universal_Wallet24_IOS}
    Wait Until Element Is Visible    ${Recover_Algorand_Universal_Wallet_IOS}    timeout=15
    Click Element    ${Recover_Algorand_Universal_Wallet_IOS}
    Wait Until Page Contains Element    ${Enter_Recovery_Passphrase1_IOS}    timeout=30
    Input Text    ${Enter_Recovery_Passphrase1_IOS}    quote
    Input Text    ${Enter_Recovery_Passphrase2_IOS}    bag
    Input Text    ${Enter_Recovery_Passphrase3_IOS}    enhance
    Input Text    ${Enter_Recovery_Passphrase4_IOS}    flee
    Input Text    ${Enter_Recovery_Passphrase5_IOS}    exclude
    Input Text    ${Enter_Recovery_Passphrase6_IOS}    fury
    Input Text    ${Enter_Recovery_Passphrase7_IOS}    wasp
    Input Text    ${Enter_Recovery_Passphrase8_IOS}    neck
    Input Text    ${Enter_Recovery_Passphrase9_IOS}    swing
    Input Text    ${Enter_Recovery_Passphrase10_IOS}    hero
    Input Text    ${Enter_Recovery_Passphrase11_IOS}    region
    Input Text    ${Enter_Recovery_Passphrase12_IOS}    child
    Input Text    ${Enter_24Recovery_Passphrase13_IOS}    boost
    Input Text    ${Enter_24Recovery_Passphrase14_IOS}    tortoise
    Input Text    ${Enter_24Recovery_Passphrase15_IOS}    angry
    Input Text    ${Enter_24Recovery_Passphrase16_IOS}    still
    Input Text    ${Enter_24Recovery_Passphrase17_IOS}    hint
    Input Text    ${Enter_24Recovery_Passphrase18_IOS}    sponsor
    Input Text    ${Enter_24Recovery_Passphrase19_IOS}    use
    Input Text    ${Enter_24Recovery_Passphrase20_IOS}    suggest
    Input Text    ${Enter_24Recovery_Passphrase21_IOS}    estate
    Input Text    ${Enter_24Recovery_Passphrase22_IOS}    seminar
    Input Text    ${Enter_24Recovery_Passphrase23_IOS}    tone
    Input Text    ${Enter_24Recovery_Passphrase24_IOS}    fan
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
    Wait Until Element Is Visible    ${Account_locators_on_Home_IOS}    timeout=10s
    Click Element    ${Account_locators_on_Home_IOS}
    Wait Until Element Is Visible    ${More_button_IOS}    timeout=10s
    Click Element    ${More_button_IOS}
    Wait Until Element Is Visible    ${Rescan_Rekeyed_Accounts_IOS}    timeout=10s
    Click Element    ${Rescan_Rekeyed_Accounts_IOS}
    Wait Until Element Is Visible    ${Continue_button_no_rekey_account_screen_IOS}    timeout=10s
    Click Element    ${Continue_button_no_rekey_account_screen_IOS}
    Capture Page Screenshot
    # Wait Until Element Is Visible    ${Start_Rekey_Process_IOS}    timeout=10s
    # Click Element    ${Start_Rekey_Process_IOS}
    # Wait Until Element Is Visible    ${Select_Account_To_Rekey_IOS}    timeout=10
    # Click Element    ${Select_Account_To_Rekey_IOS}
    # Wait Until Element Is Visible    ${Confirm_Rekeying_IOS}    timeout=10
    # Click Element    ${Confirm_Rekeying_IOS}
    # Wait Until Element Is Visible    ${Confirm_Rekeying_Again_IOS}    timeout=10
    # Click Element    ${Confirm_Rekeying_Again_IOS}

# Import wallet from QR Code this feature is not support by browser-stack opensource version, try to decode the QR code and then import it.
Import an account via QR Code
    [Documentation]    This will check the functionality till camera will get open to scan QR code and decode the QR code only Image injection isnt supported by current plan of browserstack
    Wait Until Page Contains Element    ${IMPORT_ACCOUNT_BUTTON_IOS}    timeout=30s
    Click Element    ${IMPORT_ACCOUNT_BUTTON_IOS}
    Wait Until Element Is Visible    ${Recover_account_with_QR_code_IOS}    timeout=15
    Click Element    ${Recover_account_with_QR_code_IOS}
    Handle Camera Permission Popup
    Wait Until Page Contains Element    ${QR_SCANNER_VIEW_IOS}    timeout=15
    ${qr_content}=    Scan QR From File    ${QR_CODE_IMAGE_PATH}
    Should Not Be Empty    ${qr_content}    QR code should be detected
    Log    QR Code Content: ${qr_content}
    # Log To Console    QR Code Content: ${qr_content}
    # Inject QR Code To Device    ${QR_CODE_IMAGE_PATH}
    # Wait Until Page Contains Element    ${Recover_button_after_passphrase_IOS}    30s
    Capture Page Screenshot


Handle Camera Permission Popup
    [Documentation]    Combines all possible methods with special handling
    
    # 1. First try standard locators with extended timeout
    ${standard_locators}=    Create List
    ...    xpath=//XCUIElementTypeButton[@name="OK" and @visible="true"]
    ...    accessibility_id=OK
    ...    chain=**/XCUIElementTypeButton[`name == "OK"`]
    ...    xpath=//XCUIElementTypeButton[contains(@label, "OK")]
    
    FOR    ${locator}    IN    @{standard_locators}
        ${status}=    Run Keyword And Return Status    Click Allow Button    ${locator}
        Exit For Loop If    ${status}==True
    END
    
    # 2. If standard methods fail, try system alert handling
    Run Keyword If    ${status}==False    Handle SystemAlert
    
    # 3. As final fallback, use coordinates from your screenshot
    Run Keyword If    ${status}==False    Tap Allow Coordinates

Click Allow Button
        [Arguments]    ${locator}
        Wait Until Page Contains Element    ${locator}    15s
        Click Element    ${locator}
        ${post_click_status}=    Run Keyword And Return Status    Page Should Not Contain Element    ${locator}    5s
        RETURN    ${post_click_status}

Handle SystemAlert
        Execute Script    {"script": "mobile: alert", "args": [{"action": "accept"}]}
        Sleep    2s

Tap Allow Coordinates
        [Documentation]    Uses coordinates from your screenshot (x=20, y=458) with adjustments
        Click A Point    70    500
        Sleep    3s

# Inject QR Code To Device
#     [Arguments]    ${IMAGE_PATH}
    
#     # Convert image to base64
#     ${file_bytes}=    Get Binary File    ${IMAGE_PATH}
#     ${base64_image}=    Evaluate    __import__('base64').b64encode($file_bytes).decode('ascii')    modules=base64
    
#     # Method 1: BrowserStack specific injection
#     ${status}=    Run Keyword And Return Status
#     ...    Execute Script    browserstack_executor: {"action":"cameraImageInjection","arguments":{"image":"${base64_image}"}}
    
#     # Method 2: Fallback for older BrowserStack versions
#     Run Keyword If    not ${status}
#     ...    Execute Script    mobile: pushFile, {"path": "/Users/anshoo/robot-appium-app-browserstack/QR.png", "payload": "${base64_image}"}
    
#     # Wait for injection to complete
#     Sleep    3s
#     Capture Page Screenshot

# Get Binary File As Base64
#     [Arguments]    ${file_path}
#     ${file_bytes}=    Get Binary File    ${file_path}
#     ${base64_image}=    Evaluate    __import__('base64').b64encode($file_bytes).decode('ascii')    modules=base64
#     RETURN    ${base64_image}

Create a watch an wallet to recover the account
    Wait Until Page Contains Element    ${Create_New_Wallet_IOS}    timeout=30s
    Click Element    ${Create_New_Wallet_IOS}
    Wait Until Element Is Visible    ${FINISH_BUTTON_IOS}    timeout=10s
    Click Element    ${FINISH_BUTTON_IOS}
    Wait Until Element Is Visible    ${Allow_Notification}    timeout=10s
    Click Element    ${Allow_Notification}
    Wait Until Element Is Visible    ${Plus_button_IOS}    timeout=10s
    Click Element    ${Plus_button_IOS}
    Wait Until Element Is Visible    ${Watch_An_Address_IOS}    timeout=10s
    Click Element    ${Watch_An_Address_IOS}
    Wait Until Element Is Visible    ${Create_Watch_Account_IOS}    timeout=10s
    Click Element    ${Create_Watch_Account_IOS}
    Wait Until Element Is Visible    ${Input_Field_Create_Watch_Account_IOS}    timeout=10
    Input Text    ${Input_Field_Create_Watch_Account_IOS}    ${Value_Watch_Account_Address_IOS}
    Wait Until Element Is Visible    ${Create_Watch_Account_IOS}    timeout=10s
    Click Element    ${Create_Watch_Account_IOS}
    Wait Until Element Is Visible    ${FINISH_BUTTON_IOS}    timeout=10s
    Click Element    ${FINISH_BUTTON_IOS}
    Wait Until Element Is Visible    ${Countine_button_Congratulations_screen_IOS}    timeout=10s
    Click Element    ${Countine_button_Congratulations_screen_IOS}

Import via Algorand Secure Backup
    Wait Until Element Is Visible    ${ImportAccount_IOS}    timeout=10s
    Click Element    ${ImportAccount_IOS}
    Wait Until Element Is Visible    ${Algorand_Secure_Backup_IOS}    timeout=10s
    Click Element    ${Algorand_Secure_Backup_IOS}
    Wait Until Element Is Visible    ${Select_Your_Backup_File_Button_IOS}    timeout=10s
    Click Element    ${Select_Your_Backup_File_Button_IOS}
    Wait Until Element Is Visible    ${Browser_Button_In_Files_IOS}    timeout=10s
    Click Element    ${Browser_Button_In_Files_IOS}

Push Secure Backup File
    [Arguments]    ${file_path}
        Execute Script    mobile:pushFile, {"path": "/On My iPhone/2025-06-17_backup", "payload": "${file_path}"}

Push backup file to iOS devices
        ${file_bytes}=    Get Binary File    Resources/test_data/backups_files/2025-06-17_backup
        Push File    /On My iPhone/2025-06-17_backup    ${file_bytes}

        