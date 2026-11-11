*** Settings ***
Documentation       Keywords for the Accounts feature — iOS. Mirrors the Android accounts suite:
...                 account detail, account switcher, add-account entry, account-options sheet, receive
...                 QR, and the Menu tab. Fund-independent: a freshly created wallet is enough.
...                 iOS dismissal uses the sheet backdrop + Home tab (no Android back key). Each case
...                 self-closes what it opens so the teardown stays light.

Library             AppiumLibrary
Resource            ../locators/accounts.resource
Resource            ../keywords/common.resource


*** Keywords ***
Return To Account Home
    [Documentation]    Test teardown — deterministic navigation back to Home (NO relaunch). Clear a
    ...                stray PIN prompt, dismiss every open bottom sheet, and if not on Home yet
    ...                tap the Home tab to return from the Menu/Settings tab. Never taps a
    ...                remove-confirm — dismissal is backdrop-only.
    ${pin}=    Run Keyword And Return Status    Page Should Contain Element    ${ACC_PIN_NOT_NOW}
    Run Keyword If    ${pin}    common.Click If Present    ${ACC_PIN_NOT_NOW}
    # A remove/backup confirm sub-view (from ACC-R1) blocks the backdrop; cancel it first.
    common.Click If Present    ${ACC_REMOVE_CANCEL_LABEL}
    Peel Open Bottom Sheets
    ${home}=    Run Keyword And Return Status    Page Should Contain Element    ${ACC_MORE_BUTTON}
    Return From Keyword If    ${home}
    # A pushed screen (Settings) hides the tab bar -> pop it with the iOS left-edge back swipe first.
    ${home_tab}=    Run Keyword And Return Status    Page Should Contain Element    ${ACC_HOME_TAB}
    IF    not ${home_tab}
        Run Keyword And Ignore Error    Swipe    start_x=2    start_y=400    end_x=350    end_y=400    duration=400
        Sleep    1s
    END
    ${home_tab2}=    Run Keyword And Return Status    Page Should Contain Element    ${ACC_HOME_TAB}
    Run Keyword If    ${home_tab2}    common.Click If Present    ${ACC_HOME_TAB}
    Sleep    1s
    Run Keyword And Ignore Error    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=10s

Peel Open Bottom Sheets
    [Documentation]    Dismiss every stacked bottom sheet, keyed on the backdrop being GONE.
    ...
    ...                Presence of Home controls does NOT mean the sheet closed, so the old single
    ...                backdrop tap plus a more_button check returned "already Home" with a sheet
    ...                still up and the next tap landed on the backdrop. ACC-R3 stacks two layers
    ...                (options -> passphrase), so one tap can never be enough.
    FOR    ${i}    IN RANGE    4
        ${open}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${ACC_BOTTOM_SHEET_BACKDROP}
        IF    not ${open}    BREAK
        common.Click If Present    ${ACC_BOTTOM_SHEET_BACKDROP}
        Sleep    1s
    END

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
    ...
    ...                Re-taps rather than tapping once. Clearing the backdrop is not enough on its
    ...                own: a first-run prompt arriving after Home swallows the tap, and the wait
    ...                below then fails on menu_settings_button - an item that only exists once the
    ...                Menu tap has landed. Same shape that took ContactsTest to 0/13 before it was
    ...                fixed the same way.
    common.Click If Present    ${ACC_BOTTOM_SHEET_BACKDROP}
    Sleep    1s
    Wait Until Page Contains Element    ${ACC_MENU_TAB}    timeout=30s
    common.Tap Until Screen Changes    ${ACC_MENU_TAB}    ${ACC_MENU_SETTINGS_BUTTON}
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
    ...                Idempotent: an earlier case whose backdrop dismissal was swallowed can leave
    ...                the switcher open, and tapping the selector again then stacks a SECOND sheet —
    ...                after which one close still leaves one open and the close assertion fails.
    ${already_open}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${ACC_MENU_ADD_BUTTON}
    Return From Keyword If    ${already_open}
    # v7.2.0's analytics-consent sheet ("Help improve Pera") renders a few seconds after Home; its
    # full-screen scrim silently eats the selector tap (the selector is clickable above it, so the
    # tap no-ops and the drawer never opens). Android device-proven 2026-11-11 (pera-android-tests
    # 9ba7ae4): before/after a11y trees were identical until the sheet was declined. The launch-time
    # sweep races this late sheet, so decline it here too. iOS mirrors the fix; awaits an iOS device
    # path to verify. Tolerant — a no-op on builds before v7.2.0.
    Run Keyword And Ignore Error    common.Dismiss Blocking Overlays
    Robust Tap    ${ACC_SELECTION_BUTTON}    ${ACC_MENU_ADD_BUTTON}    timeout=15s

