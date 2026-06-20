*** Settings ***
Documentation    Onboarding screen locators for React Native app

*** Variables ***

# Platform specific native elements
${ALLOW_BUTTON_iOS}    accessibility_id=Allow
${ALLOW_BUTTON_ANDROID}    id=com.android.permissioncontroller:id/permission_allow_button

# Main Onboarding Screen (from Appium inspection)
${CREATE_WALLET_BUTTON}    accessibility_id=onboarding_create_wallet_button_view
${IMPORT_ACCOUNT_BUTTON}    accessibility_id=onboarding_import_account_button_view
${CREATE_WALLET_ANDROID_BUTTON_XPATH}    xpath=//android.view.ViewGroup[@content-desc="onboarding_create_wallet_button_view"]

${RECOVER_A_WALLET_BUTTON}    accessibility_id=import_account_options_recover_wallet_button_view

#${CREATE_WALLET_IOS_BUTTON_XPATH}    xpath=//XCUIElementTypeOther[@name="onboarding_create_wallet_button_view"]
# Import Options Bottom Sheet (from React Native app code)
${IMPORT_OPTIONS_CLOSE_BUTTON}    id=import_options_close_button
# iOS: accessibility_id strategy can miss elements inside bottom sheets; XPath @name/@content-desc is more reliable
${IMPORT_OPTIONS_HD_WALLET_BUTTON}    xpath=//*[@content-desc='import_options_hd_wallet_button' or @name='import_options_hd_wallet_button']
${IMPORT_OPTIONS_ALGO25_BUTTON}    id=import_options_algo25_button
${RECOVER_WALLET_BUTTON}    accessibility_id=import_account_options_recover_wallet_button
${RECOVER_ALGORAND_WALLET_BUTTON}    accessibility_id=import_info_recover_button

# Common Elements (fallback XPath locators)
${WELCOME_TITLE}    xpath=//android.widget.TextView[contains(@text, 'Welcome')]
${NEW_TO_ALGO_TITLE}    xpath=//android.widget.TextView[contains(@text, 'New to Algorand')]
${ALREADY_HAVE_ACCOUNT_TITLE}    xpath=//android.widget.TextView[contains(@text, 'Already have an account')]
${CREATE_WALLET_TEXT}    xpath=//android.widget.TextView[contains(@text, 'Create a new wallet')]
${IMPORT_ACCOUNT_TEXT}    xpath=//android.widget.TextView[contains(@text, 'Import an account')]

# iOS Specific (same testIDs work on iOS)
${CREATE_WALLET_BUTTON_IOS}    id=onboarding_create_wallet_button
${IMPORT_ACCOUNT_BUTTON_IOS}    id=onboarding_import_account_button

# Test Account Name
${TEST_ACCOUNT_NAME}    TestAccount

# Wallet Creation Elements (from React Native app code)
${ACCOUNT_NAME_FIELD}    accessibility_id=name_account_name_input
${FINISH_BUTTON}    accessibility_id=name_account_finish_button
${CONFETTI_ANIMATION}    accessibility_id=confetti_animation

${NOT_NOW_BUTTON}    accessibility_id=Not now


# Wallet Import Elements (fallback)
${IMPORT_A_WALLET_BUTTON_ANDROID}    id=onboarding_import_account_button
${Import_Account_Android}    xpath=//android.widget.TextView[contains(@text, 'Import Account')]
${Recover_Wallet_Android}    xpath=//android.widget.TextView[contains(@text, 'Recover Wallet')]
${Recover_ALGO25_Android}    xpath=//android.widget.TextView[contains(@text, 'ALGO25')]

