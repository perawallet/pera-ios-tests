*** Settings ***
Documentation       Multisig (Shared Account) suite - iOS, Group A.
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