Verify Account Switcher Controls
    [Documentation]    ACC-04: the open switcher exposes the add-account, search and close controls.
    ...                Self-closes via the backdrop.
    Open Account Switcher
    Page Should Contain Element    ${ACC_MENU_ADD_BUTTON}
    Page Should Contain Element    ${ACC_MENU_SEARCH_BUTTON}
    # No close control is asserted: the switcher is a drawer now and the app dismisses it by
    # swiping or tapping beside it. Asserting a button the build no longer renders tested our
    # locator, not the app.
    Capture Page Screenshot
    common.Click If Present    ${ACC_BOTTOM_SHEET_BACKDROP}

Close Account Switcher Returns Home
    [Documentation]    ACC-05: dismissing the switcher returns to the account detail screen.
    ...
    ...                The switcher became a drawer with no close control - the app dismisses it by
    ...                swiping it away or tapping beside it - so the journey is the swipe and the
    ...                assertion is arriving back on the detail screen, not a button that no longer
    ...                exists. The Android harness made the same change when the drawer landed.
    ...
    ...                This mattered beyond its own case: leaving the drawer open hid more_button,
    ...                and the three cases after it all failed waiting 40s for it.
    Open Account Switcher
    ${h}=    Get Window Height
    ${w}=    Get Window Width
    ${y}=    Evaluate    int(${h} / 2)
    Run Keyword And Ignore Error    Swipe
    ...    start_x=${{int(${w} * 0.75)}}    start_y=${y}    end_x=${{int(${w} * 0.05)}}    end_y=${y}    duration=500
    Sleep    1s
    common.Click If Present    ${ACC_BOTTOM_SHEET_BACKDROP}
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=20s
    Capture Page Screenshot

Close Account Switcher
    [Documentation]    Dismiss the account-switcher DRAWER if it is open. It has no close control and
    ...                the backdrop does not reliably dismiss it — the app closes it by swiping it
    ...                away (the same swipe as Close Account Switcher Returns Home, device-proven on
    ...                iOS). Idempotent: returns early when the drawer is not open. Mirrors the Android
    ...                keyword. Needed because the open drawer's panel covers more_button and swallows
    ...                the tap, so Open Account Options Panel must close it first.
    ${open}=    common.Element Is Present    ${ACC_MENU_ADD_BUTTON}
    Return From Keyword If    not ${open}
    ${h}=    Get Window Height
    ${w}=    Get Window Width
    ${y}=    Evaluate    int(${h} / 2)
    FOR    ${attempt}    IN RANGE    3
        Run Keyword And Ignore Error
        ...    Swipe
        ...    start_x=${{int(${w} * 0.75)}}
        ...    start_y=${y}
        ...    end_x=${{int(${w} * 0.05)}}
        ...    end_y=${y}
        ...    duration=500
        Sleep    1s
        Run Keyword And Ignore Error    common.Click If Present    ${ACC_BOTTOM_SHEET_BACKDROP}
        ${gone}=    common.Element Is Absent    ${ACC_MENU_ADD_BUTTON}
        IF    ${gone}    BREAK
    END

Open Add Account From Switcher
    [Documentation]    ACC-06: the switcher "+" opens the Add Account options (create / import / watch).
    ...                Self-closes: close the Add Account screen, then the switcher.
    Open Account Switcher
    Click Element    ${ACC_MENU_ADD_BUTTON}
    Wait Until Page Contains Element    ${ACC_ADD_SEE_OTHER_BUTTON}    timeout=20s
    Capture Page Screenshot
    common.Click If Present    ${ACC_ADD_CLOSE_BUTTON}
    Sleep    1s
    common.Click If Present    ${ACC_BOTTOM_SHEET_BACKDROP}

Open Account Options Sheet
    [Documentation]    ACC-07: the account-detail "more" opens the account-options sheet (the
    ...                account-type-info header is a reliable anchor). Self-closes via the backdrop.
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=30s
    # v7.2.0 consent sheet can cover more_button and eat this tap (see Open Account Switcher).
    Run Keyword And Ignore Error    common.Dismiss Blocking Overlays
    Click Element    ${ACC_MORE_BUTTON}
    Wait Until Page Contains Element    ${ACC_TYPE_INFO_BUTTON}    timeout=15s
    Capture Page Screenshot
    common.Click If Present    ${ACC_BOTTOM_SHEET_BACKDROP}

