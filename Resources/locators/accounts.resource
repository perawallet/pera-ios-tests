*** Settings ***
Documentation     Locators for the Accounts feature — iOS. Mirrors the Android accounts suite. On iOS
...               raw testIDs surface directly as accessibility_id (unlike Android, where icon/container
...               testIDs are resource-id only), so the switcher/menu icons use accessibility_id here.
...               Account CRUD is mostly gorhom bottom-sheet content over Home — dismiss via backdrop.
Library           AppiumLibrary

*** Variables ***
# --- Account detail (Home) ---
${ACC_SELECTION_BUTTON}           accessibility_id=account_selection_button
${ACC_HOME_TAB}                   xpath=//XCUIElementTypeButton[@name="Home" or @label="Home"]
${ACC_MORE_BUTTON}                accessibility_id=more_button
${ACC_RECEIVE_BUTTON}             accessibility_id=receive_button

# --- Account switcher / list (bottom sheet) ---
${ACC_MENU_ADD_BUTTON}            accessibility_id=account_menu_add_account_button
${ACC_MENU_SEARCH_BUTTON}         accessibility_id=account_menu_search_button
${ACC_MENU_CLOSE_BUTTON}          accessibility_id=account_menu_close_button

# --- Add-account options screen ---
${ACC_ADD_SEE_OTHER_BUTTON}       accessibility_id=add_account_see_other_options_button
${ACC_ADD_CLOSE_BUTTON}           accessibility_id=add_account_close_button

# --- Account-options sheet (more_button) ---
${ACC_TYPE_INFO_BUTTON}           accessibility_id=account-type-info-button
# Option rows have NO testID (app blocker) -> tapped by exact label text (en). See needs-accounts-testids.
${ACC_OPT_REMOVE_LABEL}           xpath=//*[@name='Remove Account' or @label='Remove Account']
${ACC_REMOVE_CONFIRM_BUTTON}      accessibility_id=remove_account_confirm_button
${ACC_REMOVE_CONTINUE_LABEL}      xpath=//*[@name='Continue' or @label='Continue']

# --- Receive QR (shared with send/receive) ---
${ACC_RECEIVE_COPY_ADDRESS}       accessibility_id=receive_copy_address_button
${ACC_RECEIVE_SHARE_ADDRESS}      accessibility_id=receive_share_address_button

# --- Menu tab (tabBarButtonTestID='tab_menu_button' on iOS) ---
${ACC_MENU_TAB}                   accessibility_id=tab_menu_button
${ACC_MENU_SETTINGS_BUTTON}       accessibility_id=menu_settings_button
${ACC_MENU_STAKING_BUTTON}        accessibility_id=menu_staking_button
${ACC_MENU_CONTACTS_BUTTON}       accessibility_id=menu_contacts_button
${ACC_SETTINGS_SECURITY_ITEM}     accessibility_id=settings_item_security

# --- Bottom-sheet dismissal / PIN ---
${ACC_BOTTOM_SHEET_BACKDROP}      xpath=//*[@label='Bottom sheet backdrop' or @name='Bottom sheet backdrop']
${ACC_PIN_NOT_NOW}                accessibility_id=pin_security_prompt_not_now_button
