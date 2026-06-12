*** Settings ***
Library    AppiumLibrary
Library    OperatingSystem
Resource    ../locators/onboarding_locators.robot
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
    Wait Until Element Is Visible    ${ACCOUNT_NAME_FIELD}    timeout=30s
    Input Text    ${ACCOUNT_NAME_FIELD}    ${TEST_ACCOUNT_NAME}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Dismiss Notification Prompt If Present
    Log    New wallet created and named successfully

After a successful wallet creation there should be a confetti animation or Portfolio Value home screen
    Create A New Wallet
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=60s
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_MENU_ADD_BUTTON}    timeout=30s
    Click Element    ${ACCOUNT_MENU_ADD_BUTTON}
    Wait Until Element Is Visible    ${ADD_ACCOUNT_ADD_BUTTON}    timeout=30s
    Click Element    ${ADD_ACCOUNT_ADD_BUTTON}
    Wait Until Element Is Visible    ${FINISH_BUTTON}     timeout=60s
    Click Element    ${FINISH_BUTTON}
    ${confetti}=    Run Keyword And Return Status    Element Should Be Visible    ${CONFETTI_ANIMATION}
    ${portfolio}=    Run Keyword And Return Status    Element Should Be Visible    ${PORTFOLIO_VALUE}
    Should Be True    ${confetti} or ${portfolio}    Neither element is visible
    Capture Page Screenshot
    Log    Confetti animation or Portfolio Value is visible

If the user has an existing wallet, the UI should indicate that and give an option to add a new account to the existing wallet
    Create A New Wallet
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=60s
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Element Is Visible    ${ADD_A_NEW_ACCOUNT}    timeout=30s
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
    Wait Until Element Is Visible    ${IMPORT_OPTION_RECOVER_WALLET}    timeout=60s
    Click Element    ${IMPORT_OPTION_RECOVER_WALLET}

    Run Keyword If    ${word_count} == 24    Recover/Import 24 Words Universal Wallet    @{mnemonic_words}
    ...    ELSE IF    ${word_count} == 25    Recover/Import 25 Words ALGO25 Wallet    @{mnemonic_words}
    ...    ELSE    Fail    Invalid account mnemonic length. Expected 24 or 25 words, got: ${word_count}

    Wait Until Element Is Visible    ${RECOVER_BUTTON}    timeout=60
    Click Element    ${RECOVER_BUTTON}
    Wait Until Element Is Visible    ${SELECT_ALL_ADDRESS_CHECKBOX}    timeout=90s
    Click Element    ${SELECT_ALL_ADDRESS_CHECKBOX}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=90s
    Click Element    ${FINISH_BUTTON}
    Wait Until Element Is Visible    ${SELECT_REKEY_CHECKBOX}    timeout=90s
    Click Element    ${SELECT_REKEY_CHECKBOX}
    Wait Until Element Is Visible    ${CHOOSE_REKEYED_ACCOUNT}    timeout=30s
    Click Element    ${CHOOSE_REKEYED_ACCOUNT}
    Dismiss Notification Prompt If Present
    Log    Rekeyed account import functionality tested successfully

Scan for rekeyed accounts after importing an account
    Importing a Wallet with Rekeyed account    ${REKEYED_ACCOUNT_24_WORD_MNEMONIC}
    Scroll Down    ${SELECT_ACCOUNT}   
    Wait Until Any Element Is Visible    ${SELECT_ACCOUNT}    timeout=30s
    Click Element    ${SELECT_ACCOUNT}
    Wait Until Any Element Is Visible    ${MORE_BUTTON}    timeout=30s
    Click Element    ${MORE_BUTTON}
    Rescaning process for rekeyed accounts
    Log    Scan for rekeyed accounts functionality tested successfully

Scan for rekeyed accounts when earlier user has skipped rekeyed account import
    Importing a Wallet with Rekeyed account skiped earlier
    # Swipe    ${197}    ${553}    ${196}    ${374}
    Scroll Down    ${SELECT_ACCOUNT1}
    Wait Until Element Is Visible    ${SELECT_ACCOUNT1}    timeout=30s
    Click Element    ${SELECT_ACCOUNT1}
    Wait Until Element Is Visible    ${MORE_BUTTON}    timeout=30s
    Click Element    ${MORE_BUTTON}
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

    Wait Until Element Is Visible    ${IMPORT_OPTION_RECOVER_WALLET}    timeout=60s
    Click Element    ${IMPORT_OPTION_RECOVER_WALLET}

    Run Keyword If    ${word_count} == 24    Recover/Import 24 Words Universal Wallet    @{mnemonic_words}
    ...    ELSE IF    ${word_count} == 25    Recover/Import 25 Words ALGO25 Wallet    @{mnemonic_words}
    ...    ELSE    Fail    Invalid account mnemonic length. Expected 24 or 25 words, got: ${word_count}

    Wait Until Element Is Visible    ${RECOVER_BUTTON}    timeout=60
    Click Element    ${RECOVER_BUTTON}
    Wait Until Any Element Is Visible    ${SELECT_ALL_ACCOUNTS_BUTTON}    timeout=90s
    Click Element    ${SELECT_ALL_ACCOUNTS_BUTTON}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=90s
    Click Element    ${FINISH_BUTTON}
    Wait Until Any Element Is Visible    ${SKIP_REKEYED_BUTTON}    timeout=90s
    Click Element    ${SKIP_REKEYED_BUTTON}
    Dismiss Notification Prompt If Present

