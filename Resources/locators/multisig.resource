*** Settings ***
Library     AppiumLibrary


*** Variables ***
# ── Entry Point (AddAccountScreen) ────────────────────────────────────────────
${ADD_ACCOUNT_CREATE_MULTISIG_BUTTON}       accessibility_id=add_account_create_multisig_button

# ── MultisigIntroductionDialog ─────────────────────────────────────────────────
${MULTISIG_INTRO_DIALOG}                    accessibility_id=multisig_introduction_dialog
${MULTISIG_INTRO_CONTINUE_BUTTON}           accessibility_id=multisig_introduction_continue_button

# ── CreateMultisigScreen ───────────────────────────────────────────────────────
${CREATE_MULTISIG_CONTINUE_BUTTON}          accessibility_id=create_multisig_continue_button
${ADD_PARTICIPANT_BUTTON}                   accessibility_id=add_participant_button

# ── AddParticipantContent (bottom sheet) ──────────────────────────────────────
${ADDRESS_SEARCH_INPUT}                     accessibility_id=address_search_input
${ADDRESS_SEARCH_ADD_ICON}                  accessibility_id=address-search-add-icon
# Wildcard XPath patterns — used when the address part of the ID is not known upfront
${PARTICIPANT_ITEM_FIRST}                   xpath=//*[contains(@name, 'participant_item_0_')]
${PARTICIPANT_REMOVE_FIRST}                 xpath=//*[contains(@name, 'participant_remove_0_')]
${PARTICIPANT_EDIT_FIRST}                   xpath=//*[contains(@name, 'participant_edit_0_')]
${ACCOUNT_RESULT_ROW_FIRST}                 xpath=//*[contains(@name, 'account_result_row_')]

# ── BeforeYouCreateContent (bottom sheet) ─────────────────────────────────────
${BEFORE_CREATE_PROCEED_BUTTON}             accessibility_id=before_create_proceed_button
${BEFORE_CREATE_GO_BACK_BUTTON}             accessibility_id=before_create_go_back_button
${BEFORE_CREATE_LEARN_MORE_BUTTON}          accessibility_id=before_create_learn_more_button

# ── SetThresholdScreen ─────────────────────────────────────────────────────────
${SET_THRESHOLD_CONTINUE_BUTTON}            accessibility_id=set_threshold_continue_button
${THRESHOLD_DECREMENT_BUTTON}               accessibility_id=threshold_decrement_button
${THRESHOLD_INCREMENT_BUTTON}               accessibility_id=threshold_increment_button
${THRESHOLD_VALUE}                          accessibility_id=threshold_value
${PARTICIPANT_COUNT_VALUE}                  accessibility_id=participant_count_value

# ── NameMultisigScreen ─────────────────────────────────────────────────────────
${NAME_ACCOUNT_INPUT}                       accessibility_id=name_account_name_input
${NAME_ACCOUNT_CLEAR_BUTTON}                accessibility_id=name_account_clear_button
${NAME_ACCOUNT_FINISH_BUTTON}               accessibility_id=name_account_finish_button

# ── General Navigation ─────────────────────────────────────────────────────────
# BACK_BUTTON is defined in contacts/settings/stake (navigation_back_button) AND in
# multisig/onboarding ('icon back'). Robot resolves a colliding variable from the FIRST
# imported resource file, so which back button a suite got depended on its import order -
# six suites (CloudBackup, the four Duress ones, FeatureFlags) import both. All five
# definitions now match EITHER id, which is the union of what the two forms matched, so the
# order no longer decides and each screen still finds its own back button.
${BACK_BUTTON}                              xpath=//*[@name='navigation_back_button' or @name='icon back']
${ACCOUNT_SELECTION_BUTTON}                 accessibility_id=account_selection_button
${ACCOUNT_MENU_ADD_BUTTON}                  accessibility_id=account_menu_add_account_button
${ACCOUNT_MENU_CLOSE_BUTTON}                accessibility_id=account_menu_close_button
${HOME_TAB}                                 xpath=//XCUIElementTypeButton[@name="Home"]

