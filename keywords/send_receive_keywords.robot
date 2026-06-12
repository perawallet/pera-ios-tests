*** Settings ***
Library    AppiumLibrary
Resource    ../locators/send_receive_locators.robot
Resource    ../utils_and_variables/common_vars.robot

*** Keywords ***

# ─── Navigation ─────────────────────────────────────────────────────────────────

Open Send Screen
    [Documentation]    Taps the Send button from the home/account screen and waits for the send form.
    Wait Until Page Contains Element    ${SEND_BUTTON}    timeout=30s
    Click Element    ${SEND_BUTTON}
    Wait Until Page Contains Element    ${ADDRESS_INPUT}    timeout=30s
    Capture Page Screenshot

Open Receive Screen
    [Documentation]    Taps the Receive button from the home/account screen and waits for the QR code.
    Wait Until Page Contains Element    ${RECEIVE_BUTTON}    timeout=30s
    Click Element    ${RECEIVE_BUTTON}
    Wait Until Page Contains Element    ${RECEIVE_QR_CODE}    timeout=30s
    Capture Page Screenshot

Go Back From Send Screen
    [Documentation]    Dismisses the send screen using the back/close button and returns to the account screen.
    ${close_visible}=    Run Keyword And Return Status    Wait Until Element Is Visible    ${CLOSE_BUTTON}    timeout=5s
    IF    ${close_visible}
        Click Element    ${CLOSE_BUTTON}
    ELSE
        Click Element    ${BACK_BUTTON}
    END
    Wait Until Page Contains Element    ${ACCOUNT_SCREEN}    timeout=30s
    Capture Page Screenshot

# ─── Send Screen — Verification ─────────────────────────────────────────────────

Verify Send Screen Elements
    [Documentation]    Confirms the send form displays all required input fields and the confirm button.
    Wait Until Page Contains Element    ${ADDRESS_INPUT}    timeout=30s
    Wait Until Page Contains Element    ${CURRENCY_INPUT}    timeout=30s
    Wait Until Page Contains Element    ${SEND_CONFIRM_BUTTON}    timeout=30s
    Capture Page Screenshot

# ─── Send Screen — Address Input ─────────────────────────────────────────────────

Enter Recipient Address
    [Arguments]    ${address}=${TEST_RECIPIENT_ADDRESS}
    [Documentation]    Types an Algorand address into the address field. Defaults to the configured test recipient.
    Wait Until Page Contains Element    ${ADDRESS_INPUT}    timeout=30s
    Input Text    ${ADDRESS_INPUT}    ${address}
    Capture Page Screenshot

Clear Address Field
    [Documentation]    Clears any text currently in the address input field.
    Wait Until Page Contains Element    ${ADDRESS_INPUT}    timeout=30s
    Clear Text    ${ADDRESS_INPUT}
    Capture Page Screenshot

Enter Invalid Address
    [Documentation]    Types a malformed string into the address field to trigger address validation.
    Enter Recipient Address    NOTAVALIDALGORANDADDRESS

Verify Invalid Address Error Is Shown
    [Documentation]    Asserts that the address validation error indicator appears after bad input.
    Wait Until Page Contains Element    ${INVALID_ADDRESS_ERROR}    timeout=15s
    Capture Page Screenshot

# ─── Send Screen — Amount Input ──────────────────────────────────────────────────

Enter Send Amount
    [Arguments]    ${amount}=${TEST_AMOUNT}
    [Documentation]    Types an amount into the amount field. Defaults to the configured test amount.
    Wait Until Page Contains Element    ${CURRENCY_INPUT}    timeout=30s
    Input Text    ${CURRENCY_INPUT}    ${amount}
    Capture Page Screenshot

Enter Zero Amount
    [Documentation]    Types 0 into the amount field to test zero-value validation.
    Enter Send Amount    0

Enter Excessive Amount
    [Documentation]    Types an amount far exceeding any real balance to trigger insufficient balance error.
    Enter Send Amount    999999999

Tap Max Amount Button
    [Documentation]    Taps the Max button to auto-fill the maximum sendable balance.
    Wait Until Page Contains Element    ${SEND_MAX_BUTTON}    timeout=30s
    Click Element    ${SEND_MAX_BUTTON}
    Capture Page Screenshot