Open Receive QR From Panel
    [Documentation]    ACC-08: the Receive action opens the receive QR view (copy + share address).
    ...                Self-closes via the backdrop, and confirms Home is back before the next test.
    Wait Until Page Contains Element    ${ACC_RECEIVE_BUTTON}    timeout=30s
    Click Element    ${ACC_RECEIVE_BUTTON}
    # Receive stopped opening straight on the QR view: useReceiveFundsRoutes takes ChainSelection
    # as the INITIAL route when needsChainSelection holds. Tolerant, and it asserts nothing - the
    # copy-address wait below is still what proves the QR view was reached.
    ${chain}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ACC_RECEIVE_CHAIN_ALGORAND}    timeout=10s
    IF    ${chain}    Click Element    ${ACC_RECEIVE_CHAIN_ALGORAND}
    Wait Until Page Contains Element    ${ACC_RECEIVE_COPY_ADDRESS}    timeout=20s
    Page Should Contain Element    ${ACC_RECEIVE_SHARE_ADDRESS}
    Capture Page Screenshot
    common.Click If Present    ${ACC_BOTTOM_SHEET_BACKDROP}

Open Account Options Panel
    [Documentation]    PERA-4686 (iOS): open the account-options sheet and LEAVE it open (unlike
    ...                'Open Account Options Sheet' which self-closes via the backdrop for ACC-07).
    ...                Anchors on the sheet's header title, which is always present.
    # Retry the tap, peeling any sheet left open first. These cases run after the sheet cases, and
    # a backdrop one of those left behind swallows the tap; the sheet then never opens and the
    # failure reads as a missing option row rather than as the missed tap it is. An Android device
    # probe confirmed the rows themselves ship and are exposed, so the locator is not at fault.
    # Get back to the account screen first. ACC-08 navigates to Settings and passes there, so the
    # three cases after it started on a screen that has no more_button at all and each waited the
    # full 40s for it. Peeling sheets cannot help with that - there is no sheet, just the wrong
    # screen - which is why this is a tab tap and not another dismissal.
    Ensure On Account Screen
    FOR    ${attempt}    IN RANGE    3
        # The account-switcher drawer, open over Home, covers more_button and swallows the tap (its
        # panel sits on top; the scrim is pointerEvents=none so a tap can't dismiss it). Close it by
        # swiping it away first — device-proven on Android against the EVM staging build; iOS mirrors
        # the recipe with its own proven swipe and awaits an iOS build to verify.
        Run Keyword And Ignore Error    Close Account Switcher
        Run Keyword And Ignore Error    Peel Open Bottom Sheets
        # A promo banner is a full-screen modal, not a bottom sheet, so peeling backdrops
        # leaves it up and all three taps below land on it. The screenshot at the failure
        # showed the "Pera 7.0" card sitting over a perfectly healthy account screen.
        Run Keyword And Ignore Error    common.Dismiss Banners Carousel Modal If Present
        # v7.2.0 consent sheet can cover more_button and eat this tap (see Open Account Switcher).
        Run Keyword And Ignore Error    common.Dismiss Blocking Overlays
        Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=40s
        common.Click If Present    ${ACC_MORE_BUTTON}
        ${opened}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${ACC_OPT_HEADER}    timeout=10s
        IF    ${opened}    BREAK
        Log    Account-options sheet did not open (attempt ${attempt}); retrying    level=WARN
        Sleep    1s
    END
    Wait Until Page Contains Element    ${ACC_OPT_HEADER}    timeout=15s
    Capture Page Screenshot

Scroll Options Sheet Until Visible
    [Documentation]    Management rows (rename/remove) sit below the fold; swipe the sheet up until the
    ...                target is present + hittable (AppiumLibrary 3.2.1 Swipe: absolute start/end coords).
    [Arguments]    ${locator}    ${max_swipes}=6
    FOR    ${i}    IN RANGE    ${max_swipes}
        ${found}=    Run Keyword And Return Status    Page Should Contain Element    ${locator}
        Return From Keyword If    ${found}
        Run Keyword And Ignore Error    Swipe    start_x=200    start_y=600    end_x=200    end_y=250    duration=800
        Sleep    1s
    END
    Wait Until Page Contains Element    ${locator}    timeout=10s

