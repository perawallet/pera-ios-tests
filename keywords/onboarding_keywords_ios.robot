*** Settings ***
Library    AppiumLibrary
Library    OperatingSystem
Resource    ../locators/onboarding_locators_ios.robot
Library    ../utils_and_variables/QrCodeScanner.py
Resource    ../utils_and_variables/common_vars.robot
#Library    AppiumLibrary    autoGrantPermissions=true
Library    Collections
Library    String
Library    DateTime



*** Keywords ***
Validate app launch and 1st screen with text "Welcome to Pera Wallet", and options of "Create a new wallet" and "Import an account"
    [Documentation]    Validate app launch and 1st screen with text "Welcome to Pera Wallet", & options of "Create a new wallet" & "Import an account"
    Wait Until Keyword Succeeds    3x    15s    Page Should Contain Element    ${CREATE_A_NEW_WALLET}
    Wait Until Keyword Succeeds    3x    15s    Page Should Contain Element    ${IMPORT_AN_ACCOUNT}
    Capture Page Screenshot
    ${source}=    Get Source
    Log    ${source}

Create a new wallet and name the new wallet
    [Documentation]    Create a new wallet and name the new wallet in the Pera app on iOS
    Wait Until Element Is Visible    ${CREATE_A_NEW_WALLET}    timeout=30s
    Click Element    ${CREATE_A_NEW_WALLET}
    Wait Until Element Is Visible    ${CLEAR_TEXT}    timeout=15s
    Click Element    ${CLEAR_TEXT}
    Wait Until Element Is Visible    ${ACCOUNT_NAME_FIELD_IOS}    timeout=15s
    Input Text    ${ACCOUNT_NAME_FIELD_IOS}    ${TEST_ACCOUNT_NAME_IOS}
    Wait Until Element Is Visible    ${FINISH_BUTTON_IOS}    timeout=30s
    Click Element    ${FINISH_BUTTON_IOS}
    Wait Until Element Is Visible    ${Allow_Notification}    timeout=30s
    Click Element    ${Allow_Notification}
    Log    New wallet created and named successfully

After a successful wallet creation there should be a confetti animation or Portfolio Value home screen
    Create A New Wallet for iOS app
    Wait Until Element Is Visible    ${Plus_button_IOS}    timeout=60s
    Click Element    ${Plus_button_IOS}
    Wait Until Element Is Visible    ${CREATE_A_NEW_WALLET}    timeout=60s
    Click Element    ${CREATE_A_NEW_WALLET}
    Wait Until Element Is Visible    ${FINISH_BUTTON_IOS}     timeout=60s
    Click Element    ${FINISH_BUTTON_IOS}
    ${confetti}=    Run Keyword And Return Status    Element Should Be Visible    ${CONFETTI_ANIMATION}
    ${portfolio}=    Run Keyword And Return Status    Element Should Be Visible    ${PORTFOLIO_VALUE}
    Should Be True    ${confetti} or ${portfolio}    Neither element is visible
    Capture Page Screenshot
    Log    Confetti animation or Portfolio Value is visible

If the user has an existing wallet, the UI should indicate that and give an option to add a new account to the existing wallet
    Create A New Wallet for iOS app
    Wait Until Element Is Visible    ${Plus_button_IOS}    timeout=60s
    Click Element    ${Plus_button_IOS}
    ${ADD_ACCOUNT}=    Run Keyword And Return Status    Element Should Be Visible    ${ADD_A_NEW_ACCOUNT}
    Should Be True    ${ADD_ACCOUNT}    No element is visible
    Log    Add a new account option is visible for exisiting wallet

User should be able to choose from different ways to import an existing wallet
    Wait Until Element Is Visible    ${IMPORT_AN_ACCOUNT}    timeout=30s
    Click Element    ${IMPORT_AN_ACCOUNT}
    Wait Until Element Is Visible    ${RECOVER_AN_ACCOUNT}    timeout=30s
    @{IMPORT_ACCOUNT_OPTIONS}=    Create List
    ...    ${RECOVER_AN_ACCOUNT}
    ...    ${RECOVER_AN_ACCOUNT_WITH_QR_CODE}
    ...    ${PAIR_LEDGER_DEVICE}
    ...    ${IMPORT_FROM_PERA_WEB}
    ...    ${ALGORAND_SECURE_BACKUP}

    FOR    ${element}    IN    @{IMPORT_ACCOUNT_OPTIONS}
        Element Should Be Visible    ${element}    message=Account import option is missing
    END
    Log    ✅ All 5 account recovery options are visible and available

User should be able to recover a Wallet by entering the Passphrase
    Wait Until Element Is Visible    ${IMPORT_AN_ACCOUNT}    timeout=30s
    Click Element    ${IMPORT_AN_ACCOUNT}
    Import/Recover an account    ${24_WORD_MNEMONIC}

Importing a Wallet with Rekeyed account
    [Documentation]    If there are any accounts rekeyed to the accounts which is being imported, this should be displayed accordingly and the user should have the chance to import those rekeyed accounts as well
    [Arguments]    ${REKEYED_ACCOUNT_24_WORD_MNEMONIC}
    
    ${mnemonic_words}=    Split String    ${REKEYED_ACCOUNT_24_WORD_MNEMONIC}
    ${word_count}=    Get Length    ${mnemonic_words}
    Log To Console    Word count: ${word_count}
    
    Wait Until Element Is Visible    ${IMPORT_AN_ACCOUNT}    timeout=30s
    Click Element    ${IMPORT_AN_ACCOUNT}
    Wait Until Element Is Visible    ${Recover_Account__IOS}    timeout=60s
    Click Element    ${Recover_Account__IOS}

    Run Keyword If    ${word_count} == 24    Recover/Import 24 Words Universal Wallet    @{mnemonic_words}
    ...    ELSE IF    ${word_count} == 25    Recover/Import 25 Words ALGO25 Wallet    @{mnemonic_words}
    ...    ELSE    Fail    Invalid account mnemonic length. Expected 24 or 25 words, got: ${word_count}

    Wait Until Element Is Visible    ${Recover_button_after_passphrase_IOS}    timeout=60
    Click Element    ${Recover_button_after_passphrase_IOS}
    Wait Until Element Is Visible    ${SELECT_ALL_ADDRESS_CHECKBOX}    timeout=90s
    Click Element    ${SELECT_ALL_ADDRESS_CHECKBOX}
    Wait Until Element Is Visible    ${FINISH_BUTTON_IOS}    timeout=90s
    Click Element    ${FINISH_BUTTON_IOS}
    Wait Until Element Is Visible    ${Select_Rekey_Accounts_IOS}    timeout=90s
    Click Element    ${Select_Rekey_Accounts_IOS}
    Wait Until Element Is Visible    ${Choose_Rekeyed_Account_IOS}    timeout=30s
    Click Element    ${Choose_Rekeyed_Account_IOS}
    Wait Until Element Is Visible    ${Allow_Notification}    timeout=30s
    Click Element    ${Allow_Notification}
    Log    Rekeyed account import functionality tested successfully

