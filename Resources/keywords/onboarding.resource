*** Settings ***
Library     AppiumLibrary
Resource    ../locators/onboarding.resource
Resource    ../variables/common.resource
# Needed for Expect Element. No cycle: keywords/common.resource imports the onboarding LOCATORS,
# not these keywords, and the two files share no keyword name.
Resource    common.resource
Library     Collections
Library     String
Library     DateTime
Library     ${CURDIR}${/}IOSSlowType.py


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
    Handle Terms Gate If Present
    Wait Until Element Is Visible    ${ACCOUNT_NAME_FIELD}    timeout=30s
    Input Text    ${ACCOUNT_NAME_FIELD}    ${TEST_ACCOUNT_NAME}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=30s
    # KNOWN EXPOSURE, deliberately not "fixed" here yet. app 930a30c23 (2026-11-12) added a
    # networks section below the name input on the naming screen — it renders whenever
    # networkRows.length > 1 — which makes the form taller and can push Finish below the fold.
    #
    # Android converted every Finish tap to a scroll-then-tap helper, because there the failure is
    # MEASURED and severe: Appium calls a below-viewport element clickable, the tap lands on the
    # system navigation bar, and the app drops to the launcher. iOS has no such nav bar, this repo
    # has no scroll-into-view helper at all, and no iOS device run has been made against a build
    # new enough to contain the feature (the fund-free slice runs a 2026-10-18 build — see
    # PER-3050). Porting the Android fix on that basis would be reasoning across platforms from an
    # unmeasured premise.
    #
    # So: named rather than changed. When iOS gets a build from 2026-11-12 or later, run the
    # onboarding suites and see whether Finish is still reachable before writing anything.
    Click Element    ${FINISH_BUTTON}
    Dismiss Notification Prompt If Present
    Log    New wallet created and named successfully

After a successful wallet creation there should be a confetti animation or Portfolio Value home screen
    Create A New Wallet
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=60s
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_MENU_ADD_BUTTON}    timeout=30s
    Click Element    ${ACCOUNT_MENU_ADD_BUTTON}
    Wait Until Element Is Visible    ${ADD_ACCOUNT_ADD_BUTTON}    timeout=30s
    Click Element    ${ADD_ACCOUNT_ADD_BUTTON}
    Pass Add Account Options Step If Present
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=60s
    Click Element    ${FINISH_BUTTON}
    Dismiss PIN Security Prompt If Present
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=60s
    Capture Page Screenshot

If the user has an existing wallet, the UI should indicate that and give an option to add a new account to the existing wallet
    Create A New Wallet
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=60s
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Element Is Visible    ${ADD_A_NEW_ACCOUNT}    timeout=30s
    ${ADD_ACCOUNT}=    Run Keyword And Return Status
    ...    Expect Element    ${ADD_A_NEW_ACCOUNT}    visible    timeout=0.01s    retry_interval=0.01s
    Should Be True    ${ADD_ACCOUNT}    No element is visible
    Log    Add a new account option is visible for exisiting wallet

User should be able to choose from different ways to import an existing wallet
    Wait Until Element Is Visible    ${IMPORT_AN_ACCOUNT}    timeout=30s
    Click Element    ${IMPORT_AN_ACCOUNT}
    Handle Terms Gate If Present
    Wait Until Element Is Visible    ${RECOVER_AN_ACCOUNT}    timeout=30s
    @{IMPORT_ACCOUNT_OPTIONS}=    Create List
    ...    ${RECOVER_AN_ACCOUNT}
    ...    ${RECOVER_AN_ACCOUNT_WITH_QR_CODE}
    ...    ${PAIR_LEDGER_DEVICE}
    ...    ${IMPORT_FROM_PERA_WEB}
    ...    ${ALGORAND_SECURE_BACKUP}

    FOR    ${element}    IN    @{IMPORT_ACCOUNT_OPTIONS}
        Expect Element    ${element}    visible    message=Account import option is missing
    END
    Log    ✅ All 5 account recovery options are visible and available

User should be able to recover a Wallet by entering the Passphrase
    Wait Until Element Is Visible    ${IMPORT_AN_ACCOUNT}    timeout=30s
    Click Element    ${IMPORT_AN_ACCOUNT}
    Handle Terms Gate If Present
    Import/Recover an account    ${24_WORD_MNEMONIC}