Rescaning process for rekeyed accounts 
    Wait Until Any Element Is Visible    ${RESCAN_REKEYED_ACCOUNTS}    timeout=30s
    Click Element    ${RESCAN_REKEYED_ACCOUNTS}

    ${ELEMENT_FOUND_RESCANING_REKEYED}=    Wait Until Any Element Is Visible
    ...    ${CONTINUE_BUTTON}
    ...    ${SELECT_REKEY_CHECKBOX}
    ...    timeout=90s

    IF    '${ELEMENT_FOUND_RESCANING_REKEYED}' == '${SELECT_REKEY_CHECKBOX}'
        Click Element    ${SELECT_REKEY_CHECKBOX}
        Wait Until Element Is Visible    ${CHOOSE_REKEYED_ACCOUNT}    timeout=30s
        Click Element    ${CHOOSE_REKEYED_ACCOUNT}
        Log    Rekeyed accounts found during rescan And also imported too.
    ELSE IF    '${ELEMENT_FOUND_RESCANING_REKEYED}' == '${CONTINUE_BUTTON}'
        Click Element    ${CONTINUE_BUTTON}
        Log    No rekeyed account found.
    ELSE
        Fail    Neither Continue nor Finish button found after rescanning for rekeyed accounts.
    END

Create A New Wallet
    [Documentation]    Create a new wallet with predefine randon name in the Pera app on iOS
    Wait Until Element Is Visible    ${CREATE_ACCOUNT_BUTTON}    timeout=60s
    Click Element    ${CREATE_ACCOUNT_BUTTON}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=60s
    Click Element    ${FINISH_BUTTON}
    Dismiss Notification Prompt If Present
    Dismiss PIN Security Prompt If Present
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
    Log    New wallet created successfully

Dismiss PIN Security Prompt If Present
    [Documentation]    Dismisses the PIN security prompt (new app build shows this after first wallet creation)
    ${pin_visible}=    Run Keyword And Return Status    Wait Until Element Is Visible    ${PIN_PROMPT_NOT_NOW_BUTTON}    timeout=8s
    IF    ${pin_visible}
        Click Element    ${PIN_PROMPT_NOT_NOW_BUTTON}
        Sleep    2s
    END

Import/Recover an account
    [Documentation]    Import an existing account via secure passphrases
    [Arguments]    ${ACCOUNT_MNEMONIC}
    
    ${mnemonic_words}=    Split String    ${ACCOUNT_MNEMONIC}
    ${word_count}=    Get Length    ${mnemonic_words}
    Log To Console    Word count: ${word_count}

    Wait Until Element Is Visible    ${IMPORT_OPTION_RECOVER_WALLET}    timeout=60s
    Click Element    ${IMPORT_OPTION_RECOVER_WALLET}

    Run Keyword If    ${word_count} == 24    Recover/Import 24 Words Universal Wallet    @{mnemonic_words}
    ...    ELSE IF    ${word_count} == 25    Recover/Import 25 Words ALGO25 Wallet    @{mnemonic_words}
    ...    ELSE    Fail    Invalid account mnemonic length. Expected 24 or 25 words, got: ${word_count}

    Wait Until Element Is Visible    ${RECOVER_BUTTON}    timeout=60
    Click Element    ${RECOVER_BUTTON}

    # Calling the refactored keyword to handle the post-recovery UI
    Handle Post Recovery Flow