# Import Account Word Inputs (for 24-word mnemonic)
${IMPORT_ACCOUNT_WORD_INPUT_0}    accessibility_id=import_account_word_input_0
${IMPORT_ACCOUNT_WORD_INPUT_1}    accessibility_id=import_account_word_input_1
${IMPORT_ACCOUNT_WORD_INPUT_2}    accessibility_id=import_account_word_input_2
${IMPORT_ACCOUNT_WORD_INPUT_3}    accessibility_id=import_account_word_input_3
${IMPORT_ACCOUNT_WORD_INPUT_4}    accessibility_id=import_account_word_input_4
${IMPORT_ACCOUNT_WORD_INPUT_5}    accessibility_id=import_account_word_input_5
${IMPORT_ACCOUNT_WORD_INPUT_6}    accessibility_id=import_account_word_input_6
${IMPORT_ACCOUNT_WORD_INPUT_7}    accessibility_id=import_account_word_input_7
${IMPORT_ACCOUNT_WORD_INPUT_8}    accessibility_id=import_account_word_input_8
${IMPORT_ACCOUNT_WORD_INPUT_9}    accessibility_id=import_account_word_input_9
${IMPORT_ACCOUNT_WORD_INPUT_10}    accessibility_id=import_account_word_input_10
${IMPORT_ACCOUNT_WORD_INPUT_11}    accessibility_id=import_account_word_input_11
${IMPORT_ACCOUNT_WORD_INPUT_12}    accessibility_id=import_account_word_input_12
${IMPORT_ACCOUNT_WORD_INPUT_13}    accessibility_id=import_account_word_input_13
${IMPORT_ACCOUNT_WORD_INPUT_14}    accessibility_id=import_account_word_input_14
${IMPORT_ACCOUNT_WORD_INPUT_15}    accessibility_id=import_account_word_input_15
${IMPORT_ACCOUNT_WORD_INPUT_16}    accessibility_id=import_account_word_input_16
${IMPORT_ACCOUNT_WORD_INPUT_17}    accessibility_id=import_account_word_input_17
${IMPORT_ACCOUNT_WORD_INPUT_18}    accessibility_id=import_account_word_input_18
${IMPORT_ACCOUNT_WORD_INPUT_19}    accessibility_id=import_account_word_input_19
${IMPORT_ACCOUNT_WORD_INPUT_20}    accessibility_id=import_account_word_input_20
${IMPORT_ACCOUNT_WORD_INPUT_21}    accessibility_id=import_account_word_input_21
${IMPORT_ACCOUNT_WORD_INPUT_22}    accessibility_id=import_account_word_input_22
${IMPORT_ACCOUNT_WORD_INPUT_23}    accessibility_id=import_account_word_input_23

@{MNEMONIC_INPUT_FIELDS}
...    ${IMPORT_ACCOUNT_WORD_INPUT_0}
...    ${IMPORT_ACCOUNT_WORD_INPUT_1}
...    ${IMPORT_ACCOUNT_WORD_INPUT_2}
...    ${IMPORT_ACCOUNT_WORD_INPUT_3}
...    ${IMPORT_ACCOUNT_WORD_INPUT_4}
...    ${IMPORT_ACCOUNT_WORD_INPUT_5}
...    ${IMPORT_ACCOUNT_WORD_INPUT_6}
...    ${IMPORT_ACCOUNT_WORD_INPUT_7}
...    ${IMPORT_ACCOUNT_WORD_INPUT_8}
...    ${IMPORT_ACCOUNT_WORD_INPUT_9}
...    ${IMPORT_ACCOUNT_WORD_INPUT_10}
...    ${IMPORT_ACCOUNT_WORD_INPUT_11}
...    ${IMPORT_ACCOUNT_WORD_INPUT_12}
...    ${IMPORT_ACCOUNT_WORD_INPUT_13}
...    ${IMPORT_ACCOUNT_WORD_INPUT_14}
...    ${IMPORT_ACCOUNT_WORD_INPUT_15}
...    ${IMPORT_ACCOUNT_WORD_INPUT_16}
...    ${IMPORT_ACCOUNT_WORD_INPUT_17}
...    ${IMPORT_ACCOUNT_WORD_INPUT_18}
...    ${IMPORT_ACCOUNT_WORD_INPUT_19}
...    ${IMPORT_ACCOUNT_WORD_INPUT_20}
...    ${IMPORT_ACCOUNT_WORD_INPUT_21}
...    ${IMPORT_ACCOUNT_WORD_INPUT_22}
...    ${IMPORT_ACCOUNT_WORD_INPUT_23}