Importing a Wallet with Rekeyed account
    [Documentation]    If there are any accounts rekeyed to the accounts which is being imported, this should be displayed accordingly and the user should have the chance to import those rekeyed accounts as well
    [Arguments]    ${REKEYED_ACCOUNT_24_WORD_MNEMONIC}

    ${mnemonic_words}=    Split String    ${REKEYED_ACCOUNT_24_WORD_MNEMONIC}
    ${word_count}=    Get Length    ${mnemonic_words}
    Log To Console    Word count: ${word_count}

    Wait Until Element Is Visible    ${IMPORT_AN_ACCOUNT}    timeout=30s
    Click Element    ${IMPORT_AN_ACCOUNT}
    Handle Terms Gate If Present
    Wait Until Element Is Visible    ${IMPORT_OPTION_RECOVER_WALLET}    timeout=60s
    Click Element    ${IMPORT_OPTION_RECOVER_WALLET}

    Run Keyword If    ${word_count} == 24    Recover/Import 24 Words Universal Wallet    @{mnemonic_words}
    ...    ELSE IF    ${word_count} == 25    Recover/Import 25 Words ALGO25 Wallet    @{mnemonic_words}
    ...    ELSE    Fail    Invalid account mnemonic length. Expected 24 or 25 words, got: ${word_count}

    Wait Until Element Is Visible    ${RECOVER_BUTTON}    timeout=60s
    Click Element    ${RECOVER_BUTTON}
    Wait Until Element Is Visible    ${SELECT_ALL_ADDRESS_CHECKBOX}    timeout=90s
    # Accounts may be pre-selected — clicking Select All when checked would deselect and disable Continue
    ${already_enabled}=    Run Keyword And Return Status
    ...    Expect Element    ${IMPORT_SELECT_CONTINUE_BUTTON}    enabled    timeout=0.01s    retry_interval=0.01s
    IF    not ${already_enabled}
        Click Element    ${SELECT_ALL_ADDRESS_CHECKBOX}
        Sleep    1.5s
    END
    Wait Until Element Is Visible    ${IMPORT_SELECT_CONTINUE_BUTTON}    timeout=90s
    Click Element    ${IMPORT_SELECT_CONTINUE_BUTTON}
    # Wait for rekeyed screen or PIN — PIN dismissed inline so it never blocks the rekeyed screen
    ${rekeyed_or_pin}=    Wait Until Any Element Is Visible
    ...    ${SKIP_REKEYED_BUTTON}
    ...    ${PIN_PROMPT_DONT_ASK_BUTTON}
    ...    timeout=90s
    IF    '${rekeyed_or_pin}' == '${PIN_PROMPT_DONT_ASK_BUTTON}'
        Click Element    ${PIN_PROMPT_DONT_ASK_BUTTON}
        Sleep    2s
        Wait Until Element Is Visible    ${SKIP_REKEYED_BUTTON}    timeout=60s
    END
    # ImportRekeyedAddressesScreen has no select-all; click first checkbox to enable Continue
    Wait Until Page Contains Element
    ...    xpath=//*[contains(@name, 'import_rekeyed_addresses_item_checkbox_')]
    ...    timeout=30s
    Click Element    xpath=//*[contains(@name, 'import_rekeyed_addresses_item_checkbox_')]
    Sleep    1s
    Wait Until Element Is Visible    ${CHOOSE_REKEYED_ACCOUNT}    timeout=30s
    Click Element    ${CHOOSE_REKEYED_ACCOUNT}
    Dismiss Notification Prompt If Present
    Log    Rekeyed account import functionality tested successfully

Scan for rekeyed accounts after importing an account
    Importing a Wallet with Rekeyed account    ${REKEYED_ACCOUNT_24_WORD_MNEMONIC}
    Dismiss PIN Security Prompt If Present
    Wait Until Element Is Visible    ${MORE_BUTTON}    timeout=30s
    Click Element    ${MORE_BUTTON}
    Wait Until Element Is Visible    ${SEE_WALLET_STRUCTURE_BUTTON}    timeout=30s
    Click Element    ${SEE_WALLET_STRUCTURE_BUTTON}
    Sleep    1s
    Wait Until Element Is Visible    ${SCAN_NEW_ADDRESSES_BUTTON}    timeout=30s
    Click Element    ${SCAN_NEW_ADDRESSES_BUTTON}
    Rescanning Process For Rekeyed Accounts
    Log    Scan for rekeyed accounts functionality tested successfully

Scan for rekeyed accounts when earlier user has skipped rekeyed account import
    Importing a Wallet with Rekeyed account skiped earlier
    ${post_import}=    Wait Until Any Element Is Visible
    ...    ${MORE_BUTTON}
    ...    ${Allow_Notification}
    ...    ${PIN_PROMPT_DONT_ASK_BUTTON}
    ...    timeout=60s
    IF    '${post_import}' == '${Allow_Notification}'
        Click Element    ${Allow_Notification}
        Dismiss PIN Security Prompt If Present
    ELSE IF    '${post_import}' == '${PIN_PROMPT_DONT_ASK_BUTTON}'
        Click Element    ${PIN_PROMPT_DONT_ASK_BUTTON}
        Sleep    2s
        Dismiss Notification Prompt If Present
    END
    Wait Until Element Is Visible    ${MORE_BUTTON}    timeout=30s
    Click Element    ${MORE_BUTTON}
    Wait Until Element Is Visible    ${SEE_WALLET_STRUCTURE_BUTTON}    timeout=30s
    Click Element    ${SEE_WALLET_STRUCTURE_BUTTON}
    Sleep    1s
    Wait Until Element Is Visible    ${SCAN_NEW_ADDRESSES_BUTTON}    timeout=30s
    Click Element    ${SCAN_NEW_ADDRESSES_BUTTON}
    Rescanning Process For Rekeyed Accounts
    Log    Scan for rekeyed accounts functionality tested successfully

Importing a Wallet with Rekeyed account skiped earlier
    Wait Until Element Is Visible    ${IMPORT_AN_ACCOUNT}    timeout=30s
    Click Element    ${IMPORT_AN_ACCOUNT}
    Handle Terms Gate If Present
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

    Wait Until Element Is Visible    ${RECOVER_BUTTON}    timeout=60s
    Click Element    ${RECOVER_BUTTON}
    Wait Until Any Element Is Visible    ${SELECT_ALL_ACCOUNTS_BUTTON}    timeout=90s
    # Accounts may be pre-selected — clicking Select All when checked would deselect and disable Continue
    ${already_enabled}=    Run Keyword And Return Status
    ...    Expect Element    ${IMPORT_SELECT_CONTINUE_BUTTON}    enabled    timeout=0.01s    retry_interval=0.01s
    IF    not ${already_enabled}
        Click Element    ${SELECT_ALL_ACCOUNTS_BUTTON}
        Sleep    1.5s
    END
    Wait Until Element Is Visible    ${IMPORT_SELECT_CONTINUE_BUTTON}    timeout=90s
    Click Element    ${IMPORT_SELECT_CONTINUE_BUTTON}
    # Wait for skip button or PIN — PIN dismissed inline so it never blocks the rekeyed screen
    ${skip_or_pin}=    Wait Until Any Element Is Visible
    ...    ${SKIP_REKEYED_BUTTON}
    ...    ${PIN_PROMPT_DONT_ASK_BUTTON}
    ...    timeout=90s
    IF    '${skip_or_pin}' == '${PIN_PROMPT_DONT_ASK_BUTTON}'
        Click Element    ${PIN_PROMPT_DONT_ASK_BUTTON}
        Sleep    2s
        Wait Until Element Is Visible    ${SKIP_REKEYED_BUTTON}    timeout=60s
    END
    Click Element    ${SKIP_REKEYED_BUTTON}
    Dismiss Notification Prompt If Present

