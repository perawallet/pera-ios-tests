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
...               Status: code-complete + locally dry-run green; the WC testIDs are verified present in
...               the build's Hermes bundle. Device validation is BLOCKED on the build, not the test:
...               mobile:deepLink foregrounding is lost on a locally-resigned + AppGroup-patched IPA
...               (a control probe showed even the known-good multisig deeplink leaves the app
...               not-foreground on such a build), while the team CI IPA that deeplinks correctly
...               predates the WC testIDs (#1072/#1073, merged 2026-07-29). Tagged wip + ExcludeFromCI;
...               validate + drop the tags once a team CI iOS build carries the WC testIDs.
Library           AppiumLibrary
Resource          ../Resources/keywords/common.resource
Resource          ../Resources/keywords/walletconnect.resource
Suite Setup       WC Suite Setup
Suite Teardown    WC Suite Teardown
Test Teardown     Reset WC State
Force Tags        WalletConnect

*** Test Cases ***
WC-01 Approve Session From dApp
    [Tags]    smoke    walletconnect    ExcludeFromCI    wip
    Approve WC Session

WC-02 Reject Session From dApp
    [Tags]    regression    walletconnect    ExcludeFromCI    wip
    Reject WC Session

*** Keywords ***
WC Suite Setup
    Start WC Harness
    Open Test Application

WC Suite Teardown
    Stop WC Harness
    Close App
