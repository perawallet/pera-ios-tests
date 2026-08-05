*** Settings ***
Documentation       Transactions/Activity + Notifications — iOS. Mirrors Android. Fund-free surface:
...                 the account History tab empty-state, Overview<->History tab switching, and the
...                 notifications center (bell -> Messages screen). One freshly created wallet covers
...                 everything here.
...
...                 Real transaction rows + detail need a funded account with history (iOS funded import
...                 is walled). Tx rows / tab buttons / notification rows have no testID (tapped by
...                 label / asserted by text) — tracked as needs-tx-testids for an app PR.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/transactions.resource

Suite Setup         Open Test Application
Suite Teardown      Close app
Test Teardown       Return To Account Home From Tx

Force Tags          Transactions


*** Test Cases ***
TX-01 History Tab Shows Empty State
    [Tags]    smoke    p0    severity:critical    reliability:stable    rc
    Verify History Empty State

TX-02 Account Tabs Switch Overview And History
    [Tags]    regression    p1    severity:major    reliability:stable
    Verify Account Tabs Switch

TX-03 NFTs Tab Shows Empty State
    [Tags]    regression    p1    severity:major    reliability:stable
    Verify NFTs Empty State

TX-04 Notifications Center Opens
    [Documentation]    Runs LAST on iOS: the Messages screen is a pushed screen and popping it back is
    ...                less reliable on iOS, so keeping it last prevents any cascade into other cases.
    [Tags]    smoke    p0    severity:critical    reliability:stable    rc
    Verify Notifications Center Opens

TX-D1 Transaction Detail Opens From History
    [Documentation]    PERA-4686 + funded: tap a transaction_row_* -> transaction detail screen.
    ...                Needs the build (row testID) AND a funded account with history (iOS import walled).
    [Tags]    regression
    ...    needs-funded-account
    ...    ExcludeFromCI
    ...    p0
    ...    severity:blocker
    ...    reliability:stable
    ...    needs-funded
    Open First Transaction Detail