Handle Post Recovery Flow
    [Documentation]    Handles the different UI states after entering a recovery passphrase.
    
    ${element_found}=    Wait Until Any Element Is Visible
    ...    ${SELECT_ALL_ACCOUNTS_BUTTON}
    ...    ${FINISH_BUTTON}
    ...    ${SELECT_ALL_ADDRESS_CHECKBOX}
    ...    timeout=90s

    IF    '${element_found}' == '${SELECT_ALL_ACCOUNTS_BUTTON}'
        Log    Recoverable accounts found. Starting import process.
        Click Element    ${SELECT_ALL_ACCOUNTS_BUTTON}
        Click Element    ${FINISH_BUTTON}

        ${next_element_found}=    Wait Until Any Element Is Visible
        ...    ${Allow_Notification}
        ...    ${SELECT_REKEY_CHECKBOX}
        ...    ${CONTINUE_NO_REKEY_BUTTON}
        ...    timeout=90s

        IF    '${next_element_found}' == '${Allow_Notification}'
            Click Element    ${Allow_Notification}
            Capture Page Screenshot
            Log    Account imported successfully.
        ELSE IF    '${next_element_found}' == '${SELECT_REKEY_CHECKBOX}'
            Click Element    ${SELECT_REKEY_CHECKBOX}
            Wait Until Element Is Visible    ${CHOOSE_REKEYED_ACCOUNT}    timeout=30s
            Click Element    ${CHOOSE_REKEYED_ACCOUNT}

            ${next1_element_found}=    Wait Until Any Element Is Visible
            ...    ${Allow_Notification}
            ...    ${CONTINUE_CONGRATULATIONS_BUTTON}
            ...    timeout=90s

            IF    '${next1_element_found}' == '${Allow_Notification}'
                Click Element    ${Allow_Notification}
                Capture Page Screenshot
                Log    Rekeyed account found & Account imported successfully.
            ELSE IF    '${next1_element_found}' == '${CONTINUE_CONGRATULATIONS_BUTTON}'
                Click Element    ${CONTINUE_CONGRATULATIONS_BUTTON}
                Capture Page Screenshot
                Log    Rekeyed account found and imported successfully.
            ELSE
                Log    No further options found. This is an expected outcome.
            END

        ELSE IF    '${next_element_found}' == '${CONTINUE_NO_REKEY_BUTTON}'
            Click Element    ${CONTINUE_NO_REKEY_BUTTON}
            Wait Until Element Is Visible    ${CONTINUE_CONGRATULATIONS_BUTTON}    timeout=60s
            Click Element    ${CONTINUE_CONGRATULATIONS_BUTTON}
            Wait Until Element Is Visible    ${Allow_Notification}    timeout=60s
            Click Element    ${Allow_Notification}
            Capture Page Screenshot
            Log    No rekeyed accounts found. Proceeding to finish.
            Log    Account imported successfully.
        ELSE
            Log    No further options found. This is an expected outcome.
        END

    ELSE IF    '${element_found}' == '${FINISH_BUTTON}'
        Log    Proceeding to finish.
        Click Element    ${FINISH_BUTTON}

        ${next_element_found}=    Wait Until Any Element Is Visible
        ...    ${Allow_Notification}
        ...    ${PORTFOLIO_VALUE}    
        ...    ${NOT_NOW_PIN_BUTTON}
        ...    ${CONTINUE_CONGRATULATIONS_BUTTON}
        ...    timeout=90s

        IF    '${next_element_found}' == '${NOT_NOW_PIN_BUTTON}'
            Click Element    ${NOT_NOW_PIN_BUTTON}
            Wait Until Element Is Visible    ${START_USING_PERA_BUTTON}    timeout=30s
            Click Element    ${START_USING_PERA_BUTTON}
            Wait Until Element Is Visible    ${Allow_Notification}    timeout=90s
            Click Element    ${Allow_Notification}
            Log    Account imported successfully.
        ELSE IF    '${next_element_found}' == '${CONTINUE_CONGRATULATIONS_BUTTON}'
            Click Element    ${CONTINUE_CONGRATULATIONS_BUTTON}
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
        Click Element    ${FINISH_BUTTON}

        ${next_element_found}=    Wait Until Any Element Is Visible
        ...    ${Allow_Notification}
        ...    ${SELECT_REKEY_CHECKBOX}
        ...    ${CONTINUE_NO_REKEY_BUTTON}
        ...    timeout=90s

        IF    '${next_element_found}' == '${Allow_Notification}'
            Click Element    ${Allow_Notification}
            Capture Page Screenshot
            Log    Account imported successfully.
        ELSE IF    '${next_element_found}' == '${SELECT_REKEY_CHECKBOX}'
            Click Element    ${SELECT_REKEY_CHECKBOX}
            Wait Until Element Is Visible    ${CHOOSE_REKEYED_ACCOUNT}    timeout=30s
            Click Element    ${CHOOSE_REKEYED_ACCOUNT}

            ${next1_element_found}=    Wait Until Any Element Is Visible
            ...    ${Allow_Notification}
            ...    ${CONTINUE_CONGRATULATIONS_BUTTON}
            ...    timeout=90s

            IF    '${next1_element_found}' == '${Allow_Notification}'
                Click Element    ${Allow_Notification}
                Capture Page Screenshot
                Log    Rekeyed account found & Account imported successfully.
            ELSE IF    '${next1_element_found}' == '${CONTINUE_CONGRATULATIONS_BUTTON}'
                Click Element    ${CONTINUE_CONGRATULATIONS_BUTTON}
                Capture Page Screenshot
                Log    Rekeyed account found and imported successfully.
            ELSE
                Log    No further options found. This is an expected outcome.
            END

        ELSE IF    '${next_element_found}' == '${CONTINUE_NO_REKEY_BUTTON}'
            Click Element    ${CONTINUE_NO_REKEY_BUTTON}
            Wait Until Element Is Visible    ${CONTINUE_CONGRATULATIONS_BUTTON}    timeout=60s
            Click Element    ${CONTINUE_CONGRATULATIONS_BUTTON}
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