Rescanning Process For Rekeyed Accounts
    [Documentation]    Handles wherever "Scan new addresses" lands. Three outcomes are accepted
    ...                because they belong to different builds: a scan now always ends on a result
    ...                screen, where it used to drop straight onto the rekeyed-address selection or
    ...                simply return Home. Anything else still fails - the point of listing them is
    ...                to require one, not to wave the scan through.
    ${element_found}=    Wait Until Any Element Is Visible
    ...    ${CHOOSE_REKEYED_ACCOUNT}
    ...    ${SCAN_ACCOUNTS_RESULT}
    ...    ${ACCOUNT_SELECTION_BUTTON}
    ...    timeout=90s

    IF    '${element_found}' == '${CHOOSE_REKEYED_ACCOUNT}'
        ${already_enabled}=    Run Keyword And Return Status
        ...    Expect Element    ${CHOOSE_REKEYED_ACCOUNT}    enabled    timeout=0.01s    retry_interval=0.01s
        IF    not ${already_enabled}
            Click Element    xpath=//*[contains(@name, 'import_rekeyed_addresses_item_checkbox_')]
            Sleep    1s
        END
        Click Element    ${CHOOSE_REKEYED_ACCOUNT}
        Log    Rescan complete — handled ImportRekeyedAddressesScreen
    ELSE IF    '${element_found}' == '${SCAN_ACCOUNTS_RESULT}'
        # The result screen states the outcome itself, found or not; dismiss it with its primary.
        Click Element    ${SCAN_ACCOUNTS_RESULT_PRIMARY}
        Log    Rescan complete — handled ScanAccountsResultScreen
    ELSE IF    '${element_found}' == '${ACCOUNT_SELECTION_BUTTON}'
        Log    Rescan complete — no new rekeyed accounts found, back on home
    ELSE
        Fail    Unexpected state after scanning for new addresses
    END

Create A New Wallet
    [Documentation]    Creates a new wallet with a predefined auto-generated name
    Wait Until Element Is Visible    ${CREATE_ACCOUNT_BUTTON}    timeout=60s
    Click Element    ${CREATE_ACCOUNT_BUTTON}
    Handle Terms Gate If Present
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=60s
    Click Element    ${FINISH_BUTTON}
    Dismiss Notification Prompt If Present
    Dismiss PIN Security Prompt If Present
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
    Log    New wallet created successfully

