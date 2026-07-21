*** Settings ***
Documentation     Keywords for the Accounts feature — iOS. Mirrors the Android accounts suite:
...               account detail, account switcher, add-account entry, account-options sheet, receive
...               QR, and the Menu tab. Fund-independent: a freshly created wallet is enough.
...               iOS dismissal uses the sheet backdrop + Home tab (no Android back key). Each case
...               self-closes what it opens so the teardown stays light.
Library           AppiumLibrary
Resource          ../locators/accounts.resource
Resource          ../keywords/common.resource

*** Keywords ***
Return To Account Home
    [Documentation]    Test teardown — deterministic navigation back to Home (NO relaunch). Clear a
    ...                stray PIN prompt, dismiss any bottom sheet (backdrop), and if not on Home yet
    ...                tap the Home tab to return from the Menu/Settings tab. Never taps a
    ...                remove-confirm — dismissal is backdrop-only.
    ${pin}=    Run Keyword And Return Status    Page Should Contain Element    ${ACC_PIN_NOT_NOW}
    Run Keyword If    ${pin}    Run Keyword And Ignore Error    Click Element    ${ACC_PIN_NOT_NOW}
    Run Keyword And Ignore Error    Click Element    ${ACC_BOTTOM_SHEET_BACKDROP}
    Sleep    1s
    ${home}=    Run Keyword And Return Status    Page Should Contain Element    ${ACC_MORE_BUTTON}
    Return From Keyword If    ${home}
    # A pushed screen (Settings) hides the tab bar -> pop it with the iOS left-edge back swipe first.
    ${home_tab}=    Run Keyword And Return Status    Page Should Contain Element    ${ACC_HOME_TAB}
    IF    not ${home_tab}
        Run Keyword And Ignore Error    Swipe    2    400    350    400    400
        Sleep    1s
    END
    ${home_tab2}=    Run Keyword And Return Status    Page Should Contain Element    ${ACC_HOME_TAB}
    Run Keyword If    ${home_tab2}    Run Keyword And Ignore Error    Click Element    ${ACC_HOME_TAB}
    Sleep    1s
    Run Keyword And Ignore Error    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=10s

