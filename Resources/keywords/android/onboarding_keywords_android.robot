*** Settings ***
Library    AppiumLibrary
Resource    ../../locators/android/onboarding_locators_android.robot
Library    OperatingSystem
Library    Process
Library    RequestsLibrary
Variables    ../../utils_and_variables/variables.py
Library    ../../utils_and_variables/variables.py    WITH NAME    VarsUtil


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

    Enter 25 recovery passphrase for normal import

    Wait Until Page Contains Element    ${Recover_Button_After_Passphare_Android}    timeout=30s
    Click Element    ${Recover_Button_After_Passphare_Android}
    Capture Page Screenshot
    Wait Until Keyword Succeeds    60s    2s    Element Should Be Enabled   ${FINISH_BUTTON}
    Click Element    ${FINISH_BUTTON}
    Capture Page Screenshot

Enter 25 recovery passphrase for normal import
    Wait Until Page Contains Element    ${Enter_Recovery_Passphrase1_Android}    timeout=30s
    Input Text    ${Enter_Recovery_Passphrase1_Android}    ${25Recovery_Passphrase_Android}

    # Enter recovery passphrase 1 to 9
    # Input Text    ${Enter_Recovery_Passphrase1_Android}    advice
    # Input Text    ${Enter_Recovery_Passphrase2_Android}    accuse
    # Input Text    ${Enter_Recovery_Passphrase3_Android}    hill
    # Input Text    ${Enter_Recovery_Passphrase4_Android}    ankle
    # Input Text    ${Enter_Recovery_Passphrase5_Android}    inside
    # Input Text    ${Enter_Recovery_Passphrase6_Android}    mixed
    # Input Text    ${Enter_Recovery_Passphrase7_Android}    silver
    # Input Text    ${Enter_Recovery_Passphrase8_Android}    sentence
    # Input Text    ${Enter_Recovery_Passphrase9_Android}    spot
    # # Enter recovery passphrase 14 to 15
    # Input Text    ${Enter_Recovery_Passphrase14_Android}   erosion
    # Input Text    ${Enter_Recovery_Passphrase15_Android}   sunset
    
    # Scroll    ${Enter_Recovery_Passphrase9_Android}    ${Enter_Recovery_Passphrase21_Android}
    # # Enter recovery passphrase 10
    # Input Text    ${Enter_Recovery_Passphrase10_Android}   mask

    # Scroll    ${Enter_Recovery_Passphrase10_Android}    ${Enter_Recovery_Passphrase21_Android}
    # # Enter recovery passphrase 11 to 12
    # Input Text    ${Enter_Recovery_Passphrase11_Android}   bicycle
    # Input Text    ${Enter_Recovery_Passphrase12_Android}   what

    # Scroll    ${Enter_Recovery_Passphrase25_Android}    ${Enter_Recovery_Passphrase21_Android}
    # # Enter recovery passphrase 13
    # Input Text    ${Enter_Recovery_Passphrase11_Android}   online
    # # Enter recovery passphrase 16 to 25
    # Input Text    ${Enter_Recovery_Passphrase14_Android}   hero
    # Input Text    ${Enter_Recovery_Passphrase15_Android}   favorite
    # Input Text    ${Enter_Recovery_Passphrase16_Android}   away
    # Input Text    ${Enter_Recovery_Passphrase17_Android}   dance
    # Input Text    ${Enter_Recovery_Passphrase18_Android}   boat
    # Input Text    ${Enter_Recovery_Passphrase19_Android}   oval
    # Input Text    ${Enter_Recovery_Passphrase20_Android}   large
    # Input Text    ${Enter_Recovery_Passphrase21_Android}   excuse
    # Input Text    ${Enter_Recovery_Passphrase22_Android}   able
    # Input Text    ${Enter_Recovery_Passphrase23_Android}   crisp
    # # Wait Until Page Contains Element    ${Enter_Recovery_Passphrase23_Android}    timeout=30s
    # # Click Element    ${Enter_Recovery_Passphrase23_Android}
    # # Input Text    ${Enter_Recovery_Passphrase17_Android}   crisp

