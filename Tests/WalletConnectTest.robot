*** Settings ***
Documentation     WalletConnect (v1) session flows — iOS. Mirrors the Android WalletConnect suite. A
...               host-side WC v1 dApp harness (wc-harness/, on localhost:8899) opens sessions on
...               Pera's self-hosted bridge; the test deeplinks the wc: URI into Pera
...               (mobile: deepLink, bundleId=com.algorandllc.perarn.staging) and drives the native
...               ConnectionView approval sheet via the PERA-4740/4741 testIDs.
...
...               WC-01 approve + WC-02 reject are fund-free (a created wallet is enough). Sign-request
...               cases (WC-03/04) mirror Android and are added once the /sign path is validated on iOS.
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

*** Keywords ***
WC Suite Setup
    Start WC Harness
    Open Test Application

WC Suite Teardown
    Stop WC Harness
    Close App
