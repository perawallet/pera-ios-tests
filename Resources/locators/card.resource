*** Settings ***
Library     AppiumLibrary


*** Variables ***
# Pera Card locators — iOS. A React Native testID becomes the iOS accessibilityIdentifier, which
# accessibility_id matches directly, so iOS keeps the plain accessibility_id strategy (unlike the
# Android repo, where the same testIDs land on resource-id with empty content-desc).
#
# TIER 1 ONLY (backend-free): activation entry, intro, sign-in/forgot entry + validation, and the
# onboarding email entry. Dashboard, money and deeper onboarding locators need a Baanx sandbox
# session and are not here yet — see the Pera Card plan in the Android repo docs.

# Activation entry — inside the account switcher (shown only when enable_pera_card is on)
${CARD_ACTIVATE_BUTTON}             accessibility_id=pera_card_activate_button
${CARD_CONNECTED_ROW}               accessibility_id=pera_card_connected_row

# Intro (no screen-root testID ships yet — the create button is the reliable sentinel)
${CARD_INTRO_CREATE_BUTTON}         accessibility_id=pera_card_intro_create_button
${CARD_INTRO_LOGIN_BUTTON}          accessibility_id=pera_card_intro_login_button
${CARD_INTRO_LEARN_MORE}            accessibility_id=pera_card_intro_learn_more

# Sign-in
${CARD_SIGN_IN_SCREEN}              accessibility_id=card-sign-in
${CARD_SIGN_IN_EMAIL}               accessibility_id=card-sign-in-email-input
${CARD_SIGN_IN_PASSWORD}            accessibility_id=card-sign-in-password-input
${CARD_SIGN_IN_FORGOT}              accessibility_id=card-sign-in-forgot-password
${CARD_SIGN_IN_SUBMIT}              accessibility_id=card-sign-in-submit

# Forgot password
${CARD_FORGOT_SCREEN}               accessibility_id=card-forgot-password
${CARD_FORGOT_EMAIL}                accessibility_id=card-forgot-password-email-input
${CARD_FORGOT_SUBMIT}               accessibility_id=card-forgot-password-submit

# Onboarding — email entry (first onboarding screen; deeper screens need backend)
${CARD_ONB_EMAIL_INPUT}             accessibility_id=card-onboarding-email-input
${CARD_ONB_COUNTRY_FIELD}           accessibility_id=card-onboarding-country-field
${CARD_ONB_EMAIL_CONFIRM}           accessibility_id=card-onboarding-email-confirm

# Test data
${CARD_TEST_EMAIL}                  qa.peracard@example.com

# ============================================================================
# TIER 3 — money flows (dashboard -> add funds / withdraw / wallet balance).
# Only run with an authenticated Baanx sandbox card (the dashboard is session-
# guarded), so the suite SKIPS without one. Cases assert disabled / empty states
# and displayed values ONLY — they never tap a deposit / withdraw / confirm / claim
# control, because each moves real funds to or from the card escrow (NOT a
# KQB4<->46BWX send). Some values reference testIDs still in the app testID PR.
# ============================================================================

# Dashboard entry + action buttons
${CARD_DASH_SCREEN}                 accessibility_id=pera_card_account_screen
${CARD_DASH_ADD_FUNDS}              accessibility_id=pera_card_add_funds_button
${CARD_DASH_WITHDRAW}               accessibility_id=pera_card_withdraw_button
${CARD_DASH_REWARDS_ROW}            accessibility_id=pera_card_rewards_row
${CARD_DASH_SHOW_ALL_TX}            accessibility_id=pera_card_show_all_transactions

# Add Funds
${CARD_ADD_FUNDS_SCREEN}            accessibility_id=card-add-funds
${CARD_ADD_FUNDS_AMOUNT}            accessibility_id=card-add-funds-amount
${CARD_ADD_FUNDS_ASSET_SEL}         accessibility_id=card-add-funds-asset-selector
${CARD_ADD_FUNDS_RATE}              accessibility_id=card-add-funds-rate
${CARD_ADD_FUNDS_DEPOSIT_BTN}       accessibility_id=card_add_funds_deposit_button

