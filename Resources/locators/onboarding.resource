*** Settings ***
Library     AppiumLibrary


*** Variables ***
# ── Welcome Screen ────────────────────────────────────────────────────────────
${CREATE_A_NEW_WALLET}                      accessibility_id=onboarding_create_wallet_button
${CREATE_ACCOUNT_BUTTON}                    accessibility_id=onboarding_create_wallet_button
${IMPORT_AN_ACCOUNT}                        accessibility_id=onboarding_import_account_button
# TERMS_AGREE_BUTTON (PERA-4468 T&C gate) is defined in keywords/common.resource so it is
# visible to every suite that calls Handle Terms Gate If Present (incl. non-onboarding setup).

# ── Name Account Screen ────────────────────────────────────────────────────────
${ACCOUNT_NAME_FIELD}                       accessibility_id=name_account_name_input
${FINISH_BUTTON}                            accessibility_id=name_account_finish_button
# NameAccountForm renders the clear icon as `value ? <PWTouchableIcon .../> : undefined`, so this
# element's ABSENCE is the app's own statement that the field is empty. On iOS that matters twice
# over: Get Text on the input returns the testID, never the typed text, so reading the field back
# could not tell an empty field from a full one.
${ACCOUNT_NAME_CLEAR_BUTTON}                accessibility_id=name_account_clear_button
# The duplicate-name error has no testID of its own - NameAccountForm hands it to PWInput as
# errorMessage - so match the sentence. A fragment, not the whole string: the copy is a full
# sentence and a wording change would break the test without the behaviour changing.
${ACCOUNT_NAME_TAKEN_ERROR}                 xpath=//*[contains(@name,'already have an account with this name') or contains(@label,'already have an account with this name') or contains(@value,'already have an account with this name')]
${TEST_ACCOUNT_NAME}                        Ashish
${SECOND_ACCOUNT_NAME}                      Ashish Second

# ── Post-creation prompts ──────────────────────────────────────────────────────
${PIN_PROMPT_DONT_ASK_BUTTON}               accessibility_id=pin_security_prompt_dont_ask_button
${PIN_PROMPT_NOT_NOW_BUTTON}                accessibility_id=pin_security_prompt_not_now_button
${Allow_Notification}                       xpath=//XCUIElementTypeButton[@name="Allow"]

# ── Home Screen ────────────────────────────────────────────────────────────────
${ACCOUNT_SELECTION_BUTTON}                 accessibility_id=account_selection_button
${PORTFOLIO_VALUE}                          accessibility_id=Portfolio Value
${CONFETTI_ANIMATION}                       xpath=//XCUIElementTypeOther[@name="home.animation.confetti"]/XCUIElementTypeOther

# ── Account Selection Bottom Sheet ────────────────────────────────────────────
${ACCOUNT_MENU_ADD_BUTTON}                  accessibility_id=account_menu_add_account_button
${ADD_A_NEW_ACCOUNT}                        accessibility_id=account_menu_add_account_button

# ── AddAccount Screen ──────────────────────────────────────────────────────────
${ADD_ACCOUNT_ADD_BUTTON}                   accessibility_id=add_account_add_button
# The first row of the AddAccountOptions step, and the one that actually builds the account:
# add_account_add_button no longer creates anything, it pushes that step.
${ADD_ACCOUNT_OPTIONS_BUTTON}               accessibility_id=add_account_options_multichain_button
${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}     accessibility_id=add_account_see_other_options_button
${ADD_ACCOUNT_CLOSE_BUTTON}                 accessibility_id=add_account_close_button
${ADD_ACCOUNT_IMPORT_BUTTON}                accessibility_id=add_account_import_button
${ADD_ACCOUNT_WATCH_BUTTON}                 accessibility_id=add_account_watch_button
${ADD_ACCOUNT_CREATE_ALGO25_BUTTON}         accessibility_id=add_account_create_algo25_button