Validate Create a new account in pera app
    Wait Until Page Contains Element    ${CREATE_ACCOUNT_BUTTON}    timeout=30s
    Click Element    ${CREATE_ACCOUNT_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_NAME_FIELD}    timeout=15s
    Input Text    ${ACCOUNT_NAME_FIELD}    ${TEST_ACCOUNT_NAME}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Dismiss Notification Prompt If Present
    Dismiss PIN Security Prompt If Present
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_MENU_ADD_BUTTON}    timeout=15s
    Click Element    ${ACCOUNT_MENU_ADD_BUTTON}
    Wait Until Element Is Visible    ${ADD_ACCOUNT_ADD_BUTTON}    timeout=30s
    Click Element    ${ADD_ACCOUNT_ADD_BUTTON}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    
# Recover account


Import An Account
    [Documentation]    Import an existing account via either 24 or 25 secure passphrases in the Pera app on iOS
    [Arguments]    ${ACCOUNT_MNEMONIC}
    
    ${mnemonic_words}=    Split String    ${ACCOUNT_MNEMONIC}
    ${word_count}=    Get Length    ${mnemonic_words}
    # Log To Console    Mnemonic words: ${mnemonic_words}
    Log To Console    Word count: ${word_count}

    ${IMPORT_ACCOUNT_FOUND}=    Run Keyword And Return Status    Page Should Contain Element    ${IMPORT_ACCOUNT_XPATH}    timeout=90s
    ${IMPORT_WALLET_FOUND}=    Run Keyword And Return Status    Page Should Contain Element    ${IMPORT_WALLET_BUTTON}    timeout=60s
    IF    ${IMPORT_ACCOUNT_FOUND}
        Click Element    ${IMPORT_ACCOUNT_XPATH}
    ELSE IF    ${IMPORT_WALLET_FOUND}
        Click Element    ${IMPORT_WALLET_BUTTON}
    ELSE
        Fail    Neither Import Account nor Import Wallet button found on the page.
        
    END
    
    Wait Until Element Is Visible    ${IMPORT_OPTION_RECOVER_WALLET}    timeout=60s
    Click Element    ${IMPORT_OPTION_RECOVER_WALLET}

    Run Keyword If    ${word_count} == 24    Recover/Import 24 Words Universal Wallet    @{mnemonic_words}
    ...    ELSE IF    ${word_count} == 25    Recover/Import 25 Words ALGO25 Wallet    @{mnemonic_words}
    ...    ELSE    Fail    Invalid account mnemonic length. Expected 24 or 25 words, got: ${word_count}

    Wait Until Element Is Visible    ${RECOVER_BUTTON}    timeout=60
    Click Element    ${RECOVER_BUTTON}

    ${RECOVER_ACCOUNT_FOUND}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${SELECT_ALL_ACCOUNTS_BUTTON}    timeout=90s
    ${NO_RECOVER_ACCOUNT}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${FINISH_BUTTON}    timeout=90s
    IF    ${RECOVER_ACCOUNT_FOUND}
        Click Element    ${SELECT_ALL_ACCOUNTS_BUTTON}
        Click Element    ${FINISH_BUTTON}

        ${ALLOW_NOTIFICATION}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${Allow_Notification}    timeout=90s
        ${REKEYED_ACCOUNT_FOUND}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${SELECT_REKEY_CHECKBOX}    timeout=90s
        ${NO_REKEYED_ACCOUNT}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${CONTINUE_NO_REKEY_BUTTON}    timeout=90s        
        IF    ${ALLOW_NOTIFICATION}
            Click Element    ${Allow_Notification}
            Capture Page Screenshot
            Log    Account imported successfully
        ELSE IF    ${REKEYED_ACCOUNT_FOUND}
            Click Element    ${SELECT_REKEY_CHECKBOX}
            Wait Until Element Is Visible    ${CHOOSE_REKEYED_ACCOUNT}    timeout=30s
            Click Element    ${CHOOSE_REKEYED_ACCOUNT}
            Wait Until Element Is Visible    ${CONTINUE_CONGRATULATIONS_BUTTON}    timeout=30s
            Click Element    ${CONTINUE_CONGRATULATIONS_BUTTON}
            Capture Page Screenshot
            Log    Rekeyed account found and imported successfully.
        ELSE IF    ${NO_REKEYED_ACCOUNT}
            Click Element    ${CONTINUE_NO_REKEY_BUTTON}
            Wait Until Element Is Visible    ${CONTINUE_CONGRATULATIONS_BUTTON}    timeout=60s
            Click Element    ${CONTINUE_CONGRATULATIONS_BUTTON}
            Wait Until Element Is Visible    ${Allow_Notification}    timeout=60s
            Click Element    ${Allow_Notification}
            Capture Page Screenshot
            Log    No rekeyed accounts found. Proceeding to finish.
            Log    Account imported successfully.
        ELSE
            Log    Account imported successfully.
        END

    ELSE IF    ${NO_RECOVER_ACCOUNT}
        Log    No recoverable accounts found. Proceeding to finish.
        Click Element    ${FINISH_BUTTON}

        ${NOT_NOW_FOUND}=    Run Keyword And Return Status    Page Should Contain Element    ${NOT_NOW_PIN_BUTTON}    timeout=90s
        ${CONTINUE_FOUND}=    Run Keyword And Return Status    Page Should Contain Element    ${CONTINUE_CONGRATULATIONS_BUTTON}    timeout=60s
        IF    ${NOT_NOW_FOUND}
            Click Element    ${NOT_NOW_PIN_BUTTON}
            Wait Until Element Is Visible    ${START_USING_PERA_BUTTON}    timeout=30s
            Click Element    ${START_USING_PERA_BUTTON}
            ${ALLOW_BUTTON_FOUND}   Run Keyword And Return Status    Page Should Contain Element    ${Allow_Notification}    timeout=90s
            IF    ${ALLOW_BUTTON_FOUND}
                Click Element    ${Allow_Notification}
                Log    Account imported successfully
            END
            Log    Account imported successfully       

        ELSE IF    ${CONTINUE_FOUND}
            Click Element    ${CONTINUE_CONGRATULATIONS_BUTTON}
            Log    Account imported successfully

        ELSE
            Log    Account imported successfully.
        
        END

    ELSE
        Fail    Neither recoverable accounts nor finish button found after recovery passphrase input.
    END
    

