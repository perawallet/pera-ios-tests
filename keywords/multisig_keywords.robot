*** Settings ***
Library    AppiumLibrary
Resource    ../keywords/common_keywords.robot
Resource    ../locators/multisig_locators.robot
Resource    ../locators/onboarding_locators.robot
Variables    ../utils_and_variables/variables.py

*** Keywords ***

# ─── Suite Setup ───────────────────────────────────────────────────────────────

Setup Multisig Test Suite
    [Documentation]    Opens app once for the full suite. Minimal setup — just wallet creation.
    Open Application    ${BROWSERSTACK_URL}
    Sleep    5s
    Dismiss App Launch Notification Prompt
    Ensure Account Exists

Import Watch Account If Not Present
    [Documentation]    Imports the watch address as a watch-only account. Used by A-08 only.
    ...                Uses the correct path: account menu → Add Account → See other options → Watch.
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_MENU_ADD_BUTTON}    timeout=15s
    Click Element    ${ACCOUNT_MENU_ADD_BUTTON}
    Wait Until Element Is Visible    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}    timeout=15s
    Click Element    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}
    Wait Until Element Is Visible    ${ADD_ACCOUNT_WATCH_BUTTON}    timeout=15s
    Click Element    ${ADD_ACCOUNT_WATCH_BUTTON}
    Wait Until Element Is Visible    ${WATCH_ADDRESS_INPUT}    timeout=15s
    Input Text    ${WATCH_ADDRESS_INPUT}    ${WATCH_ADDRESS}
    Click Element    ${WATCH_ADDRESS_SUBMIT}
    Wait Until Element Is Visible    ${CREATE_WATCH_ACCOUNT_BUTTON}    timeout=15s
    Click Element    ${CREATE_WATCH_ACCOUNT_BUTTON}
    Dismiss PIN Prompt If Showing
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s

# ─── Core Navigation ───────────────────────────────────────────────────────────

Navigate To Multisig Introduction Dialog
    [Documentation]    Home → account menu → Add Account → Create Shared Account. Ends at intro dialog visible.
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=15s
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_MENU_ADD_BUTTON}    timeout=15s
    Click Element    ${ACCOUNT_MENU_ADD_BUTTON}
    Wait Until Element Is Visible    ${ADD_ACCOUNT_CREATE_MULTISIG_BUTTON}    timeout=15s
    Click Element    ${ADD_ACCOUNT_CREATE_MULTISIG_BUTTON}
    Wait Until Element Is Visible    ${MULTISIG_INTRO_DIALOG}    timeout=15s

Proceed Through Multisig Introduction Dialog
    [Documentation]    Taps Continue on the intro dialog. Ends at CreateMultisigScreen.
    Click Element    ${MULTISIG_INTRO_CONTINUE_BUTTON}
    Wait Until Element Is Visible    ${CREATE_MULTISIG_CONTINUE_BUTTON}    timeout=15s

Navigate To Create Multisig Screen
    [Documentation]    Full navigation from Home to CreateMultisigScreen (intro dialog dismissed).
    Navigate To Multisig Introduction Dialog
    Proceed Through Multisig Introduction Dialog

Navigate Back To Home
    [Documentation]    Pops/dismisses screens until the home account selector is visible.
    ...                Handles: MultisigIntroDialog (backdrop tap), AddAccount (close button), nav screens (back button), sheets (swipe down).
    ${dialog_visible}=    Run Keyword And Return Status
    ...    Element Should Be Visible    ${MULTISIG_INTRO_DIALOG}    timeout=2s
    IF    ${dialog_visible}
        Tap    200    80
        Sleep    1s
    END
    FOR    ${i}    IN RANGE    15
        ${on_home}=    Run Keyword And Return Status
        ...    Element Should Be Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=2s
        EXIT FOR LOOP IF    ${on_home}
        ${back_visible}=    Run Keyword And Return Status
        ...    Element Should Be Visible    ${BACK_BUTTON}    timeout=2s
        IF    ${back_visible}
            Click Element    ${BACK_BUTTON}
            Sleep    1s
        ELSE
            ${close_visible}=    Run Keyword And Return Status
            ...    Element Should Be Visible    ${ADD_ACCOUNT_CLOSE_BUTTON}    timeout=2s
            IF    ${close_visible}
                Click Element    ${ADD_ACCOUNT_CLOSE_BUTTON}
            ELSE
                Swipe    200    400    200    800    500
            END
            Sleep    1s
        END
    END
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=15s

# ─── Participant Management ─────────────────────────────────────────────────────

Add Participant By Address
    [Documentation]    Taps Add Participant, types the address, and confirms via the add icon.
    [Arguments]    ${address}
    Click Element    ${ADD_PARTICIPANT_BUTTON}
    Wait Until Element Is Visible    ${ADDRESS_SEARCH_INPUT}    timeout=15s
    Input Text    ${ADDRESS_SEARCH_INPUT}    ${address}
    Wait Until Element Is Visible    ${ADDRESS_SEARCH_ADD_ICON}    timeout=15s
    Click Element    ${ADDRESS_SEARCH_ADD_ICON}
    Wait Until Element Is Visible    ${CREATE_MULTISIG_CONTINUE_BUTTON}    timeout=15s

