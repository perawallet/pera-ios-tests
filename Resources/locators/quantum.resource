*** Settings ***
Documentation       Locators for Quantum (post-quantum / Falcon-1024) accounts — iOS.
...
...                 iOS maps testID to accessibilityIdentifier, so accessibility_id resolves these
...                 directly; no resource-id/content-desc split as on Android.


*** Variables ***
# ── Add-account entry (gated by useIsQuantumAccountsEnabled) ──
${QM_ADD_CREATE_BUTTON}             accessibility_id=add_account_create_quantum_button
${QM_ADD_IMPORT_BUTTON}             accessibility_id=add_account_import_button

# ── Import path ──
${QM_IMPORT_QUANTUM_BUTTON}         accessibility_id=import_account_quantum_button
${QM_IMPORT_QUANTUM_NOTE}           accessibility_id=import_account_quantum_note
${QM_IMPORT_ALGO25_BUTTON}          accessibility_id=import_options_algo25_button

# ── Rekey-to-quantum (testIDs composed from testIdPrefix='rekey-to-quantum') ──
${QM_REKEY_OPTION}                  accessibility_id=rekey_option_quantum_title
${QM_REKEY_OPTION_STANDARD}         accessibility_id=rekey_option_standard_title
${QM_REKEY_INTRO_SCREEN}            accessibility_id=rekey-to-quantum-intro-screen
${QM_REKEY_INTRO_START}             accessibility_id=rekey-to-quantum-intro-start
${QM_REKEY_SELECT_TARGET}           accessibility_id=rekey-to-quantum-select-target-screen
${QM_DOWNGRADE_SHEET}               accessibility_id=quantum-downgrade-warning-sheet

# ── Quantum surface elsewhere ──
${QM_DAPP_WARNING_SHEET}            accessibility_id=quantum-dapp-warning-sheet
${QM_LEGACY_NOTICE}                 accessibility_id=legacy_quantum_notice_marker
${QM_LEGACY_PROMPT}                 accessibility_id=legacy_quantum_prompt

# ── Shared onboarding controls reused by the quantum flows ──
${QM_NAME_INPUT}                    accessibility_id=name_account_name_input
${QM_NAME_FINISH_BUTTON}            accessibility_id=name_account_finish_button
${QM_ADD_CLOSE_BUTTON}              accessibility_id=add_account_close_button

# ── Identification (no testID on the type text; the app renders the i18n label) ──
# Prefer the testID; fall back to the rendered label so this also works on a build made before
# account_type_label landed. The text form only ever matched English.
${QM_TYPE_LABEL}                    xpath=//*[@name='account_type_label' or @name='Quantum Account' or @label='Quantum Account']

# ── Passphrase (a quantum mnemonic is 25 words, an ed25519 one 24) ──
${QM_PASSPHRASE_GRID}               accessibility_id=view_passphrase_bottom_sheet_grid
# Each word now carries its own id; the grid-descendant form stays as the fallback.
# The id is `passphrase_word_<n>` (PassphraseGrid), NOT
# `view_passphrase_bottom_sheet_word_<n>` — that spelling has never existed in the app, so this
# matched nothing and every run silently fell through to the text-reading fallback.
# `view_passphrase_bottom_sheet_grid` IS real, which is why the fallback kept working.
${QM_PASSPHRASE_WORD_ANY}           xpath=//*[starts-with(@name,'passphrase_word_')]
${QM_PASSPHRASE_WORD_FALLBACK}      xpath=//*[@name='view_passphrase_bottom_sheet_grid']//XCUIElementTypeStaticText

# ── Signing restrictions (NOT flag-gated themselves; they need a quantum signer) ──
${QM_ARBITRARY_BLOCKED}             accessibility_id=arbitrary-data-quantum-blocked
${QM_ARC60_BLOCKED}                 accessibility_id=arc60-quantum-blocked
