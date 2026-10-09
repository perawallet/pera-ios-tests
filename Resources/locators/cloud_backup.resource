*** Settings ***
Documentation       Locators for Cloud Backup (PERA-5849).
...
...                 Cloud Backup is the SECOND of the two backup features and the one that can
...                 actually be automated. It is gated on enable_cloud_backup, which defaults off -
...                 see Resources/keywords/feature_flags.resource for the on-device unlock.
...
...                 Unlike the red passphrase-reminder banner, Cloud Backup needs NO funded account:
...                 confirmed in product (Eric, 2026-10-07: "for cloud backup it makes no difference
...                 if an account has funds or not") and on device.
...
...                 Entry: Settings -> Cloud Backup (the row only renders when the flag is on).
...
...                 iOS: testID maps to accessibilityIdentifier, read as @name. NOT VALIDATED ON
...                 DEVICE - iOS runs are blocked on PERA-4851 and the enterprise-signing blocker.


*** Variables ***
# Entry + intro
${CB_SETTINGS_ROW}          xpath=//*[@text='Cloud Backup']
${CB_INTRO_SCREEN}          accessibility_id=cloud_backup_intro_screen
${CB_INTRO_STEPS}           accessibility_id=cloud_backup_intro_steps
${CB_INTRO_CONTINUE}        accessibility_id=cloud_backup_intro_continue_button

# Choose set-up or restore
${CB_SCREEN}                accessibility_id=cloud_backup_screen
${CB_SETUP_OPTION}          accessibility_id=cloud_backup_setup_option
${CB_RESTORE_OPTION}        accessibility_id=cloud_backup_restore_option

# Set-up: the generated encryption passphrase
${CB_SETUP_SCREEN}          accessibility_id=cloud_backup_setup_screen
${CB_SETUP_CHECKBOX}        accessibility_id=cloud_backup_setup_checkbox
${CB_SETUP_PROCEED}         accessibility_id=cloud_backup_setup_proceed_button
${CB_CLOSE_BUTTON}          accessibility_id=cloud_backup_close_button

# Verify quiz - same shape as the passphrase quiz: item labelled "Select word #N",
# each option carrying its own word in the id.
${CB_VERIFY_SCREEN}         accessibility_id=cloud_backup_verify_screen
${CB_VERIFY_ITEM_ANY}       xpath=//*[starts-with(@name,'cloud_backup_verify_item_') and not(contains(@name,'_option_'))]
${CB_VERIFY_PROCEED}        accessibility_id=cloud_backup_verify_proceed_button

# Leave-setup confirmation
${CB_LEAVE_SHEET}           accessibility_id=cloud_backup_leave_setup_sheet
${CB_LEAVE_CANCEL}          accessibility_id=cloud_backup_leave_setup_cancel
${CB_LEAVE_CONFIRM}         accessibility_id=cloud_backup_leave_setup_confirm

# Selection screens
${CB_ACCOUNTS_SCREEN}       accessibility_id=cloud_backup_accounts_screen
${CB_CONTACTS_SCREEN}       accessibility_id=cloud_backup_contacts_screen
${CB_PASSKEYS_SCREEN}       accessibility_id=cloud_backup_passkeys_screen

# Overview
${CB_OVERVIEW_SCREEN}       accessibility_id=cloud_backup_overview_screen
${CB_OVERVIEW_ACCOUNTS}     accessibility_id=cloud_backup_overview_accounts
${CB_STORE_KEY_SCREEN}      accessibility_id=cloud_backup_store_encryption_key_screen
${CB_STORE_KEY_ENABLE}      accessibility_id=cloud_backup_store_encryption_key_enable_button
${CB_STORE_KEY_CHECKBOX}    accessibility_id=cloud_backup_store_encryption_key_checkbox