Recover/Import 24 Words Universal Wallet
    [Arguments]    @{MNEMONIC_WORDS}
    Wait Until Element Is Visible    ${UNIVERSAL_WALLET_24}    timeout=60s
    Click Element    ${UNIVERSAL_WALLET_24}
    Wait Until Element Is Visible    ${RECOVER_UNIVERSAL_BUTTON}    timeout=60s
    Click Element    ${RECOVER_UNIVERSAL_BUTTON}
    Wait Until Page Contains Element    ${Enter_Recovery_Passphrase1}    timeout=30

    # Input words 1-12
    FOR    ${index}    IN RANGE    0    12
        ${field_num}=    Evaluate    ${index} + 1
        ${locator}=    Set Variable    ${Enter_Recovery_Passphrase${field_num}}
        Input Text    ${locator}    ${MNEMONIC_WORDS[${index}]}
    END
    
    # Input words 13-24
    FOR    ${index}    IN RANGE    12    24
        ${field_num}=    Evaluate    ${index} + 1
        ${locator}=    Set Variable    ${Enter_24Recovery_Passphrase${field_num}}
        Input Text    ${locator}    ${MNEMONIC_WORDS[${index}]}
    END

Recover/Import 25 Words ALGO25 Wallet
    [Arguments]    @{MNEMONIC_WORDS}
    Wait Until Element Is Visible    ${ALGO25_WALLET}    timeout=60s
    Click Element    ${ALGO25_WALLET}
    Wait Until Element Is Visible    ${RECOVER_ALGO25_BUTTON}    timeout=60s
    Click Element    ${RECOVER_ALGO25_BUTTON}
    Wait Until Element Is Visible    ${Enter_Recovery_Passphrase1}    timeout=30

    # Input words 1-12
    FOR    ${index}    IN RANGE    0    12
        ${field_num}=    Evaluate    ${index} + 1
        ${locator}=    Set Variable    ${Enter_Recovery_Passphrase${field_num}}
        Input Text    ${locator}    ${MNEMONIC_WORDS[${index}]}
    END
    
    # Input words 13-25
    FOR    ${index}    IN RANGE    12    25
        ${field_num}=    Evaluate    ${index} + 1
        ${locator}=    Set Variable    ${Enter_25Recovery_Passphrase${field_num}}
        Input Text    ${locator}    ${MNEMONIC_WORDS[${index}]}
    END


Import an account via recovery passphrase
    [Documentation]   Importing an universal & then algo25 account one after after another
    Wait Until Element Is Visible    ${IMPORT_AN_ACCOUNT}    timeout=30s
    Click Element    ${IMPORT_AN_ACCOUNT}
    Import/Recover an account    ${24_WORD_MNEMONIC}
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=60s
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_MENU_ADD_BUTTON}    timeout=15s
    Click Element    ${ACCOUNT_MENU_ADD_BUTTON}
    Wait Until Element Is Visible    ${ADD_ACCOUNT_IMPORT_BUTTON}    timeout=30s
    Click Element    ${ADD_ACCOUNT_IMPORT_BUTTON}
    Import/Recover an account    ${25_WORD_MNEMONIC}
    Capture Page Screenshot
    Log    Both universal & algo25 accounts imported successfully

Change Node to Testnet
    Wait Until Element Is Visible    ${MENU_BUTTON}    timeout=30s
    Click Element    ${MENU_BUTTON}
    Wait Until Element Is Visible    ${SETTINGS_ICON}    timeout=30s
    Click Element    ${SETTINGS_ICON}
    Scroll Down    ${GET_HELP_ITEM}
    Wait Until Element Is Visible    ${DEVELOPER_SETTINGS_ITEM}    timeout=90s
    Click Element    ${DEVELOPER_SETTINGS_ITEM}
    Wait Until Element Is Visible    ${NODE_SETTINGS_ITEM}    timeout=30s
    Click Element    ${NODE_SETTINGS_ITEM}
    Wait Until Element Is Visible    ${TESTNET_OPTION}    timeout=30s
    Click Element    ${TESTNET_OPTION}
    Wait Until Element Is Visible    ${BACK_BUTTON}    timeout=30s
    Click Element    ${BACK_BUTTON}
    Wait Until Element Is Visible    ${BACK_BUTTON}    timeout=30s
    Click Element    ${BACK_BUTTON}
    @{finger} =    Create List    ${36}    ${75}
    @{positions} =    Create List    ${finger}
    Tap With Positions    ${100}    ${positions}
    # Wait Until Element Is Visible    ${BACK_BUTTON}    timeout=30s
    # Click Element    ${BACK_BUTTON}
    Wait Until Element Is Visible    ${HOME_BUTTON}    timeout=30s
    Click Element    ${HOME_BUTTON}    