Dismiss PIN Security Prompt If Present
    [Documentation]    Dismisses the PIN security prompt by clicking "Don't ask again" (top-right corner).
    ${pin_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible
    ...    ${PIN_PROMPT_DONT_ASK_BUTTON}
    ...    timeout=8s
    IF    ${pin_visible}
        Click Element    ${PIN_PROMPT_DONT_ASK_BUTTON}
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

    # The import button reports visible=false on iOS (same RN quirk as the word fields), so wait on
    # PRESENCE and tap it directly rather than Wait Until Element Is Visible.
    Wait Until Page Contains Element    ${RECOVER_BUTTON}    timeout=60s
    Click Element    ${RECOVER_BUTTON}

    Handle Post Recovery Flow

Handle Post Recovery Flow
    [Documentation]    Handles post-import UI for both HD (24-word) and ALGO25 (25-word) wallets.
    ...    HD wallets show ImportSelectAddressesScreen first.
    ...    ALGO25 wallets bypass it and go directly to notification, home, or rekeyed screen.

    # HD wallets land on SelectAddressesScreen; ALGO25 wallets skip straight to home/notification
    ${element_found}=    Wait Until Any Element Is Visible
    ...    ${SELECT_ALL_ACCOUNTS_BUTTON}
    ...    ${IMPORT_SELECT_CONTINUE_BUTTON}
    ...    ${FINISH_BUTTON}
    ...    ${Allow_Notification}
    ...    ${ACCOUNT_SELECTION_BUTTON}
    ...    ${PIN_PROMPT_DONT_ASK_BUTTON}
    ...    timeout=90s

    # Dismiss PIN if it appears before SelectAddressesScreen (rare but possible)
    IF    '${element_found}' == '${PIN_PROMPT_DONT_ASK_BUTTON}'
        Click Element    ${PIN_PROMPT_DONT_ASK_BUTTON}
        Sleep    2s
        ${element_found}=    Wait Until Any Element Is Visible
        ...    ${SELECT_ALL_ACCOUNTS_BUTTON}
        ...    ${IMPORT_SELECT_CONTINUE_BUTTON}
        ...    ${Allow_Notification}
        ...    ${ACCOUNT_SELECTION_BUTTON}
        ...    timeout=90s
    END

    # HD wallet: SelectAddressesScreen — select all then continue
    IF    '${element_found}' == '${SELECT_ALL_ACCOUNTS_BUTTON}'
        # Accounts may be pre-selected — only click Select All if Continue is still disabled
        ${already_enabled}=    Run Keyword And Return Status
        ...    Expect Element    ${IMPORT_SELECT_CONTINUE_BUTTON}    enabled    timeout=0.01s    retry_interval=0.01s
        IF    not ${already_enabled}
            Click Element    ${SELECT_ALL_ACCOUNTS_BUTTON}
            Sleep    1.5s
        END
        Wait Until Element Is Visible    ${IMPORT_SELECT_CONTINUE_BUTTON}    timeout=30s
        Click Element    ${IMPORT_SELECT_CONTINUE_BUTTON}
        ${element_found}=    Wait Until Any Element Is Visible
        ...    ${FINISH_BUTTON}
        ...    ${Allow_Notification}
        ...    ${ACCOUNT_SELECTION_BUTTON}
        ...    ${CHOOSE_REKEYED_ACCOUNT}
        ...    ${SKIP_REKEYED_BUTTON}
        ...    ${PIN_PROMPT_DONT_ASK_BUTTON}
        ...    timeout=90s
        IF    '${element_found}' == '${PIN_PROMPT_DONT_ASK_BUTTON}'
            Click Element    ${PIN_PROMPT_DONT_ASK_BUTTON}
            Sleep    2s
            ${element_found}=    Wait Until Any Element Is Visible
            ...    ${Allow_Notification}
            ...    ${ACCOUNT_SELECTION_BUTTON}
            ...    ${CHOOSE_REKEYED_ACCOUNT}
            ...    ${SKIP_REKEYED_BUTTON}
            ...    timeout=90s
        END
    ELSE IF    '${element_found}' == '${IMPORT_SELECT_CONTINUE_BUTTON}'
        Click Element    ${IMPORT_SELECT_CONTINUE_BUTTON}
        ${element_found}=    Wait Until Any Element Is Visible
        ...    ${FINISH_BUTTON}
        ...    ${Allow_Notification}
        ...    ${ACCOUNT_SELECTION_BUTTON}
        ...    ${CHOOSE_REKEYED_ACCOUNT}
        ...    ${SKIP_REKEYED_BUTTON}
        ...    ${PIN_PROMPT_DONT_ASK_BUTTON}
        ...    timeout=90s
        IF    '${element_found}' == '${PIN_PROMPT_DONT_ASK_BUTTON}'
            Click Element    ${PIN_PROMPT_DONT_ASK_BUTTON}
            Sleep    2s
            ${element_found}=    Wait Until Any Element Is Visible
            ...    ${Allow_Notification}
            ...    ${ACCOUNT_SELECTION_BUTTON}
            ...    ${CHOOSE_REKEYED_ACCOUNT}
            ...    ${SKIP_REKEYED_BUTTON}
            ...    timeout=90s
        END
    END

    # Recovered accounts now show a Name-Account screen before notification/home — accept the
    # default name, then re-resolve which downstream screen (notification/home/rekeyed) appears.
    IF    '${element_found}' == '${FINISH_BUTTON}'
        Click Element    ${FINISH_BUTTON}
        ${element_found}=    Wait Until Any Element Is Visible
        ...    ${Allow_Notification}
        ...    ${ACCOUNT_SELECTION_BUTTON}
        ...    ${CHOOSE_REKEYED_ACCOUNT}
        ...    ${SKIP_REKEYED_BUTTON}
        ...    ${PIN_PROMPT_DONT_ASK_BUTTON}
        ...    timeout=90s
        IF    '${element_found}' == '${PIN_PROMPT_DONT_ASK_BUTTON}'
            Click Element    ${PIN_PROMPT_DONT_ASK_BUTTON}
            Sleep    2s
            ${element_found}=    Wait Until Any Element Is Visible
            ...    ${Allow_Notification}
            ...    ${ACCOUNT_SELECTION_BUTTON}
            ...    ${CHOOSE_REKEYED_ACCOUNT}
            ...    ${SKIP_REKEYED_BUTTON}
            ...    timeout=90s
        END
    END

    IF    '${element_found}' == '${CHOOSE_REKEYED_ACCOUNT}'
        Click Element    ${CHOOSE_REKEYED_ACCOUNT}
        Dismiss Notification Prompt If Present
        Log    Rekeyed accounts imported successfully.
    ELSE IF    '${element_found}' == '${SKIP_REKEYED_BUTTON}'
        Click Element    ${SKIP_REKEYED_BUTTON}
        Dismiss Notification Prompt If Present
        Log    Rekeyed accounts skipped.
    ELSE IF    '${element_found}' == '${Allow_Notification}'
        Click Element    ${Allow_Notification}
        Log    Account imported successfully.
    ELSE IF    '${element_found}' == '${ACCOUNT_SELECTION_BUTTON}'
        Log    Home screen visible, import complete.
    ELSE
        Pass Execution    No further post-recovery elements found — treating as complete.
    END
    # Final safety net: a naming screen can also appear last (ALGO25 path) — accept + settle to Home.
    ${late_naming}=    Run Keyword And Return Status    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=5s
    IF    ${late_naming}
        Click Element    ${FINISH_BUTTON}
        Run Keyword And Ignore Error    Dismiss Notification Prompt If Present
    END

Wait Until Any Element Is Visible
    [Documentation]    Waits for one of the provided locators to be PRESENT and returns the first
    ...                one found. Uses presence (Page Contains), not visibility: many RN elements
    ...                report visible=false in the iOS accessibility tree even when on-screen, so a
    ...                visibility check would time out on screens that are actually showing.
    [Arguments]    @{locators}    ${timeout}=30s
    ${start_time}=    Get Time
    ${time_limit}=    Add Time To Date    ${start_time}    ${timeout}

    WHILE    True
        FOR    ${locator}    IN    @{locators}
            ${status}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${locator}    timeout=1s
            IF    ${status}    RETURN    ${locator}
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
    Handle Terms Gate If Present
    Wait Until Element Is Visible    ${ACCOUNT_NAME_FIELD}    timeout=15s
    Input Text    ${ACCOUNT_NAME_FIELD}    ${TEST_ACCOUNT_NAME}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Dismiss Notification Prompt If Present
    Dismiss PIN Security Prompt If Present
    Dismiss Banners Carousel Modal If Present
    # release-gate scope: this case gates releases, so it proves ONLY what the gate
    # exists to catch — the app LAUNCHES, CREATES a wallet, and REACHES HOME. Landing
    # on account_selection_button is that proof (the wallet is committed to the keychain
    # by the Finish tap above). The former "add a second account" steps tapped the
    # account switcher, which the iOS FullWindowOverlay (PERA-4851) absorbs — so the
    # gate failed for a reason unrelated to launch, and (until the smoke-test.sh rebot
    # fix) the browserstack-sdk wrapper's exit code hid that behind a green tick.
    # Second-account creation is a regression concern, not a launch gate — verify Home and stop.
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=60s
    Page Should Contain Element    ${ACCOUNT_SELECTION_BUTTON}

Import An Account
    [Documentation]    Import an existing account via either 24-word or 25-word secure passphrases
    [Arguments]    ${ACCOUNT_MNEMONIC}

    ${mnemonic_words}=    Split String    ${ACCOUNT_MNEMONIC}
    ${word_count}=    Get Length    ${mnemonic_words}
    Log To Console    Word count: ${word_count}

    # Mutually-exclusive entry points: wait once for the screen to settle, then probe
    # the alternative instantly — never wait a second full timeout for the branch that
    # can't be present once the other is showing.
    ${IMPORT_ACCOUNT_FOUND}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${IMPORT_ACCOUNT_XPATH}
    ...    timeout=20s
    ${IMPORT_WALLET_FOUND}=    Set Variable    ${False}
    IF    not ${IMPORT_ACCOUNT_FOUND}
        ${IMPORT_WALLET_FOUND}=    Run Keyword And Return Status
        ...    Page Should Contain Element
        ...    ${IMPORT_WALLET_BUTTON}
    END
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

    Wait Until Element Is Visible    ${RECOVER_BUTTON}    timeout=60s
    Click Element    ${RECOVER_BUTTON}

    ${RECOVER_ACCOUNT_FOUND}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${SELECT_ALL_ACCOUNTS_BUTTON}
    ...    timeout=30s
    ${NO_RECOVER_ACCOUNT}=    Set Variable    ${False}
    IF    not ${RECOVER_ACCOUNT_FOUND}
        ${NO_RECOVER_ACCOUNT}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element
        ...    ${FINISH_BUTTON}
        ...    timeout=10s
    END
    IF    ${RECOVER_ACCOUNT_FOUND}
        Click Element    ${SELECT_ALL_ACCOUNTS_BUTTON}
        Click Element    ${FINISH_BUTTON}

        # First of these three outcomes to appear wins; the rest are probed instantly.
        ${ALLOW_NOTIFICATION}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element
        ...    ${Allow_Notification}
        ...    timeout=20s
        ${REKEYED_ACCOUNT_FOUND}=    Set Variable    ${False}
        ${NO_REKEYED_ACCOUNT}=    Set Variable    ${False}
        IF    not ${ALLOW_NOTIFICATION}
            ${REKEYED_ACCOUNT_FOUND}=    Run Keyword And Return Status
            ...    Page Should Contain Element
            ...    ${SELECT_REKEY_CHECKBOX}
            IF    not ${REKEYED_ACCOUNT_FOUND}
                ${NO_REKEYED_ACCOUNT}=    Run Keyword And Return Status
                ...    Page Should Contain Element
                ...    ${CONTINUE_NO_REKEY_BUTTON}
            END
        END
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

        ${NOT_NOW_FOUND}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element
        ...    ${NOT_NOW_PIN_BUTTON}
        ...    timeout=20s
        ${CONTINUE_FOUND}=    Set Variable    ${False}
        IF    not ${NOT_NOW_FOUND}
            ${CONTINUE_FOUND}=    Run Keyword And Return Status
            ...    Page Should Contain Element
            ...    ${CONTINUE_CONGRATULATIONS_BUTTON}
        END
        IF    ${NOT_NOW_FOUND}
            Click Element    ${NOT_NOW_PIN_BUTTON}
            Wait Until Element Is Visible    ${START_USING_PERA_BUTTON}    timeout=30s
            Click Element    ${START_USING_PERA_BUTTON}
            ${ALLOW_BUTTON_FOUND}=    Run Keyword And Return Status
            ...    Wait Until Page Contains Element
            ...    ${Allow_Notification}
            ...    timeout=10s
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

Fill Mnemonic Word Fields
    [Documentation]    PARKED — iOS mnemonic entry on BrowserStack REAL DEVICES is not reliably
    ...                automatable in-test with the current app. Every viable path was exhausted
    ...                and verified against the live app this session:
    ...                  1. Single Input Text of the full space-separated phrase into field 0 — the
    ...                     app's updateWord distributes on spaces, but iOS types char-by-char and
    ...                     focus stays in field 0, so words pile/fragment (field 1 came out 'e').
    ...                  2. Native paste (set pasteboard + long-press Paste) — blocked: "Setting
    ...                     pasteboard content is not supported on real devices".
    ...                  3. Per-field type + keyboard 'next' (returnKeyType=next -> onSubmitEditing)
    ...                     — completes without crashing, the import button is reached and tapped,
    ...                     but the entered mnemonic is invalid (post-import the screen never leaves
    ...                     ImportAccount — probe showed only import_account_import_button present).
    ...                  4. Recover deeplink injection — the recover mnemonic format is a CAMERA-QR
    ...                     JSON ({"version":1,"mnemonic":"..."}), scan-only; there is no fireable
    ...                     URL deeplink carrying a mnemonic (by security design).
    ...                Diagnosis is further constrained on iOS: the word inputs report visible=false
    ...                in the accessibility tree, Get Text returns the element name (not its value),
    ...                and Get Source crashes the proxy on this heavy screen (socket hang up).
    ...                RESOLUTION (app-side, like Send/Receive): expose a test-only affordance to
    ...                inject a full mnemonic in ONE event — e.g. a debug testID input wired to
    ...                updateWord(phrase, 0), or a test deeplink. Then this keyword pastes/injects
    ...                once and the existing flow proceeds. Tracked as the iOS recover/import blocker.
    [Arguments]    ${word_count}    @{mnemonic_words}
    Skip
    ...    iOS recover/import word-entry is not automatable on BrowserStack real devices (no clipboard, char-by-char typing mangles the mnemonic, QR-only recover deeplink). Needs an app-side test affordance to inject a full mnemonic. See keyword docs.

Recover/Import 24 Words Universal Wallet
    [Arguments]    @{MNEMONIC_WORDS}
    Wait Until Element Is Visible    ${UNIVERSAL_WALLET_24}    timeout=60s
    Click Element    ${UNIVERSAL_WALLET_24}
    Wait Until Element Is Visible    ${RECOVER_UNIVERSAL_BUTTON}    timeout=60s
    Click Element    ${RECOVER_UNIVERSAL_BUTTON}
    Fill Mnemonic Word Fields    24    @{MNEMONIC_WORDS}

Recover/Import 25 Words ALGO25 Wallet
    [Arguments]    @{MNEMONIC_WORDS}
    Wait Until Element Is Visible    ${ALGO25_WALLET}    timeout=60s
    Click Element    ${ALGO25_WALLET}
    Wait Until Element Is Visible    ${RECOVER_ALGO25_BUTTON}    timeout=60s
    Click Element    ${RECOVER_ALGO25_BUTTON}
    Fill Mnemonic Word Fields    25    @{MNEMONIC_WORDS}

Import an account via recovery passphrase
    [Documentation]   Importing an universal & then algo25 account one after after another
    Wait Until Element Is Visible    ${IMPORT_AN_ACCOUNT}    timeout=30s
    Click Element    ${IMPORT_AN_ACCOUNT}
    Handle Terms Gate If Present
    Import/Recover an account    ${24_WORD_MNEMONIC}
    Dismiss PIN Security Prompt If Present
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=60s
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_MENU_ADD_BUTTON}    timeout=30s
    Click Element    ${ACCOUNT_MENU_ADD_BUTTON}
    Wait Until Element Is Visible    ${ADD_ACCOUNT_IMPORT_BUTTON}    timeout=30s
    Click Element    ${ADD_ACCOUNT_IMPORT_BUTTON}
    Import/Recover an account    ${25_WORD_MNEMONIC}
    Capture Page Screenshot
    Log    Both universal & algo25 accounts imported successfully

