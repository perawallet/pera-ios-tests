*** Settings ***
Documentation       Multisig (Shared Account) suite - iOS, Group A (part 2).
...                 SPLIT across two suites: a 20-case run passed the one-hour pabot
...                 process timeout that browserstack-sdk enforces, so the case in flight
...                 was SIGTERMed and reported as a failure with nothing wrong with it.
...                 Each suite is its own process, so keeping both well inside the hour is
...                 the remedy - --processtimeout is accepted by pabot, but the SDK wrapper
...                 re-applies its own 3600s default, so passing it does not help.

Resource            ../Resources/keywords/multisig.resource

Suite Setup         Setup Multisig Test Suite
Suite Teardown      Close Application
Test Teardown       Navigate Back To Home


*** Test Cases ***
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
