*** Settings ***
Library             AppiumLibrary
Resource            ../Resources/keywords/multisig.resource
Resource            ../Resources/locators/multisig.resource
Variables           ../Resources/variables/config.py

Suite Setup         Setup Multisig Phase4 Test Suite
Suite Teardown      Close Application
Test Teardown       Navigate Back To Home Phase4


*** Test Cases ***
B-01 Import Shared Account Screen Loads
    [Documentation]    Deeplink to a known multisig address opens the import screen with
    ...                Ignore and Add buttons visible.
    [Tags]    p2    severity:minor    reliability:stable
    Import Shared Account Screen Loads Test

B-08 Import Screen Lists All Participants
    [Documentation]    Import screen shows at least one participant row, including P1.
    [Tags]    p2    severity:minor    reliability:stable
    Import Screen Lists All Participants Test

B-03 Import Ignore Dismisses Without Adding
    [Documentation]    Tapping Ignore on the import screen returns to Home without adding.
    [Tags]    p1    severity:major    reliability:stable
    Import Ignore Dismisses Without Adding Test

F-05 Non Participant Can Import Shared Account
    [Documentation]    A wallet that is not a participant can still import the shared account.
    [Tags]    p1    severity:major    reliability:stable
    Non Participant Can Import Shared Account Test

B-02 Import Tap Add Saves Account
    [Documentation]    Tapping Add on the import screen saves the account and returns to Home.
    [Tags]    p1    severity:major    reliability:stable
    Import Tap Add Saves Account Test

F-04 Import Duplicate Already In Wallet
    [Documentation]    Deeplink to an already-imported address shows no Add button (or skips to Home).
    ...                Depends on B-02 having imported the account first.
    [Tags]    p1    severity:major    reliability:stable
    Import Duplicate Already In Wallet Test
