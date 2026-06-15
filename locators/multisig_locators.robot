*** Settings ***
Library    AppiumLibrary

*** Variables ***

# ── Entry Point (AddAccountScreen) ────────────────────────────────────────────
${ADD_ACCOUNT_CREATE_MULTISIG_BUTTON}    accessibility_id=add_account_create_multisig_button

# ── MultisigIntroductionDialog ─────────────────────────────────────────────────
${MULTISIG_INTRO_DIALOG}                accessibility_id=multisig_introduction_dialog
${MULTISIG_INTRO_CONTINUE_BUTTON}       accessibility_id=multisig_introduction_continue_button

# ── CreateMultisigScreen ───────────────────────────────────────────────────────
${CREATE_MULTISIG_CONTINUE_BUTTON}      accessibility_id=create_multisig_continue_button
${ADD_PARTICIPANT_BUTTON}               accessibility_id=add_participant_button

# ── AddParticipantContent (bottom sheet) ──────────────────────────────────────
${ADDRESS_SEARCH_INPUT}                 accessibility_id=address_search_input
${ADDRESS_SEARCH_ADD_ICON}              accessibility_id=address-search-add-icon
# Wildcard XPath patterns — used when the address part of the ID is not known upfront
${PARTICIPANT_ITEM_FIRST}               xpath=//*[contains(@name, 'participant_item_0_')]
${PARTICIPANT_REMOVE_FIRST}             xpath=//*[contains(@name, 'participant_remove_0_')]
${PARTICIPANT_EDIT_FIRST}               xpath=//*[contains(@name, 'participant_edit_0_')]
${ACCOUNT_RESULT_ROW_FIRST}             xpath=//*[contains(@name, 'account_result_row_')]

# ── BeforeYouCreateContent (bottom sheet) ─────────────────────────────────────
${BEFORE_CREATE_PROCEED_BUTTON}         accessibility_id=before_create_proceed_button
${BEFORE_CREATE_GO_BACK_BUTTON}         accessibility_id=before_create_go_back_button
${BEFORE_CREATE_LEARN_MORE_BUTTON}      accessibility_id=before_create_learn_more_button

# ── SetThresholdScreen ─────────────────────────────────────────────────────────
${SET_THRESHOLD_CONTINUE_BUTTON}        accessibility_id=set_threshold_continue_button
${THRESHOLD_DECREMENT_BUTTON}           accessibility_id=threshold_decrement_button
${THRESHOLD_INCREMENT_BUTTON}           accessibility_id=threshold_increment_button
${THRESHOLD_VALUE}                      accessibility_id=threshold_value
${PARTICIPANT_COUNT_VALUE}              accessibility_id=participant_count_value

# ── NameMultisigScreen ─────────────────────────────────────────────────────────
${NAME_ACCOUNT_INPUT}                   accessibility_id=name_account_name_input
${NAME_ACCOUNT_FINISH_BUTTON}           accessibility_id=name_account_finish_button

# ── General Navigation ─────────────────────────────────────────────────────────
${BACK_BUTTON}                          accessibility_id=icon back
${ACCOUNT_SELECTION_BUTTON}             accessibility_id=account_selection_button
${ACCOUNT_MENU_ADD_BUTTON}              accessibility_id=account_menu_add_account_button
${HOME_TAB}                             xpath=//XCUIElementTypeButton[@name="Home"]

# ── Test Data — Participant Addresses (mainnet-compatible, no funds required) ──
${PARTICIPANT_1}    YMSZFDG4DBNPTTQUYH6WIQ7YEPJGVDGGBHII6JW3C6BAWUN7ENHOAP5BTY
${PARTICIPANT_2}    O7Y6N65VUJPLIXG6ZHJDY2GBOR3JFDHSGMNYZKQYZHO32MIHBYGLZC2HC4
${PARTICIPANT_3}    2PO3E4FM2G7RR3FGB7CHQCGF5744CPSMTJ6TQ32F3WJYVNIAIPUBKNRLGU
${PARTICIPANT_4}    QZNKYCQXYZPPMXSAEADF6QQP5KBXVAMNG3WTSNBOGBG3ISOV2LMSVNSM4M
# Watch account — must be imported into test wallet during suite setup (for A-08)
${WATCH_ADDRESS}    IHPZHJZA4P76ICZHG5TDJYGWGBQHNBWSCAYFM3LKY5JAU7ELOJYMGIIZTI
# External mainnet multisig address — needed for A-09; fill in before running that test
${KNOWN_MAINNET_MULTISIG_ADDRESS}    TODO_FILL_KNOWN_MAINNET_MULTISIG_ADDRESS
# Custom name used in A-17
${SHARED_ACCOUNT_CUSTOM_NAME}       TestSharedA17
