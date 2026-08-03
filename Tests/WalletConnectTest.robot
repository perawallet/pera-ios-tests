*** Settings ***
Documentation     WalletConnect (v1) session flows — iOS. Mirrors the Android WalletConnect suite. A
...               host-side WC v1 dApp harness (wc-harness/, on localhost:8899) opens sessions on
...               Pera's self-hosted bridge; the test deeplinks the wc: URI into Pera
...               (mobile: deepLink, bundleId=com.algorandllc.perarn.staging) and drives the native
...               ConnectionView approval sheet via the PERA-4740/4741 testIDs.
...
...               WC-01 approve + WC-02 reject are fund-free (a created wallet is enough) and PASS.
...               WC-03 sign-reject + WC-04 sign-approve are ported (parity with Android) but wip: the
...               harness reliably SENDS the algo_signTxn (requested:true) yet the wallet's signing
...               sheet renders only intermittently on BrowserStack (same ~1/7 app/bridge-side WC-v1
...               delivery flakiness as Android — NOT a test/build issue; confirmed on the clean build).
...
...               VALIDATED 2026-08-01 — WC-01 approve + WC-02 reject PASS on device (BrowserStack).
...               The earlier "mobile:deepLink can't foreground a resigned IPA" finding was actually
...               the app CRASHING ON LAUNCH (stale react-native-worklets native from the incremental
...               build — the deeplink can't foreground a crashed app). A CLEAN iOS build (pod install
...               + clear DerivedData + resolve SPM + fresh archive) fixes launch, and the deeplink
...               then foregrounds Pera + surfaces the ConnectionView normally. Still ExcludeFromCI
...               (needs the host WC harness + a build carrying the WC testIDs).
Library           AppiumLibrary
Resource          ../Resources/keywords/common.resource
Resource          ../Resources/keywords/walletconnect.resource
Suite Setup       WC Suite Setup
Suite Teardown    WC Suite Teardown
Test Teardown     Reset WC State
Force Tags        WalletConnect

*** Test Cases ***
WC-01 Approve Session From dApp
    [Tags]    smoke    walletconnect    ExcludeFromCI
    Approve WC Session

WC-02 Reject Session From dApp
    [Tags]    regression    walletconnect    ExcludeFromCI
    Reject WC Session

WC-03 Reject Transaction Sign Request
    [Tags]    regression    walletconnect    ExcludeFromCI    wip
    Reject Sign Request

WC-04 Approve Transaction Sign Request
    [Tags]    regression    walletconnect    ExcludeFromCI    wip
    Approve Sign Request

WC-05 Active Session Appears In Settings List And Disconnects
    [Documentation]    Session-list (management) coverage: a live session shows up under
    ...                Settings -> WalletConnect, opens its details, the delete dialog cancels
    ...                cleanly, then disconnects -> the list returns to the empty state.
    ...                Self-cleaning (ends session-clean), so order-independent from WC-06.
    [Tags]    regression    walletconnect    ExcludeFromCI
    Reach WC Settings List With Active Session
    Open WC Session Details
    Cancel WC Session Delete
    Disconnect WC Session From Details

WC-06 Clear All Sessions From Settings List
    [Documentation]    Session-list "Clear all": a live session shows up under Settings ->
    ...                WalletConnect, then Clear All removes every session -> empty state.
    ...                Self-cleaning (ends session-clean), so order-independent from WC-05.
    [Tags]    regression    walletconnect    ExcludeFromCI
    Reach WC Settings List With Active Session
    Clear All WC Sessions

*** Keywords ***
WC Suite Setup
    Start WC Harness
    Open Test Application

WC Suite Teardown
    Stop WC Harness
    Close App
