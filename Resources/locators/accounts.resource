*** Settings ***
Documentation       Locators for the Accounts feature — iOS. Mirrors the Android accounts suite. On iOS
...                 raw testIDs surface directly as accessibility_id (unlike Android, where icon/container
...                 testIDs are resource-id only), so the switcher/menu icons use accessibility_id here.
...                 Account CRUD is mostly gorhom bottom-sheet content over Home — dismiss via backdrop.

Library             AppiumLibrary


*** Variables ***
# --- Account detail (Home) ---
${ACC_SELECTION_BUTTON}             accessibility_id=account_selection_button
${ACC_HOME_TAB}                     xpath=//XCUIElementTypeButton[@name="Home" or @label="Home"]
${ACC_MORE_BUTTON}                  accessibility_id=more_button
${ACC_RECEIVE_BUTTON}               accessibility_id=receive_button
# Receive now opens on a chain picker whenever needsChainSelection holds
# (options.length > 1 || any option not enabled) - true for a Universal wallet that
# merely lists an EVM chain. Pinned to Algorand by chain id, never the first row.
${ACC_RECEIVE_CHAIN_ALGORAND}       accessibility_id=receive_chain_row_algorand

# --- Account switcher / list (bottom sheet) ---
${ACC_MENU_ADD_BUTTON}              accessibility_id=account_menu_add_account_button
# The switcher became a drawer, so the search control is account_drawer_search_button there; the
# older account_menu_search_button still exists on the sheet AccountSelection and the card funding
# picker use. Match either, as the Android harness already does, so this does not depend on which
# surface the build opens.
${ACC_MENU_SEARCH_BUTTON}           xpath=//*[@name='account_drawer_search_button' or @name='account_menu_search_button']
${ACC_MENU_CLOSE_BUTTON}            accessibility_id=account_menu_close_button

# --- Add-account options screen ---
${ACC_ADD_SEE_OTHER_BUTTON}         accessibility_id=add_account_see_other_options_button
${ACC_ADD_CLOSE_BUTTON}             accessibility_id=add_account_close_button

# --- Account-options sheet (more_button) ---
${ACC_TYPE_INFO_BUTTON}             accessibility_id=account-type-info-button
# Option rows have NO testID (app blocker) -> tapped by exact label text (en). See needs-accounts-testids.
${ACC_OPT_REMOVE_LABEL}             xpath=//*[@name='Remove Account' or @label='Remove Account']
${ACC_REMOVE_CONFIRM_BUTTON}        accessibility_id=remove_account_confirm_button
# --- Account-options ROWS (PERA-4686 testIDs → accessibility_id on iOS) ---
${ACC_OPT_REMOVE}                   accessibility_id=account_option_remove-account
${ACC_OPT_RENAME}                   accessibility_id=account_option_rename-account
${ACC_OPT_VIEW_PASSPHRASE}          accessibility_id=account_option_view-passphrase
${ACC_OPT_COPY_ADDRESS}             accessibility_id=account_option_copy-address
# The #2175 redesign made copy per-network (account_network_<chain>_copy) and dropped the generic
# copy-address option, so it is no longer the sheet's always-present row. The header title is, and
# it is what the app's own account-options-networks integration spec anchors on.
${ACC_OPT_HEADER}                   accessibility_id=account_options_header-title
# --- Rename sheet (PERA-4686) ---
${ACC_RENAME_INPUT}                 accessibility_id=rename_account_input
${ACC_RENAME_SAVE}                  accessibility_id=rename_account_save_button
# --- View-passphrase flow (existing app testIDs) ---
${ACC_PASSPHRASE_ACK_REVEAL}        accessibility_id=passphrase_acknowledge_bottom_sheet_reveal
${ACC_PASSPHRASE_ACK_CANCEL}        accessibility_id=passphrase_acknowledge_bottom_sheet_cancel
${ACC_PASSPHRASE_ACK_ROW0}          accessibility_id=passphrase_acknowledge_bottom_sheet_row_0
${ACC_PASSPHRASE_ACK_ROW1}          accessibility_id=passphrase_acknowledge_bottom_sheet_row_1
${ACC_PASSPHRASE_ACK_ROW2}          accessibility_id=passphrase_acknowledge_bottom_sheet_row_2
${ACC_PASSPHRASE_ACK_ROW3}          accessibility_id=passphrase_acknowledge_bottom_sheet_row_3
${ACC_PASSPHRASE_GRID}              accessibility_id=view_passphrase_bottom_sheet_grid
${ACC_PASSPHRASE_SHEET}             accessibility_id=view_passphrase_bottom_sheet
${ACC_RENAME_NEW_NAME}              E2E Renamed
${ACC_REMOVE_CONTINUE_LABEL}        xpath=//*[@name='Yes, continue' or @label='Yes, continue']
${ACC_REMOVE_CANCEL_LABEL}          xpath=//*[@name='No, keep account' or @label='No, keep account' or @name='Cancel' or @label='Cancel']
# --- Phase-2 (PERA-4686) NEW testIDs: switcher-row select + remove-execute + add-account create ---
${ACC_SWITCHER_ROW_ANY}             xpath=//*[starts-with(@name,'account_switcher_row_') or starts-with(@label,'account_switcher_row_')]
${ACC_REMOVE_CANCEL_BUTTON}         accessibility_id=remove_account_cancel_button
${ACC_REMOVE_BACKUP_CONTINUE}       accessibility_id=remove_account_backup_continue_button
${ACC_REMOVE_BACKUP_CANCEL}         accessibility_id=remove_account_backup_cancel_button
${ACC_ADD_ADD_BUTTON}               accessibility_id=add_account_add_button
${ACC_ADD_OPTIONS_BUTTON}           accessibility_id=add_account_options_multichain_button
${ACC_NAME_FINISH_BUTTON}           accessibility_id=name_account_finish_button

# --- Receive QR (shared with send/receive) ---
${ACC_RECEIVE_COPY_ADDRESS}         accessibility_id=receive_copy_address_button
${ACC_RECEIVE_SHARE_ADDRESS}        accessibility_id=receive_share_address_button

# --- Menu tab (tabBarButtonTestID='tab_menu_button' on iOS) ---
${ACC_MENU_TAB}                     accessibility_id=tab_menu_button
${ACC_MENU_SETTINGS_BUTTON}         accessibility_id=menu_settings_button
${ACC_MENU_STAKING_BUTTON}          accessibility_id=menu_staking_button
${ACC_MENU_CONTACTS_BUTTON}         accessibility_id=menu_contacts_button
${ACC_SETTINGS_SECURITY_ITEM}       accessibility_id=settings_item_security

# --- Bottom-sheet dismissal / PIN ---
${ACC_BOTTOM_SHEET_BACKDROP}        xpath=//*[@label='Bottom sheet backdrop' or @name='Bottom sheet backdrop']
${ACC_PIN_NOT_NOW}                  accessibility_id=pin_security_prompt_not_now_button
