# *** Settings ***
# Resource    ../Resources/keywords/common.resource
# Resource    ../keywords/send_receive_keywords.robot
# Test Setup      Open Test Application
# Test Teardown   Close app
# 
# *** Test Cases ***
# 
# # ─── Send — Navigation & Screen Entry ───────────────────────────────────────────
# 
# Test User can open the Send screen from the account home
#     [Tags]    smoke    send    navigation
#     [Documentation]    Tapping Send from the account home must open the send form with
#     ...    address input, amount field, and confirm button all visible.
#     Open Send Screen
#     Verify Send Screen Elements
# 
# Test User can dismiss the Send screen and return to home
#     [Tags]    smoke    send    navigation
#     [Documentation]    The send form must be fully dismissible — tapping back/close must
#     ...    return the user to the account home screen without leaving the flow open.
#     Open Send Screen
#     Go Back From Send Screen
# 
# # ─── Send — Address Input ────────────────────────────────────────────────────────
# 
# Test User can enter a valid Algorand address into the Send form
#     [Tags]    regression    send    input
#     [Documentation]    A valid 58-character Algorand address must be accepted by the
#     ...    address field without any validation error appearing.
#     Open Send Screen
#     Enter Recipient Address
#     Capture Page Screenshot
# 
# Test Invalid address entry triggers an inline validation error
#     [Tags]    regression    send    input    validation
#     [Documentation]    Typing a non-Algorand string (wrong length/format) must trigger
#     ...    the address validation error indicator immediately or on confirm attempt,
#     ...    preventing the user from proceeding with a bad address.
#     Open Send Screen
#     Enter Invalid Address
#     Verify Invalid Address Error Is Shown
# 
# # ─── Send — Amount Input ─────────────────────────────────────────────────────────
# 
# Test User can enter a valid amount in the Send form
#     [Tags]    regression    send    input
#     [Documentation]    Typing a decimal ALGO amount must populate the amount field.
#     ...    The field must accept numeric input including decimals.
#     Open Send Screen
#     Enter Recipient Address
#     Enter Send Amount
#     Verify Amount Field Is Populated
# 
# Test Entering zero as the amount shows a validation error
#     [Tags]    regression    send    input    validation
#     [Documentation]    Zero is not a valid send amount. The app must block the user from
#     ...    proceeding or show an inline error when amount is 0.
#     Open Send Screen
#     Enter Recipient Address
#     Enter Zero Amount
#     Capture Page Screenshot
# 
# Test Entering an amount exceeding balance shows insufficient balance error
#     [Tags]    regression    send    input    validation
#     [Documentation]    If the entered amount exceeds the wallet balance the app must show
#     ...    an insufficient balance error and prevent the transaction from being confirmed.
#     Open Send Screen
#     Enter Recipient Address
#     Enter Excessive Amount
#     Verify Insufficient Balance Error Is Shown
# 
# # ─── Send — Asset Selection ──────────────────────────────────────────────────────
# 
# Test User can open the asset selector from the Send form
#     [Tags]    regression    send    assets
#     [Documentation]    Tapping the asset selector must open a picker sheet listing all
#     ...    assets held in the wallet so the user can choose what to send.
#     Open Send Screen
#     Open Asset Selector
# 
# Test User can select ALGO as the asset to send
#     [Tags]    regression    send    assets
#     [Documentation]    ALGO must always appear in the asset list and be selectable.
#     ...    After selection the send form must update to reflect ALGO as the chosen asset.
#     Open Send Screen
#     Open Asset Selector
#     Select ALGO Asset
# 
# # ─── Send — Confirmation Flow ───────────────────────────────────────────────────
# 
# Test User reaches the transaction summary screen after filling send form
#     [Tags]    regression    send    flow    critical
#     [Documentation]    Entering a valid address and amount then tapping Confirm must
#     ...    navigate to the transaction summary screen showing the final details
#     ...    (recipient, amount, fee) before the user commits the transaction.
#     Open Send Screen
#     Enter Recipient Address
#     Enter Send Amount
#     Tap Send Confirm Button
#     Verify Transaction Summary Is Displayed
# 
# # ─── Send — QR Scanner ───────────────────────────────────────────────────────────
# 
# Test User can open the QR scanner to scan a recipient address
#     [Tags]    regression    send    qr    ExcludeFromCI
#     [Documentation]    Tapping the QR scan icon inside the address field must open the
#     ...    camera QR scanner view. Camera permission may be requested; the scanner view
#     ...    must be visible once permission is granted.
#     ...    ExcludeFromCI: camera hardware not available in BrowserStack headless runner.
#     Open Send Screen
#     Tap QR Scan Button In Address Field
#     Verify QR Scanner Is Open
# 
# # ─── Receive — Screen Entry ──────────────────────────────────────────────────────
# 
# Test User can open the Receive screen from the account home
#     [Tags]    smoke    receive    navigation
#     [Documentation]    Tapping Receive from the account home must open the receive screen
#     ...    with the QR code visible — the core entry point for receiving funds.
#     Open Receive Screen
#     Verify Receive Screen Elements
# 
# # ─── Receive — QR Code & Address ────────────────────────────────────────────────
# 
# Test Receive screen renders a QR code encoding the wallet address
#     [Tags]    regression    receive
#     [Documentation]    The QR code element must be rendered on the receive screen so that
#     ...    senders can scan it to automatically populate the recipient address field.
#     Open Receive Screen
#     Verify QR Code Is Rendered
# 
# Test Receive screen displays the wallet address in readable text
#     [Tags]    regression    receive
#     [Documentation]    In addition to the QR code, the full Algorand address must be shown
#     ...    as readable text so the user can manually share or verify it.
#     Open Receive Screen
#     Verify Wallet Address Is Displayed
# 
# # ─── Receive — Copy & Share ──────────────────────────────────────────────────────
# 
# Test User can copy their wallet address to the clipboard
#     [Tags]    regression    receive    critical
#     [Documentation]    Tapping Copy on the receive screen must copy the displayed wallet
#     ...    address to the system clipboard so the user can paste it elsewhere.
#     Open Receive Screen
#     Tap Copy Address
# 
# Test Share address button is accessible from the Receive screen
#     [Tags]    regression    receive
#     [Documentation]    The Share button must be present and tappable on the receive screen,
#     ...    enabling the user to share their address via the system share sheet.
#     Open Receive Screen
#     Verify Share Button Is Accessible