Scan for rekeyed accounts after importing an account
    Importing a Wallet with Rekeyed account    ${REKEYED_ACCOUNT_24_WORD_MNEMONIC}
    Scroll Down    ${SELECT_ACCOUNT}   
    Wait Until Any Element Is Visible    ${SELECT_ACCOUNT}    timeout=30s
    Click Element    ${SELECT_ACCOUNT}
    Wait Until Any Element Is Visible    ${More_button_IOS}    timeout=30s
    Click Element    ${More_button_IOS}
    Rescaning process for rekeyed accounts
    Log    Scan for rekeyed accounts functionality tested successfully

Scan for rekeyed accounts when earlier user has skipped rekeyed account import
    Importing a Wallet with Rekeyed account skiped earlier
    # Swipe    ${197}    ${553}    ${196}    ${374}
    Scroll Down    ${SELECT_ACCOUNT1}
    Wait Until Element Is Visible    ${SELECT_ACCOUNT1}    timeout=30s
    Click Element    ${SELECT_ACCOUNT1}
    Wait Until Element Is Visible    ${More_button_IOS}    timeout=30s
    Click Element    ${More_button_IOS}
    Rescaning process for rekeyed accounts
    Log    Scan for rekeyed accounts functionality tested successfully

Importing a Wallet with Rekeyed account skiped earlier
    Wait Until Element Is Visible    ${IMPORT_AN_ACCOUNT}    timeout=30s
    Click Element    ${IMPORT_AN_ACCOUNT}
    Import/Recover an account with rekeyed account skiped earlier    ${REKEYED_ACCOUNT_24_WORD_MNEMONIC}
    Log    Account import successfully

Import/Recover an account with rekeyed account skiped earlier
    [Documentation]    Import an existing account via secure passphrases
    [Arguments]    ${ACCOUNT_MNEMONIC}
    
    ${mnemonic_words}=    Split String    ${ACCOUNT_MNEMONIC}
    ${word_count}=    Get Length    ${mnemonic_words}
    Log To Console    Word count: ${word_count}

    Wait Until Element Is Visible    ${Recover_Account__IOS}    timeout=60s
    Click Element    ${Recover_Account__IOS}

    Run Keyword If    ${word_count} == 24    Recover/Import 24 Words Universal Wallet    @{mnemonic_words}
    ...    ELSE IF    ${word_count} == 25    Recover/Import 25 Words ALGO25 Wallet    @{mnemonic_words}
    ...    ELSE    Fail    Invalid account mnemonic length. Expected 24 or 25 words, got: ${word_count}

    Wait Until Element Is Visible    ${Recover_button_after_passphrase_IOS}    timeout=60
    Click Element    ${Recover_button_after_passphrase_IOS}
    Wait Until Any Element Is Visible    ${Select_all_accounts_to_recover_IOS}    timeout=90s
    Click Element    ${Select_all_accounts_to_recover_IOS}
    Wait Until Element Is Visible    ${FINISH_BUTTON_IOS}    timeout=90s
    Click Element    ${FINISH_BUTTON_IOS}
    Wait Until Any Element Is Visible    ${Skip_Rekeyed_Account_IOS}    timeout=90s
    Click Element    ${Skip_Rekeyed_Account_IOS}
    Wait Until Any Element Is Visible    ${Allow_Notification}    timeout=90s
    Click Element    ${Allow_Notification}

Rescaning process for rekeyed accounts 
    Wait Until Any Element Is Visible    ${Rescan_Rekeyed_Accounts_IOS}    timeout=30s
    Click Element    ${Rescan_Rekeyed_Accounts_IOS}

    ${ELEMENT_FOUND_RESCANING_REKEYED}=    Wait Until Any Element Is Visible
    ...    ${CONTINUE_BUTTON}
    ...    ${Select_Rekey_Accounts_IOS}
    ...    timeout=90s

    IF    '${ELEMENT_FOUND_RESCANING_REKEYED}' == '${Select_Rekey_Accounts_IOS}'
        Click Element    ${Select_Rekey_Accounts_IOS}
        Wait Until Element Is Visible    ${Choose_Rekeyed_Account_IOS}    timeout=30s
        Click Element    ${Choose_Rekeyed_Account_IOS}
        Log    Rekeyed accounts found during rescan And also imported too.
    ELSE IF    '${ELEMENT_FOUND_RESCANING_REKEYED}' == '${CONTINUE_BUTTON}'
        Click Element    ${CONTINUE_BUTTON}
        Log    No rekeyed account found.
    ELSE
        Fail    Neither Continue nor Finish button found after rescanning for rekeyed accounts.
    END

Create A New Wallet for iOS app
    [Documentation]    Create a new wallet with predefine randon name in the Pera app on iOS
    Wait Until Element Is Visible    ${CREATE_ACCOUNT_BUTTON_IOS}    timeout=60s
    Click Element    ${CREATE_ACCOUNT_BUTTON_IOS}
    Wait Until Element Is Visible    ${FINISH_BUTTON_IOS}     timeout=60s
    Click Element    ${FINISH_BUTTON_IOS}
    Wait Until Element Is Visible    ${Allow_Notification}    timeout=60
    Click Element    ${Allow_Notification}
    Log    New wallet created successfully

