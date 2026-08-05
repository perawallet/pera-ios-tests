*** Settings ***
Documentation       WalletConnect (v1) session flows — iOS. Mirrors the Android WalletConnect suite. A
...                 host-side WC v1 dApp harness (wc-harness/, on localhost:8899) opens sessions on
...                 Pera's self-hosted bridge; the test deeplinks the wc: URI into Pera
...                 (mobile: deepLink, bundleId=com.algorandllc.perarn.staging) and drives the native
...                 ConnectionView approval sheet via the PERA-4740/4741 testIDs.
...
...                 WC-01 approve + WC-02 reject are fund-free (a created wallet is enough) and PASS.
...                 WC-03 sign-reject + WC-04 sign-approve are ported (parity with Android) but the signing
...                 sheet renders only ~1/7 on BrowserStack. RESOLVED 2026-08-03 as NOT AN APP BUG: manual
...                 on-device testing (Pera Connect demo dApp, immediate + idle, many attempts) shows the
...                 Review-Transactions / Slide-To-Confirm sheet renders reliably every time. The ~1/7 is a
...                 BrowserStack automation-env artifact (Appium a11y polling doesn't keep the app's WC-v1
...                 socket warm; a socket-warmth probe didn't help either). Kept ExcludeFromCI as
...                 automation-env-limited — NOT chasing an app fix. See WC_SIGN_SHEET_TICKET.md.
...
...                 VALIDATED 2026-08-01 — WC-01 approve + WC-02 reject PASS on device (BrowserStack).
...                 The earlier "mobile:deepLink can't foreground a resigned IPA" finding was actually
...                 the app CRASHING ON LAUNCH (stale react-native-worklets native from the incremental
...                 build — the deeplink can't foreground a crashed app). A CLEAN iOS build (pod install
...                 + clear DerivedData + resolve SPM + fresh archive) fixes launch, and the deeplink
...                 then foregrounds Pera + surfaces the ConnectionView normally. Still ExcludeFromCI
...                 (needs the host WC harness + a build carrying the WC testIDs).

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/walletconnect.resource

Suite Setup         WC Suite Setup
Suite Teardown      WC Suite Teardown
Test Teardown       Reset WC State

Force Tags          WalletConnect


*** Test Cases ***
WC-01 Approve Session From dApp
    [Tags]    smoke    walletconnect    ExcludeFromCI    p0    severity:critical    reliability:stable    needs-harness
    Approve WC Session

WC-02 Reject Session From dApp
    [Tags]    regression
    ...    walletconnect
    ...    ExcludeFromCI
    ...    p1
    ...    severity:major
    ...    reliability:stable
    ...    needs-harness
    Reject WC Session

WC-03 Reject Transaction Sign Request
    [Documentation]    NOT-A-BUG (2026-08-03): sheet renders reliably in manual on-device testing; the
    ...                ~1/7 render on BrowserStack is an automation-env artifact. env-limited, not wip.
    [Tags]    regression
    ...    walletconnect
    ...    ExcludeFromCI
    ...    env-limited
    ...    p1
    ...    severity:major
    ...    reliability:env-limited
    Reject Sign Request

WC-04 Approve Transaction Sign Request
    [Documentation]    NOT-A-BUG (2026-08-03): sheet renders reliably in manual on-device testing; the
    ...                ~1/7 render on BrowserStack is an automation-env artifact. env-limited, not wip.
    [Tags]    regression
    ...    walletconnect
    ...    ExcludeFromCI
    ...    env-limited
    ...    p1
    ...    severity:major
    ...    reliability:env-limited
    Approve Sign Request

WC-05 Active Session Appears In Settings List And Disconnects
    [Documentation]    Session-list (management) coverage: a live session shows up under
    ...                Settings -> WalletConnect, opens its details, the delete dialog cancels
    ...                cleanly, then disconnects -> the list returns to the empty state.
    ...                Self-cleaning (ends session-clean), so order-independent from WC-06.
    [Tags]    regression
    ...    walletconnect
    ...    ExcludeFromCI
    ...    p1
    ...    severity:major
    ...    reliability:stable
    ...    needs-harness
    Reach WC Settings List With Active Session
    Open WC Session Details
    Cancel WC Session Delete
    Disconnect WC Session From Details

WC-06 Clear All Sessions From Settings List
    [Documentation]    Session-list "Clear all": a live session shows up under Settings ->
    ...                WalletConnect, then Clear All removes every session -> empty state.
    ...                Self-cleaning (ends session-clean), so order-independent from WC-05.
    [Tags]    regression
    ...    walletconnect
    ...    ExcludeFromCI
    ...    p1
    ...    severity:major
    ...    reliability:stable
    ...    needs-harness
    Reach WC Settings List With Active Session
    Clear All WC Sessions

WC-07 Arbitrary Data Sign Request Sheet
    [Documentation]    dApp sends algo_signData (arbitrary-data array shape) -> the arbitrary-data
    ...                signing sheet renders (arbitrary-data-confirm-slide) with BOTH its confirm slide
    ...                and its reject control (arbitrary-data-reject-button). Distinct handler path from
    ...                WC-03/04's payment sign. env-limited (same ~1/7 sheet render); the reject assertion
    ...                needs a build carrying the signing control-testIDs (app PR).
    [Tags]    regression    walletconnect    ExcludeFromCI    wip    p1    severity:major    reliability:stable
    Connect Then Send Sign Kind    /sign-arbitrary    ${WC_ARBITRARY_SHEET}
    Wait Until Page Contains Element    ${WC_ARBITRARY_REJECT}    timeout=10s
    Capture Page Screenshot

WC-09 Group Sign Request Sheet
    [Documentation]    dApp sends a grouped algo_signTxn (2 self amount-0 txns, shared group id) -> the
    ...                group signing review renders with its reject control (signing_reject_button), then
    ...                tapping the group preview row (group_preview_item) drills into the group detail
    ...                (group_detail_screen). Never submitted. env-limited (same ~1/7 sheet render); the
    ...                reject + drill-in need a build carrying the signing control-testIDs (app PR). The
    ...                drill-in is tolerant (the harness's 2 txns may render as a group row or as separate
    ...                rows depending on the signing pipeline) — the reject control is the hard assertion.
    [Tags]    regression    walletconnect    ExcludeFromCI    wip    p1    severity:major    reliability:stable
    Connect Then Send Sign Kind    /sign-group    ${WC_GROUP_SHEET}
    Wait Until Page Contains Element    ${WC_SIGN_REJECT}    timeout=10s
    Run Keyword And Ignore Error    Drill Into Group Detail
    Capture Page Screenshot


*** Keywords ***
WC Suite Setup
    Start WC Harness
    Open Test Application

WC Suite Teardown
    Stop WC Harness
    Close App