Enter 25 recovery passphrase for rekeyed account import
    Wait Until Page Contains Element    ${Enter_Recovery_Passphrase1_Android}    timeout=30s
    Input Text    ${Enter_Recovery_Passphrase1_Android}    ${Rekeyed_25Recovery_Passphrase_Android}

    # # Enter recovery passphrase 1 to 9
    # Wait Until Page Contains Element    ${Enter_Recovery_Passphrase1_Android}    timeout=30s
    # Input Text    ${Enter_Recovery_Passphrase1_Android}    error
    # Input Text    ${Enter_Recovery_Passphrase2_Android}    spell
    # Input Text    ${Enter_Recovery_Passphrase3_Android}    window
    # Input Text    ${Enter_Recovery_Passphrase4_Android}    room
    # Input Text    ${Enter_Recovery_Passphrase5_Android}    kite
    # Input Text    ${Enter_Recovery_Passphrase6_Android}    despair
    # Input Text    ${Enter_Recovery_Passphrase7_Android}    popular
    # Input Text    ${Enter_Recovery_Passphrase8_Android}    arch
    # Input Text    ${Enter_Recovery_Passphrase9_Android}    knife
    # # Enter recovery passphrase 14 to 15
    # Input Text    ${Enter_Recovery_Passphrase14_Android}   large
    # Input Text    ${Enter_Recovery_Passphrase15_Android}   stone
    # # Enter recovery passphrase 16 to 22
    # Input Text    ${Enter_Recovery_Passphrase16_Android}   venue
    # Input Text    ${Enter_Recovery_Passphrase17_Android}   put
    # Input Text    ${Enter_Recovery_Passphrase18_Android}   leopard
    # Input Text    ${Enter_Recovery_Passphrase19_Android}   ridge
    # Input Text    ${Enter_Recovery_Passphrase20_Android}   prize
    # Input Text    ${Enter_Recovery_Passphrase21_Android}   believe
    # Input Text    ${Enter_Recovery_Passphrase22_Android}   prevent

    # Execute Script    mobile: scroll    strategy=-android uiautomator    selector=new UiSelector().resourceId("com.algorand.android:id/passphraseInputEditText").instance(20)
    # # Enter recovery passphrase 10 to 13
    # Input Text    ${Enter_Recovery_Passphrase8_Android}   float
    # Input Text    ${Enter_Recovery_Passphrase9_Android}   right
    # Input Text    ${Enter_Recovery_Passphrase10_Android}   saddle
    # Input Text    ${Enter_Recovery_Passphrase11_Android}   chimney
    # # Enter recovery passphrase 23 to 25
    # Input Text    ${Enter_Recovery_Passphrase21_Android}   write
    # Input Text    ${Enter_Recovery_Passphrase22_Android}   ability
    # Input Text    ${Enter_Recovery_Passphrase23_Android}   law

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

    #Scroll
    Execute Script    mobile: scroll    strategy=-android uiautomator    selector=new UiSelector().text("Get Help")              
    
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
    Wait Until Page Contains Element    ${Recover_Algorand_Account_Android}    timeout=30s
    Click Element    ${Recover_Algorand_Account_Android}
    
    Enter 25 recovery passphrase for rekeyed account import

    Wait Until Keyword Succeeds    60s    2s    Element Should Be Enabled    ${Recover_Button_After_Passphare_Android}
    Click Element    ${Recover_Button_After_Passphare_Android}
    Wait Until Page Contains Element    ${Choose_ReKeyed_Account_Android}    timeout=30s
    Click Element    ${Choose_ReKeyed_Account_Android}
    Wait Until Page Contains Element    ${Add_ReKeyed_Account_Android}    timeout=30s
    Click Element    ${Add_ReKeyed_Account_Android}
    Wait Until Page Contains Element    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Capture Page Screenshot   

Scan for rekeyed account
    Change node to TestNet
    
    Wait Until Page Contains Element    ${Plus_button_}    timeout=30s
    Click Element    ${Plus_button_}
    Wait Until Page Contains Element    ${Import_Account_Android}    timeout=30s
    Click Element    ${Import_Account_Android}
    Wait Until Page Contains Element    ${Recover_Account_Android}    timeout=30s
    Click Element    ${Recover_Account_Android}
    Wait Until Page Contains Element    ${Recover_Algorand_Account_Android}    timeout=30s
    Click Element    ${Recover_Algorand_Account_Android}

    Wait Until Page Contains Element    ${Enter_Recovery_Passphrase1_Android}    timeout=30s
    Input Text    ${Enter_Recovery_Passphrase1_Android}    ${25Recover_Pasphrase_To_Rescan_Rekeyed_Account_Android}

    Wait Until Page Contains Element    ${Recover_Button_After_Passphare_Android}    timeout=30s
    Click Element    ${Recover_Button_After_Passphare_Android}
    Wait Until Keyword Succeeds    60s    2s    Element Should Be Enabled   ${FINISH_BUTTON}
    Click Element    ${FINISH_BUTTON}
    
    Wait Until Page Contains Element    ${Select_2ndAccount_On_Home_Android}    timeout=30s
    Click Element    ${Select_2ndAccount_On_Home_Android}
    Wait Until Page Contains Element    ${More_Button_On_Account_View_Android}    timeout=30s
    Click Element    ${More_Button_On_Account_View_Android}
    
    ${is_present}=    Run Keyword And Return Status    Page Should Contain Element    ${Rescan_Rekeyed_Account_Android}
    IF    '${is_present}' == 'True'
        Click Element    ${Rescan_Rekeyed_Account_Android}
        Wait Until Page Contains Element    ${Countinue_Button_When_No_Rekeyed_Account_Found_Android}    timeout=30s
        Click Element    ${Countinue_Button_When_No_Rekeyed_Account_Found_Android}
        Capture Page Screenshot
    ELSE
        Capture Page Screenshot
        # Fail    Element '${Rescan_Rekeyed_Account_Android}' not found — failing the test.
    END