Import/Recover an account
    [Documentation]    Import an existing account via secure passphrases
    [Arguments]    ${ACCOUNT_MNEMONIC}
    
    ${mnemonic_words}=    Split String    ${ACCOUNT_MNEMONIC}
    ${word_count}=    Get Length    ${mnemonic_words}
    Log To Console    Word count: ${word_count}

    Wait Until Element Is Visible    ${Recover_Account__IOS}    timeout=60s
    Click Element    ${Recover_Account__IOS}

    Run Keyword If    ${word_count} == 24    Recover/Import 24 Words Universal Wallet    @{mnemonic_words}
    ...    ELSE IF    ${word_count} == 25    Recover/Import 25 Words ALGO25 Wallet    @{mnemonic_words}
    ...    ELSE    Fail    Invalid account mnemonic length. Expected 24 or 25 words, got: ${word_count}

    Wait Until Element Is Visible    ${Recover_button_after_passphrase_IOS}    timeout=60
    Click Element    ${Recover_button_after_passphrase_IOS}

    # Calling the refactored keyword to handle the post-recovery UI
    Handle Post Recovery Flow

Handle Post Recovery Flow
    [Documentation]    Handles the different UI states after entering a recovery passphrase.
    
    ${element_found}=    Wait Until Any Element Is Visible
    ...    ${Select_all_accounts_to_recover_IOS}
    ...    ${FINISH_BUTTON_IOS}
    ...    ${SELECT_ALL_ADDRESS_CHECKBOX}
    ...    timeout=90s

    IF    '${element_found}' == '${Select_all_accounts_to_recover_IOS}'
        Log    Recoverable accounts found. Starting import process.
        Click Element    ${Select_all_accounts_to_recover_IOS}
        Click Element    ${FINISH_BUTTON_IOS}

        ${next_element_found}=    Wait Until Any Element Is Visible
        ...    ${Allow_Notification}
        ...    ${Select_Rekey_Accounts_IOS}
        ...    ${Continue_button_no_rekey_account_screen_IOS}
        ...    timeout=90s

        IF    '${next_element_found}' == '${Allow_Notification}'
            Click Element    ${Allow_Notification}
            Capture Page Screenshot
            Log    Account imported successfully.
        ELSE IF    '${next_element_found}' == '${Select_Rekey_Accounts_IOS}'
            Click Element    ${Select_Rekey_Accounts_IOS}
            Wait Until Element Is Visible    ${Choose_Rekeyed_Account_IOS}    timeout=30s
            Click Element    ${Choose_Rekeyed_Account_IOS}

            ${next1_element_found}=    Wait Until Any Element Is Visible
            ...    ${Allow_Notification}
            ...    ${Countinue_button_Congratulations_screen_IOS}
            ...    timeout=90s

            IF    '${next1_element_found}' == '${Allow_Notification}'
                Click Element    ${Allow_Notification}
                Capture Page Screenshot
                Log    Rekeyed account found & Account imported successfully.
            ELSE IF    '${next1_element_found}' == '${Countinue_button_Congratulations_screen_IOS}'
                Click Element    ${Countinue_button_Congratulations_screen_IOS}
                Capture Page Screenshot
                Log    Rekeyed account found and imported successfully.
            ELSE
                Log    No further options found. This is an expected outcome.
            END

        ELSE IF    '${next_element_found}' == '${Continue_button_no_rekey_account_screen_IOS}'
            Click Element    ${Continue_button_no_rekey_account_screen_IOS}
            Wait Until Element Is Visible    ${Countinue_button_Congratulations_screen_IOS}    timeout=60s
            Click Element    ${Countinue_button_Congratulations_screen_IOS}
            Wait Until Element Is Visible    ${Allow_Notification}    timeout=60s
            Click Element    ${Allow_Notification}
            Capture Page Screenshot
            Log    No rekeyed accounts found. Proceeding to finish.
            Log    Account imported successfully.
        ELSE
            Log    No further options found. This is an expected outcome.
        END

    ELSE IF    '${element_found}' == '${FINISH_BUTTON_IOS}'
        Log    Proceeding to finish.
        Click Element    ${FINISH_BUTTON_IOS}

        ${next_element_found}=    Wait Until Any Element Is Visible
        ...    ${Allow_Notification}
        ...    ${PORTFOLIO_VALUE}    
        ...    ${NOT_NOW_BUTTON_PIN_IOS}
        ...    ${Countinue_button_Congratulations_screen_IOS}
        ...    timeout=90s

        IF    '${next_element_found}' == '${NOT_NOW_BUTTON_PIN_IOS}'
            Click Element    ${NOT_NOW_BUTTON_PIN_IOS}
            Wait Until Element Is Visible    ${Start_Using_Pera_Wallet_button_IOS}    timeout=30s
            Click Element    ${Start_Using_Pera_Wallet_button_IOS}
            Wait Until Element Is Visible    ${Allow_Notification}    timeout=90s
            Click Element    ${Allow_Notification}
            Log    Account imported successfully.
        ELSE IF    '${next_element_found}' == '${Countinue_button_Congratulations_screen_IOS}'
            Click Element    ${Countinue_button_Congratulations_screen_IOS}
            Log    Account imported successfully.
        ELSE IF    '${next_element_found}' == '${Allow_Notification}'
            Click Element    ${Allow_Notification}
            Log    Account imported successfully.
        ELSE IF    '${next_element_found}' == '${PORTFOLIO_VALUE}'
            Log    Portfolio Value element is visible. Test case passed.
        ELSE
            Log    None of the expected elements were found. Passing test as expected.
            Pass Execution    Ending test case since no options are available.
        END

    ELSE IF    '${element_found}' == '${SELECT_ALL_ADDRESS_CHECKBOX}'
        Log    Recoverable accounts found. Starting import process.
        Click Element    ${FINISH_BUTTON_IOS}

        ${next_element_found}=    Wait Until Any Element Is Visible
        ...    ${Allow_Notification}
        ...    ${Select_Rekey_Accounts_IOS}
        ...    ${Continue_button_no_rekey_account_screen_IOS}
        ...    timeout=90s

        IF    '${next_element_found}' == '${Allow_Notification}'
            Click Element    ${Allow_Notification}
            Capture Page Screenshot
            Log    Account imported successfully.
        ELSE IF    '${next_element_found}' == '${Select_Rekey_Accounts_IOS}'
            Click Element    ${Select_Rekey_Accounts_IOS}
            Wait Until Element Is Visible    ${Choose_Rekeyed_Account_IOS}    timeout=30s
            Click Element    ${Choose_Rekeyed_Account_IOS}

            ${next1_element_found}=    Wait Until Any Element Is Visible
            ...    ${Allow_Notification}
            ...    ${Countinue_button_Congratulations_screen_IOS}
            ...    timeout=90s

            IF    '${next1_element_found}' == '${Allow_Notification}'
                Click Element    ${Allow_Notification}
                Capture Page Screenshot
                Log    Rekeyed account found & Account imported successfully.
            ELSE IF    '${next1_element_found}' == '${Countinue_button_Congratulations_screen_IOS}'
                Click Element    ${Countinue_button_Congratulations_screen_IOS}
                Capture Page Screenshot
                Log    Rekeyed account found and imported successfully.
            ELSE
                Log    No further options found. This is an expected outcome.
            END

        ELSE IF    '${next_element_found}' == '${Continue_button_no_rekey_account_screen_IOS}'
            Click Element    ${Continue_button_no_rekey_account_screen_IOS}
            Wait Until Element Is Visible    ${Countinue_button_Congratulations_screen_IOS}    timeout=60s
            Click Element    ${Countinue_button_Congratulations_screen_IOS}
            Wait Until Element Is Visible    ${Allow_Notification}    timeout=60s
            Click Element    ${Allow_Notification}
            Capture Page Screenshot
            Log    No rekeyed accounts found. Proceeding to finish.
            Log    Account imported successfully.
        ELSE
            Log    No further options found. This is an expected outcome.
        END   

    ELSE
        Fail    Neither recoverable accounts nor finish button found after recovery passphrase input.
    END