# Import Flow Buttons
${IMPORT_ACCOUNT_IMPORT_BUTTON}    accessibility_id=import_account_import_button
${IMPORT_SELECT_ADDRESSES_CONTINUE_BUTTON}    accessibility_id=import_select_addresses_continue_button

# Passphrase Entry Elements (fallback)
${Enter_Recovery_Passphrase1_Android}    xpath=//android.widget.EditText
${Recover_Button_After_Passphrase_Android}    xpath=//android.widget.Button[contains(@text, 'Recover')]

# Rekeyed Account Elements (fallback)
${REKEYED_ADDRESS_SCREEN}    xpath=//android.view.View[contains(@content-desc, 'rekeyed')]
${Choose_ReKeyed_Account_Android}    xpath=//android.widget.TextView[contains(@text, 'Choose Account')]
${Add_ReKeyed_Account_Android}    xpath=//android.widget.Button[contains(@text, 'Add Account')]

# Existing Wallet Elements (fallback)
${EXISTING_WALLET_INDICATOR}    xpath=//android.widget.TextView[contains(@text, 'Existing Wallet')]
${PLUS_BUTTON}    xpath=//android.widget.Button[contains(@content-desc, 'plus')]

# Error Elements (fallback)
${ERROR_MESSAGE_INVALID_PASSPHRASE}    xpath=//android.widget.TextView[contains(@text, 'Invalid')]
${ERROR_MESSAGE_PASSPHRASE_MISMATCH}    xpath=//android.widget.TextView[contains(@text, 'mismatch')]

# Home screen elements
${ACCOUNT_SELECTION_BUTTON}    accessibility_id=account_selection_button

# Add account elements
${PLUS_BUTTON_ON_ADD_ACCOUNT}    accessibility_id=account_menu_add_account_button

${ADD_ACCOUNT_BUTTON}    accessibility_id=add_account_add_button_view

# Import Option Elements

${IMPORT_ACCOUNT_OPTIONS_RECOVER_QR_BUTTON_TEXT}    accessibility_id=import_account_options_recover_qr_button_view
${IMPORT_ACCOUNT_OPTIONS_PAIR_LEDGER_BUTTON_TEXT}    accessibility_id=import_account_options_pair_ledger_button_view
${IMPORT_ACCOUNT_OPTIONS_PAIR_LEDGER_USB_BUTTON_TEXT}    accessibility_id=import_account_options_pair_ledger_usb_button_view
${IMPORT_ACCOUNT_OPTIONS_PERA_WEB_BUTTON_TEXT}    accessibility_id=import_account_options_pera_web_button_view
${IMPORT_ACCOUNT_OPTIONS_ASB_BUTTON_VIEW}    accessibility_id=import_account_options_asb_button_view

# Rekeyed Accounts Found Screen Elements
${IMPORT_REKEYED_ADDRESSES_CONTINUE_BUTTON}    accessibility_id=import_rekeyed_addresses_continue_button
${IMPORT_REKEYED_ADDRESSES_ITEM_CHECKBOX}    accessibility_id=import_rekeyed_addresses_item_checkbox_HYGA2IG2JMF273PAGFHSM3AC3DJV2XZK62RKEUVCVAYJYQMN7GDT72WTYI
${RESCAN_REKEYED_SELECT_ALL_CHECKBOX}    accessibility_id=rescan-rekeyed-select-all-checkbox
${RESCAN_REKEYED_ROW_CHECKBOX}    accessibility_id=rescan-rekeyed-row-checkbox-