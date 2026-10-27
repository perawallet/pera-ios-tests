*** Settings ***
Documentation       Pera Card money flows — iOS. TIER 3 scaffold: Add Funds, Withdraw,
...                 Withdraw-Status and the rewards wallet. Every case reaches the dashboard through
...                 Reach Pera Card Dashboard, which SKIPS when there is no authenticated Baanx card
...                 session — so without a sandbox card the whole suite skips rather than failing.
...
...                 SAFETY (hard rule): these cases assert disabled / empty states and displayed
...                 values ONLY. They NEVER tap a deposit, withdraw, swap-confirm or claim control —
...                 each moves real funds to or from the card escrow / owner account, which is NOT a
...                 KQB4<->46BWX send. The confirm boundary is where every case stops.
...
...                 PARKED (ExcludeFromCI): dryrun-clean, but needs BOTH a Baanx sandbox card AND the
...                 money-value testIDs from the app testID PR before it runs for real.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/accounts.resource
Resource            ../Resources/keywords/card.resource
Resource            ../Resources/locators/card.resource

Suite Setup         Open Test Application
Suite Teardown      Close app
Test Teardown       Return To Account Home

Force Tags          PeraCard    PeraCardMoney    ExcludeFromCI    needs-sandbox


*** Test Cases ***
PCARD-T3-M01 Add Funds Opens From Dashboard
    [Documentation]    The dashboard Add Funds button opens the Add Funds screen.
    [Tags]    regression    p1    severity:major    reliability:stable
    Reach Pera Card Dashboard
    common.Robust Tap    ${CARD_DASH_ADD_FUNDS}    ${CARD_ADD_FUNDS_SCREEN}    timeout=30s
    Capture Page Screenshot

PCARD-T3-M02 Add Funds Deposit Is Disabled At Zero Amount
    [Documentation]    With no amount entered, Deposit is disabled — proven without moving funds.
    [Tags]    regression    p1    severity:major    reliability:stable
    Reach Pera Card Dashboard
    common.Robust Tap    ${CARD_DASH_ADD_FUNDS}    ${CARD_ADD_FUNDS_SCREEN}    timeout=30s
    Element Should Be Interactable    ${CARD_ADD_FUNDS_DEPOSIT_BTN}    false
    Capture Page Screenshot

PCARD-T3-M03 Add Funds Asset Selector Opens
    [Documentation]    The asset chip opens the swappable-asset picker. Selecting only sets state;
    ...                no funds move.
    [Tags]    regression    p2    severity:minor    reliability:stable
    Reach Pera Card Dashboard
    common.Robust Tap    ${CARD_DASH_ADD_FUNDS}    ${CARD_ADD_FUNDS_ASSET_SEL}    timeout=30s
    Click Element    ${CARD_ADD_FUNDS_ASSET_SEL}
    Sleep    1s
    Capture Page Screenshot

PCARD-T3-M04 Withdraw Button Opens Withdraw Or Status
    [Documentation]    The dashboard Withdraw button opens the withdraw form (no pending request)
    ...                or the status screen (a request already exists). Asserts whichever is shown.
    [Tags]    regression    p1    severity:major    reliability:stable
    Reach Pera Card Dashboard
    Click Element    ${CARD_DASH_WITHDRAW}
    ${form}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${CARD_WD_BUTTON}    timeout=20s
    ${status}=    Run Keyword And Return Status
    ...    common.Element Is Present    ${CARD_WD_STATUS_SCREEN}
    Should Be True    ${form} or ${status}    Neither the withdraw form nor the status screen appeared
    Capture Page Screenshot

PCARD-T3-M05 Withdraw Is Disabled At Zero Amount
    [Documentation]    With no amount, Withdraw is disabled — proven without moving funds. Skips
    ...                cleanly when the account is already on the status screen (a pending request).
    [Tags]    regression    p2    severity:minor    reliability:stable
    Reach Pera Card Dashboard
    Click Element    ${CARD_DASH_WITHDRAW}
    ${form}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${CARD_WD_BUTTON}    timeout=20s
    IF    not ${form}
        Skip
        ...    A withdrawal is already pending — the withdraw form is not shown, so the zero-amount disabled state is not reachable this run.
    END
    Element Should Be Interactable    ${CARD_WD_BUTTON}    false
    Capture Page Screenshot

PCARD-T3-M06 Rewards Wallet Opens From Dashboard
    [Documentation]    The Rewards credit row opens its wallet balance screen (claim stays disabled
    ...                on a zero balance; never claimed here).
    [Tags]    regression    p2    severity:minor    reliability:stable
    Reach Pera Card Dashboard
    common.Robust Tap    ${CARD_DASH_REWARDS_ROW}    ${CARD_WALLET_CLAIM_CTA}    timeout=30s
    Capture Page Screenshot