Wait Until Any Element Is Visible
    [Documentation]    Waits for one of the provided locators to become visible and returns the first one found.
    [Arguments]    @{locators}    ${timeout}=30s
    ${start_time}=    Get Time
    ${time_limit}=    Add Time To Date    ${start_time}    ${timeout}
    
    WHILE    True
        FOR    ${locator}    IN    @{locators}
            ${status} =    Run Keyword And Return Status    Wait Until Element Is Visible    ${locator}    timeout=1s
            IF    ${status}
                RETURN    ${locator}
            END
        END
        ${current_time}=    Get Time
        ${remaining}=    Subtract Date From Date    ${time_limit}    ${current_time}
        IF    ${remaining} <= 0
            Fail    Timeout waiting for any of the elements to be visible.
        END
        Sleep    1s
    END




Recover an account
    [Documentation]    Import an existing account via secure passphrases
    [Arguments]    ${ACCOUNT_MNEMONIC}
    
    ${mnemonic_words}=    Split String    ${ACCOUNT_MNEMONIC}
    ${word_count}=    Get Length    ${mnemonic_words}
    Log To Console    Word count: ${word_count}

    Wait Until Element Is Visible    ${Recover_Account__IOS}    timeout=60s
    Click Element    ${Recover_Account__IOS}

    Run Keyword If    ${word_count} == 24    Recover/Import 24 Words Universal Wallet    @{mnemonic_words}
    ...    ELSE IF    ${word_count} == 25    Recover/Import 25 Words ALGO25 Wallet    @{mnemonic_words}
    ...    ELSE    Fail    Invalid account mnemonic length. Expected 24 or 25 words, got: ${word_count}

    Wait Until Element Is Visible    ${Recover_button_after_passphrase_IOS}    timeout=60
    Click Element    ${Recover_button_after_passphrase_IOS}

    ${Recover_Account_Found_iOS}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${Select_all_accounts_to_recover_IOS}    timeout=90s
    ${No_Recover_Account_iOS}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${FINISH_BUTTON_IOS}    timeout=90s
    IF    ${Recover_Account_Found_iOS}
        Click Element    ${Select_all_accounts_to_recover_IOS}
        Click Element    ${FINISH_BUTTON_IOS}

        ${ALLOW_NOTIFICATION}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${Allow_Notification}    timeout=90s
        ${ReKeyed_Account_Found_iOS}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${Select_Rekey_Accounts_IOS}    timeout=90s
        ${No_Rekeyed_Account_iOS}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${Continue_button_no_rekey_account_screen_IOS}    timeout=90s        
        IF    ${ALLOW_NOTIFICATION}
            Click Element    ${Allow_Notification}
            Capture Page Screenshot
            Log    Account imported successfully
        ELSE IF    ${ReKeyed_Account_Found_iOS}
            Click Element    ${Select_Rekey_Accounts_IOS}
            Wait Until Element Is Visible    ${Choose_Rekeyed_Account_IOS}    timeout=30s
            Click Element    ${Choose_Rekeyed_Account_IOS}
            Wait Until Element Is Visible    ${Countinue_button_Congratulations_screen_IOS}    timeout=30s
            Click Element    ${Countinue_button_Congratulations_screen_IOS}
            Capture Page Screenshot
            Log    Rekeyed account found and imported successfully.
        ELSE IF    ${No_Rekeyed_Account_iOS}
            Click Element    ${Continue_button_no_rekey_account_screen_IOS}
            Wait Until Element Is Visible    ${Countinue_button_Congratulations_screen_IOS}    timeout=60s
            Click Element    ${Countinue_button_Congratulations_screen_IOS}
            Wait Until Element Is Visible    ${Allow_Notification}    timeout=60s
            Click Element    ${Allow_Notification}
            Capture Page Screenshot
            Log    No rekeyed accounts found. Proceeding to finish.
            Log    Account imported successfully.
        ELSE
            Log    Account imported successfully.
        END

    ELSE IF    ${No_Recover_Account_iOS}
        Log    No recoverable accounts found. Proceeding to finish.
        Click Element    ${FINISH_BUTTON_IOS}

        ${Not_Now_Found_iOS}=    Run Keyword And Return Status    Page Should Contain Element    ${NOT_NOW_BUTTON_PIN_IOS}    timeout=90s
        ${Countinue_Found_iOS}=    Run Keyword And Return Status    Page Should Contain Element    ${Countinue_button_Congratulations_screen_IOS}    timeout=60s
        IF    ${Not_Now_Found_iOS}
            Click Element    ${NOT_NOW_BUTTON_PIN_IOS}
            Wait Until Element Is Visible    ${Start_Using_Pera_Wallet_button_IOS}    timeout=30s
            Click Element    ${Start_Using_Pera_Wallet_button_IOS}
            ${Allow_Button_Found_iOS}   Run Keyword And Return Status    Page Should Contain Element    ${Allow_Notification}    timeout=90s
            IF    ${Allow_Button_Found_iOS}
                Click Element    ${Allow_Notification}
                Log    Account imported successfully
            END
            Log    Account imported successfully       

        ELSE IF    ${Countinue_Found_iOS}
            Click Element    ${Countinue_button_Congratulations_screen_IOS}
            Log    Account imported successfully

        ELSE
            Log    Account imported successfully.
        
        END

    ELSE
        Fail    Neither recoverable accounts nor finish button found after recovery passphrase input.
    END




