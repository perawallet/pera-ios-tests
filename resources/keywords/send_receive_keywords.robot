*** Settings ***
Library    AppiumLibrary
Library    RequestsLibrary
Resource    ../locators/send_receive_locators.robot
Resource    permission_keywords.robot
Library    OperatingSystem
Library    Process
Variables   ../utils_and_variables/variables.py
Resource   ../utils_and_variables/common_vars.robot

*** Keywords ***
Open Send Funds Flow
    [Documentation]    Opens the send funds flow from the main screen
    Wait Until Page Contains Element    ${ACCOUNT_SCREEN}    30s
    Wait Until Page Contains Element    ${SEND_BUTTON}    30s
    Click Element    ${SEND_BUTTON}
    Capture Page Screenshot

Verify Send Flow Elements
    [Documentation]    Verifies all send flow elements are present
    Wait Until Page Contains Element    ${ADDRESS_INPUT}    30s
    Wait Until Page Contains Element    ${CURRENCY_INPUT}    30s
    Wait Until Page Contains Element    ${ASSET_SELECTOR}    30s
    Capture Page Screenshot

Open Receive Funds Flow
    [Documentation]    Opens the receive funds flow from the main screen
    Wait Until Page Contains Element    ${ACCOUNT_SCREEN}    30s
    Wait Until Page Contains Element    ${RECEIVE_BUTTON}    30s
    Click Element    ${RECEIVE_BUTTON}
    Capture Page Screenshot

Verify Receive Flow Elements
    [Documentation]    Verifies all receive flow elements are present
    Wait Until Page Contains Element    ${RECEIVE_QR_CODE}    30s
    Wait Until Page Contains Element    ${RECEIVE_ADDRESS_DISPLAY}    30s
    Wait Until Page Contains Element    ${RECEIVE_COPY_ADDRESS_BUTTON}    30s
    Wait Until Page Contains Element    ${RECEIVE_SHARE_ADDRESS_BUTTON}    30s
    Capture Page Screenshot

Tap QR Scanner Button
    [Documentation]    Taps the QR scanner button in send flow
    Wait Until Page Contains Element    ${ADDRESS_ENTRY_FIELD_QR_BUTTON}    30s
    Click Element    ${ADDRESS_ENTRY_FIELD_QR_BUTTON}
    Handle Permission If Present    camera    5s    # Handle camera permission
    Capture Page Screenshot

Verify QR Scanner Opens
    [Documentation]    Verifies QR scanner interface opens
    Wait Until Page Contains Element    ${QR_SCANNER_VIEW}    30s
    Wait Until Page Contains Element    ${QR_CAMERA_BUTTON}    30s
    Wait Until Page Contains Element    ${QR_GALLERY_BUTTON}    30s
    Capture Page Screenshot

Enter Test Address
    [Arguments]    ${address}=TEST_ADDRESS_12345
    [Documentation]    Enters a test address in the address field
    Wait Until Page Contains Element    ${ADDRESS_INPUT}    30s
    Input Text    ${ADDRESS_INPUT}    ${address}
    Capture Page Screenshot

Enter Amount for Send
    [Arguments]    ${amount}=1.0
    [Documentation]    Enters amount for sending
    Wait Until Page Contains Element    ${CURRENCY_INPUT}    30s
    Input Text    ${CURRENCY_INPUT}    ${amount}
    Capture Page Screenshot

Verify Amount Displayed
    [Arguments]    ${amount}=1.0
    [Documentation]    Verifies amount is displayed correctly
    Wait Until Page Contains    ${amount}    30s
    Capture Page Screenshot

Proceed to Confirmation
    [Documentation]    Proceeds to transaction confirmation
    Wait Until Page Contains Element    ${SEND_CONFIRM_BUTTON}    30s
    Click Element    ${SEND_CONFIRM_BUTTON}
    Capture Page Screenshot

Verify Transaction Details
    [Documentation]    Verifies transaction details on confirmation screen
    Wait Until Page Contains Element    ${TRANSACTION_AMOUNT_FIELD}    30s
    Wait Until Page Contains Element    ${TRANSACTION_CONFIRM_BUTTON}    30s
    Capture Page Screenshot

Confirm Transaction
    [Documentation]    Confirms and sends transaction
    Wait Until Page Contains Element    ${TRANSACTION_CONFIRM_BUTTON}    30s
    Click Element    ${TRANSACTION_CONFIRM_BUTTON}
    Capture Page Screenshot

Verify QR Code Display
    [Documentation]    Verifies QR code is displayed in receive flow
    Wait Until Page Contains Element    ${RECEIVE_QR_CODE}    30s
    Capture Page Screenshot

Verify Wallet Address Visible
    [Documentation]    Verifies wallet address is visible
    Wait Until Page Contains Element    ${RECEIVE_ADDRESS_DISPLAY}    30s
    Capture Page Screenshot

Verify Copy and Share Buttons
    [Documentation]    Verifies copy and share buttons are present
    Wait Until Page Contains Element    ${RECEIVE_COPY_ADDRESS_BUTTON}    30s
    Wait Until Page Contains Element    ${RECEIVE_SHARE_ADDRESS_BUTTON}    30s
    Capture Page Screenshot

Copy Wallet Address
    [Documentation]    Copies wallet address to clipboard
    Wait Until Page Contains Element    ${RECEIVE_COPY_ADDRESS_BUTTON}    30s
    Click Element    ${RECEIVE_COPY_ADDRESS_BUTTON}
    Capture Page Screenshot

Verify Address Copied Success
    [Documentation]    Verifies address was copied successfully
    Wait Until Page Contains    Address copied    30s
    Capture Page Screenshot

Tap Account Selector
    [Documentation]    Taps account selector in receive flow
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    30s
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Capture Page Screenshot

Select Different Account
    [Arguments]    ${account}=Account 2
    [Documentation]    Selects a different account
    Wait Until Page Contains Element    ${ACCOUNT_2}    30s
    Click Element    ${ACCOUNT_2}
    Capture Page Screenshot

Verify QR Code Updates
    [Documentation]    Verifies QR code updates for new account
    Wait Until Page Contains Element    ${RECEIVE_QR_CODE}    30s
    Capture Page Screenshot

Tap Asset Selector
    [Documentation]    Taps asset selector in send flow
    Wait Until Page Contains Element    ${ASSET_SELECTOR}    30s
    Click Element    ${ASSET_SELECTOR}
    Capture Page Screenshot

Select Different Asset
    [Arguments]    ${asset}=USDC
    [Documentation]    Selects a different asset
    Wait Until Page Contains Element    ${USDC_ASSET}    30s
    Click Element    ${USDC_ASSET}
    Capture Page Screenshot

Verify Asset Displayed
    [Arguments]    ${asset}=USDC
    [Documentation]    Verifies selected asset is displayed
    Wait Until Page Contains    ${asset}    30s
    Capture Page Screenshot

Verify Transaction Result
    [Documentation]    Verifies transaction result (success/pending)
    Wait Until Page Contains Element    ${TRANSACTION_SUCCESS}    60s
    Capture Page Screenshot