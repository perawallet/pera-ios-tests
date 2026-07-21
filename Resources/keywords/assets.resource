*** Settings ***
Documentation     Keywords for the Assets feature — iOS. Mirrors Android: add-asset search + the
...               opt-in CONFIRMATION sheet (asserted, never slid). A freshly created (ALGO-only)
...               wallet is enough. iOS dismissal is backdrop-based (no Android back key).
Library           AppiumLibrary
Resource          ../locators/assets.resource
Resource          ../keywords/common.resource

*** Keywords ***
Return To Account Home From Assets
    [Documentation]    Test teardown — dismiss any bottom sheet (backdrop) and confirm the account
    ...                detail (more_button) is back. No relaunch.
    Run Keyword And Ignore Error    Click Element    ${AST_BOTTOM_SHEET_BACKDROP}
    Sleep    1s
    Run Keyword And Ignore Error    Wait Until Page Contains Element    ${AST_MORE_BUTTON}    timeout=10s

Open Add Asset Search
    [Documentation]    Tap the "Add Asset" button on the account overview to open the add-asset
    ...                search sheet, and wait for the search input.
    Wait Until Page Contains Element    ${AST_ADD_ASSET_BUTTON}    timeout=30s
    Click Element    ${AST_ADD_ASSET_BUTTON}
    Wait Until Page Contains Element    ${AST_SEARCH_INPUT}    timeout=20s

Add Asset Search Finds USDC
    [Documentation]    AST-01: the add-asset global search returns a result for USDC (remote lookup,
    ...                not balance-based — works on a fresh wallet).
    Open Add Asset Search
    Input Text    ${AST_SEARCH_INPUT}    USDC
    Wait Until Page Contains Element    ${AST_USDC_RESULT}    timeout=20s
    Capture Page Screenshot
    Run Keyword And Ignore Error    Click Element    ${AST_BOTTOM_SHEET_BACKDROP}

Opt In Confirmation Sheet Shows
    [Documentation]    AST-02: selecting a searched ASA opens the opt-in CONFIRMATION sheet (fee +
    ...                slide-to-confirm). Asserts the sheet only — never slides opt_in_confirm (a real
    ...                opt-in costs the MBR and needs funds). Backs out clean.
    Open Add Asset Search
    Input Text    ${AST_SEARCH_INPUT}    USDC
    Wait Until Page Contains Element    ${AST_USDC_RESULT}    timeout=20s
    Click Element    ${AST_USDC_RESULT}
    Wait Until Page Contains Element    ${AST_OPT_IN_CONFIRM}    timeout=20s
    Page Should Contain Element    ${AST_OPT_IN_FEE}
    Capture Page Screenshot
    Run Keyword And Ignore Error    Click Element    ${AST_BOTTOM_SHEET_BACKDROP}

Open ALGO Asset Detail
    [Documentation]    AST-03 (fund-dependent): tapping the ALGO row opens the asset-detail screen.
    ...                On a 0-balance wallet the overview shows a deposit empty-state instead of a
    ...                tappable ALGO row, so this needs a funded account.
    Wait Until Page Contains Element    ${AST_ALGO_ROW}    timeout=30s
    Click Element    ${AST_ALGO_ROW}
    Wait Until Page Contains Element    ${AST_ASSET_DETAILS_SCREEN}    timeout=20s
    Capture Page Screenshot