Verify Account Detail Screen
    [Documentation]    ACC-01: the account detail (Home) renders with the account selector + action
    ...                buttons (receive + more are present even on a no-funds account).
    Wait Until Page Contains Element    ${ACC_SELECTION_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=20s
    Page Should Contain Element    ${ACC_RECEIVE_BUTTON}
    Capture Page Screenshot

Open Menu Tab
    [Documentation]    Tap the Menu bottom tab (tab_menu_button). Clear any lingering backdrop first
    ...                so it can't swallow the tap. Anchors on menu_settings_button.
    Run Keyword And Ignore Error    Click Element    ${ACC_BOTTOM_SHEET_BACKDROP}
    Sleep    1s
    Wait Until Page Contains Element    ${ACC_MENU_TAB}    timeout=30s
    Click Element    ${ACC_MENU_TAB}
    Wait Until Page Contains Element    ${ACC_MENU_SETTINGS_BUTTON}    timeout=30s

Verify Menu Tab Entries
    [Documentation]    ACC-02: the Menu tab renders its core entries (Settings / Staking / Contacts).
    Open Menu Tab
    Page Should Contain Element    ${ACC_MENU_SETTINGS_BUTTON}
    Page Should Contain Element    ${ACC_MENU_STAKING_BUTTON}
    Page Should Contain Element    ${ACC_MENU_CONTACTS_BUTTON}
    Capture Page Screenshot

Menu Navigates To Settings
    [Documentation]    ACC-03: Menu -> Settings reaches the Settings screen (Security item).
    Open Menu Tab
    Click Element    ${ACC_MENU_SETTINGS_BUTTON}
    Wait Until Page Contains Element    ${ACC_SETTINGS_SECURITY_ITEM}    timeout=20s
    Capture Page Screenshot

Open Account Switcher
    [Documentation]    Tap the top-left account selector to open the account menu bottom sheet.
    Wait Until Page Contains Element    ${ACC_SELECTION_BUTTON}    timeout=30s
    Click Element    ${ACC_SELECTION_BUTTON}
    Wait Until Page Contains Element    ${ACC_MENU_ADD_BUTTON}    timeout=15s

Verify Account Switcher Controls
    [Documentation]    ACC-04: the open switcher exposes the add-account, search and close controls.
    ...                Self-closes via the backdrop.
    Open Account Switcher
    Page Should Contain Element    ${ACC_MENU_ADD_BUTTON}
    Page Should Contain Element    ${ACC_MENU_SEARCH_BUTTON}
    Page Should Contain Element    ${ACC_MENU_CLOSE_BUTTON}
    Capture Page Screenshot
    Run Keyword And Ignore Error    Click Element    ${ACC_BOTTOM_SHEET_BACKDROP}

Close Account Switcher Returns Home
    [Documentation]    ACC-05: the close control dismisses the switcher (its add-account control, a
    ...                switcher-only element, disappears) and the account detail action panel is back.
    Open Account Switcher
    Click Element    ${ACC_MENU_CLOSE_BUTTON}
    Wait Until Page Does Not Contain Element    ${ACC_MENU_ADD_BUTTON}    timeout=15s
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=15s
    Capture Page Screenshot

Open Add Account From Switcher
    [Documentation]    ACC-06: the switcher "+" opens the Add Account options (create / import / watch).
    ...                Self-closes: close the Add Account screen, then the switcher.
    Open Account Switcher
    Click Element    ${ACC_MENU_ADD_BUTTON}
    Wait Until Page Contains Element    ${ACC_ADD_SEE_OTHER_BUTTON}    timeout=20s
    Capture Page Screenshot
    Run Keyword And Ignore Error    Click Element    ${ACC_ADD_CLOSE_BUTTON}
    Sleep    1s
    Run Keyword And Ignore Error    Click Element    ${ACC_BOTTOM_SHEET_BACKDROP}

Open Account Options Sheet
    [Documentation]    ACC-07: the account-detail "more" opens the account-options sheet (the
    ...                account-type-info header is a reliable anchor). Self-closes via the backdrop.
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=30s
    Click Element    ${ACC_MORE_BUTTON}
    Wait Until Page Contains Element    ${ACC_TYPE_INFO_BUTTON}    timeout=15s
    Capture Page Screenshot
    Run Keyword And Ignore Error    Click Element    ${ACC_BOTTOM_SHEET_BACKDROP}

Open Receive QR From Panel
    [Documentation]    ACC-08: the Receive action opens the receive QR view (copy + share address).
    ...                Self-closes via the backdrop, and confirms Home is back before the next test.
    Wait Until Page Contains Element    ${ACC_RECEIVE_BUTTON}    timeout=30s
    Click Element    ${ACC_RECEIVE_BUTTON}
    Wait Until Page Contains Element    ${ACC_RECEIVE_COPY_ADDRESS}    timeout=20s
    Page Should Contain Element    ${ACC_RECEIVE_SHARE_ADDRESS}
    Capture Page Screenshot
    Run Keyword And Ignore Error    Click Element    ${ACC_BOTTOM_SHEET_BACKDROP}

Remove Account Shows Confirmation
    [Documentation]    PHASE-2 (needs-accounts-testids): opening Remove Account should surface the
    ...                testID'd remove CONFIRMATION button (assert-only, never tapped). BLOCKED today:
    ...                the account-options ROWS have no testID, and matching the "Remove Account" label
    ...                is unreliable. Needs an app PR adding a remove-account option-row testID.
    Open Account Options Sheet
    Click Element    ${ACC_OPT_REMOVE_LABEL}
    ${confirm}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ACC_REMOVE_CONFIRM_BUTTON}    timeout=8s
    IF    not ${confirm}
        Run Keyword And Ignore Error    Click Element    ${ACC_REMOVE_CONTINUE_LABEL}
        Wait Until Page Contains Element    ${ACC_REMOVE_CONFIRM_BUTTON}    timeout=10s
    END
    Page Should Contain Element    ${ACC_REMOVE_CONFIRM_BUTTON}
    Capture Page Screenshot
