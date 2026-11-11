*** Settings ***
Documentation       Locators for the Rekey feature — iOS. Fund-free slice: reach rekey-to-standard's
...                 confirm and assert the underfunded/blocked state on a zero-balance source, plus the
...                 rescan-rekeyed screen. On iOS a testID surfaces as accessibility_id; PWScreen
...                 containers are visible=false, so anchor on the accessible buttons + the notice text.

Library             AppiumLibrary


*** Variables ***
${REK_OPT_REKEY_TO_STANDARD}        accessibility_id=account_option_rekey-to-standard
${REK_OPT_SCAN_REKEYED}             accessibility_id=account_option_scan-rekeyed
${REK_INTRO_START}                  accessibility_id=rekey-to-standard-intro-start
${REK_TARGET_ROW_ANY}               xpath=//*[starts-with(@name,'rekey-target-row') or starts-with(@label,'rekey-target-row')]
${REK_CONFIRM_CTA}                  accessibility_id=rekey-to-standard-confirm-cta
${REK_UNDERFUNDED_NOTICE}           accessibility_id=rekey-to-standard-underfunded-notice
${REK_RESCAN_ANY}                   xpath=//*[@name='rescan-rekeyed-empty' or @name='rescan-rekeyed-select-screen' or @label='rescan-rekeyed-empty' or @label='rescan-rekeyed-select-screen']

# RK_* locators for the expanded rekey suite (RK-01..RK-10). PR #14 ported these cases from Android
# but not the locators they reference, so every RK-* case referenced an undefined variable (invisible
# to dry-run, which does not resolve keyword-argument variables). Mirror Android's shared testIDs in
# iOS convention: accessible buttons/CTAs by accessibility_id; visible=false PWScreen containers by
# @name/@label xpath (as REK_RESCAN_ANY / REK_TARGET_ROW_ANY already do). NOTE: unverified on-device —
# iOS runs are blocked by the FullWindowOverlay (PERA-4851); verify these once a device run is possible.
${RK_OPT_TO_STANDARD}               accessibility_id=account_option_rekey-to-standard
${RK_OPT_TO_SHARED}                 accessibility_id=account_option_rekey-to-shared
${RK_OPT_TO_LEDGER}                 accessibility_id=account_option_rekey-to-ledger
${RK_TARGET_ROW_ANY}                xpath=//*[starts-with(@name,'rekey-target-row') or starts-with(@label,'rekey-target-row')]
# rekey-to-standard
${RK_STD_INTRO_SCREEN}              xpath=//*[@name='rekey-to-standard-intro-screen' or @label='rekey-to-standard-intro-screen']
${RK_STD_INTRO_START}               accessibility_id=rekey-to-standard-intro-start
${RK_STD_SELECT_TARGET_SCREEN}      xpath=//*[@name='rekey-to-standard-select-target-screen' or @label='rekey-to-standard-select-target-screen']
${RK_STD_CONFIRM_SCREEN}            xpath=//*[@name='rekey-to-standard-confirm-screen' or @label='rekey-to-standard-confirm-screen']
${RK_STD_CONFIRM_CTA}               accessibility_id=rekey-to-standard-confirm-cta
# rekey-to-shared
${RK_SHR_INTRO_SCREEN}              xpath=//*[@name='rekey-to-shared-intro-screen' or @label='rekey-to-shared-intro-screen']
${RK_SHR_INTRO_START}               accessibility_id=rekey-to-shared-intro-start
${RK_SHR_SELECT_TARGET_SCREEN}      xpath=//*[@name='rekey-to-shared-select-target-screen' or @label='rekey-to-shared-select-target-screen']
# rekey-to-ledger
${RK_LDG_INTRO_SCREEN}              xpath=//*[@name='rekey-to-ledger-intro-screen' or @label='rekey-to-ledger-intro-screen']
${RK_LDG_INTRO_START}               accessibility_id=rekey-to-ledger-intro-start
# undo-rekey
${RK_UNDO_CONFIRM_SCREEN}           xpath=//*[@name='undo-rekey-confirm-screen' or @label='undo-rekey-confirm-screen']
${RK_UNDO_CONFIRM_CTA}              accessibility_id=undo-rekey-confirm-cta
# rescan-rekeyed (RK-05/06/07) — the rescan keyword references these RK_ names but only the legacy
# REK_ scan vars were defined, so RK-05/06/07 died on 'Variable not found'. Mirror Android's shared
# testIDs: accessible buttons by accessibility_id; visible=false screen containers by @name/@label.
${RK_OPT_SCAN_REKEYED}              accessibility_id=account_option_scan-rekeyed
# ── Unified rekey menu (PERA-4971, app 2026-08-25) ────────────────────────────
# The per-target rows above were replaced by ONE 'rekey-account' entry that opens a
# target-type sheet. Builds older than 2026-08-25 still show the old rows, so both
# shapes are kept and the keyword tries the new one first.
${RK_OPT_REKEY_ACCOUNT}             accessibility_id=account_option_rekey-account
# Rekey option rows render as '<type>_title' / '<type>_description' (testID + '_title'); the bare
# id never renders (device bundle has only *_title/_description — shared JS testID, so same on iOS).
# Bundle-confirmed 2026-11-11 on the Android APK; iOS mirrors (awaits an iOS device path to verify).
${RK_TYPE_STANDARD}                 accessibility_id=rekey_option_standard_title
${RK_TYPE_LEDGER}                   accessibility_id=rekey_option_ledger_title
# Quantum is gated on the enable_quantum_accounts remote-config flag (default false), so
# its ABSENCE means the flag is off — not that the locator is stale.
${RK_TYPE_QUANTUM}                  accessibility_id=rekey_option_quantum_title

# ── Rekey to quantum ──────────────────────────────────────────────────────────
${RK_QTM_INTRO_SCREEN}              accessibility_id=rekey-to-quantum-intro-screen
${RK_QTM_INTRO_START}               accessibility_id=rekey-to-quantum-intro-start
${RK_QTM_SELECT_TARGET_SCREEN}      accessibility_id=rekey-to-quantum-select-target-screen
${RK_QTM_CONFIRM_SCREEN}            accessibility_id=rekey-to-quantum-confirm-screen
${RK_QTM_CONFIRM_CTA}               accessibility_id=rekey-to-quantum-confirm-cta
${RK_QTM_UNDERFUNDED_NOTICE}        accessibility_id=rekey-to-quantum-underfunded-notice

# ── Warning sheets (previously untested) ──────────────────────────────────────
${RK_STD_PREV_REKEY_WARNING}        accessibility_id=rekey-to-standard-previous-rekey-warning-sheet
${RK_QUANTUM_DOWNGRADE_WARNING}     accessibility_id=quantum-downgrade-warning-sheet
${RK_SCAN_SELECT_SCREEN}            xpath=//*[@name='rescan-rekeyed-select-screen' or @label='rescan-rekeyed-select-screen']
${RK_SCAN_SELECT_ALL}               accessibility_id=rescan-rekeyed-select-all-checkbox
${RK_SCAN_ADD}                      accessibility_id=rescan-rekeyed-add
${RK_SCAN_SKIP}                     accessibility_id=rescan-rekeyed-skip
${RK_SCAN_EMPTY}                    xpath=//*[@name='rescan-rekeyed-empty' or @label='rescan-rekeyed-empty']
${RK_SCAN_ERROR}                    xpath=//*[@name='rescan-rekeyed-error' or @label='rescan-rekeyed-error']