Add Own Wallet Account As Participant
    [Documentation]    Opens participant search without typing — selects the first wallet account shown under "My Accounts".
    Click Element    ${ADD_PARTICIPANT_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_RESULT_ROW_FIRST}    timeout=15s
    Click Element    ${ACCOUNT_RESULT_ROW_FIRST}
    Wait Until Element Is Visible    ${CREATE_MULTISIG_CONTINUE_BUTTON}    timeout=15s

# ─── Screen Transitions ────────────────────────────────────────────────────────

Proceed To Set Threshold Screen
    [Documentation]    Taps Continue on CreateMultisigScreen. Ends at SetThresholdScreen.
    Click Element    ${CREATE_MULTISIG_CONTINUE_BUTTON}
    Wait Until Element Is Visible    ${SET_THRESHOLD_CONTINUE_BUTTON}    timeout=15s

Proceed To Before You Create Sheet
    [Documentation]    Taps Continue on SetThresholdScreen. Ends at BeforeYouCreate sheet visible.
    Click Element    ${SET_THRESHOLD_CONTINUE_BUTTON}
    Wait Until Element Is Visible    ${BEFORE_CREATE_PROCEED_BUTTON}    timeout=15s

Proceed To Name Screen
    [Documentation]    Taps Proceed on BeforeYouCreate sheet. Ends at NameMultisigScreen.
    Click Element    ${BEFORE_CREATE_PROCEED_BUTTON}
    Wait Until Element Is Visible    ${NAME_ACCOUNT_FINISH_BUTTON}    timeout=15s

Complete Creation With Default Name
    [Documentation]    Taps Finish on NameMultisigScreen without entering a name. Returns to Home.
    Click Element    ${NAME_ACCOUNT_FINISH_BUTTON}
    Dismiss PIN Prompt If Showing
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s

Complete Creation With Custom Name
    [Documentation]    Clears default name, enters custom name, taps Finish. Returns to Home.
    [Arguments]    ${name}
    Clear Text    ${NAME_ACCOUNT_INPUT}
    Input Text    ${NAME_ACCOUNT_INPUT}    ${name}
    Click Element    ${NAME_ACCOUNT_FINISH_BUTTON}
    Dismiss PIN Prompt If Showing
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s

# ─── Group A Test Keywords ─────────────────────────────────────────────────────

Create Shared Account 2 Of 2 Happy Path
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Proceed To Set Threshold Screen
    Proceed To Before You Create Sheet
    Proceed To Name Screen
    Complete Creation With Default Name

Create Shared Account 2 Of 3 Happy Path
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Add Participant By Address    ${PARTICIPANT_3}
    Proceed To Set Threshold Screen
    Proceed To Before You Create Sheet
    Proceed To Name Screen
    Complete Creation With Default Name

Verify Introduction Dialog Appears And Return
    Navigate To Multisig Introduction Dialog
    Element Should Be Visible    ${MULTISIG_INTRO_DIALOG}
    Navigate Back To Home

Dismiss Introduction Dialog Via Backdrop And Return
    Navigate To Multisig Introduction Dialog
    Element Should Be Visible    ${MULTISIG_INTRO_DIALOG}
    Tap    200    80
    Wait Until Page Does Not Contain Element    ${MULTISIG_INTRO_DIALOG}    timeout=10s
    Navigate Back To Home

Before You Create Go Back Test
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Proceed To Set Threshold Screen
    Proceed To Before You Create Sheet
    Click Element    ${BEFORE_CREATE_GO_BACK_BUTTON}
    Wait Until Element Is Visible    ${SET_THRESHOLD_CONTINUE_BUTTON}    timeout=10s
    Navigate Back To Home

Before You Create Proceed Test
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Proceed To Set Threshold Screen
    Proceed To Before You Create Sheet
    Proceed To Name Screen
    Element Should Be Visible    ${NAME_ACCOUNT_FINISH_BUTTON}
    Navigate Back To Home

Invalid Address Shows No Add Icon
    Navigate To Create Multisig Screen
    Click Element    ${ADD_PARTICIPANT_BUTTON}
    Wait Until Element Is Visible    ${ADDRESS_SEARCH_INPUT}    timeout=15s
    Input Text    ${ADDRESS_SEARCH_INPUT}    INVALID123
    Sleep    2s
    Page Should Not Contain Element    ${ADDRESS_SEARCH_ADD_ICON}
    Swipe    200    400    200    900    500
    Navigate Back To Home