# ── Watch Account Screen ───────────────────────────────────────────────────────
${WATCH_AN_ADDRESS}                         accessibility_id=add_account_watch_button
${WATCH_ADDRESS_INPUT}                      accessibility_id=watch_account_address_input
${WATCH_ADDRESS_SUBMIT}                     accessibility_id=watch_account_submit_button
${WATCH_ACCOUNT_ADDRESS}                    UUZB34HTTJ6GM2XB44YSL333AWASFH7K3HSAK7R2AOJ4POGUXQSZIUM5XM
# WatchInfoScreen "Create a Watch Account" button — no testID; TouchableOpacity without accessibilityRole renders as XCUIElementTypeOther
${CREATE_WATCH_ACCOUNT_BUTTON}              xpath=//XCUIElementTypeOther[@name="Create a Watch Account"]

# ── ImportAccountOptions Screen ────────────────────────────────────────────────
${IMPORT_OPTION_RECOVER_WALLET}             accessibility_id=import_account_options_recover_wallet_button
${IMPORT_OPTION_RECOVER_QR}                 accessibility_id=import_account_options_recover_qr_button
${IMPORT_OPTION_PAIR_LEDGER}                accessibility_id=import_account_options_pair_ledger_button
${IMPORT_OPTION_PERA_WEB}                   accessibility_id=import_account_options_pera_web_button
${IMPORT_OPTION_ASB}                        accessibility_id=import_account_options_asb_button
${RECOVER_AN_ACCOUNT}                       accessibility_id=import_account_options_recover_wallet_button
${RECOVER_AN_ACCOUNT_WITH_QR_CODE}          accessibility_id=import_account_options_recover_qr_button
${PAIR_LEDGER_DEVICE}                       accessibility_id=import_account_options_pair_ledger_button
${IMPORT_FROM_PERA_WEB}                     accessibility_id=import_account_options_pera_web_button
${ALGORAND_SECURE_BACKUP}                   accessibility_id=import_account_options_asb_button

# ── Recovery — Wallet Type Selection (bottom sheet after tapping Recover Wallet) ─
${UNIVERSAL_WALLET_24}                      accessibility_id=import_options_hd_wallet_button
${ALGO25_WALLET}                            accessibility_id=import_options_algo25_button
# Both wallet types land on the same ImportInfo screen with this recover button
${RECOVER_UNIVERSAL_BUTTON}                 accessibility_id=import_info_recover_button
${RECOVER_ALGO25_BUTTON}                    accessibility_id=import_info_recover_button
# "Import" button at end of passphrase entry on ImportAccountScreen
${RECOVER_BUTTON}                           accessibility_id=import_account_import_button

# ── Recovery — Account Selection (ImportSelectAddressesScreen) ─────────────────
${SELECT_ALL_ADDRESS_CHECKBOX}              accessibility_id=import_select_addresses_select_all_checkbox
${SELECT_ALL_ACCOUNTS_BUTTON}               accessibility_id=import_select_addresses_select_all_checkbox
${IMPORT_SELECT_CONTINUE_BUTTON}            accessibility_id=import_select_addresses_continue_button
# Rekeyed screen continue/skip — ImportRekeyedAddressesFooter
${CONTINUE_NO_REKEY_BUTTON}                 accessibility_id=import_rekeyed_addresses_continue_button
${CONTINUE_CONGRATULATIONS_BUTTON}          accessibility_id=import_rekeyed_addresses_continue_button
${CONTINUE_BUTTON}                          accessibility_id=import_rekeyed_addresses_continue_button
${IMPORT_WALLET_BUTTON}                     accessibility_id=Import a wallet
${IMPORT_ACCOUNT_XPATH}                     xpath=//XCUIElementTypeStaticText[@name="Import an account"]
${START_USING_PERA_BUTTON}                  xpath=//XCUIElementTypeStaticText[@name="Start Using Pera Wallet"]
${NOT_NOW_PIN_BUTTON}                       xpath=//XCUIElementTypeButton[@name="Not now"]