Recover account through watch an Address
    Wait Until Page Contains Element    ${Watch_An_Address_Android}    timeout=30s
    Click Element    ${Watch_An_Address_Android}
    Wait Until Page Contains Element    ${Create_Watch_Account_Android}    timeout=30s
    Click Element    ${Create_Watch_Account_Android}
    Wait Until Page Contains Element    ${Input_Field_Create_Watch_Account_Android}    timeout=30s
    Input Text    ${Input_Field_Create_Watch_Account_Android}    ${Value_Watch_Account_Address_Android}
    Wait Until Page Contains Element    ${Confirm_Button_Create_Watch_Account_Android}    timeout=30s
    Click Element    ${Confirm_Button_Create_Watch_Account_Android}
    Wait Until Page Contains Element    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Wait Until Element Is Visible    ${Start_Using_Pera_Wallet_Button_Android}    timeout=10s
    Click Element    ${Start_Using_Pera_Wallet_Button_Android}
    Wait Until Element Is Visible    ${Not_Now_Button_Android}    timeout=10s
    Click Element    ${Not_Now_Button_Android}
    Capture Page Screenshot

Import Wallet via Algorand Secure Backup

    Test wallet import via Algorand Secure Backup Android

    Wait Until Page Contains Element    ${Import_Account_Android}    timeout=30s
    Click Element    ${Import_Account_Android}
    Wait Until Page Contains Element    ${Algorand_Secure_Backup_Import_Android}    timeout=30s
    Click Element    ${Algorand_Secure_Backup_Import_Android}
    Wait Until Page Contains Element    ${Backup_File_Upload_Button_Android}    timeout=30s
    Click Element    ${Backup_File_Upload_Button_Android}
    Wait Until Page Contains Element    ${Hamburger_Button_In_Mobile_Files_Android}    timeout=30s
    Click Element    ${Hamburger_Button_In_Mobile_Files_Android}
    Wait Until Page Contains Element    ${Download_From_Mobile_Files_Android}    timeout=30s
    Click Element    ${Download_From_Mobile_Files_Android}
    


*** Variables ***
${BROWSERSTACK_UPLOAD_URL}    https://api-cloud.browserstack.com/app-automate/upload
${BACKUP_FILE_PATH}           /Users/anshoo/robot-appium-app-browserstack/Resources/test_data/backups_files/2025-06-17_backup
${DEVICE_FILE_PATH}           /sdcard/Download/2025-06-17_backup
*** Keywords ***
Test wallet import via Algorand Secure Backup Android
    ${file_url}=    Upload Backup File To BrowserStack
    Transfer Backup To Device    ${file_url}
    Import Wallet From Backup
    

Upload Backup File To BrowserStack
    # 1. Verify file exists and is accessible
    File Should Exist    ${BACKUP_FILE_PATH}
    
    # 2. Create proper multipart form data with explicit content type
    ${file_data}=    Get Binary File    ${BACKUP_FILE_PATH}
    ${files}=    Create Dictionary    
    ...    file=(${BACKUP_FILE_PATH}, ${file_data}, application/octet-stream)
    
    # 3. Create auth and headers
    ${auth}=    Create List    ashishsharma_WR6DdO    BTaJ8qK7fxhzTTs6MEwc
    ${headers}=    Create Dictionary    
    ...    Content-Type=multipart/form-data
    
    # 4. Create session and make request
    Create Session    browserstack    https://api-cloud.browserstack.com    
    ...    auth=${auth}    
    ...    headers=${headers}
    
    ${response}=    POST On Session    browserstack    /app-automate/upload    
    ...    files=${files}    
    ...    expected_status=any
    
    # 5. Handle response
    ${status}=    Set Variable    ${response.status_code}
    Run Keyword If    ${status} == 422    
    ...    Fail    Upload failed - Invalid file format or size (422)
    Should Be Equal As Integers    ${status}    200    
    ...    msg=Upload failed (${status}): ${response.text}
    
    RETURN    ${response.json()}[app_url]

Transfer Backup To Device
    [Arguments]    ${file_url}
    ${params}=    Create Dictionary    
    ...    action=receive    
    ...    path=${DEVICE_FILE_PATH}    
    ...    data=${file_url}
    ${result}=    Execute Script    mobile:fileTransfer    ${params}
    Should Be Equal    ${result}    success    msg=File transfer failed

Import Wallet From Backup
    Click Element    id=btn_import
    Wait Until Page Contains    Backup File    10s
    Click Element    xpath=//*[@text="2025-06-17_backup"]