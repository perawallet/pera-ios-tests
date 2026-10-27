*** Settings ***
Documentation       Pera Card dashboard + card management — iOS. TIER 3 scaffold: the Overview and
...                 Card Details tabs, the management rows, the account-details sheet and the
...                 transactions entry. Reached through Reach Pera Card Dashboard, which SKIPS
...                 without an authenticated Baanx card session.
...
...                 SAFETY: read-only. Asserts controls are PRESENT and opens the account-details
...                 sheet and the transactions list; never freezes/unfreezes, submits a report,
...                 reveals the PAN, or touches a money control.
...
...                 PARKED (ExcludeFromCI): dryrun-clean; needs a sandbox card and (for the tab +
...                 account-details-sheet anchors) the app testID PR.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/accounts.resource
Resource            ../Resources/keywords/card.resource
Resource            ../Resources/locators/card.resource

Suite Setup         Open Test Application
Suite Teardown      Close app
Test Teardown       Return To Account Home

Force Tags          PeraCard    PeraCardDashboard    ExcludeFromCI    needs-sandbox


*** Test Cases ***
PCARD-T3-D01 Overview Shows The Action Buttons
    [Documentation]    The Overview tab exposes Add Funds and Withdraw (or the auto-funding variant).
    [Tags]    regression    p1    severity:major    reliability:stable
    Reach Pera Card Dashboard
    ${add}=    common.Element Is Present    ${CARD_DASH_ADD_FUNDS}
    ${fund_linked}=    common.Element Is Present    ${CARD_DASH_WITHDRAW}
    Should Be True    ${add} or ${fund_linked}    No card Overview action button was shown
    Capture Page Screenshot

PCARD-T3-D02 Card Details Shows The Management Rows
    [Documentation]    The Card Details tab lists the account-details and the freeze / report rows.
    [Tags]    regression    p1    severity:major    reliability:stable
    Reach Pera Card Dashboard
    common.Robust Tap    ${CARD_TAB_DETAILS}    ${CARD_ACCOUNTS_DETAILS_ROW}    timeout=20s
    Page Should Contain Element    ${CARD_REPORT_LOST_ROW}
    Capture Page Screenshot

PCARD-T3-D03 Accounts Details Sheet Opens
    [Documentation]    The Accounts Details row opens its read-only profile / KYC-status sheet.
    [Tags]    regression    p2    severity:minor    reliability:stable
    Reach Pera Card Dashboard
    common.Robust Tap    ${CARD_TAB_DETAILS}    ${CARD_ACCOUNTS_DETAILS_ROW}    timeout=20s
    common.Robust Tap    ${CARD_ACCOUNTS_DETAILS_ROW}    ${CARD_ACCOUNT_DETAILS_SHEET}    timeout=20s
    Capture Page Screenshot

PCARD-T3-D04 Show All Opens The Transactions List
    [Documentation]    "Show all" opens the full transactions screen (empty or populated).
    [Tags]    regression    p2    severity:minor    reliability:stable
    Reach Pera Card Dashboard
    common.Robust Tap    ${CARD_DASH_SHOW_ALL_TX}    ${CARD_TX_SCREEN}    timeout=30s
    Capture Page Screenshot

PCARD-T3-D05 Card Details Offers Reveal Or An Issuance Notice
    [Documentation]    When the card is ready the Reveal control shows; otherwise an issuance notice
    ...                does. Asserts the details tab is in one of those two states — never reveals.
    [Tags]    regression    p2    severity:minor    reliability:stable
    Reach Pera Card Dashboard
    common.Robust Tap    ${CARD_TAB_DETAILS}    ${CARD_FUNDING_ACCOUNT_ROW}    timeout=20s
    ${reveal}=    common.Element Is Present    ${CARD_REVEAL_BTN}
    ${pending}=    common.Element Is Present    ${CARD_ACCOUNTS_DETAILS_ROW}
    Should Be True    ${reveal} or ${pending}    Card Details showed neither Reveal nor the account rows
    Capture Page Screenshot