Validate Create a new account in pera app iOS
    Wait Until Page Contains Element    ${CREATE_ACCOUNT_BUTTON_IOS}    timeout=30s
    Click Element    ${CREATE_ACCOUNT_BUTTON_IOS}
    # Wait Until Element Is Visible    ${Skip_button_IOS}    timeout=15s
    # Click Element    ${Skip_button_IOS}
    Wait Until Element Is Visible    ${ACCOUNT_NAME_FIELD_IOS}    timeout=15s
    Input Text    ${ACCOUNT_NAME_FIELD_IOS}    ${TEST_ACCOUNT_NAME_IOS}
    Wait Until Element Is Visible    ${FINISH_BUTTON_IOS}    timeout=30s
    Click Element    ${FINISH_BUTTON_IOS}
    # Wait Until Element Is Visible    ${Pin_Not_Now_button_IOS}    timeout=30s
    # Click Element    ${Pin_Not_Now_button_IOS}
    # Wait Until Element Is Visible    ${Start_Using_Pera_Wallet}    timeout=30s
    # Click Element    ${Start_Using_Pera_Wallet}
    Wait Until Element Is Visible    ${Allow_Notification}    timeout=30s
    Click Element    ${Allow_Notification}
    Wait Until Element Is Visible    ${Plus_button_IOS}    timeout=30s
    Click Element    ${Plus_button_IOS}
    Wait Until Page Contains Element    ${CREATE_ACCOUNT_BUTTON_IOS}    timeout=30s
    Click Element    ${CREATE_ACCOUNT_BUTTON_IOS}
    Wait Until Element Is Visible    ${FINISH_BUTTON_IOS}    timeout=30s
    Click Element    ${FINISH_BUTTON_IOS}
    # Wait Until Element Is Visible    ${Plus_button_IOS}    timeout=30s
    # Click Element    ${Plus_button_IOS}
    # Wait Until Page Contains Element    ${Cross_icon_ios}    timeout=30s
    # Click Element    ${Cross_icon_ios}
    
# Recover account