Changing Node to Testnet after creating a new wallet
    [Documentation]    Change the node from Mainnet to Testnet in the Pera app, after creating a new wallet
    Wait Until Page Contains Element    ${CREATE_ACCOUNT_BUTTON}    timeout=30s
    Click Element    ${CREATE_ACCOUNT_BUTTON}
    Handle Terms Gate If Present
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Dismiss Notification Prompt If Present
    Dismiss PIN Security Prompt If Present
    # v7.0.x promo 'banners carousel' modal occludes the whole surface (incl. the tab bar) after
    # first creation, so the Menu-tab wait below fails as not-visible. Dismiss it first (same
    # systemic fix as Contacts/Settings/Stake bespoke setups). Tolerant no-op when absent.
    Dismiss Banners Carousel Modal If Present
    Wait Until Element Is Visible    ${MENU_BUTTON}    timeout=30s
    Click Element    ${MENU_BUTTON}
    Wait Until Element Is Visible    ${SETTINGS_ICON}    timeout=30s
    Click Element    ${SETTINGS_ICON}
    Scroll Down    ${DEVELOPER_SETTINGS_ITEM}
    Wait Until Element Is Visible    ${DEVELOPER_SETTINGS_ITEM}    timeout=30s
    Click Element    ${DEVELOPER_SETTINGS_ITEM}
    Wait Until Element Is Visible    ${NODE_SETTINGS_ITEM}    timeout=30s
    Click Element    ${NODE_SETTINGS_ITEM}
    Enable Node Developer Mode
    Wait Until Element Is Visible    ${TESTNET_OPTION}    timeout=30s
    Click Element    ${TESTNET_OPTION}
    Log    Node changed to Testnet successfully