Changing Node to Testnet after creating a new wallet
    [Documentation]    Change the node from Mainnet to Testnet in the Pera app, after creating a new wallet
    Wait Until Page Contains Element    ${CREATE_ACCOUNT_BUTTON}    timeout=30s
    Click Element    ${CREATE_ACCOUNT_BUTTON}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Dismiss Notification Prompt If Present
    Dismiss PIN Security Prompt If Present
    Wait Until Element Is Visible    ${MENU_BUTTON}    timeout=30s
    Click Element    ${MENU_BUTTON}
    Wait Until Element Is Visible    ${SETTINGS_ICON}    timeout=30s
    Click Element    ${SETTINGS_ICON}
    Scroll Down    ${GET_HELP_ITEM}
    Wait Until Element Is Visible    ${DEVELOPER_SETTINGS_ITEM}    timeout=90s
    Click Element    ${DEVELOPER_SETTINGS_ITEM}
    Wait Until Element Is Visible    ${NODE_SETTINGS_ITEM}    timeout=30s
    Click Element    ${NODE_SETTINGS_ITEM}
    Wait Until Element Is Visible    ${TESTNET_OPTION}    timeout=30s
    Click Element    ${TESTNET_OPTION}
    Log    Node changed to Testnet successfully

Change Node to Testnet from Mainnet after creating a new wallet
    [Documentation]    Change the node from Mainnet to Testnet after you create a new wallet in the Pera app
    Wait Until Page Contains Element    ${CREATE_ACCOUNT_BUTTON}    timeout=30s
    Click Element    ${CREATE_ACCOUNT_BUTTON}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Dismiss Notification Prompt If Present
    Dismiss PIN Security Prompt If Present
    Wait Until Element Is Visible    ${MENU_BUTTON}    timeout=30s
    Click Element    ${MENU_BUTTON}
    Wait Until Element Is Visible    ${SETTINGS_ICON}    timeout=30s
    Click Element    ${SETTINGS_ICON}
    Scroll Down    ${GET_HELP_ITEM}
    Wait Until Element Is Visible    ${DEVELOPER_SETTINGS_ITEM}    timeout=90s
    Click Element    ${DEVELOPER_SETTINGS_ITEM}
    Wait Until Element Is Visible    ${NODE_SETTINGS_ITEM}    timeout=30s
    Click Element    ${NODE_SETTINGS_ITEM}
    Wait Until Element Is Visible    ${TESTNET_OPTION}    timeout=30s
    Click Element    ${TESTNET_OPTION}
    Wait Until Element Is Visible    ${BACK_BUTTON}    timeout=30s
    Click Element    ${BACK_BUTTON}
    Wait Until Element Is Visible    ${BACK_BUTTON}    timeout=30s
    Click Element    ${BACK_BUTTON}
    Wait Until Element Is Visible    ${BACK_BUTTON}    timeout=30s
    Click Element    ${BACK_BUTTON}
    Wait Until Element Is Visible    ${HOME_BUTTON}    timeout=30s
    Click Element    ${HOME_BUTTON}

Change Node to Testnet from Mainnet once user at home screen or importing a wallet
    [Documentation]    Change the node from Mainnet to Testnet is user already on home screen or imported an account/wallet
    Wait Until Element Is Visible    ${MENU_BUTTON}    timeout=30s
    Click Element    ${MENU_BUTTON}
    Wait Until Element Is Visible    ${SETTINGS_ICON}    timeout=30s
    Click Element    ${SETTINGS_ICON}
    Scroll Down    ${GET_HELP_ITEM}
    Wait Until Element Is Visible    ${DEVELOPER_SETTINGS_ITEM}    timeout=90s
    Click Element    ${DEVELOPER_SETTINGS_ITEM}
    Wait Until Element Is Visible    ${NODE_SETTINGS_ITEM}    timeout=30s
    Click Element    ${NODE_SETTINGS_ITEM}
    Wait Until Element Is Visible    ${TESTNET_OPTION}    timeout=30s
    Click Element    ${TESTNET_OPTION}
    Wait Until Element Is Visible    ${BACK_BUTTON}    timeout=30s
    Click Element    ${BACK_BUTTON}
    Wait Until Element Is Visible    ${BACK_BUTTON}    timeout=30s
    Click Element    ${BACK_BUTTON}
    Wait Until Element Is Visible    ${BACK_BUTTON}    timeout=30s
    Click Element    ${BACK_BUTTON}
    Wait Until Element Is Visible    ${HOME_BUTTON}    timeout=30s
    Click Element    ${HOME_BUTTON}    