# Confirm Swap (value testIDs land with the app testID PR)
${CARD_SWAP_SCREEN}                 accessibility_id=card-confirm-swap
${CARD_SWAP_PAY}                    accessibility_id=card-confirm-swap-pay
${CARD_SWAP_RECEIVE}                accessibility_id=card-confirm-swap-receive
${CARD_SWAP_PERA_FEE}               accessibility_id=card-confirm-swap-pera-fee
${CARD_SWAP_CONFIRM_BTN}            accessibility_id=card_confirm_swap_button

# Withdraw + its confirmation sheet
${CARD_WD_TO_ACCOUNT}               accessibility_id=card-withdraw-to-account
${CARD_WD_AMOUNT}                   accessibility_id=card-withdraw-amount
${CARD_WD_PENDING_HINT}             accessibility_id=card-withdraw-pending-hint
${CARD_WD_BUTTON}                   accessibility_id=card_withdraw_button
${CARD_WD_CONFIRM_SHEET}            accessibility_id=card_withdraw_confirmation_sheet
${CARD_WD_CONFIRM_BTN}              accessibility_id=card_withdraw_confirm_button
${CARD_WD_CLOSE_BTN}                accessibility_id=card_withdraw_close_button

# Withdraw status
${CARD_WD_STATUS_SCREEN}            accessibility_id=card-withdraw-status
${CARD_WD_STATUS_AMOUNT}            accessibility_id=card-withdraw-status-amount
${CARD_WD_STATUS_NONE}              accessibility_id=card-withdraw-status-none

# Wallet balance (rewards / refunds)
${CARD_WALLET_AMOUNT}               accessibility_id=card-wallet-balance-amount
${CARD_WALLET_CLAIM_CTA}            accessibility_id=card-wallet-balance-claim-cta

# Shared NumberPad (the only amount entry in every card money flow)
${NUMPAD_1}                         accessibility_id=numpad_key_1
${NUMPAD_0}                         accessibility_id=numpad_key_0
${NUMPAD_DELETE}                    accessibility_id=numpad_key_delete

# ---- Tier 3 dashboard / card management (read-only asserts; never freeze/report-confirm) ----
${CARD_DASH_MORE}                   accessibility_id=pera_card_account_more_button
# The card Overview/Details tabs have no testID yet (PWTabView doesn't thread
# one — app infra TODO), so fall back to the visible tab label.
${CARD_TAB_OVERVIEW}                xpath=//*[@name='pera_card_tab_overview' or @name='Overview' or @label='Overview']
${CARD_TAB_DETAILS}                 xpath=//*[@name='pera_card_tab_details' or @name='Card Details' or @label='Card Details']
${CARD_REVEAL_BTN}                  accessibility_id=pera_card_reveal_button
${CARD_FUNDING_ACCOUNT_ROW}         accessibility_id=pera_card_funding_account_row
${CARD_ACCOUNTS_DETAILS_ROW}        accessibility_id=pera_card_accounts_details_row
${CARD_SET_PIN_ROW}                 accessibility_id=pera_card_set_pin_row
${CARD_FREEZE_ROW}                  accessibility_id=pera_card_freeze_row
${CARD_REPORT_LOST_ROW}             accessibility_id=pera_card_report_lost_row
${CARD_REPORT_SUSPICIOUS_ROW}       accessibility_id=pera_card_report_suspicious_row
${CARD_ACCOUNT_DETAILS_SHEET}       accessibility_id=card_account_details_sheet
${CARD_TX_SCREEN}                   accessibility_id=card_transactions_screen
${CARD_TX_EMPTY}                    accessibility_id=card_transactions_empty