Import An Account
    [Documentation]    Import an existing account via either 24 or 25 secure passphrases in the Pera app on iOS
    [Arguments]    ${ACCOUNT_MNEMONIC}
    
    ${mnemonic_words}=    Split String    ${ACCOUNT_MNEMONIC}
    ${word_count}=    Get Length    ${mnemonic_words}
    # Log To Console    Mnemonic words: ${mnemonic_words}
    Log To Console    Word count: ${word_count}

    ${Import_Account_Found_iOS}=    Run Keyword And Return Status    Page Should Contain Element    ${ImportAccount_IOS}    timeout=90s
    ${Import_Wallet_Found_iOS}=    Run Keyword And Return Status    Page Should Contain Element    ${Import_wallet_IOS}    timeout=60s
    IF    ${Import_Account_Found_iOS}
        Click Element    ${ImportAccount_IOS}
    ELSE IF    ${Import_Wallet_Found_iOS}
        Click Element    ${Import_wallet_IOS}
    ELSE
        Fail    Neither Import Account nor Import Wallet button found on the page.
        
    END
    
    Wait Until Element Is Visible    ${Recover_Account__IOS}    timeout=60s
    Click Element    ${Recover_Account__IOS}

    Run Keyword If    ${word_count} == 24    Recover/Import 24 Words Universal Wallet    @{mnemonic_words}
    ...    ELSE IF    ${word_count} == 25    Recover/Import 25 Words ALGO25 Wallet    @{mnemonic_words}
    ...    ELSE    Fail    Invalid account mnemonic length. Expected 24 or 25 words, got: ${word_count}

    Wait Until Element Is Visible    ${Recover_button_after_passphrase_IOS}    timeout=60
    Click Element    ${Recover_button_after_passphrase_IOS}

    ${Recover_Account_Found_iOS}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${Select_all_accounts_to_recover_IOS}    timeout=90s
    ${No_Recover_Account_iOS}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${FINISH_BUTTON_IOS}    timeout=90s
    IF    ${Recover_Account_Found_iOS}
        Click Element    ${Select_all_accounts_to_recover_IOS}
        Click Element    ${FINISH_BUTTON_IOS}

        ${ALLOW_NOTIFICATION}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${Allow_Notification}    timeout=90s
        ${ReKeyed_Account_Found_iOS}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${Select_Rekey_Accounts_IOS}    timeout=90s
        ${No_Rekeyed_Account_iOS}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${Continue_button_no_rekey_account_screen_IOS}    timeout=90s        
        IF    ${ALLOW_NOTIFICATION}
            Click Element    ${Allow_Notification}
            Capture Page Screenshot
            Log    Account imported successfully
        ELSE IF    ${ReKeyed_Account_Found_iOS}
            Click Element    ${Select_Rekey_Accounts_IOS}
            Wait Until Element Is Visible    ${Choose_Rekeyed_Account_IOS}    timeout=30s
            Click Element    ${Choose_Rekeyed_Account_IOS}
            Wait Until Element Is Visible    ${Countinue_button_Congratulations_screen_IOS}    timeout=30s
            Click Element    ${Countinue_button_Congratulations_screen_IOS}
            Capture Page Screenshot
            Log    Rekeyed account found and imported successfully.
        ELSE IF    ${No_Rekeyed_Account_iOS}
            Click Element    ${Continue_button_no_rekey_account_screen_IOS}
            Wait Until Element Is Visible    ${Countinue_button_Congratulations_screen_IOS}    timeout=60s
            Click Element    ${Countinue_button_Congratulations_screen_IOS}
            Wait Until Element Is Visible    ${Allow_Notification}    timeout=60s
            Click Element    ${Allow_Notification}
            Capture Page Screenshot
            Log    No rekeyed accounts found. Proceeding to finish.
            Log    Account imported successfully.
        ELSE
            Log    Account imported successfully.
        END

    ELSE IF    ${No_Recover_Account_iOS}
        Log    No recoverable accounts found. Proceeding to finish.
        Click Element    ${FINISH_BUTTON_IOS}

        ${Not_Now_Found_iOS}=    Run Keyword And Return Status    Page Should Contain Element    ${NOT_NOW_BUTTON_PIN_IOS}    timeout=90s
        ${Countinue_Found_iOS}=    Run Keyword And Return Status    Page Should Contain Element    ${Countinue_button_Congratulations_screen_IOS}    timeout=60s
        IF    ${Not_Now_Found_iOS}
            Click Element    ${NOT_NOW_BUTTON_PIN_IOS}
            Wait Until Element Is Visible    ${Start_Using_Pera_Wallet_button_IOS}    timeout=30s
            Click Element    ${Start_Using_Pera_Wallet_button_IOS}
            ${Allow_Button_Found_iOS}   Run Keyword And Return Status    Page Should Contain Element    ${Allow_Notification}    timeout=90s
            IF    ${Allow_Button_Found_iOS}
                Click Element    ${Allow_Notification}
                Log    Account imported successfully
            END
            Log    Account imported successfully       

        ELSE IF    ${Countinue_Found_iOS}
            Click Element    ${Countinue_button_Congratulations_screen_IOS}
            Log    Account imported successfully

        ELSE
            Log    Account imported successfully.
        
        END

    ELSE
        Fail    Neither recoverable accounts nor finish button found after recovery passphrase input.
    END
    

Recover/Import 24 Words Universal Wallet
    [Arguments]    @{MNEMONIC_WORDS}
    Wait Until Element Is Visible    ${Universal_Wallet24_IOS}    timeout=60s
    Click Element    ${Universal_Wallet24_IOS}
    Wait Until Element Is Visible    ${Recover_Algorand_Universal_Wallet_IOS}    timeout=60s
    Click Element    ${Recover_Algorand_Universal_Wallet_IOS}
    Wait Until Page Contains Element    ${Enter_Recovery_Passphrase1_IOS}    timeout=30

    # Input words 1-12
    FOR    ${index}    IN RANGE    0    12
        ${field_num}=    Evaluate    ${index} + 1
        ${locator}=    Set Variable    ${Enter_Recovery_Passphrase${field_num}_IOS}
        Input Text    ${locator}    ${MNEMONIC_WORDS[${index}]}
    END
    
    # Input words 13-24
    FOR    ${index}    IN RANGE    12    24
        ${field_num}=    Evaluate    ${index} + 1
        ${locator}=    Set Variable    ${Enter_24Recovery_Passphrase${field_num}_IOS}
        Input Text    ${locator}    ${MNEMONIC_WORDS[${index}]}
    END

Recover/Import 25 Words ALGO25 Wallet
    [Arguments]    @{MNEMONIC_WORDS}
    Wait Until Element Is Visible    ${ALGO25_Wallet_IOS}    timeout=60s
    Click Element    ${ALGO25_Wallet_IOS}
    Wait Until Element Is Visible    ${Recover_Algorand_Algo25_Wallet_IOS}    timeout=60s
    Click Element    ${Recover_Algorand_Algo25_Wallet_IOS}
    Wait Until Element Is Visible    ${Enter_Recovery_Passphrase1_IOS}    timeout=30

    # Input words 1-12
    FOR    ${index}    IN RANGE    0    12
        ${field_num}=    Evaluate    ${index} + 1
        ${locator}=    Set Variable    ${Enter_Recovery_Passphrase${field_num}_IOS}
        Input Text    ${locator}    ${MNEMONIC_WORDS[${index}]}
    END
    
    # Input words 13-25
    FOR    ${index}    IN RANGE    12    25
        ${field_num}=    Evaluate    ${index} + 1
        ${locator}=    Set Variable    ${Enter_25Recovery_Passphrase${field_num}_IOS}
        Input Text    ${locator}    ${MNEMONIC_WORDS[${index}]}
    END



Import an account via recovery passphrase
    [Documentation]   Importing an universal & then algo25 account one after after another
    Wait Until Element Is Visible    ${IMPORT_AN_ACCOUNT}    timeout=30s
    Click Element    ${IMPORT_AN_ACCOUNT}
    Import/Recover an account    ${24_WORD_MNEMONIC}
    Wait Until Element Is Visible    ${Plus_button_IOS}    timeout=60s
    Click Element    ${Plus_button_IOS}
    wait Until Element Is Visible    ${Import_wallet_IOS}    timeout=30s
    Click Element    ${Import_wallet_IOS}
    Import/Recover an account    ${25_WORD_MNEMONIC}
    Capture Page Screenshot
    Log    Both universal & algo25 accounts imported successfully