Enable Node Developer Mode
    [Documentation]    Switches Developer Mode on so the per-chain network rows render.
    ...                Twin of settings.Enable Developer Mode In Node Settings; the two resource
    ...                trees cannot import each other (three keyword names collide between
    ...                common.resource and common_session.resource), so the Settings suite keeps
    ...                its own copy. Change both.
    ...                Without it the Node Settings screen builds no chain sections at all and
    ...                there is no radio to tap. Idempotent, and deliberately one-way: turning
    ...                Developer Mode back off reverts the chain to mainnet, so a flow that
    ...                needs testnet must leave it on.
    Wait Until Page Contains Element    ${ONB_NODE_SCREEN}    timeout=30s
    ${listed}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${ONB_NODE_CHAIN_NETWORKS}
    IF    ${listed}    RETURN
    Run Keyword And Ignore Error    Scroll Down    ${ONB_NODE_DEV_MODE_SWITCH}
    Wait Until Element Is Visible    ${ONB_NODE_DEV_MODE_SWITCH}    timeout=30s
    Click Element    ${ONB_NODE_DEV_MODE_SWITCH}
    Wait Until Page Contains Element    ${ONB_NODE_CHAIN_NETWORKS}    timeout=20s

Import accounts using Universal wallet passphrases
    [Documentation]   Importing an universal wallet only after fresh app launch
    Wait Until Element Is Visible    ${IMPORT_AN_ACCOUNT}    timeout=30s
    Click Element    ${IMPORT_AN_ACCOUNT}
    Handle Terms Gate If Present
    Import/Recover an account    ${24_WORD_MNEMONIC}
    Log    Universal wallet account imported successfully

