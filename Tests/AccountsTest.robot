*** Settings ***
Documentation     Accounts — iOS. Mirrors the Android accounts suite. Account detail (Home), account
...               switcher, add-account entry, account-options sheet, receive QR, and the Menu tab.
...               Fund-independent: one freshly created wallet covers everything here.
...
...               One fresh launch + one wallet (Suite Setup), then all cases run on that session.
...               The Menu tab-nav cases run FIRST (a lingering bottom-sheet backdrop from a sheet case
...               can swallow a tab tap), then the sheet cases which each self-close; Test Teardown is
...               a light safety net back to Home.
Library           AppiumLibrary
Resource          ../Resources/keywords/common.resource
Resource          ../Resources/keywords/accounts.resource
Suite Setup       Open Test Application
Suite Teardown    Close app
Test Teardown     Return To Account Home
Force Tags        Accounts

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
    [Tags]    regression
    [Documentation]    Runs LAST: Settings is a pushed screen that hides the tab bar on iOS, so the
    ...                teardown can't reliably return Home afterward — keeping it last prevents any
    ...                cascade into other cases.
    Menu Navigates To Settings

ACC-R1 Remove Account Shows Confirmation Then Cancel
    [Tags]    regression    needs-accounts-testids    ExcludeFromCI
    [Documentation]    BLOCKED: account-options rows have no testID; matching the "Remove Account"
    ...                label is unreliable. Needs an app PR adding a remove-option-row testID.
    ...                Activate once that ships. Asserts the confirmation only — never executes remove.
    Remove Account Shows Confirmation
