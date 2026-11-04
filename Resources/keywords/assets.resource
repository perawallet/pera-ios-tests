*** Settings ***
Documentation       Keywords for the Assets feature — iOS. Mirrors Android: add-asset search + the
...                 opt-in CONFIRMATION sheet (asserted, never slid). A freshly created (ALGO-only)
...                 wallet is enough. iOS dismissal is backdrop-based (no Android back key).

Library             AppiumLibrary
Resource            ../locators/assets.resource
Resource            ../keywords/common.resource
# For Close Account Switcher: the add-asset button sits on the account overview, which the open
# account-switcher drawer covers, so it must be dismissed before the tap (no import cycle — accounts
# does not import assets, and the keyword names do not collide).
Resource            ../keywords/accounts.resource


*** Keywords ***
Return To Account Home From Assets
    [Documentation]    Test teardown — dismiss any bottom sheet (backdrop) and confirm the account
    ...                detail (more_button) is back. No relaunch.
    common.Click If Present    ${AST_BOTTOM_SHEET_BACKDROP}
    Sleep    1s
    Run Keyword And Ignore Error    Wait Until Page Contains Element    ${AST_MORE_BUTTON}    timeout=10s

Open Add Asset Search
    [Documentation]    Tap the "Add Asset" button on the account overview to open the add-asset
    ...                search sheet, and wait for the search input.
    ...
    ...                Re-taps rather than tapping once. A single blind Click Element here lost
    ...                AST-01 and AST-02 on Android v7.2.0-alpha.2 with "searchable-list-search-input
    ...                did not appear in 20 seconds", on a screen where Add Asset was plainly
    ...                present: a late first-run prompt swallowed the tap, so the sheet never opened
    ...                and the wait had nothing to wait for. Dismissing the prompt afterwards is not
    ...                enough on its own - the tap that happened while it was up did nothing, so it
    ...                has to be repeated once the way is clear.
    # The add-asset button is on the account overview, which the open account-switcher drawer covers;
    # when open, the tap is swallowed and the sheet never opens. Close it first (Android-proven; iOS
    # mirrors the recipe).
    Run Keyword And Ignore Error    Close Account Switcher
    Wait Until Page Contains Element    ${AST_ADD_ASSET_BUTTON}    timeout=30s
    common.Tap Until Screen Changes    ${AST_ADD_ASSET_BUTTON}    ${AST_SEARCH_INPUT}
    Wait Until Page Contains Element    ${AST_SEARCH_INPUT}    timeout=20s

Search Add Asset For USDC
    [Documentation]    Open the add-asset search and type USDC, retrying the type+wait a few times so
    ...                a slow/empty REMOTE asset-search response (backend latency) can't flake the
    ...                test — the result appears once the remote lookup returns.
    Open Add Asset Search
    FOR    ${i}    IN RANGE    4
        Run Keyword And Ignore Error    Clear Text    ${AST_SEARCH_INPUT}
        Input Text    ${AST_SEARCH_INPUT}    USDC
        ${found}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${AST_USDC_RESULT}    timeout=15s
        IF    ${found}    BREAK
        Sleep    2s
    END
    Wait Until Page Contains Element    ${AST_USDC_RESULT}    timeout=15s

Add Asset Search Finds USDC
    [Documentation]    AST-01: the add-asset global search returns a result for USDC (remote lookup,
    ...                not balance-based — works on a fresh wallet). Retries the remote search.
    Search Add Asset For USDC
    Capture Page Screenshot
    common.Click If Present    ${AST_BOTTOM_SHEET_BACKDROP}

Opt In Confirmation Sheet Shows
    [Documentation]    AST-02: selecting a searched ASA opens the opt-in CONFIRMATION sheet (fee +
    ...                slide-to-confirm). Asserts the sheet only — never slides opt_in_confirm (a real
    ...                opt-in costs the MBR and needs funds). Backs out clean.
    Search Add Asset For USDC
    ${has_row}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${AST_USDC_RESULT}    timeout=30s
    Run Keyword If    not ${has_row}    Skip
    ...    Asset search returned no USDC row on this run (backend) — nothing to open the sheet from.
    # A single tap is not enough on iOS: the row sits under the sheet layer, which swallows
    # synthetic taps, so the press silently does nothing and the sheet never opens. Retry
    # until the sheet is actually up rather than asserting on one tap that may not have landed.
    ${opened}=    Set Variable    ${FALSE}
    FOR    ${attempt}    IN RANGE    3
        common.Click If Present    ${AST_USDC_RESULT}
        ${opened}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${AST_OPT_IN_CONFIRM}    timeout=10s
        IF    ${opened}    BREAK
        Sleep    1s
    END
    Should Be True    ${opened}
    ...    Tapping the searched USDC row did not open the opt-in confirmation sheet.
    Page Should Contain Element    ${AST_OPT_IN_FEE}
    Capture Page Screenshot
    common.Click If Present    ${AST_BOTTOM_SHEET_BACKDROP}