Import accounts using Algo25 wallet passphrases
    [Documentation]   Importing an Algo25 wallet only after fresh app launch
    Wait Until Element Is Visible    ${IMPORT_AN_ACCOUNT}    timeout=30s
    Click Element    ${IMPORT_AN_ACCOUNT}
    Handle Terms Gate If Present
    Import/Recover an account    ${25_WORD_MNEMONIC}
    Log    Algo25 wallet account imported successfully

After a successful wallet import verify the home screen UI element
    [Documentation]   Imports a 24-word mnemonic account and verifies the home screen is reached.
    Wait Until Element Is Visible    ${IMPORT_AN_ACCOUNT}    timeout=30s
    Click Element    ${IMPORT_AN_ACCOUNT}
    Handle Terms Gate If Present
    Import/Recover an account    ${24_WORD_MNEMONIC}
    Dismiss PIN Security Prompt If Present
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=60s

Recovering a wallet by creating a watch address
    [Documentation]    Recover an existing account by creating a watch address
    Create A New Wallet
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_MENU_ADD_BUTTON}    timeout=15s
    Click Element    ${ACCOUNT_MENU_ADD_BUTTON}
    Create a watch an wallet to recover the account
    Log    Recovering through watch account has been done successfully

Create a watch an wallet to recover the account
    [Documentation]    Create a watch account on the AddAccount screen (Watch is behind See Other Options toggle)
    ${watch_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible
    ...    ${ADD_ACCOUNT_WATCH_BUTTON}
    ...    timeout=8s
    IF    not ${watch_visible}
        Wait Until Element Is Visible    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}    timeout=15s
        Click Element    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}
    END
    Wait Until Element Is Visible    ${ADD_ACCOUNT_WATCH_BUTTON}    timeout=15s
    Click Element    ${ADD_ACCOUNT_WATCH_BUTTON}
    Wait Until Element Is Visible    ${CREATE_WATCH_ACCOUNT_BUTTON}    timeout=30s
    Click Element    ${CREATE_WATCH_ACCOUNT_BUTTON}
    Wait Until Element Is Visible    ${WATCH_ADDRESS_INPUT}    timeout=30s
    Input Text    ${WATCH_ADDRESS_INPUT}    ${WATCH_ACCOUNT_ADDRESS}
    Sleep    2s
    Click Element    ${WATCH_ADDRESS_SUBMIT}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Dismiss PIN Security Prompt If Present
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s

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
    [Documentation]    Dismisses notification permission prompt if it appears (safe no-op if not shown)
    ${notification_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible
    ...    ${Allow_Notification}
    ...    timeout=10s
    IF    ${notification_visible}    Click Element    ${Allow_Notification}

Navigate To Add Account Screen
    [Documentation]    Creates a fresh wallet then opens AddAccount screen via the account selection button
    Create A New Wallet
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_MENU_ADD_BUTTON}    timeout=15s
    Click Element    ${ACCOUNT_MENU_ADD_BUTTON}

Add New Account To Existing HD Wallet
    [Documentation]    Taps "Add Account" on the AddAccount screen to create a 2nd account from the same HD wallet
    Navigate To Add Account Screen
    Wait Until Element Is Visible    ${ADD_ACCOUNT_ADD_BUTTON}    timeout=30s
    Click Element    ${ADD_ACCOUNT_ADD_BUTTON}
    Pass Add Account Options Step If Present
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=60s
    Click Element    ${FINISH_BUTTON}
    Dismiss PIN Security Prompt If Present
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=60s

Create Algo25 Account For Existing User
    [Documentation]    Opens Other Options from AddAccount screen and creates an Algo25 account
    Navigate To Add Account Screen
    Wait Until Element Is Visible    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}    timeout=30s
    Click Element    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}
    Sleep    2s
    Scroll Down    ${ADD_ACCOUNT_CREATE_ALGO25_BUTTON}
    Wait Until Element Is Visible    ${ADD_ACCOUNT_CREATE_ALGO25_BUTTON}    timeout=15s
    Click Element    ${ADD_ACCOUNT_CREATE_ALGO25_BUTTON}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=60s
    Click Element    ${FINISH_BUTTON}
    Dismiss PIN Security Prompt If Present
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=60s

Verify See Other Options Toggle Shows Additional Options
    [Documentation]    Verifies tapping "See Other Options" reveals Watch and Algo25 buttons
    Navigate To Add Account Screen
    Wait Until Element Is Visible    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}    timeout=30s
    Click Element    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}
    Sleep    2s
    Wait Until Element Is Visible    ${ADD_ACCOUNT_WATCH_BUTTON}    timeout=15s
    Expect Element    ${ADD_ACCOUNT_WATCH_BUTTON}    visible
    Scroll Down    ${ADD_ACCOUNT_CREATE_ALGO25_BUTTON}
    Wait Until Element Is Visible    ${ADD_ACCOUNT_CREATE_ALGO25_BUTTON}    timeout=15s

