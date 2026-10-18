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
# The row's own testID, not its label. @text is an ANDROID attribute - iOS exposes a label as
# @name or @label - so the text match could never have matched here, and it would also break
# on any localisation. settings_item_cloud_backup is on the row and was visible in a device dump.
${CB_SETTINGS_ROW}                      accessibility_id=settings_item_cloud_backup
${CB_INTRO_SCREEN}                      accessibility_id=cloud_backup_intro_screen
${CB_INTRO_STEPS}                       accessibility_id=cloud_backup_intro_steps
${CB_INTRO_CONTINUE}                    accessibility_id=cloud_backup_intro_continue_button

# Choose set-up or restore
${CB_SCREEN}                            accessibility_id=cloud_backup_screen
${CB_SETUP_OPTION}                      accessibility_id=cloud_backup_setup_option
${CB_RESTORE_OPTION}                    accessibility_id=cloud_backup_restore_option

# Set-up: the generated encryption passphrase
${CB_SETUP_SCREEN}                      accessibility_id=cloud_backup_setup_screen
${CB_SETUP_CHECKBOX}                    accessibility_id=cloud_backup_setup_checkbox
${CB_SETUP_PROCEED}                     accessibility_id=cloud_backup_setup_proceed_button
${CB_CLOSE_BUTTON}                      accessibility_id=cloud_backup_close_button

# Verify quiz - same shape as the passphrase quiz: item labelled "Select word #N",
# each option carrying its own word in the id.
${CB_VERIFY_SCREEN}                     accessibility_id=cloud_backup_verify_screen
${CB_VERIFY_ITEM_ANY}                   xpath=//*[starts-with(@name,'cloud_backup_verify_item_') and not(contains(@name,'_option_'))]
${CB_VERIFY_PROCEED}                    accessibility_id=cloud_backup_verify_proceed_button

# Leave-setup confirmation
${CB_LEAVE_SHEET}                       accessibility_id=cloud_backup_leave_setup_sheet
${CB_LEAVE_CANCEL}                      accessibility_id=cloud_backup_leave_setup_cancel
${CB_LEAVE_CONFIRM}                     accessibility_id=cloud_backup_leave_setup_confirm

# Selection screens
${CB_ACCOUNTS_SCREEN}                   accessibility_id=cloud_backup_accounts_screen
${CB_CONTACTS_SCREEN}                   accessibility_id=cloud_backup_contacts_screen
${CB_PASSKEYS_SCREEN}                   accessibility_id=cloud_backup_passkeys_screen

# Overview
${CB_OVERVIEW_SCREEN}                   accessibility_id=cloud_backup_overview_screen
${CB_OVERVIEW_ACCOUNTS}                 accessibility_id=cloud_backup_overview_accounts
${CB_STORE_KEY_SCREEN}                  accessibility_id=cloud_backup_store_encryption_key_screen
${CB_STORE_KEY_ENABLE}                  accessibility_id=cloud_backup_store_encryption_key_enable_button
${CB_STORE_KEY_CHECKBOX}                accessibility_id=cloud_backup_store_encryption_key_checkbox

# --- Downstream of activation -------------------------------------------------------------------
# Mirrors the Android repo. Reachable only on a build carrying BACKEND_API_KEY: registration has to
# succeed before the store-key screen renders, and Enable comes after it.
#
# Tapping Enable does NOT write to iCloud. useActivateCloudBackupMutation only persists the key
# material to the device keystore, marks the store configured and resets navigation to
# CloudBackupOverview, so every screen below is testable on a device with no iCloud session.
#
# NOT YET EXERCISED ON A DEVICE. Every iOS build offered so far (v7.1.8-rc.3, alpha.7,
# v7.2.0-alpha.1, v7.2.0-alpha.2) hangs on the splash screen, so these are ported from the Android
# run that proved them, not validated here. Run this suite the day a launching iOS build exists.
${CB_OVERVIEW_CONTACTS}                 accessibility_id=cloud_backup_overview_contacts
${CB_OVERVIEW_PASSKEYS}                 accessibility_id=cloud_backup_overview_passkeys
${CB_OVERVIEW_CREDENTIAL_ADDRESS}       accessibility_id=cloud_backup_overview_credential_address
${CB_OVERVIEW_SYNC_DEVICES}             accessibility_id=cloud_backup_overview_sync_devices
${CB_OVERVIEW_TURN_OFF}                 accessibility_id=cloud_backup_overview_turn_off
# The Back Up BUTTON shares the row prefix (cloud_backup_account_back_up), so it is excluded by
# name - otherwise "an account is offered" would pass on a screen listing no accounts at all.
${CB_ACCOUNT_ROW_ANY}                   xpath=//*[starts-with(@name,'cloud_backup_account_') and not(contains(@name,'_back_up'))]
${CB_ACCOUNT_BACK_UP}                   accessibility_id=cloud_backup_account_back_up
# The app's own refusal message (cloud_backup.verify.error_message). Matched on text because the
# toast carries no id - asserting it is what separates "the quiz refused the answer" from "the
# submit never fired".
${CB_VERIFY_WRONG_TOAST}                xpath=//*[contains(@name,'Incorrect selection') or contains(@label,'Incorrect selection') or contains(@value,'Incorrect selection')]
# The row states its own backup status, and the Back Up BUTTON is rendered only when the account is
# NOT yet backed up (DeviceAccountRow: `isBackedUp ? undefined : <PWButton .../>`). Asserting the
# button unconditionally fails against correct behaviour on a device whose only account activation
# already covered - which is exactly what happened on Android alpha.2.
${CB_ACCOUNT_BACKED_UP}                 accessibility_id=backup_account_row_backed_up
${CB_ACCOUNT_NOT_BACKED_UP}             accessibility_id=backup_account_row_not_backed_up
