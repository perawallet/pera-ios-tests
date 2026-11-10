*** Settings ***
Documentation       Funded read-only Tier-2 (iOS) — mirrors the Android funded execution suites
...                 (Accounts PORT-01 + Assets AF-03 + Transactions TX-D1/D2/D3) in ONE shared session.
...                 Full mnemonic import is walled on iOS, so the funded account is reached via a WATCH
...                 account of KQB4 (address-only, read-only — shows the same testnet balance / ALGO
...                 holding / tx history; no key on device, no sends). Covers: PORT-01 portfolio +
...                 ALGO-holding, AF-03 ALGO asset detail, TX-D1 tx detail, TX-D2 tx detail fields,
...                 TX-D3 real history rows. Tagged testnet-exec + ExcludeFromCI (needs the funded
...                 secret + a build carrying the funded testIDs). Run with `--include testnet-exec`.
...
...                 iOS build note: the local resign+AppGroup-patch recipe from CURRENT main first
...                 crashed on launch (stale compiled react-native-worklets native from the INCREMENTAL
...                 build — JS calls installUIRuntimeBindings which the old native didn't provide). Fixed
...                 by a CLEAN build: `pod install` + clear DerivedData + `xcodebuild
...                 -resolvePackageDependencies` + fresh archive (recompiles worklets to match the JS).
...                 iOS value-read: testID overrides an element's name/label/value with the identifier
...                 (unlike Android resource-id), so funded assertions use element PRESENCE (e.g.
...                 asset_row_0 = ALGO holding) not the value string. Tagged wip + ExcludeFromCI.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/funded_watch.resource

Suite Setup         Reach Funded Watch Account
Suite Teardown      Close App
Test Teardown       Return To Funded Overview

Force Tags          Accounts    testnet-exec


*** Test Cases ***
PORT-01 Funded Account Shows Portfolio And ALGO Holding
    [Documentation]    On the funded (watch KQB4) account overview: the portfolio headline
    ...                (account_portfolio + portfolio_primary_value) renders AND the ALGO holding row
    ...                (asset_row_0) is shown — a funded-only signal (a 0-balance account shows the
    ...                deposit empty-state instead of an ALGO row). KQB4 holds ~1058 testnet ALGO.
    ...                Read-only. NOTE: unlike Android, iOS can't read the exact value text — the testID
    ...                overrides the element's name/label/value with the identifier.
    ...
    ...                That note was only half right, and it cost this case its assertion. Get Text
    ...                does return the identifier on iOS, but the rendered figure is still in the
    ...                element's `value`/`label` or in a descendant static text — which is exactly
    ...                what Get Displayed Amount walks. So the portfolio value IS readable here,
    ...                and this case now asserts the same non-zero balance Android's PORT-01 does
    ...                (KQB4 holds ~1058 testnet ALGO) instead of only that the element rendered.
    ...                Where the value is genuinely masked — getTestProps setting
    ...                accessibilityLabel to the testID really does hide it on some elements — the
    ...                case Skips with that reason rather than passing on a string it never read.
    [Tags]    regression    testnet-exec    ExcludeFromCI    wip    p0    severity:blocker    reliability:stable
    Wait Until Element Is Visible    ${IOS_ACC_PORTFOLIO}    timeout=40s
    Page Should Contain Element    ${IOS_ACC_PORTFOLIO_VALUE}
    Wait Until Element Is Visible    ${IOS_ALGO_ROW}    timeout=20s
    ${val}=    Get Displayed Amount    ${IOS_ACC_PORTFOLIO_VALUE}
    ${masked}=    Amount Is Masked By Its Test Id    ${val}    portfolio_primary_value
    Run Keyword If
    ...    ${masked}
    ...    Skip
    ...    iOS exposes only the testID for the portfolio value (getTestProps overrides the label), so the rendered figure is unreachable — needs the id applied without replacing the label.
    Should Match Regexp
    ...    ${val}
    ...    [1-9]
    ...    msg=The portfolio headline reads "${val}" on an account holding ~1058 testnet ALGO — a funded account showing no non-zero figure is the defect this case exists to catch.
    Capture Page Screenshot

AF-03 Funded ALGO Asset Detail Opens
    [Documentation]    Funded (watch KQB4): tapping the ALGO row (asset_row_0) opens the
    ...                asset_details_screen. Read-only. Mirrors Android AF-03.
    [Tags]    regression    testnet-exec    ExcludeFromCI    wip    p0    severity:blocker    reliability:stable
    Wait Until Element Is Visible    ${IOS_ALGO_ROW}    timeout=40s
    Click Element    ${IOS_ALGO_ROW}
    # asset_details_screen is a container (PWScreen) → visible=false on iOS; assert PRESENCE.
    Wait Until Page Contains Element    ${IOS_ASSET_DETAILS_SCREEN}    timeout=25s
    Capture Page Screenshot

TX-D1 Transaction Detail Opens From History
    [Documentation]    Funded (watch KQB4): History tab -> tap the first transaction_row_* -> the
    ...                transaction_details_screen. Read-only. Mirrors Android TX-D1.
    [Tags]    regression    testnet-exec    ExcludeFromCI    wip    p0    severity:blocker    reliability:stable
    Wait Until Element Is Visible    ${IOS_HISTORY_TAB}    timeout=40s
    Click Element    ${IOS_HISTORY_TAB}
    Wait Until Page Contains Element    ${IOS_TX_ROW_ANY}    timeout=30s
    Click Element    ${IOS_TX_ROW_ANY}
    Wait Until Page Contains Element    ${IOS_TX_DETAILS_SCREEN}    timeout=25s
    Capture Page Screenshot

TX-D2 Payment Transaction Detail Shows Fields
    [Documentation]    Funded (watch KQB4): open the first (payment) tx detail and assert the payment
    ...                field rows render AND the amount row states an amount.
    ...
    ...                A transaction detail exists to tell the user what moved. Asserting only that
    ...                the four rows rendered passes a detail screen with four empty values, which
    ...                is the failure a user would actually notice. The amount is read through Get
    ...                Displayed Amount (see PORT-01: the figure lives in value/label, not in the
    ...                text Get Text returns on iOS), and Skips rather than passes where the
    ...                testID genuinely masks it.
    [Tags]    regression    testnet-exec    ExcludeFromCI    wip    p0    severity:blocker    reliability:stable
    Wait Until Element Is Visible    ${IOS_HISTORY_TAB}    timeout=40s
    Click Element    ${IOS_HISTORY_TAB}
    Wait Until Page Contains Element    ${IOS_TX_ROW_ANY}    timeout=30s
    Click Element    ${IOS_TX_ROW_ANY}
    Wait Until Page Contains Element    ${IOS_TX_DETAILS_SCREEN}    timeout=25s
    Page Should Contain Element    ${IOS_TX_DETAIL_AMOUNT}
    Page Should Contain Element    ${IOS_TX_DETAIL_FROM}
    Page Should Contain Element    ${IOS_TX_DETAIL_TO}
    Page Should Contain Element    ${IOS_TX_DETAIL_FEE}
    ${amt}=    Get Displayed Amount    ${IOS_TX_DETAIL_AMOUNT}
    ${masked}=    Amount Is Masked By Its Test Id    ${amt}    transaction_detail_amount
    Run Keyword If
    ...    ${masked}
    ...    Skip
    ...    iOS exposes only the testID for the transaction amount (getTestProps overrides the label), so the rendered figure is unreachable — needs the id applied without replacing the label.
    ${num}=    Extract First Number    ${amt}
    Should Be True    $num is not None
    ...    The transaction detail's amount row reads "${amt}" — a payment detail that states no amount.
    Capture Page Screenshot

NFT-D1 Collectible Detail Opens From NFTs Tab
    [Documentation]    Funded (watch KQB4): NFTs tab -> tap a collectible_row_* -> collectible_detail_screen.
    ...                KQB4 is opted into 3 testnet NFTs (Drizzy, PakTani@arc3, Algo Pixelboard). Read-only.
    [Tags]    regression    testnet-exec    ExcludeFromCI    wip    p0    severity:blocker    reliability:stable
    Wait Until Element Is Visible    ${IOS_NFT_TAB}    timeout=40s
    Click Element    ${IOS_NFT_TAB}
    Wait Until Page Contains Element    ${IOS_COLLECTIBLE_ROW_ANY}    timeout=30s
    Click Element    ${IOS_COLLECTIBLE_ROW_ANY}
    Wait Until Page Contains Element    ${IOS_COLLECTIBLE_DETAIL}    timeout=25s
    Capture Page Screenshot

TX-D3 Funded History Shows Real Transaction Rows
    [Documentation]    Funded (watch KQB4): the History tab renders real transaction_row_* rows (>=2)
    ...                — the populated counterpart to the fund-free empty-state. Mirrors Android TX-D3.
    [Tags]    regression    testnet-exec    ExcludeFromCI    wip    p0    severity:blocker    reliability:stable
    Wait Until Element Is Visible    ${IOS_HISTORY_TAB}    timeout=40s
    Click Element    ${IOS_HISTORY_TAB}
    Wait Until Page Contains Element    ${IOS_TX_ROW_ANY}    timeout=40s
    @{rows}=    Get WebElements    ${IOS_TX_ROW_ANY}
    ${count}=    Get Length    ${rows}
    Should Be True    ${count} >= 2    History should show >=2 real transaction rows (got ${count})
    Capture Page Screenshot
