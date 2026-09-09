*** Settings ***
Resource            ../Resources/keywords/multisig.resource

Suite Setup         Setup Multisig Test Suite
Suite Teardown      Close Application
Test Teardown       Navigate Back To Home


*** Test Cases ***
# ═══════════════════════════════════════════════════════════════════════════════
# GROUP A — Creation Tests
# ═══════════════════════════════════════════════════════════════════════════════

[RN_Automation] A-01 Happy path — create 2-of-2 shared account
    [Documentation]    A user with 2 participant addresses can complete the full creation flow and land back on the home screen.
    [Tags]    multisig    creation    smoke    p0    severity:critical    reliability:stable    rc
    Create Shared Account 2 Of 2 Happy Path

[RN_Automation] A-02 Happy path — create 2-of-3 shared account
    [Documentation]    A user with 3 participant addresses can complete the full creation flow; threshold defaults to 3.
    [Tags]    multisig    creation    smoke    p0    severity:critical    reliability:stable    rc
    Create Shared Account 2 Of 3 Happy Path

[RN_Automation] A-03 Introduction dialog is shown every time Create Shared Account is tapped
    [Documentation]    The MultisigIntroductionDialog must appear on every tap — it is not persisted after first view.
    [Tags]    multisig    creation    p1    severity:major    reliability:stable
    Verify Introduction Dialog Appears And Return

[RN_Automation] A-04 Introduction dialog can be dismissed by tapping the backdrop
    [Documentation]    Tapping outside the introduction dialog (backdrop) dismisses it without proceeding.
    [Tags]    multisig    creation    p1    severity:blocker    reliability:stable
    Dismiss Introduction Dialog Via Backdrop And Return

[RN_Automation] A-05 Before-you-create sheet — Go Back returns to SetThreshold screen
    [Documentation]    Tapping Go Back on the BeforeYouCreate sheet leaves the user on SetThresholdScreen, not Home.
    [Tags]    multisig    creation    p2    severity:minor    reliability:stable
    Before You Create Go Back Test

[RN_Automation] A-06 Before-you-create sheet — Proceed advances to Name screen
    [Documentation]    Tapping Proceed on the BeforeYouCreate sheet navigates to NameMultisigScreen.
    [Tags]    multisig    creation    p2    severity:minor    reliability:stable
    Before You Create Proceed Test

[RN_Automation] A-07 Add participant — invalid address does not show add icon
    [Documentation]    Typing an invalid address in the participant search yields no add icon; the user is blocked from proceeding.
    [Tags]    multisig    creation    validation    p2    severity:minor    reliability:stable
    Invalid Address Shows No Add Icon

[RN_Automation] A-08 Cannot add watch account as participant
    [Documentation]    Selecting a wallet-resident watch account as participant shows an error toast; the participant is not added.
    [Tags]    multisig    creation    validation    p1    severity:major    reliability:stable
    Watch Account Cannot Be Added As Participant

[RN_Automation] A-09 Cannot add shared account as participant
    [Documentation]    Entering a known external multisig address as participant shows an error toast; the participant is not added.
    ...                Requires KNOWN_MAINNET_MULTISIG_ADDRESS to be set in multisig_locators.robot — skipped otherwise.
    [Tags]    multisig    creation    validation    p1    severity:major    reliability:stable
    Shared Account Cannot Be Added As Participant

[RN_Automation] A-10 Remove a participant
    [Documentation]    A wallet-resident participant (in-wallet account) shows a remove button; tapping it removes the participant from the list.
    [Tags]    multisig    creation    p1    severity:major    reliability:stable
    Remove Participant Test

[RN_Automation] A-11 Edit participant — opens edit name screen
    [Documentation]    An external participant shows an edit button; tapping it navigates to EditParticipantScreen.
    [Tags]    multisig    creation    p2    severity:minor    reliability:stable
    Edit Participant Name Test

[RN_Automation] A-12 Continue button is disabled with only one participant
    [Documentation]    The Continue button on CreateMultisigScreen must remain disabled until at least 2 participants are added.
    [Tags]    multisig    creation    validation    p1    severity:major    reliability:stable
    Continue Disabled With One Participant Test

[RN_Automation] A-13 Maximum 16 participants enforced
    [Documentation]    After 16 participants are added the Add Participant button is replaced by a max-reached message; no 17th slot is possible.
    [Tags]    multisig    creation    validation    p1    severity:major    reliability:stable
    Max 16 Participants Enforced Test

[RN_Automation] A-14 Default threshold equals total participant count
    [Documentation]    When arriving at SetThresholdScreen the threshold value must match the participant count (3-of-3 by default for 3 participants).
    [Tags]    multisig    creation    p1    severity:major    reliability:stable
    Default Threshold Equals Participant Count Test

[RN_Automation] A-15 Threshold increment button is disabled when threshold equals participant count
    [Documentation]    The + button on SetThresholdScreen must be disabled when threshold already equals the max (participant count).
    [Tags]    multisig    creation    validation    p1    severity:major    reliability:stable
    Threshold Increment Disabled At Max Test

[RN_Automation] A-16 Threshold decrement button is disabled when threshold equals 1
    [Documentation]    The - button on SetThresholdScreen must be disabled when threshold is already at its minimum (1).
    [Tags]    multisig    creation    validation    p1    severity:major    reliability:stable
    Threshold Decrement Disabled At One Test

[RN_Automation] A-17 Custom account name persists on home screen after creation
    [Documentation]    A shared account created with a custom name must appear on the home screen under that exact name.
    [Tags]    multisig    creation    p2    severity:minor    reliability:stable
    Custom Name Persists On Home Screen Test

[RN_Automation] A-18 Default account name is "Shared Account"
    [Documentation]    The name input on NameMultisigScreen must be pre-filled with "Shared Account" when no custom name was entered.
    [Tags]    multisig    creation    p1    severity:major    reliability:stable
    Default Name Is Shared Account Test

# ═══════════════════════════════════════════════════════════════════════════════
# Cases relocated here from Phase2/Phase3: they need only a wallet, not a created
# shared account, and this suite's setup provides exactly that. Behind the Phase2/3
# setup they could never run on a build that cannot create one.
# ═══════════════════════════════════════════════════════════════════════════════

[RN_Automation] B-04 Invalid shared account deeplink shows error state
    [Documentation]    A deeplink with a non-Algorand address opens ImportSharedAccountScreen
    ...                in the error state with a retry button — the app does not crash.
    [Tags]    multisig    import    p2    severity:minor    reliability:stable
    Invalid Deeplink Import Shows Error Test

# ═══════════════════════════════════════════════════════════════════════════════
# GROUP D — Constraint Tests
# ═══════════════════════════════════════════════════════════════════════════════

[RN_Automation] F-01 Same participant address added twice is accepted
    [Documentation]    Adding the same Algorand address twice to a shared account creation
    ...                is intentionally allowed — Algorand multisig treats slots as ordered,
    ...                so [A, A, B] is a valid composition. Both rows appear in the
    ...                participant list and the Continue button is enabled.
    [Tags]    multisig    creation    p1    severity:major    reliability:stable
    Duplicate Participant Accepted Test