Remove Account Shows Confirmation
    [Documentation]    PERA-4686 activation (iOS): open Remove Account via account_option_remove-account,
    ...                assert the testID'd remove CONFIRMATION button, then cancel WITHOUT executing.
    ...                A not-yet-backed-up account shows a backup-warning ("Yes, continue") sub-view first.
    Open Account Options Panel
    Scroll Options Sheet Until Visible    ${ACC_OPT_REMOVE}
    Click Element    ${ACC_OPT_REMOVE}
    ${confirm}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ACC_REMOVE_CONFIRM_BUTTON}    timeout=8s
    IF    not ${confirm}
        Wait Until Page Contains Element    ${ACC_REMOVE_CONTINUE_LABEL}    timeout=10s
        Click Element    ${ACC_REMOVE_CONTINUE_LABEL}
        Wait Until Page Contains Element    ${ACC_REMOVE_CONFIRM_BUTTON}    timeout=10s
    END
    Page Should Contain Element    ${ACC_REMOVE_CONFIRM_BUTTON}
    Capture Page Screenshot
    common.Click If Present    ${ACC_REMOVE_CANCEL_LABEL}
    Sleep    1s
    common.Click If Present    ${ACC_BOTTOM_SHEET_BACKDROP}

Rename Account Updates Name
    [Documentation]    PERA-4686 activation (iOS): Rename via account_option_rename-account →
    ...                rename_account_input → rename_account_save_button; assert the new name shows.
    Open Account Options Panel
    Scroll Options Sheet Until Visible    ${ACC_OPT_RENAME}
    Click Element    ${ACC_OPT_RENAME}
    Wait Until Page Contains Element    ${ACC_RENAME_INPUT}    timeout=15s
    Clear Text    ${ACC_RENAME_INPUT}
    Input Text    ${ACC_RENAME_INPUT}    ${ACC_RENAME_NEW_NAME}
    Click Element    ${ACC_RENAME_SAVE}
    # iOS confirms a rename with an "Account renamed" toast and does NOT surface the new name as
    # queryable text on the account detail (unlike Android). Assert the success confirmation, which
    # is the app's explicit signal that the rename persisted.
    Wait Until Page Contains Element
    ...    xpath=//*[contains(@name,'Account renamed') or contains(@label,'Account renamed')]
    ...    timeout=15s
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=15s
    Capture Page Screenshot

View Passphrase Reveal
    [Documentation]    PERA-4686 activation (iOS): account_option_view-passphrase → acknowledge (4 rows)
    ...                → reveal → passphrase grid. No PIN on a fresh wallet. Read-only; throwaway wallet.
    Open Account Options Panel
    Scroll Options Sheet Until Visible    ${ACC_OPT_VIEW_PASSPHRASE}
    Click Element    ${ACC_OPT_VIEW_PASSPHRASE}
    Wait Until Page Contains Element    ${ACC_PASSPHRASE_ACK_REVEAL}    timeout=20s
    Click Element    ${ACC_PASSPHRASE_ACK_ROW0}
    Click Element    ${ACC_PASSPHRASE_ACK_ROW1}
    Click Element    ${ACC_PASSPHRASE_ACK_ROW2}
    Click Element    ${ACC_PASSPHRASE_ACK_ROW3}
    Click Element    ${ACC_PASSPHRASE_ACK_REVEAL}
    Wait Until Page Contains Element    ${ACC_PASSPHRASE_GRID}    timeout=20s
    Capture Page Screenshot
    # Self-close like every other sheet case in this suite; this one stacks two layers, and
    # leaving them up is what sank ACC-P2-1 and ACC-P2-2.
    Peel Open Bottom Sheets

Add Account To Wallet
    [Documentation]    Phase-2 helper (iOS): create a new account inside the current wallet via the
    ...                switcher '+' (fund-free). The new account becomes active on Home.
    Open Account Switcher
    Click Element    ${ACC_MENU_ADD_BUTTON}
    Wait Until Page Contains Element    ${ACC_ADD_ADD_BUTTON}    timeout=20s
    Click Element    ${ACC_ADD_ADD_BUTTON}
    # Tolerant: add_account_add_button stopped creating the account and now pushes an
    # AddAccountOptions step whose first row builds it. Builds from before that step go straight to
    # naming. Nothing is asserted here and the naming screen is still waited for below, so a tap
    # that does not land fails there rather than passing quietly.
    ${options}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ACC_ADD_OPTIONS_BUTTON}    timeout=12s
    IF    ${options}    Click Element    ${ACC_ADD_OPTIONS_BUTTON}
    Wait Until Page Contains Element    ${ACC_NAME_FINISH_BUTTON}    timeout=60s
    Click Element    ${ACC_NAME_FINISH_BUTTON}
    # Settle: dismiss the PIN prompt if it appears, then wait for Home. iOS sometimes leaves a
    # post-create sheet/prompt covering the account selector, so if Home doesn't surface, relaunch
    # to a guaranteed clean Home (the created account persists) — the repo's standard iOS recovery.
    Run Keyword And Ignore Error    Click Element    accessibility_id=pin_security_prompt_dont_ask_button
    Run Keyword And Ignore Error    Click Element    accessibility_id=pin_security_prompt_not_now_button
    ${home}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ACC_SELECTION_BUTTON}    timeout=30s
    IF    not ${home}
        Run Keyword And Ignore Error    Terminate Application    com.algorandllc.perarn.staging
        Sleep    2s
        Run Keyword And Ignore Error    Activate Application    com.algorandllc.perarn.staging
        Run Keyword And Ignore Error    Click Element    accessibility_id=pin_security_prompt_dont_ask_button
        Wait Until Page Contains Element    ${ACC_SELECTION_BUTTON}    timeout=45s
    END