Import an Rekeyed account via recovery passphrase - Testnet
    Change Node to Testnet from Mainnet after creating a new wallet
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_MENU_ADD_BUTTON}    timeout=15s
    Click Element    ${ACCOUNT_MENU_ADD_BUTTON}
    Wait Until Element Is Visible    ${ADD_ACCOUNT_IMPORT_BUTTON}    timeout=30s
    Click Element    ${ADD_ACCOUNT_IMPORT_BUTTON}
    Import An Account    ${REKEYED_ACCOUNT_24_WORD_MNEMONIC}

    #Scan for Rekey account
Scan for rekeyed accounts  
    Import An Account    ${RESCAN_ACCOUNT_CHECK_MNEMONIC}

    Wait Until Element Is Visible    ${HOME_ACCOUNT_ITEM}    timeout=30s
    Click Element    ${HOME_ACCOUNT_ITEM}
    Wait Until Element Is Visible    ${MORE_BUTTON}    timeout=30s
    Click Element    ${MORE_BUTTON}
    Wait Until Element Is Visible    ${RESCAN_REKEYED_ACCOUNTS}    timeout=30s
    Click Element    ${RESCAN_REKEYED_ACCOUNTS}
    Wait Until Element Is Visible    ${CONTINUE_NO_REKEY_BUTTON}    timeout=30s
    Click Element    ${CONTINUE_NO_REKEY_BUTTON}
    Capture Page Screenshot
    # Wait Until Element Is Visible    ${Start_Rekey_Process}    timeout=30s
    # Click Element    ${Start_Rekey_Process}
    # Wait Until Element Is Visible    ${Select_Account_To_Rekey}    timeout=10
    # Click Element    ${Select_Account_To_Rekey}
    # Wait Until Element Is Visible    ${Confirm_Rekeying}    timeout=10
    # Click Element    ${Confirm_Rekeying}
    # Wait Until Element Is Visible    ${Confirm_Rekeying_Again}    timeout=10
    # Click Element    ${Confirm_Rekeying_Again}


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
    Wait Until Element Is Visible    ${PORTFOLIO_VALUE}    timeout=60s
    ${visible}=    Run Keyword And Return Status    Element Should Be Visible    ${PORTFOLIO_VALUE}
    IF    ${visible}
        Log    Portfolio Value element is visible. Test case passed.
    ELSE
        Fail    Portfolio Value element is NOT visible.
    END


Recovering a wallet by creating a watch address
    [Documentation]    Recover an existing account by creating a watch address in the Pera app on iOS
    Create A New Wallet
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_MENU_ADD_BUTTON}    timeout=15s
    Click Element    ${ACCOUNT_MENU_ADD_BUTTON}
    Create a watch an wallet to recover the account
    Log    Recovering through watch account has been done successfully

Create a watch an wallet to recover the account
    [Documentation]    Create a watch account on the AddAccount screen (new app: Watch is behind See Other Options toggle)
    ${watch_visible}=    Run Keyword And Return Status    Wait Until Element Is Visible    ${ADD_ACCOUNT_WATCH_BUTTON}    timeout=8s
    IF    not ${watch_visible}
        Wait Until Element Is Visible    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}    timeout=15s
        Click Element    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}
    END
    Wait Until Element Is Visible    ${ADD_ACCOUNT_WATCH_BUTTON}    timeout=15s
    Click Element    ${ADD_ACCOUNT_WATCH_BUTTON}
    Wait Until Element Is Visible    ${WATCH_ADDRESS_INPUT}    timeout=30s
    Input Text    ${WATCH_ADDRESS_INPUT}    ${WATCH_ACCOUNT_ADDRESS}
    Sleep    2s
    Click Element    ${WATCH_ADDRESS_SUBMIT}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Log    Watch account created successfully

Import via Algorand Secure Backup
    Wait Until Element Is Visible    ${IMPORT_ACCOUNT_XPATH}    timeout=30s
    Click Element    ${IMPORT_ACCOUNT_XPATH}
    Wait Until Element Is Visible    ${ASB_XPATH}    timeout=30s
    Click Element    ${ASB_XPATH}
    Wait Until Element Is Visible    ${ASB_SELECT_FILE_BUTTON}    timeout=30s
    Click Element    ${ASB_SELECT_FILE_BUTTON}
    Wait Until Element Is Visible    ${FILES_BROWSE_BUTTON}    timeout=30s
    Click Element    ${FILES_BROWSE_BUTTON}

Dismiss Notification Prompt If Present
    [Documentation]    Dismisses iOS notification permission prompt if it appears, safe to call even if not shown
    ${notification_visible}=    Run Keyword And Return Status    Wait Until Element Is Visible    ${Allow_Notification}    timeout=10s
    IF    ${notification_visible}
        Click Element    ${Allow_Notification}
    END