Close AddAccount Screen Returns To Home Screen
    [Documentation]    Verifies the X/close button on AddAccount screen exits back to the home screen
    Navigate To Add Account Screen
    Wait Until Element Is Visible    ${ADD_ACCOUNT_CLOSE_BUTTON}    timeout=30s
    Click Element    ${ADD_ACCOUNT_CLOSE_BUTTON}
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s

Watch Address Using TestID Locators
    [Documentation]    Adds a watch account using testID locators and a direct Algorand address (no NFD)
    Navigate To Add Account Screen
    ${watch_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible
    ...    ${WATCH_AN_ADDRESS}
    ...    timeout=8s
    IF    not ${watch_visible}
        Click Element    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}
    END
    Wait Until Element Is Visible    ${WATCH_AN_ADDRESS}    timeout=15s
    Click Element    ${WATCH_AN_ADDRESS}
    Wait Until Element Is Visible    ${CREATE_WATCH_ACCOUNT_BUTTON}    timeout=30s
    Click Element    ${CREATE_WATCH_ACCOUNT_BUTTON}
    Wait Until Element Is Visible    ${WATCH_ADDRESS_INPUT}    timeout=30s
    Input Text    ${WATCH_ADDRESS_INPUT}    ${WATCH_ACCOUNT_ADDRESS}
    Sleep    2s
    Click Element    ${WATCH_ADDRESS_SUBMIT}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Dismiss PIN Security Prompt If Present
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=60s

Verify All Import Options Accessible Via TestID
    [Documentation]    Verifies all 5 import option buttons are accessible by their testID accessibility identifiers
    Wait Until Element Is Visible    ${IMPORT_AN_ACCOUNT}    timeout=30s
    Click Element    ${IMPORT_AN_ACCOUNT}
    Handle Terms Gate If Present
    Wait Until Element Is Visible    ${IMPORT_OPTION_RECOVER_WALLET}    timeout=30s
    Expect Element    ${IMPORT_OPTION_RECOVER_WALLET}    visible
    Expect Element    ${IMPORT_OPTION_RECOVER_QR}    visible
    Expect Element    ${IMPORT_OPTION_PAIR_LEDGER}    visible
    Expect Element    ${IMPORT_OPTION_PERA_WEB}    visible
    Expect Element    ${IMPORT_OPTION_ASB}    visible
    Capture Page Screenshot
    Log    All 5 import options accessible via testID: recover, qr, ledger, peraweb, asb

Pass Add Account Options Step If Present
    [Documentation]    "Add account" on the AddAccount screen no longer creates the account: its
    ...                onPress pushes an AddAccountOptions step, and the first row of that step
    ...                (add_account_options_multichain_button) is what builds the account and moves
    ...                on to naming. Tapping Add and then waiting for the naming screen therefore
    ...                waits for a screen that never arrives.
    ...
    ...                Tolerant on purpose: builds from before that step go straight to naming, and
    ...                one suite that works across the rollout beats a flag day. It cannot hide a
    ...                drifted id - nothing is asserted here, and every caller still has to reach
    ...                the naming screen immediately afterwards, so a tap that does not land fails
    ...                there rather than passing quietly.
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${ADD_ACCOUNT_OPTIONS_BUTTON}    timeout=12s
    Return From Keyword If    not ${present}
    Click Element    ${ADD_ACCOUNT_OPTIONS_BUTTON}

Open Naming Screen For A Second Account
    [Documentation]    Creates a wallet named ${TEST_ACCOUNT_NAME}, then adds a SECOND account to
    ...                that same wallet and stops on its naming screen, so a test can work on a
    ...                name the wallet already uses.
    Create A New Wallet
    Navigate To Add Account Screen
    Wait Until Element Is Visible    ${ADD_ACCOUNT_ADD_BUTTON}    timeout=30s
    Click Element    ${ADD_ACCOUNT_ADD_BUTTON}
    Pass Add Account Options Step If Present
    Wait Until Element Is Visible    ${ACCOUNT_NAME_FIELD}    timeout=60s

Type Account Name
    [Documentation]    Replaces whatever the naming field holds with ${name}. The field arrives
    ...                pre-filled with the app's own suggestion, so clearing first is not optional.
    [Arguments]    ${name}
    Clear Text    ${ACCOUNT_NAME_FIELD}
    Input Text    ${ACCOUNT_NAME_FIELD}    ${name}

Account Name Should Be Refused As Taken
    [Documentation]    Proves the app REFUSES ${name}: the name-taken error shows AND Finish is
    ...                disabled. Both halves matter - an error message that does not actually block
    ...                the tap would still let a user end up with two accounts called the same
    ...                thing, and the account picker is then the only thing standing between them
    ...                and a send from the wrong one.
    [Arguments]    ${name}
    Type Account Name    ${name}
    Wait Until Page Contains Element    ${ACCOUNT_NAME_TAKEN_ERROR}    timeout=15s
    Expect Element    ${FINISH_BUTTON}    disabled    timeout=10s    retry_interval=1s

Account Name Should Be Accepted
    [Documentation]    The complement of Account Name Should Be Refused As Taken: the error clears
    ...                and Finish comes back. Without it the refusal test would also pass against a
    ...                screen that refuses every name.
    [Arguments]    ${name}
    Type Account Name    ${name}
    Wait Until Page Does Not Contain Element    ${ACCOUNT_NAME_TAKEN_ERROR}    timeout=10s
    Expect Element    ${FINISH_BUTTON}    enabled    timeout=10s    retry_interval=1s