Count Switcher Rows
    [Documentation]    Open the switcher and return the count of testID'd per-account rows
    ...                (account_switcher_row_<address>).
    Open Account Switcher
    ${rows}=    Get WebElements    ${ACC_SWITCHER_ROW_ANY}
    ${n}=    Get Length    ${rows}
    RETURN    ${n}

Switch Account Via Switcher Row
    [Documentation]    ACC-P2-1 (iOS): add a 2nd account, open the switcher, assert 2+ per-account rows
    ...                (account_switcher_row_<address>), tap one to select it, and confirm the account
    ...                home returns. Fund-free, non-destructive.
    Add Account To Wallet
    Open Account Switcher
    ${rows}=    Get WebElements    ${ACC_SWITCHER_ROW_ANY}
    ${n}=    Get Length    ${rows}
    Should Be True    ${n} >= 2    Expected 2+ switcher rows, found ${n}
    Capture Page Screenshot
    Click Element    ${ACC_SWITCHER_ROW_ANY}
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=20s
    Capture Page Screenshot

Remove Account Executes
    [Documentation]    ACC-P2-2 (iOS): add an account first (so a real removal never wipes the wallet),
    ...                then remove the active account for real: more -> account_option_remove-account ->
    ...                backup-warning Continue (remove_account_backup_continue_button) ->
    ...                remove_account_confirm_button. Verify the switcher row count drops by one.
    Add Account To Wallet
    ${before}=    Count Switcher Rows
    common.Click If Present    ${ACC_BOTTOM_SHEET_BACKDROP}
    Sleep    1s
    Open Account Options Panel
    Scroll Options Sheet Until Visible    ${ACC_OPT_REMOVE}
    Click Element    ${ACC_OPT_REMOVE}
    ${warn}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ACC_REMOVE_BACKUP_CONTINUE}    timeout=8s
    IF    ${warn}    Click Element    ${ACC_REMOVE_BACKUP_CONTINUE}
    Wait Until Page Contains Element    ${ACC_REMOVE_CONFIRM_BUTTON}    timeout=15s
    Click Element    ${ACC_REMOVE_CONFIRM_BUTTON}
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=30s
    ${after}=    Count Switcher Rows
    Should Be True    ${after} == ${before} - 1    Removal did not drop the account count (${before} -> ${after})
    common.Click If Present    ${ACC_BOTTOM_SHEET_BACKDROP}
    Capture Page Screenshot

Ensure On Account Screen
    [Documentation]    Start on the account detail screen, whatever the last case left behind.
    ...
    ...                A safety net, not the mechanism. The cascade this was written for is fixed
    ...                properly by ACC-08 running last, where its own note always said it belonged;
    ...                this only has to catch a case that strands the app some other way.
    ...
    ...                Deliberately NO relaunch. An earlier version called
    ...                common.Ensure On Home Or Relaunch, and a relaunch inside a per-case guard is
    ...                far too expensive to sit on the common path - it took the suite from about
    ...                fifteen minutes to over forty without fixing anything. Backing out of a
    ...                pushed screen is cheap and is what the situation actually needs.
    ${here}=    common.Element Is Present    ${ACC_MORE_BUTTON}
    IF    ${here}    RETURN
    Log    Not on the account screen; backing out before the test body runs.    level=WARN
    Run Keyword And Ignore Error    Peel Open Bottom Sheets
    FOR    ${i}    IN RANGE    4
        ${back}=    common.Element Is Present    ${ACC_MORE_BUTTON}
        IF    ${back}    RETURN
        ${tab}=    common.Element Is Present    ${ACC_HOME_TAB}
        IF    ${tab}
            Run Keyword And Ignore Error    Click Element    ${ACC_HOME_TAB}
        ELSE
            Run Keyword And Ignore Error    Click Element    ${BACK_BUTTON}
        END
        Sleep    1s
    END