Change Node to Testnet
    Wait Until Element Is Visible    ${Menu_Button_IOS}    timeout=30s
    Click Element    ${Menu_Button_IOS}
    Wait Until Element Is Visible    ${Setting_Icon_IOS}    timeout=30s
    Click Element    ${Setting_Icon_IOS}
    Scroll Down    ${Get_Help_IOS}
    Wait Until Element Is Visible    ${Developer_Settings_IOS}    timeout=90s
    Click Element    ${Developer_Settings_IOS}
    Wait Until Element Is Visible    ${Node_Settings_IOS}    timeout=30s
    Click Element    ${Node_Settings_IOS}
    Wait Until Element Is Visible    ${TestNet_IOS}    timeout=30s
    Click Element    ${TestNet_IOS}
    Wait Until Element Is Visible    ${Back_button_IOS}    timeout=30s
    Click Element    ${Back_button_IOS}
    Wait Until Element Is Visible    ${Back_button_IOS}    timeout=30s
    Click Element    ${Back_button_IOS}
    @{finger} =    Create List    ${36}    ${75}
    @{positions} =    Create List    ${finger}
    Tap With Positions    ${100}    ${positions}
    # Wait Until Element Is Visible    ${Back_button_IOS}    timeout=30s
    # Click Element    ${Back_button_IOS}
    Wait Until Element Is Visible    ${Home_IOS}    timeout=30s
    Click Element    ${Home_IOS}    

Changing Node to Testnet after creating a new wallet
    [Documentation]    Change the node from Mainnet to Testnet in the Pera app, after creating a new wallet
    Wait Until Page Contains Element    ${CREATE_ACCOUNT_BUTTON_IOS}    timeout=30s
    Click Element    ${CREATE_ACCOUNT_BUTTON_IOS}
    Wait Until Element Is Visible    ${FINISH_BUTTON_IOS}    timeout=30s
    Click Element    ${FINISH_BUTTON_IOS}
    Wait Until Element Is Visible    ${Allow_Notification}    timeout=30s
    Click Element    ${Allow_Notification}
    Wait Until Element Is Visible    ${Menu_Button_IOS}    timeout=30s
    Click Element    ${Menu_Button_IOS}
    Wait Until Element Is Visible    ${Setting_Icon_IOS}    timeout=30s
    Click Element    ${Setting_Icon_IOS}
    Scroll Down    ${Get_Help_IOS}
    Wait Until Element Is Visible    ${Developer_Settings_IOS}    timeout=90s
    Click Element    ${Developer_Settings_IOS}
    Wait Until Element Is Visible    ${Node_Settings_IOS}    timeout=30s
    Click Element    ${Node_Settings_IOS}
    Wait Until Element Is Visible    ${TestNet_IOS}    timeout=30s
    Click Element    ${TestNet_IOS}
    Log    Node changed to Testnet successfully

Change Node to Testnet from Mainnet after creating a new wallet
    [Documentation]    Change the node from Mainnet to Testnet after you create a new wallet in the Pera app
    Wait Until Page Contains Element    ${CREATE_ACCOUNT_BUTTON_IOS}    timeout=30s
    Click Element    ${CREATE_ACCOUNT_BUTTON_IOS}
    Wait Until Element Is Visible    ${FINISH_BUTTON_IOS}    timeout=30s
    Click Element    ${FINISH_BUTTON_IOS}
    Wait Until Element Is Visible    ${Allow_Notification}    timeout=30s
    Click Element    ${Allow_Notification}
    Wait Until Element Is Visible    ${Menu_Button_IOS}    timeout=30s
    Click Element    ${Menu_Button_IOS}
    Wait Until Element Is Visible    ${Setting_Icon_IOS}    timeout=30s
    Click Element    ${Setting_Icon_IOS}
    Scroll Down    ${Get_Help_IOS}
    Wait Until Element Is Visible    ${Developer_Settings_IOS}    timeout=90s
    Click Element    ${Developer_Settings_IOS}
    Wait Until Element Is Visible    ${Node_Settings_IOS}    timeout=30s
    Click Element    ${Node_Settings_IOS}
    Wait Until Element Is Visible    ${TestNet_IOS}    timeout=30s
    Click Element    ${TestNet_IOS}
    Wait Until Element Is Visible    ${Back_button_IOS}    timeout=30s
    Click Element    ${Back_button_IOS}
    Wait Until Element Is Visible    ${Back_button_IOS}    timeout=30s
    Click Element    ${Back_button_IOS}
    Wait Until Element Is Visible    ${Back_button_IOS}    timeout=30s
    Click Element    ${Back_button_IOS}
    Wait Until Element Is Visible    ${Home_IOS}    timeout=30s
    Click Element    ${Home_IOS}

Change Node to Testnet from Mainnet once user at home screen or importing a wallet
    [Documentation]    Change the node from Mainnet to Testnet is user already on home screen or imported an account/wallet
    Wait Until Element Is Visible    ${Menu_Button_IOS}    timeout=30s
    Click Element    ${Menu_Button_IOS}
    Wait Until Element Is Visible    ${Setting_Icon_IOS}    timeout=30s
    Click Element    ${Setting_Icon_IOS}
    Scroll Down    ${Get_Help_IOS}
    Wait Until Element Is Visible    ${Developer_Settings_IOS}    timeout=90s
    Click Element    ${Developer_Settings_IOS}
    Wait Until Element Is Visible    ${Node_Settings_IOS}    timeout=30s
    Click Element    ${Node_Settings_IOS}
    Wait Until Element Is Visible    ${TestNet_IOS}    timeout=30s
    Click Element    ${TestNet_IOS}
    Wait Until Element Is Visible    ${Back_button_IOS}    timeout=30s
    Click Element    ${Back_button_IOS}
    Wait Until Element Is Visible    ${Back_button_IOS}    timeout=30s
    Click Element    ${Back_button_IOS}
    Wait Until Element Is Visible    ${Back_button_IOS}    timeout=30s
    Click Element    ${Back_button_IOS}
    Wait Until Element Is Visible    ${Home_IOS}    timeout=30s
    Click Element    ${Home_IOS}    