Watch Account Cannot Be Added As Participant
    Import Watch Account If Not Present
    Navigate To Create Multisig Screen
    Click Element    ${ADD_PARTICIPANT_BUTTON}
    Wait Until Element Is Visible    ${ADDRESS_SEARCH_INPUT}    timeout=15s
    Input Text    ${ADDRESS_SEARCH_INPUT}    ${WATCH_ADDRESS}
    Wait Until Element Is Visible    ${ADDRESS_SEARCH_ADD_ICON}    timeout=15s
    Click Element    ${ADDRESS_SEARCH_ADD_ICON}
    Sleep    3s
    Page Should Not Contain Element    ${PARTICIPANT_ITEM_FIRST}
    Swipe    200    400    200    900    500
    Navigate Back To Home

Shared Account Cannot Be Added As Participant
    [Documentation]    Requires ${KNOWN_MAINNET_MULTISIG_ADDRESS} to be filled in multisig_locators.robot.
    Skip If    '${KNOWN_MAINNET_MULTISIG_ADDRESS}' == 'TODO_FILL_KNOWN_MAINNET_MULTISIG_ADDRESS'
    ...    A-09 skipped: no mainnet multisig address configured in multisig_locators.robot
    Navigate To Create Multisig Screen
    Click Element    ${ADD_PARTICIPANT_BUTTON}
    Wait Until Element Is Visible    ${ADDRESS_SEARCH_INPUT}    timeout=15s
    Input Text    ${ADDRESS_SEARCH_INPUT}    ${KNOWN_MAINNET_MULTISIG_ADDRESS}
    Wait Until Element Is Visible    ${ADDRESS_SEARCH_ADD_ICON}    timeout=15s
    Click Element    ${ADDRESS_SEARCH_ADD_ICON}
    Sleep    5s
    Page Should Not Contain Element    ${PARTICIPANT_ITEM_FIRST}
    Swipe    200    400    200    900    500
    Navigate Back To Home

Remove Participant Test
    Navigate To Create Multisig Screen
    Add Own Wallet Account As Participant
    Element Should Be Visible    ${PARTICIPANT_ITEM_FIRST}
    Element Should Be Visible    ${PARTICIPANT_REMOVE_FIRST}
    Click Element    ${PARTICIPANT_REMOVE_FIRST}
    Page Should Not Contain Element    ${PARTICIPANT_ITEM_FIRST}
    Navigate Back To Home

Edit Participant Name Test
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Element Should Be Visible    ${PARTICIPANT_EDIT_FIRST}
    Click Element    ${PARTICIPANT_EDIT_FIRST}
    Wait Until Element Is Visible    accessibility_id=contact_name_input    timeout=15s
    Navigate Back To Home

Continue Disabled With One Participant Test
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Element Should Be Disabled    ${CREATE_MULTISIG_CONTINUE_BUTTON}
    Navigate Back To Home

Max 16 Participants Enforced Test
    Navigate To Create Multisig Screen
    FOR    ${round}    IN RANGE    4
        Add Participant By Address    ${PARTICIPANT_1}
        Add Participant By Address    ${PARTICIPANT_2}
        Add Participant By Address    ${PARTICIPANT_3}
        Add Participant By Address    ${PARTICIPANT_4}
    END
    Page Should Not Contain Element    ${ADD_PARTICIPANT_BUTTON}
    Navigate Back To Home

Default Threshold Equals Participant Count Test
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Add Participant By Address    ${PARTICIPANT_3}
    Proceed To Set Threshold Screen
    ${threshold}=    Get Text    ${THRESHOLD_VALUE}
    ${participant_count}=    Get Text    ${PARTICIPANT_COUNT_VALUE}
    Should Be Equal    ${threshold}    ${participant_count}
    Navigate Back To Home

Threshold Increment Disabled At Max Test
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Add Participant By Address    ${PARTICIPANT_3}
    Proceed To Set Threshold Screen
    Element Should Be Disabled    ${THRESHOLD_INCREMENT_BUTTON}
    Navigate Back To Home

Threshold Decrement Disabled At One Test
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Add Participant By Address    ${PARTICIPANT_3}
    Proceed To Set Threshold Screen
    Click Element    ${THRESHOLD_DECREMENT_BUTTON}
    Click Element    ${THRESHOLD_DECREMENT_BUTTON}
    ${threshold}=    Get Text    ${THRESHOLD_VALUE}
    Should Be Equal    ${threshold}    1
    Element Should Be Disabled    ${THRESHOLD_DECREMENT_BUTTON}
    Navigate Back To Home

Custom Name Persists On Home Screen Test
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Proceed To Set Threshold Screen
    Proceed To Before You Create Sheet
    Proceed To Name Screen
    Complete Creation With Custom Name    ${SHARED_ACCOUNT_CUSTOM_NAME}
    Page Should Contain Text    ${SHARED_ACCOUNT_CUSTOM_NAME}

Default Name Is Shared Account Test
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Proceed To Set Threshold Screen
    Proceed To Before You Create Sheet
    Proceed To Name Screen
    ${default_name}=    Get Text    ${NAME_ACCOUNT_INPUT}
    Should Contain    ${default_name}    Shared Account
    Navigate Back To Home