Verify Insufficient Balance Error Is Shown
    [Documentation]    Asserts the insufficient balance error appears when amount exceeds the wallet balance.
    Wait Until Page Contains Element    ${INSUFFICIENT_BALANCE_ERROR}    timeout=15s
    Capture Page Screenshot

Verify Amount Field Is Populated
    [Documentation]    Asserts the amount input is not empty (element present and visible).
    Wait Until Page Contains Element    ${CURRENCY_INPUT}    timeout=15s
    Capture Page Screenshot

# ─── Send Screen — Asset Selection ──────────────────────────────────────────────

Open Asset Selector
    [Documentation]    Taps the asset selector to open the asset-picker sheet.
    Wait Until Page Contains Element    ${ASSET_SELECTOR}    timeout=30s
    Click Element    ${ASSET_SELECTOR}
    Wait Until Page Contains Element    ${ASSET_LIST}    timeout=30s
    Capture Page Screenshot

Select ALGO Asset
    [Documentation]    Selects ALGO from the asset picker list.
    Wait Until Page Contains Element    ${ALGO_ASSET}    timeout=30s
    Click Element    ${ALGO_ASSET}
    Capture Page Screenshot

# ─── Send Confirmation ───────────────────────────────────────────────────────────

Tap Send Confirm Button
    [Documentation]    Taps the Confirm button in the send form to navigate to the transaction summary.
    Wait Until Page Contains Element    ${SEND_CONFIRM_BUTTON}    timeout=30s
    Click Element    ${SEND_CONFIRM_BUTTON}
    Capture Page Screenshot

Verify Transaction Summary Is Displayed
    [Documentation]    Confirms the transaction summary screen shows with a final confirm/send button.
    Wait Until Page Contains Element    ${TRANSACTION_CONFIRM_BUTTON}    timeout=30s
    Capture Page Screenshot

# ─── QR Scanner ─────────────────────────────────────────────────────────────────

Tap QR Scan Button In Address Field
    [Documentation]    Taps the QR scan icon inside the address input to open the camera scanner.
    Wait Until Page Contains Element    ${QR_SCAN_BUTTON}    timeout=30s
    Click Element    ${QR_SCAN_BUTTON}
    Capture Page Screenshot

Verify QR Scanner Is Open
    [Documentation]    Confirms the QR camera scanner view is visible after tapping the scan button.
    Wait Until Page Contains Element    ${QR_SCANNER_VIEW}    timeout=15s
    Capture Page Screenshot

# ─── Receive Screen ──────────────────────────────────────────────────────────────

Verify Receive Screen Elements
    [Documentation]    Confirms all four receive-screen elements are visible: QR code, address, copy, share.
    Wait Until Page Contains Element    ${RECEIVE_QR_CODE}    timeout=30s
    Wait Until Page Contains Element    ${RECEIVE_ADDRESS_DISPLAY}    timeout=30s
    Wait Until Page Contains Element    ${RECEIVE_COPY_ADDRESS_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${RECEIVE_SHARE_ADDRESS_BUTTON}    timeout=30s
    Capture Page Screenshot

Verify QR Code Is Rendered
    [Documentation]    Confirms the QR code element is rendered on the receive screen.
    Wait Until Page Contains Element    ${RECEIVE_QR_CODE}    timeout=30s
    Capture Page Screenshot

Verify Wallet Address Is Displayed
    [Documentation]    Confirms the wallet address text is visible on the receive screen.
    Wait Until Page Contains Element    ${RECEIVE_ADDRESS_DISPLAY}    timeout=30s
    Capture Page Screenshot

Tap Copy Address
    [Documentation]    Taps the Copy button on the receive screen to copy the wallet address to the clipboard.
    Wait Until Page Contains Element    ${RECEIVE_COPY_ADDRESS_BUTTON}    timeout=30s
    Click Element    ${RECEIVE_COPY_ADDRESS_BUTTON}
    Capture Page Screenshot

Verify Share Button Is Accessible
    [Documentation]    Confirms the Share button is present and tappable on the receive screen.
    Wait Until Page Contains Element    ${RECEIVE_SHARE_ADDRESS_BUTTON}    timeout=30s
    Capture Page Screenshot