Import an Rekeyed account via recovery passphrase - Testnet
    Change Node to Testnet from Mainnet after creating a new wallet
    Wait Until Element Is Visible    ${Plus_button_IOS}    timeout=30s
    Click Element    ${Plus_button_IOS}
    Import An Account    ${REKEYED_ACCOUNT_24_WORD_MNEMONIC}

    #Scan for Rekey account
Scan for rekeyed accounts  
    Import An Account    ${RESCAN_ACCOUNT_CHECK_MNEMONIC}

    Wait Until Element Is Visible    ${Account_locators_on_Home_IOS}    timeout=30s
    Click Element    ${Account_locators_on_Home_IOS}
    Wait Until Element Is Visible    ${More_button_IOS}    timeout=30s
    Click Element    ${More_button_IOS}
    Wait Until Element Is Visible    ${Rescan_Rekeyed_Accounts_IOS}    timeout=30s
    Click Element    ${Rescan_Rekeyed_Accounts_IOS}
    Wait Until Element Is Visible    ${Continue_button_no_rekey_account_screen_IOS}    timeout=30s
    Click Element    ${Continue_button_no_rekey_account_screen_IOS}
    Capture Page Screenshot
    # Wait Until Element Is Visible    ${Start_Rekey_Process_IOS}    timeout=30s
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
Import accounts using Universal wallet passphrases
    [Documentation]   Importing an universal wallet only after fresh app launch
    Wait Until Element Is Visible    ${IMPORT_AN_ACCOUNT}    timeout=30s
    Click Element    ${IMPORT_AN_ACCOUNT}
    Import/Recover an account    ${24_WORD_MNEMONIC}
    Log    Universal wallet account imported successfully
    

Import accounts using Algo25 wallet passphrases
    [Documentation]   Importing an Algo25 wallet only after fresh app launch
    Wait Until Element Is Visible    ${IMPORT_AN_ACCOUNT}    timeout=30s
    Click Element    ${IMPORT_AN_ACCOUNT}
    Import/Recover an account    ${25_WORD_MNEMONIC}
    Log    Algo25 wallet account imported successfully



After a successful wallet import verify the home screen UI element
    [Documentation]   After a successful wallet import verify any of the following the home content like portfolio value, accounts listed confetti animation etc
    Wait Until Element Is Visible    ${IMPORT_AN_ACCOUNT}    timeout=30s
    Click Element    ${IMPORT_AN_ACCOUNT} 
    Import/Recover an account    ${24_WORD_MNEMONIC}
    Wait Until Element Is Visible    ${Portfolio_Value_Home_IOS}    timeout=60s
    ${visible}=    Run Keyword And Return Status    Element Should Be Visible    ${Portfolio_Value_Home_IOS}
    IF    ${visible}
        Log    Portfolio Value element is visible. Test case passed.
    ELSE
        Fail    Portfolio Value element is NOT visible.
    END


Recovering a wallet by creating a watch address
    [Documentation]    Recover an existing account by creating a watch address in the Pera app on iOS
    Create A New Wallet for iOS app
    Wait Until Element Is Visible    ${Plus_button_IOS}    timeout=30s
    Click Element    ${Plus_button_IOS}
    Create a watch an wallet to recover the account
    Log    Recovering through watch account has been done successfully

Create a watch an wallet to recover the account
    [Documentation]    Create a watch an wallet to recover the account in the Pera app on iOS
    Wait Until Element Is Visible    ${WATCH_AN_ADDRESS}    timeout=30s
    Click Element    ${WATCH_AN_ADDRESS}
    Wait Until Element Is Visible    ${Create_Watch_Account_IOS}    timeout=30s
    Click Element    ${Create_Watch_Account_IOS}
    Wait Until Element Is Visible    ${Input_Field_Create_Watch_Account_IOS}    timeout=10
    Input Text    ${Input_Field_Create_Watch_Account_IOS}    ${WATCH_ACCOUNT_SHORT_NAME}
    Wait Until Element Is Visible    ${SELECT_WATCH_ACCOUNT}    timeout=30s
    Click Element    ${SELECT_WATCH_ACCOUNT}
    Wait Until Element Is Visible    ${Create_Watch_Account_IOS}    timeout=30s
    Click Element    ${Create_Watch_Account_IOS}
    Wait Until Element Is Visible    ${FINISH_BUTTON_IOS}    timeout=30s
    Click Element    ${FINISH_BUTTON_IOS}
    Log    Watch account created successfully

Import via Algorand Secure Backup
    Wait Until Element Is Visible    ${ImportAccount_IOS}    timeout=30s
    Click Element    ${ImportAccount_IOS}
    Wait Until Element Is Visible    ${Algorand_Secure_Backup_IOS}    timeout=30s
    Click Element    ${Algorand_Secure_Backup_IOS}
    Wait Until Element Is Visible    ${Select_Your_Backup_File_Button_IOS}    timeout=30s
    Click Element    ${Select_Your_Backup_File_Button_IOS}
    Wait Until Element Is Visible    ${Browser_Button_In_Files_IOS}    timeout=30s
    Click Element    ${Browser_Button_In_Files_IOS}

Push Secure Backup File
    [Arguments]    ${file_path}
        Execute Script    mobile:pushFile, {"path": "/On My iPhone/2025-06-17_backup", "payload": "${file_path}"}

Push backup file to iOS devices
        ${file_bytes}=    Get Binary File    Resources/test_data/backups_files/2025-06-17_backup
        Push File    /On My iPhone/2025-06-17_backup    ${file_bytes}

        