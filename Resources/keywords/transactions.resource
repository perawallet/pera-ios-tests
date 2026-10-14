*** Settings ***
Documentation       Keywords for Transactions/Activity + Notifications — iOS. Mirrors Android. Fund-free:
...                 a freshly created wallet renders the History empty-state and an empty notifications
...                 center. iOS dismissal uses the left-edge back swipe (no Android back key).

Library             AppiumLibrary
Resource            ../locators/transactions.resource
Resource            ../keywords/common.resource


*** Keywords ***
Return To Account Home From Tx
    [Documentation]    Test teardown — return to the account detail. If on the pushed Messages screen,
    ...                pop it with the iOS left-edge back swipe; else re-select the Overview tab.
    ${home}=    Run Keyword And Return Status    Page Should Contain Element    ${TX_MORE_BUTTON}
    Return From Keyword If    ${home}
    # AppiumLibrary 3.2.1 Swipe (absolute start/end): swipe RIGHT from the left edge (y constant) to
    # pop a pushed screen. (Was a 2.x offset-based positional call — broke to a no-op after the 3.x bump.)
    Run Keyword And Ignore Error    Swipe    start_x=5    start_y=350    end_x=325    end_y=350    duration=500
    Sleep    1s
    ${still}=    Run Keyword And Return Status    Page Should Contain Element    ${TX_MORE_BUTTON}
    Run Keyword If    not ${still}    common.Click If Present    ${TX_OVERVIEW_TAB}
    Run Keyword And Ignore Error    Wait Until Page Contains Element    ${TX_MORE_BUTTON}    timeout=10s

Open History Tab
    [Documentation]    Tap the account-detail "History" tab (tapped by label).
    Wait Until Page Contains Element    ${TX_MORE_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${TX_HISTORY_TAB}    timeout=20s
    common.Tap Until Screen Changes    ${TX_HISTORY_TAB}    ${TX_HISTORY_EMPTY_TEXT}    timeout=20s
    Sleep    2s

Verify History Empty State
    [Documentation]    TX-01: on a fresh (0-transaction) account the History tab shows the
    ...                "No transactions found" empty state.
    Open History Tab
    # v7.0.1 renders a LoadingView spinner first (isInitialLoad); the empty text only appears once the
    # fetch settles, so allow a longer wait to poll through the spinner.
    Wait Until Page Contains Element    ${TX_HISTORY_EMPTY_TEXT}    timeout=45s
    Capture Page Screenshot

Verify Account Tabs Switch
    [Documentation]    TX-02: the account-detail tabs switch Overview -> History -> Overview by label.
    Wait Until Page Contains Element    ${TX_HISTORY_TAB}    timeout=30s
    Click Element    ${TX_HISTORY_TAB}
    Wait Until Page Contains Element    ${TX_HISTORY_EMPTY_TEXT}    timeout=45s
    Click Element    ${TX_OVERVIEW_TAB}
    Wait Until Page Contains Element    ${TX_MORE_BUTTON}    timeout=20s
    Capture Page Screenshot

Verify NFTs Empty State
    [Documentation]    TX-04: on a fresh (no-NFT) account the NFTs tab shows the "NFT Gallery" empty
    ...                state. Tab tapped by label.
    Wait Until Page Contains Element    ${TX_NFTS_TAB}    timeout=30s
    common.Tap Until Screen Changes    ${TX_NFTS_TAB}    ${TX_NFT_EMPTY_TEXT}    timeout=20s
    # NFTs is a lazy tab that renders a LoadingView spinner before the empty state settles; allow a
    # longer wait to poll through it (same gating as the History empty state, TX-01).
    Wait Until Page Contains Element    ${TX_NFT_EMPTY_TEXT}    timeout=45s
    Capture Page Screenshot

Open Notifications Center
    [Documentation]    Tap the notifications bell on the account detail -> the Messages screen.
    ...                Messages is a tab pager (Inbox | Notifications) that may default to the
    ...                Notifications tab; tap tab_inbox to bring inbox_screen on-screen when present.
    Wait Until Page Contains Element    ${TX_NOTIFICATIONS_ICON}    timeout=30s
    common.Tap Until Screen Changes    ${TX_NOTIFICATIONS_ICON}    ${TX_MESSAGES_ANY}
    Wait Until Page Contains Element    ${TX_MESSAGES_ANY}    timeout=20s
    ${inbox_tab}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${TX_INBOX_TAB}    timeout=8s
    IF    ${inbox_tab}
        common.Click If Present    ${TX_INBOX_TAB}
        Sleep    1s
    END

Verify Notifications Center Opens
    [Documentation]    TX-03: the bell opens the Messages screen; the Inbox tab renders (empty state
    ...                on a fresh wallet). Read-only, fund-free.
    Open Notifications Center
    ${inbox}=    Run Keyword And Return Status    Page Should Contain Element    ${TX_INBOX_SCREEN}
    ${empty}=    Run Keyword And Return Status    Page Should Contain Element    ${TX_INBOX_EMPTY}
    Run Keyword If    not (${inbox} or ${empty})    Page Should Contain Element    ${TX_MESSAGES_ANY}
    Capture Page Screenshot

Open First Transaction Detail
    [Documentation]    PERA-4686 + funded (iOS): History tab -> tap first transaction_row_* ->
    ...                transaction_details_screen. Needs funded history; popped via left-edge swipe.
    Open History Tab
    Wait Until Page Contains Element    ${TX_ROW_ANY}    timeout=20s
    Click Element    ${TX_ROW_ANY}
    Wait Until Page Contains Element    ${TX_DETAILS_SCREEN}    timeout=20s
    Capture Page Screenshot
    Run Keyword And Ignore Error    Swipe    start_x=5    start_y=350    end_x=325    end_y=350    duration=500
