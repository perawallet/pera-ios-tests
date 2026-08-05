*** Settings ***
Documentation       Assets — iOS. Mirrors the Android assets suite. Fund-independent asset surface:
...                 add-asset global search + the opt-in CONFIRMATION sheet (asserted but NEVER slid —
...                 a real opt-in needs ~0.1 ALGO MBR). One freshly created (ALGO-only) wallet covers
...                 everything here.
...
...                 NOTE: AST-M1..M4 (manage sheet / sort / filter / remove-assets screen) are validated
...                 on device and ACTIVE (the manage_assets_* / asset_sort_* / asset_filter_* testIDs are
...                 in main). Asset-detail needs a funded account (0-balance shows a deposit empty state)
...                 so AST-03 stays needs-funded-account.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/assets.resource

Suite Setup         Open Test Application
Suite Teardown      Close app
Test Teardown       Return To Account Home From Assets

Force Tags          Assets


*** Test Cases ***
AST-01 Add Asset Search Finds USDC
    [Tags]    smoke
    Add Asset Search Finds USDC

AST-02 Opt In Confirmation Sheet Shows Then Cancel
    [Tags]    regression
    Opt In Confirmation Sheet Shows

AST-03 Asset Detail Opens For ALGO
    [Documentation]    FUND-DEPENDENT: a 0-balance wallet shows the deposit empty-state, not a
    ...                tappable ALGO row. Needs a funded account; excluded from the default/CI run.
    ...                (iOS funded-account import is also walled — see memory.)
    [Tags]    regression    needs-funded-account    ExcludeFromCI
    Open ALGO Asset Detail

AST-M1 Manage Assets Sheet Opens
    [Documentation]    PERA-4686: staged until a build carries manage_assets_button.
    [Tags]    regression    ExcludeFromCI
    Open Manage Assets Sheet

AST-M2 Asset Sort Options Render
    [Tags]    regression    ExcludeFromCI
    Verify Asset Sort Options

AST-M3 Asset Filter Options Render
    [Tags]    regression    ExcludeFromCI
    Verify Asset Filter Options

AST-M4 Remove Assets Screen Opens
    [Tags]    regression    ExcludeFromCI
    Open Remove Assets Screen

AST-P2-1 Apply Asset Sort
    [Documentation]    PERA-4686 Phase-2: manage -> sort -> pick option -> Apply
    ...                (asset_sort_apply_button) -> back on the account overview. Needs the Phase-2 build.
    [Tags]    regression    ExcludeFromCI
    Apply Asset Sort

AST-P2-2 Apply Asset Filter
    [Documentation]    PERA-4686 Phase-2: manage -> filter -> toggle -> Apply
    ...                (asset_filter_apply_button) -> back on the account overview. Needs the Phase-2 build.
    [Tags]    regression    ExcludeFromCI
    Apply Asset Filter
