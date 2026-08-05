*** Settings ***
Documentation       Send / Receive funds — genuine end-to-end journeys.
...
...                 RECEIVE is fully covered: it needs no funds (receive_button is on the no-funds
...                 panel), so it runs on a freshly created wallet and exercises the real QR / copy /
...                 share journey. Parity mirror of pera-android-tests Receive cases.
...
...                 SEND is PARKED on iOS (see below) — it requires a funded account, which needs the
...                 25-word import, and iOS Appium Input Text truncates the mnemonic to ~3 words
...                 (verified against a visible-password build; mobile:setValue won't fire RN
...                 onChangeText). Additionally the send bottom sheet's in-sheet controls (numpad,
...                 MAX, Next) don't receive Appium taps. Both are app/infra blockers tracked for a
...                 dev fix; the Send cases are kept below (commented) ready to enable once unblocked.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/send_receive.resource

Test Setup          Reach Account Overview For Receive
Test Teardown       Close app


*** Test Cases ***
# ─── RECEIVE ──────────────────────────────────────────────────────────────────
Receive Flow Opens QR View
    [Documentation]    Tapping Receive on the account overview opens the QR view.
    [Tags]    SendReceive    receive    smoke    p0    severity:critical    reliability:stable    rc
    Open Receive Flow
    Verify Receive QR Displayed

Receive Address Can Be Copied
    [Documentation]    The copy-address action on the receive QR view is usable.
    [Tags]    SendReceive    receive    regression    p1    severity:major    reliability:stable
    Open Receive Flow
    Copy Receive Address

Receive Address Can Be Shared
    [Documentation]    The share-address action opens the OS share sheet from the receive QR view.
    [Tags]    SendReceive    receive    regression    p1    severity:major    reliability:stable
    Open Receive Flow
    Share Receive Address

# ─── SEND (PARKED — see suite Documentation; needs funded import + in-sheet tap support) ──────
# Send Flow Opens Asset Selection
#    [Tags]    SendReceive    send    smoke
#    Reach Funded Account Overview
#    Open Send Flow
#
# Send Asset Selection Opens Amount Entry
#    [Tags]    SendReceive    send    regression
#    Reach Funded Account Overview
#    Open Send Flow
#    Select First Send Asset
#
# Send Amount Entry Reaches Destination
#    [Tags]    SendReceive    send    regression
#    Reach Funded Account Overview
#    Open Send Flow
#    Select First Send Asset
#    Enter Amount On Numpad    ${SR_SEND_AMOUNT}
#    Proceed To Destination
#
# Send Reaches Confirmation Screen
#    [Tags]    SendReceive    send    critical
#    Reach Funded Account Overview
#    Open Send Flow
#    Select First Send Asset
#    Enter Amount On Numpad    ${SR_SEND_AMOUNT}
#    Proceed To Destination
#    Select Own Account As Recipient
#    Reach Send Confirmation
