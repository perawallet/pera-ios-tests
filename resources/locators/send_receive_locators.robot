*** Settings ***
Library    AppiumLibrary

*** Variables ***

# Platform specific native elements
${ALLOW_BUTTON_iOS}    accessibility_id=Allow
${ALLOW_BUTTON_ANDROID}    id=com.android.permissioncontroller:id/permission_allow_button
${CAMERA_PERMISSION_ALLOW_BUTTON_iOS}    accessibility_id=OK
${CAMERA_PERMISSION_ALLOW_BUTTON_ANDROID}    id=com.android.permissioncontroller:id/permission_allow_button
${PHOTOS_PERMISSION_ALLOW_BUTTON_iOS}    accessibility_id=OK
${PHOTOS_PERMISSION_ALLOW_BUTTON_ANDROID}    id=com.android.permissioncontroller:id/permission_allow_button

# Core Navigation Elements
${ACCOUNT_SCREEN}    accessibility_id=account_screen
${BUTTON_PANEL}    accessibility_id=button_panel
${SEND_BUTTON}    accessibility_id=send_button
${RECEIVE_BUTTON}    accessibility_id=receive_button

# Send Flow Elements
${ADDRESS_INPUT}    accessibility_id=address_input
${ADDRESS_ENTRY_FIELD_INPUT}    accessibility_id=address_entry_field_input
${ADDRESS_ENTRY_FIELD_QR_BUTTON}    accessibility_id=address_entry_field_qr_button
${CURRENCY_INPUT}    accessibility_id=amount_input
${ASSET_SELECTOR}    accessibility_id=asset_selector
${FIRST_ASSET_OPTION}    accessibility_id=first_asset_option
${SEND_CONFIRM_BUTTON}    accessibility_id=send_confirm_button

# Receive Flow Elements
${ACCOUNT_SELECTION_BUTTON}    accessibility_id=account_selection_button
${ACCOUNT_1}    accessibility_id=account-Account 1
${ACCOUNT_2}    accessibility_id=account-Account 2
${ACCOUNT_3}    accessibility_id=account-Account 3
${RECEIVE_QR_CODE}    accessibility_id=receive_qr_code
${RECEIVE_ADDRESS_DISPLAY}    accessibility_id=receive_address_display
${RECEIVE_COPY_ADDRESS_BUTTON}    accessibility_id=receive_copy_address_button
${RECEIVE_SHARE_ADDRESS_BUTTON}    accessibility_id=receive_share_address_button

# QR Scanner Elements
${QR_SCANNER_VIEW}    accessibility_id=qr_scanner_view
${QR_CAMERA_BUTTON}    accessibility_id=qr_camera_button
${QR_GALLERY_BUTTON}    accessibility_id=qr_gallery_button

# Asset Selection Elements
${ASSET_LIST}    accessibility_id=asset_list
${ALGO_ASSET}    accessibility_id=asset-ALGO
${USDC_ASSET}    accessibility_id=asset-USDC
${USDT_ASSET}    accessibility_id=asset-USDT

# Transaction Elements
${TRANSACTION_AMOUNT_FIELD}    accessibility_id=transaction_amount_field
${TRANSACTION_NOTE_FIELD}    accessibility_id=transaction_note_field
${TRANSACTION_SEND_BUTTON}    accessibility_id=transaction_send_button
${TRANSACTION_CONFIRM_BUTTON}    accessibility_id=transaction_confirm_button

# Error/Validation Elements
${ERROR_MESSAGE}    accessibility_id=error_message
${INSUFFICIENT_BALANCE_ERROR}    accessibility_id=insufficient_balance_error
${INVALID_ADDRESS_ERROR}    accessibility_id=invalid_address_error
${INVALID_AMOUNT_ERROR}    accessibility_id=invalid_amount_error

# Success Elements
${TRANSACTION_SUCCESS}    accessibility_id=transaction_success
${TRANSACTION_PENDING}    accessibility_id=transaction_pending
${BACK_TO_HOME_BUTTON}    accessibility_id=back_to_home_button



${TEST_RECIPIENT_ADDRESS}    X2F7OS3PEQ3KCCYVGF7D3YQD6K2EJZJW5G5V
${TEST_AMOUNT}               1.5
${TEST_TIMEOUT}              10s
 
# Cross-Platform Locators
${AMOUNT_INPUT}           accessibility_id=amount_input
${ASSET_ALGO}            accessibility_id=asset-ALGO
${ASSET_USDC}            accessibility_id=asset-USDC