# ── Test Data — Participant Addresses (mainnet-compatible, no funds required) ──
${PARTICIPANT_1}                            YMSZFDG4DBNPTTQUYH6WIQ7YEPJGVDGGBHII6JW3C6BAWUN7ENHOAP5BTY
${PARTICIPANT_2}                            O7Y6N65VUJPLIXG6ZHJDY2GBOR3JFDHSGMNYZKQYZHO32MIHBYGLZC2HC4
${PARTICIPANT_3}                            2PO3E4FM2G7RR3FGB7CHQCGF5744CPSMTJ6TQ32F3WJYVNIAIPUBKNRLGU
${PARTICIPANT_4}                            QZNKYCQXYZPPMXSAEADF6QQP5KBXVAMNG3WTSNBOGBG3ISOV2LMSVNSM4M
# Watch account — must be imported into test wallet during suite setup (for A-08)
${WATCH_ADDRESS}                            IHPZHJZA4P76ICZHG5TDJYGWGBQHNBWSCAYFM3LKY5JAU7ELOJYMGIIZTI
# External mainnet multisig address — needed for A-09; fill in before running that test
${KNOWN_MAINNET_MULTISIG_ADDRESS}           TODO_FILL_KNOWN_MAINNET_MULTISIG_ADDRESS
# Custom name used in A-17
${SHARED_ACCOUNT_CUSTOM_NAME}               TestSharedA17

# ── Home Screen Button Panel ───────────────────────────────────────────────────
${MORE_BUTTON}                              accessibility_id=more_button

# ── SharedAccountDetailsContent (bottom sheet) ────────────────────────────────
${SHARED_ACCOUNT_DETAILS_CONTENT}           accessibility_id=shared_account_details_content
${SHARED_ACCOUNT_THRESHOLD}                 accessibility_id=shared_account_threshold
${SHARED_ACCOUNT_PARTICIPANT_COUNT}         accessibility_id=shared_account_participant_count

# ── ImportSharedAccountScreen ──────────────────────────────────────────────────
${IMPORT_SHARED_ACCOUNT_SCREEN}             accessibility_id=import-shared-account-screen
${IMPORT_SHARED_ACCOUNT_RETRY}              accessibility_id=import-shared-account-retry
${IMPORT_SHARED_ACCOUNT_ADD_BUTTON}         accessibility_id=import-shared-account-add-button
${IMPORT_SHARED_ACCOUNT_IGNORE_BUTTON}      accessibility_id=import-shared-account-ignore-button

# ── Phase 2 test data ──────────────────────────────────────────────────────────
# Account created during Phase 2 suite setup (P1+P3+P4, 3-of-3) — used in D-01, E-01..E-04
${PHASE2_SETUP_ACCOUNT_NAME}                Phase2ShAccount
# Account created and immediately removed in E-05
${PHASE2_E05_ACCOUNT_NAME}                  Phase2E05Acct

# ── Phase 3 test data ──────────────────────────────────────────────────────────
# Account created during Phase 3 suite setup (own wallet + P1 + P2, 3-of-3, canSign=true)
# Used in D-04 (verifies standard rekey options are absent for shared accounts)
${PHASE3_SETUP_ACCOUNT_NAME}                Phase3ShAccount
# Second participant slot locator — used in F-01 to verify duplicate address is accepted
${PARTICIPANT_ITEM_SECOND}                  xpath=//*[contains(@name, 'participant_item_1_')]

# ── ImportSharedAccountScreen participant rows (Phase 4) ───────────────────────
${IMPORT_PARTICIPANT_ROW_ANY}               xpath=//*[contains(@name, 'import-participant-row-')]
${IMPORT_PARTICIPANT_ROW_P1}                xpath=//*[contains(@name, 'import-participant-row-YMSZFDG4')]

# ── PIN security prompt (blocks deeplinks if not permanently dismissed) ─────────
# not_now = session-only hide (onHide → in-memory); reappears on every relaunch.
# dont_ask = persisted suppression (onDismiss → setPreference → MMKV); survives relaunch.
${PIN_PROMPT}                               accessibility_id=pin_security_prompt
${PIN_PROMPT_NOT_NOW_BUTTON}                accessibility_id=pin_security_prompt_not_now_button
${PIN_PROMPT_DONT_ASK_BUTTON}               accessibility_id=pin_security_prompt_dont_ask_button

# ── Staging bundle id — used for terminate+activate recovery in shared teardown ──
${STAGING_BUNDLE_ID}                        com.algorandllc.perarn.staging

# ── Phase 4 test data ──────────────────────────────────────────────────────────
# Phase2ShAccount address (P1+P3+P4, 3-of-3, threshold=3) — deterministic and
# registered with the backend during Phase 2 creation runs.
${PHASE4_KNOWN_MSIG_ADDRESS}                XUYLM5AGYOJ2JDHUKZVQFSP47K447G54BS36MRAEHSILEMEX2CWW3SHU64
# Bundle ID for mobile:deepLink — follows the installed app (local device build is
# com.algorandllc.perarn; BrowserStack staging overrides via IOS_BUNDLE_ID env).
${PHASE4_BUNDLE_ID}                         ${IOS_BUNDLE_ID}
