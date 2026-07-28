*** Settings ***
Documentation     Assets — iOS. Mirrors the Android assets suite. Fund-independent asset surface:
...               add-asset global search + the opt-in CONFIRMATION sheet (asserted but NEVER slid —
...               a real opt-in needs ~0.1 ALGO MBR). One freshly created (ALGO-only) wallet covers
...               everything here.
...
...               NOTE: the account-list "Manage" button (sort/filter/remove) is icon-only with no
...               testID, and asset-detail needs a funded account (0-balance shows a deposit empty
...               state) — staged under needs-assets-testids / needs-funded-account (see memory).
Library           AppiumLibrary
Resource          ../Resources/keywords/common.resource
Resource          ../Resources/keywords/assets.resource
Suite Setup       Open Test Application
Suite Teardown    Close app
Test Teardown     Return To Account Home From Assets
Force Tags        Assets

*** Test Cases ***
AST-01 Add Asset Search Finds USDC
    [Tags]    smoke
    Add Asset Search Finds USDC

AST-02 Opt In Confirmation Sheet Shows Then Cancel
    [Tags]    regression
    Opt In Confirmation Sheet Shows

AST-03 Asset Detail Opens For ALGO
    [Tags]    regression    needs-funded-account    ExcludeFromCI
    [Documentation]    FUND-DEPENDENT: a 0-balance wallet shows the deposit empty-state, not a
    ...                tappable ALGO row. Needs a funded account; excluded from the default/CI run.
    ...                (iOS funded-account import is also walled — see memory.)
    Open ALGO Asset Detail

AST-M1 Manage Assets Sheet Opens
    [Tags]    regression    needs-assets-testids    ExcludeFromCI
    [Documentation]    PERA-4686: staged until a build carries manage_assets_button.
    Open Manage Assets Sheet

AST-M2 Asset Sort Options Render
    [Tags]    regression    needs-assets-testids    ExcludeFromCI
    Verify Asset Sort Options

AST-M3 Asset Filter Options Render
    [Tags]    regression    needs-assets-testids    ExcludeFromCI
    Verify Asset Filter Options

AST-M4 Remove Assets Screen Opens
    [Tags]    regression    needs-assets-testids    ExcludeFromCI
    Open Remove Assets Screen