Open ALGO Asset Detail
    [Documentation]    AST-03 (fund-dependent): tapping the ALGO row opens the asset-detail screen.
    ...                On a 0-balance wallet the overview shows a deposit empty-state instead of a
    ...                tappable ALGO row, so this needs a funded account.
    Wait Until Page Contains Element    ${AST_ALGO_ROW}    timeout=30s
    Click Element    ${AST_ALGO_ROW}
    Wait Until Page Contains Element    ${AST_ASSET_DETAILS_SCREEN}    timeout=20s
    Capture Page Screenshot

Open Manage Assets Sheet
    [Documentation]    PERA-4686 (iOS): manage button -> manage-assets sheet (sort/filter/remove).
    ...                Leaves the sheet OPEN: every caller needs it open, and the settle below is
    ...                what clears a stale one.
    # Settle first. A sheet an earlier case left open swallows this tap, and because a covered
    # element drops out of the iOS accessibility tree the failure surfaces as a missing sort row
    # rather than as the missed tap it really is.
    Ensure On Home Or Relaunch
    Wait Until Page Contains Element    ${AST_MANAGE_BUTTON}    timeout=30s
    Click Element    ${AST_MANAGE_BUTTON}
    Wait Until Page Contains Element    ${AST_MANAGE_SORT}    timeout=15s
    Page Should Contain Element    ${AST_MANAGE_FILTER}
    Capture Page Screenshot

Verify Asset Sort Options
    [Documentation]    PERA-4686 (iOS): manage -> sort -> options render.
    Open Manage Assets Sheet
    Wait Until Page Contains Element    ${AST_MANAGE_SORT}    timeout=15s
    Click Element    ${AST_MANAGE_SORT}
    Wait Until Page Contains Element    ${AST_SORT_OPTION_ANY}    timeout=15s
    Capture Page Screenshot
    common.Click If Present    ${AST_BOTTOM_SHEET_BACKDROP}

Verify Asset Filter Options
    [Documentation]    PERA-4686 (iOS): manage -> filter -> toggles render.
    Open Manage Assets Sheet
    Wait Until Page Contains Element    ${AST_MANAGE_FILTER}    timeout=15s
    Click Element    ${AST_MANAGE_FILTER}
    Wait Until Page Contains Element    ${AST_FILTER_HIDE_ZERO}    timeout=15s
    Capture Page Screenshot
    common.Click If Present    ${AST_BOTTOM_SHEET_BACKDROP}

Apply Asset Sort
    [Documentation]    AST-P2-1 (iOS): manage -> sort -> pick option -> Apply (asset_sort_apply_button);
    ...                the sheet closes and the account overview (manage button) is back. Asserts the
    ...                manage button (overview header), not an ALGO row (fresh iOS wallet = deposit empty).
    Open Manage Assets Sheet
    Wait Until Page Contains Element    ${AST_MANAGE_SORT}    timeout=15s
    Click Element    ${AST_MANAGE_SORT}
    Wait Until Page Contains Element    ${AST_SORT_OPTION_ANY}    timeout=15s
    Click Element    ${AST_SORT_OPTION_ANY}
    Wait Until Page Contains Element    ${AST_SORT_APPLY_BUTTON}    timeout=10s
    Click Element    ${AST_SORT_APPLY_BUTTON}
    Wait Until Page Contains Element    ${AST_MANAGE_BUTTON}    timeout=20s
    Capture Page Screenshot

Apply Asset Filter
    [Documentation]    AST-P2-2 (iOS): manage -> filter -> toggle 'display NFTs' -> Apply
    ...                (asset_filter_apply_button); the sheet closes and the overview is back. Uses the
    ...                display-NFTs toggle (not hide-zero) so a fresh 0-ALGO wallet still has chrome to assert.
    Open Manage Assets Sheet
    Wait Until Page Contains Element    ${AST_MANAGE_FILTER}    timeout=15s
    Click Element    ${AST_MANAGE_FILTER}
    Wait Until Page Contains Element    ${AST_FILTER_DISPLAY_NFTS}    timeout=15s
    Click Element    ${AST_FILTER_DISPLAY_NFTS}
    Wait Until Page Contains Element    ${AST_FILTER_APPLY_BUTTON}    timeout=10s
    Click Element    ${AST_FILTER_APPLY_BUTTON}
    Wait Until Page Contains Element    ${AST_MANAGE_BUTTON}    timeout=20s
    Capture Page Screenshot

Open Remove Assets Screen
    [Documentation]    PERA-4686 (iOS): manage -> remove -> Remove Assets screen (empty state on a
    ...                fresh wallet). Popped via the iOS left-edge back swipe.
    Open Manage Assets Sheet
    Wait Until Page Contains Element    ${AST_MANAGE_REMOVE}    timeout=15s
    Click Element    ${AST_MANAGE_REMOVE}
    Wait Until Page Contains Element    ${AST_REMOVE_ASSETS_SCREEN}    timeout=15s
    Capture Page Screenshot
    Run Keyword And Ignore Error    Swipe    start_x=5    start_y=350    end_x=325    end_y=350    duration=500