# ── Rekeyed Accounts (ImportRekeyedAddressesScreen) ───────────────────────────
${SELECT_REKEY_CHECKBOX}                    accessibility_id=rescan-rekeyed-select-all-checkbox
${CHOOSE_REKEYED_ACCOUNT}                   accessibility_id=import_rekeyed_addresses_continue_button
${SKIP_REKEYED_BUTTON}                      accessibility_id=import_rekeyed_addresses_skip_button
${RESCAN_REKEYED_ACCOUNTS}                  accessibility_id=rescan-rekeyed-add
${MORE_BUTTON}                              accessibility_id=more_button
${SEE_WALLET_STRUCTURE_BUTTON}              accessibility_id=See wallet structure
${SCAN_NEW_ADDRESSES_BUTTON}                xpath=//XCUIElementTypeOther[@name="Scan new addresses"]
# A scan now always ends on a result screen (ScanAccountsResultScreen, a PWResultView), whether it
# found anything or not. PWResultView composes its buttons as `${testID}-primary`/`-secondary`, so
# the primary id below is real even though that exact string appears nowhere in the app source.
${SCAN_ACCOUNTS_RESULT}                     accessibility_id=scan_accounts_result
${SCAN_ACCOUNTS_RESULT_PRIMARY}             accessibility_id=scan_accounts_result-primary

# ── Recovery Passphrase Fields — use dynamic locator in keywords ───────────────
# Pattern: accessibility_id=import_account_word_input_${index} where index is 0-based
# Words 1-24 → import_account_word_input_0 … import_account_word_input_23
# Words 1-25 → import_account_word_input_0 … import_account_word_input_24

# ── Settings / Navigation ──────────────────────────────────────────────────────
${MENU_BUTTON}                              accessibility_id=tab_menu_button
${SETTINGS_ICON}                            accessibility_id=menu_settings_button
${DEVELOPER_SETTINGS_ITEM}                  accessibility_id=settings_item_developer_settings
${NODE_SETTINGS_ITEM}                       accessibility_id=developer_settings_node_item
# Network rows carry the chain in their id - node_settings_<chainId>_<networkId>_radio - and
# the whole list is gated behind Developer Mode, which SettingsDeveloperNodeSettingsScreen uses
# to decide whether to build any chain sections at all. The flat node_settings_testnet_radio id
# exists on no build. Switching Developer Mode back off also reverts the selection to mainnet,
# so a flow that needs testnet must leave it on.
${ONB_NODE_SCREEN}                          accessibility_id=node_settings_screen
${ONB_NODE_DEV_MODE_SWITCH}                 accessibility_id=node_settings_developer_mode_switch
${ONB_NODE_CHAIN_NETWORKS}                  accessibility_id=node_settings_chain_networks
${TESTNET_OPTION}                           accessibility_id=node_settings_algorand_testnet_radio
# BACK_BUTTON is defined in contacts/settings/stake (navigation_back_button) AND in
# multisig/onboarding ('icon back'). Robot resolves a colliding variable from the FIRST
# imported resource file, so which back button a suite got depended on its import order -
# six suites (CloudBackup, the four Duress ones, FeatureFlags) import both. All five
# definitions now match EITHER id, which is the union of what the two forms matched, so the
# order no longer decides and each screen still finds its own back button.
${BACK_BUTTON}                              xpath=//*[@name='navigation_back_button' or @name='icon back']
${HOME_BUTTON}                              xpath=//XCUIElementTypeButton[@name="Home"]

# ── Algorand Secure Backup (ASB) ───────────────────────────────────────────────
${ASB_XPATH}                                xpath=//XCUIElementTypeStaticText[@name="Algorand Secure Backup"]
${ASB_SELECT_FILE_BUTTON}                   xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther
${FILES_BROWSE_BUTTON}                      xpath=//XCUIElementTypeButton[@name="Browse"]

# ── Account list (for rekeyed account rescan tests) ────────────────────────────
${HOME_ACCOUNT_ITEM}                        xpath=//XCUIElementTypeCollectionView/XCUIElementTypeCell[5]/XCUIElementTypeOther
${SELECT_ACCOUNT}                           xpath=//XCUIElementTypeApplication[@name="Pera Algo Wallet"]/XCUIElementTypeWindow[1]/XCUIElementTypeOther[2]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeCollectionView/XCUIElementTypeCell[5]/XCUIElementTypeOther
${SELECT_ACCOUNT1}                          xpath=//XCUIElementTypeApplication[@name="Pera Algo Wallet"]/XCUIElementTypeWindow[1]/XCUIElementTypeOther[2]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeCollectionView/XCUIElementTypeCell[6]/XCUIElementTypeOther/XCUIElementTypeOther[1]
