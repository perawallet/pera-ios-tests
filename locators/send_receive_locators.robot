*** Settings ***
Library    AppiumLibrary

*** Variables ***

# ─── Home Screen Action Buttons ────────────────────────────────────────────────
${ACCOUNT_SCREEN}                        accessibility_id=account_screen
${BUTTON_PANEL}                          accessibility_id=button_panel
${SEND_BUTTON}                           accessibility_id=send_button
${RECEIVE_BUTTON}                        accessibility_id=receive_button

# ─── Send Screen ────────────────────────────────────────────────────────────────
${SEND_SCREEN}                           accessibility_id=send_screen
${ADDRESS_INPUT}                         accessibility_id=address_input
${QR_SCAN_BUTTON}                        accessibility_id=qr_scan_button
${ADDRESS_PASTE_BUTTON}                  accessibility_id=address_paste_button
${CURRENCY_INPUT}                        accessibility_id=amount_input
${SEND_MAX_BUTTON}                       accessibility_id=send_max_button
${ASSET_SELECTOR}                        accessibility_id=asset_selector
${SEND_NOTE_FIELD}                       accessibility_id=send_note_field
${SEND_CONFIRM_BUTTON}                   accessibility_id=send_confirm_button

# ─── Asset Selection ────────────────────────────────────────────────────────────
${ASSET_LIST}                            accessibility_id=asset_list
${ASSET_SEARCH_INPUT}                    accessibility_id=asset_search_input
${ALGO_ASSET}                            accessibility_id=asset-ALGO

# ─── Send Confirmation Screen ───────────────────────────────────────────────────
${TRANSACTION_AMOUNT_FIELD}              accessibility_id=transaction_amount_field
${TRANSACTION_NOTE_FIELD}                accessibility_id=transaction_note_field
${TRANSACTION_SEND_BUTTON}               accessibility_id=transaction_send_button
${TRANSACTION_CONFIRM_BUTTON}            accessibility_id=transaction_confirm_button

# ─── QR Scanner ─────────────────────────────────────────────────────────────────
${QR_SCANNER_VIEW}                       accessibility_id=qr_scanner_view
${QR_PERMISSION_ALLOW_BUTTON}            xpath=//XCUIElementTypeButton[@name="Allow"]
${QR_PERMISSION_DENY_BUTTON}             xpath=//XCUIElementTypeButton[@name="Don't Allow"]

# ─── Receive Screen ─────────────────────────────────────────────────────────────
${RECEIVE_SCREEN}                        accessibility_id=receive_screen
${RECEIVE_ACCOUNT_PICKER}                accessibility_id=receive_account_picker
${RECEIVE_QR_CODE}                       accessibility_id=receive_qr_code
${RECEIVE_ADDRESS_DISPLAY}               accessibility_id=receive_address_display
${RECEIVE_COPY_ADDRESS_BUTTON}           accessibility_id=receive_copy_address_button
${RECEIVE_SHARE_ADDRESS_BUTTON}          accessibility_id=receive_share_address_button

# ─── Validation & Error Elements ───────────────────────────────────────────────
${INVALID_ADDRESS_ERROR}                 accessibility_id=invalid_address_error
${INSUFFICIENT_BALANCE_ERROR}            accessibility_id=insufficient_balance_error
${AMOUNT_VALIDATION_ERROR}               accessibility_id=amount_validation_error
${ERROR_MESSAGE}                         accessibility_id=error_message

# ─── Navigation ─────────────────────────────────────────────────────────────────
${BACK_BUTTON}                           accessibility_id=icon back
${CLOSE_BUTTON}                          accessibility_id=close_button