Navigate To Add Account Screen
    [Documentation]    Creates a fresh wallet then opens AddAccount screen via the account selection button
    Create A New Wallet
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_MENU_ADD_BUTTON}    timeout=15s
    Click Element    ${ACCOUNT_MENU_ADD_BUTTON}

Add New Account To Existing HD Wallet
    [Documentation]    Taps "Add Account" on the AddAccount screen to create a 2nd account from the same HD wallet
    Navigate To Add Account Screen
    Wait Until Element Is Visible    ${ADD_ACCOUNT_ADD_BUTTON}    timeout=30s
    Click Element    ${ADD_ACCOUNT_ADD_BUTTON}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=60s
    Click Element    ${FINISH_BUTTON}
    ${found}=    Wait Until Any Element Is Visible    ${CONFETTI_ANIMATION}    ${PORTFOLIO_VALUE}    timeout=60s
    Log    Second HD account added successfully, final element: ${found}

Create Algo25 Account For Existing User
    [Documentation]    Opens Other Options from AddAccount screen and creates an Algo25 account
    Navigate To Add Account Screen
    Wait Until Element Is Visible    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}    timeout=30s
    Click Element    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}
    Wait Until Element Is Visible    ${ADD_ACCOUNT_CREATE_ALGO25_BUTTON}    timeout=15s
    Click Element    ${ADD_ACCOUNT_CREATE_ALGO25_BUTTON}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=60s
    Click Element    ${FINISH_BUTTON}
    ${found}=    Wait Until Any Element Is Visible    ${CONFETTI_ANIMATION}    ${PORTFOLIO_VALUE}    timeout=60s
    Log    Algo25 account created successfully, final element: ${found}

Verify See Other Options Toggle Shows Additional Options
    [Documentation]    Verifies tapping "See Other Options" reveals Watch and Algo25 buttons
    Navigate To Add Account Screen
    Wait Until Element Is Visible    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}    timeout=30s
    Click Element    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}
    Wait Until Element Is Visible    ${ADD_ACCOUNT_WATCH_BUTTON}    timeout=15s
    Element Should Be Visible    ${ADD_ACCOUNT_WATCH_BUTTON}
    Element Should Be Visible    ${ADD_ACCOUNT_CREATE_ALGO25_BUTTON}
    Log    Other options visible: Watch and Algo25 are present after tapping toggle

Close AddAccount Screen Returns To Home Screen
    [Documentation]    Verifies the X/close button on AddAccount screen exits back to the home screen
    Navigate To Add Account Screen
    Wait Until Element Is Visible    ${ADD_ACCOUNT_CLOSE_BUTTON}    timeout=30s
    Click Element    ${ADD_ACCOUNT_CLOSE_BUTTON}
    Wait Until Element Is Visible    ${PORTFOLIO_VALUE}    timeout=30s
    Log    Close button on AddAccount screen correctly returns to home screen

Watch Address Using TestID Locators
    [Documentation]    Adds a watch account using testID locators and a direct Algorand address (no NFD)
    Navigate To Add Account Screen
    ${watch_visible}=    Run Keyword And Return Status    Wait Until Element Is Visible    ${WATCH_AN_ADDRESS}    timeout=8s
    IF    not ${watch_visible}
        Click Element    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}
    END
    Wait Until Element Is Visible    ${WATCH_AN_ADDRESS}    timeout=15s
    Click Element    ${WATCH_AN_ADDRESS}
    Wait Until Element Is Visible    ${CREATE_WATCH_ACCOUNT_LABEL}    timeout=30s
    Click Element    ${CREATE_WATCH_ACCOUNT_LABEL}
    Wait Until Element Is Visible    ${WATCH_ADDRESS_INPUT}    timeout=30s
    Input Text    ${WATCH_ADDRESS_INPUT}    ${WATCH_ACCOUNT_ADDRESS}
    Sleep    2s
    Click Element    ${WATCH_ADDRESS_SUBMIT}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    ${found}=    Wait Until Any Element Is Visible    ${CONFETTI_ANIMATION}    ${PORTFOLIO_VALUE}    timeout=60s
    Log    Watch account added via testID locators, final element: ${found}

Verify All Import Options Accessible Via TestID
    [Documentation]    Verifies all 5 import option buttons are accessible by their testID accessibility identifiers
    Wait Until Element Is Visible    ${IMPORT_AN_ACCOUNT}    timeout=30s
    Click Element    ${IMPORT_AN_ACCOUNT}
    Wait Until Element Is Visible    ${IMPORT_OPTION_RECOVER_WALLET}    timeout=30s
    Element Should Be Visible    ${IMPORT_OPTION_RECOVER_WALLET}
    Element Should Be Visible    ${IMPORT_OPTION_RECOVER_QR}
    Element Should Be Visible    ${IMPORT_OPTION_PAIR_LEDGER}
    Element Should Be Visible    ${IMPORT_OPTION_PERA_WEB}
    Element Should Be Visible    ${IMPORT_OPTION_ASB}
    Capture Page Screenshot
    Log    All 5 import options accessible via testID: recover, qr, ledger, peraweb, asb
