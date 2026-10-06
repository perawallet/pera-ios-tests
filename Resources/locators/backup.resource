*** Settings ***
Documentation       Locators for the passphrase backup reminder flow (PERA-5848 / PERA-5850).
...                 This is the flow behind the red "You need to backup the recovery passphrase"
...                 banner on the accounts screen - NOT Cloud Backup, which is a separate, newer,
...                 flag-gated feature.
...
...                 iOS exposure note. testID maps to accessibilityIdentifier, read as @name. The
...                 screen anchors sit on PWScreen/PWInfoView containers which are accessible:false,
...                 and this repo already documents those as unreliable on iOS - so every case here
...                 anchors on an accessible:true ACTION (backup_info_continue and friends) and
...                 treats the screen id as a bonus, never as the only anchor.
...
...                 passphrase_word_<n> follows the established pattern from
...                 QM_PASSPHRASE_WORD_ANY: match on @name, with a text-reading fallback inside the
...                 grid for builds where the per-cell id is not exposed.


*** Variables ***
# Entry point - the banner on the accounts screen
${BK_BANNER}                    accessibility_id=backup_reminder_banner
${BK_BANNER_CTA}                accessibility_id=backup_reminder_banner_cta

# Screen anchors (PWInfoView / PWScreen -> container props, resource-id only)
${BK_INFO_SCREEN}               accessibility_id=backup_info_screen
${BK_WRITE_DOWN_SCREEN}         accessibility_id=backup_write_down_screen
${BK_MNEMONIC_SCREEN}           accessibility_id=backup_mnemonic_screen
${BK_SUCCESS_SCREEN}            accessibility_id=backup_success_screen
${BK_VERIFICATION_SCREEN}       accessibility_id=backup_verification_screen

# Actions
${BK_INFO_CONTINUE}             accessibility_id=backup_info_continue
${BK_WRITE_DOWN_BEGIN}          accessibility_id=backup_write_down_begin
${BK_MNEMONIC_CONTINUE}         accessibility_id=backup_mnemonic_continue
${BK_VERIFICATION_NEXT}         accessibility_id=backup_verification_next
${BK_SUCCESS_DONE}              accessibility_id=backup_success_done

# Passphrase grid - one cell per word, 1-indexed
${BK_WORD_ANY}                  xpath=//*[starts-with(@name,'passphrase_word_')]
${BK_QUIZ_ITEM_ANY}             xpath=//*[starts-with(@name,'backup_verification_item_')]
