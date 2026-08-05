*** Settings ***
Resource            ../Resources/keywords/multisig.resource

Suite Setup         Setup Multisig Phase2 Test Suite
Suite Teardown      Close Application
Test Teardown       Navigate Back To Home


*** Test Cases ***
# ═══════════════════════════════════════════════════════════════════════════════
# GROUP B — Import Tests
# ═══════════════════════════════════════════════════════════════════════════════

[RN_Automation] B-04 Invalid shared account deeplink shows error state
    [Documentation]    A deeplink with a non-Algorand address opens ImportSharedAccountScreen
    ...                in the error state with a retry button — the app does not crash.
    [Tags]    multisig    import    p2    severity:minor    reliability:stable
    Invalid Deeplink Import Shows Error Test

# ═══════════════════════════════════════════════════════════════════════════════
# GROUP D — Constraint Tests
# ═══════════════════════════════════════════════════════════════════════════════

[RN_Automation] D-01 Unsignable shared account shows No Auth in account info
    [Documentation]    A shared account whose signer addresses are not in the wallet shows
    ...                "No Auth" in AccountInfoCard inside the account options sheet.
    [Tags]    multisig    constraints    p2    severity:minor    reliability:stable
    No Auth Shown For Unsignable Shared Account Test

# ═══════════════════════════════════════════════════════════════════════════════
# GROUP E — Account Management Tests
# ═══════════════════════════════════════════════════════════════════════════════

[RN_Automation] E-01 Shared account visible and selectable in account menu
    [Documentation]    A shared account created in suite setup appears in the account menu
    ...                and can be selected to become the active account.
    [Tags]    multisig    account_management    smoke    p0    severity:critical    reliability:stable    rc
    Shared Account Visible And Selectable Test

[RN_Automation] E-02 Shared Account Detail info card shows correct M-of-N values
    [Documentation]    Opening Shared Account Detail from the account options sheet shows
    ...                the correct threshold and participant count values on the info card.
    [Tags]    multisig    account_management    p2    severity:minor    reliability:stable
    Shared Account Detail Shows M Of N Test

[RN_Automation] E-03 Shared Account Detail info card lists participant addresses
    [Documentation]    Shared Account Detail sheet lists all participant address rows;
    ...                PARTICIPANT_1 is present at index 0.
    [Tags]    multisig    account_management    p2    severity:minor    reliability:stable
    Shared Account Detail Lists Participants Test

[RN_Automation] E-04 Export/Share Account option opens export sheet with QR
    [Documentation]    Tapping Export/Share Account in account options opens the export
    ...                sheet which provides Copy URL and Share URL actions.
    [Tags]    multisig    account_management    p2    severity:minor    reliability:stable
    Export Share Account Opens Export Sheet Test

[RN_Automation] E-05 Remove shared account removes it from the wallet
    [Documentation]    Creating a fresh shared account and then removing it via account
    ...                options results in the account no longer appearing in the account menu.
    [Tags]    multisig    account_management    p1    severity:major    reliability:stable
    Remove Shared Account Test
