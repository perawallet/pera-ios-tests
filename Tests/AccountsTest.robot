*** Settings ***
Documentation       Accounts — iOS. Mirrors the Android accounts suite. Account detail (Home), account
...                 switcher, add-account entry, account-options sheet, receive QR, and the Menu tab.
...                 Fund-independent: one freshly created wallet covers everything here.
...
...                 One fresh launch + one wallet (Suite Setup), then all cases run on that session.
...                 The Menu tab-nav cases run FIRST (a lingering bottom-sheet backdrop from a sheet case
...                 can swallow a tab tap), then the sheet cases which each self-close; Test Teardown is
...                 a light safety net back to Home.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/accounts.resource

Suite Setup         Open Test Application
Suite Teardown      Close app
Test Teardown       Return To Account Home

Force Tags          Accounts


*** Test Cases ***
ACC-01 Account Detail Screen Loads With Button Panel
    [Tags]    smoke
    Verify Account Detail Screen

ACC-02 Menu Tab Loads With Entries
    [Tags]    smoke
    Verify Menu Tab Entries

ACC-03 Account Switcher Shows Add Search And Close
    [Tags]    regression
    Verify Account Switcher Controls

ACC-04 Close Account Switcher Returns To Account Screen
    [Tags]    regression
    Close Account Switcher Returns Home

ACC-05 Add Account Opens Add Account Options
    [Tags]    regression
    Open Add Account From Switcher

ACC-06 Account Options Sheet Opens From More
    [Tags]    smoke
    Open Account Options Sheet

ACC-07 Receive QR Opens From Button Panel
    [Tags]    smoke
    Open Receive QR From Panel

ACC-08 Menu Navigates To Settings
    [Documentation]    Runs LAST: Settings is a pushed screen that hides the tab bar on iOS, so the
    ...                teardown can't reliably return Home afterward — keeping it last prevents any
    ...                cascade into other cases.
    [Tags]    regression
    Menu Navigates To Settings

ACC-R1 Remove Account Shows Confirmation Then Cancel
    [Documentation]    PERA-4686: staged until a build carries the account-options-row testIDs.
    ...                Opens Remove via account_option_remove-account, asserts remove_account_confirm_button,
    ...                then dismisses WITHOUT executing (assert-only). Un-exclude once the build lands.
    [Tags]    regression    ExcludeFromCI
    Remove Account Shows Confirmation

ACC-R2 Rename Account Updates Name
    [Documentation]    PERA-4686: rename via account_option_rename-account → rename_account_input →
    ...                rename_account_save_button; assert the new name shows. Non-destructive.
    [Tags]    regression    ExcludeFromCI
    Rename Account Updates Name

ACC-R3 View Passphrase Reveal
    [Documentation]    PERA-4686: account_option_view-passphrase → acknowledge (4 rows) → reveal →
    ...                passphrase grid. Read-only; reveals the throwaway test wallet's mnemonic only.
    [Tags]    smoke    ExcludeFromCI
    View Passphrase Reveal

ACC-P2-1 Switch Account Via Switcher Row
    [Documentation]    PERA-4686 Phase-2: add a 2nd account, then SELECT it from the switcher via the
    ...                per-account row testID (account_switcher_row_<address>). Needs the Phase-2 build.
    [Tags]    regression    ExcludeFromCI
    Switch Account Via Switcher Row

ACC-P2-2 Remove Account Executes
    [Documentation]    PERA-4686 Phase-2: remove an account for REAL (adds one first so the wallet is
    ...                never wiped) via the backup-warning Continue + confirm testIDs; asserts the
    ...                switcher row count drops by one. Needs the Phase-2 build.
    [Tags]    regression    ExcludeFromCI
    Remove Account Executes
