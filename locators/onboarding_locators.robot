*** Settings ***
Library    AppiumLibrary

*** Variables ***

# ── Welcome Screen ────────────────────────────────────────────────────────────
${CREATE_A_NEW_WALLET}               accessibility_id=onboarding_create_wallet_button
${CREATE_ACCOUNT_BUTTON}             accessibility_id=onboarding_create_wallet_button
${IMPORT_AN_ACCOUNT}                 accessibility_id=onboarding_import_account_button

# ── Name Account Screen ────────────────────────────────────────────────────────
${ACCOUNT_NAME_FIELD}                accessibility_id=name_account_name_input
${FINISH_BUTTON}                     accessibility_id=name_account_finish_button
${TEST_ACCOUNT_NAME}                 Ashish

# ── Post-creation prompts ──────────────────────────────────────────────────────
${PIN_PROMPT_NOT_NOW_BUTTON}         accessibility_id=pin_security_prompt_not_now_button
${Allow_Notification}                xpath=//XCUIElementTypeButton[@name="Allow"]

# ── Home Screen ────────────────────────────────────────────────────────────────
${ACCOUNT_SELECTION_BUTTON}          accessibility_id=account_selection_button
${PORTFOLIO_VALUE}                   accessibility_id=Portfolio Value
${CONFETTI_ANIMATION}                xpath=//XCUIElementTypeOther[@name="home.animation.confetti"]/XCUIElementTypeOther


# ── Account Selection Bottom Sheet ────────────────────────────────────────────
${ACCOUNT_MENU_ADD_BUTTON}           accessibility_id=account_menu_add_account_button
${ADD_A_NEW_ACCOUNT}                 accessibility_id=account_menu_add_account_button

# ── AddAccount Screen ──────────────────────────────────────────────────────────
${ADD_ACCOUNT_ADD_BUTTON}            accessibility_id=add_account_add_button
${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}  accessibility_id=add_account_see_other_options_button
${ADD_ACCOUNT_CLOSE_BUTTON}          accessibility_id=add_account_close_button
${ADD_ACCOUNT_IMPORT_BUTTON}         accessibility_id=add_account_import_button
${ADD_ACCOUNT_WATCH_BUTTON}          accessibility_id=add_account_watch_button
${ADD_ACCOUNT_CREATE_ALGO25_BUTTON}  accessibility_id=add_account_create_algo25_button

# ── Watch Account Screen ───────────────────────────────────────────────────────
${WATCH_AN_ADDRESS}                  accessibility_id=add_account_watch_button
${WATCH_ADDRESS_INPUT}               accessibility_id=watch_account_address_input
${WATCH_ADDRESS_SUBMIT}              accessibility_id=watch_account_submit_button
${WATCH_ACCOUNT_ADDRESS}             UUZB34HTTJ6GM2XB44YSL333AWASFH7K3HSAK7R2AOJ4POGUXQSZIUM5XM
# WatchInfoScreen "Create a Watch Account" button — no testID; TouchableOpacity without accessibilityRole renders as XCUIElementTypeOther
${CREATE_WATCH_ACCOUNT_BUTTON}       xpath=//XCUIElementTypeOther[@name="Create a Watch Account"]

# ── ImportAccountOptions Screen ────────────────────────────────────────────────
${IMPORT_OPTION_RECOVER_WALLET}      accessibility_id=import_account_options_recover_wallet_button
${IMPORT_OPTION_RECOVER_QR}          accessibility_id=import_account_options_recover_qr_button
${IMPORT_OPTION_PAIR_LEDGER}         accessibility_id=import_account_options_pair_ledger_button
${IMPORT_OPTION_PERA_WEB}            accessibility_id=import_account_options_pera_web_button
${IMPORT_OPTION_ASB}                 accessibility_id=import_account_options_asb_button
${RECOVER_AN_ACCOUNT}                accessibility_id=import_account_options_recover_wallet_button
${RECOVER_AN_ACCOUNT_WITH_QR_CODE}   accessibility_id=import_account_options_recover_qr_button
${PAIR_LEDGER_DEVICE}                accessibility_id=import_account_options_pair_ledger_button
${IMPORT_FROM_PERA_WEB}              accessibility_id=import_account_options_pera_web_button
${ALGORAND_SECURE_BACKUP}            accessibility_id=import_account_options_asb_button

# ── Recovery — Wallet Type Selection ──────────────────────────────────────────
${UNIVERSAL_WALLET_24}               accessibility_id=Universal Wallet
${ALGO25_WALLET}                     accessibility_id=ALGO25
${RECOVER_UNIVERSAL_BUTTON}          xpath=(//XCUIElementTypeStaticText[@name="Recover an Algorand Wallet"])[2]
${RECOVER_ALGO25_BUTTON}             xpath=(//XCUIElementTypeStaticText[@name="Recover an Algorand Account"])[2]
${RECOVER_BUTTON}                    xpath=//XCUIElementTypeStaticText[@name="Recover"]

# ── Recovery — Account Selection ──────────────────────────────────────────────
${SELECT_ALL_ADDRESS_CHECKBOX}       xpath=//XCUIElementTypeButton[@name="Select all"]
${SELECT_ALL_ACCOUNTS_BUTTON}        xpath=/XCUIElementTypeApplication/XCUIElementTypeWindow[1]/XCUIElementTypeOther[3]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeButton
${CONTINUE_NO_REKEY_BUTTON}          xpath=//XCUIElementTypeButton[@name="Continue"]
${CONTINUE_CONGRATULATIONS_BUTTON}   xpath=//XCUIElementTypeStaticText[@name="Continue"]
${CONTINUE_BUTTON}                   accessibility_id=Continue
${IMPORT_WALLET_BUTTON}              accessibility_id=Import a wallet
${IMPORT_ACCOUNT_XPATH}              xpath=//XCUIElementTypeStaticText[@name="Import an account"]
${START_USING_PERA_BUTTON}           xpath=//XCUIElementTypeStaticText[@name="Start Using Pera Wallet"]
${NOT_NOW_PIN_BUTTON}                xpath=//XCUIElementTypeButton[@name="Not now"]

# ── Rekeyed Accounts ───────────────────────────────────────────────────────────
${SELECT_REKEY_CHECKBOX}             xpath=//XCUIElementTypeButton[@name="icon-checkbox-unselected"]
${CHOOSE_REKEYED_ACCOUNT}            accessibility_id=Choose accounts to add
${SKIP_REKEYED_BUTTON}               accessibility_id=Skip for now
${RESCAN_REKEYED_ACCOUNTS}           accessibility_id=Rescan Rekeyed Accounts
${MORE_BUTTON}                       xpath=//XCUIElementTypeButton[@name="More"]

# ── Recovery Passphrase Fields — shared words 1–12 ────────────────────────────
${Enter_Recovery_Passphrase1}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[1]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase2}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[2]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase3}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[3]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase4}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[4]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase5}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[5]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase6}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[6]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase7}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[7]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase8}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[8]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase9}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[9]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase10}   xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[10]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase11}   xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[11]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase12}   xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[12]/XCUIElementTypeTextField

# ── Recovery Passphrase — Universal Wallet words 13–24 ────────────────────────
${Enter_24Recovery_Passphrase13}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[1]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase14}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[2]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase15}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[3]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase16}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[4]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase17}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[5]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase18}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[6]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase19}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[7]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase20}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[8]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase21}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[9]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase22}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[10]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase23}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[11]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase24}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[12]/XCUIElementTypeTextField

# ── Recovery Passphrase — Algo25 wallet words 13–25 ───────────────────────────
${Enter_25Recovery_Passphrase13}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[13]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase14}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[1]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase15}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[2]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase16}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[3]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase17}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[4]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase18}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[5]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase19}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[6]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase20}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[7]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase21}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[8]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase22}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[9]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase23}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[10]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase24}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[11]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase25}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[12]/XCUIElementTypeTextField

# ── Settings / Navigation ──────────────────────────────────────────────────────
${MENU_BUTTON}                       accessibility_id=tab_menu_button
${SETTINGS_ICON}                     accessibility_id=menu_settings_button
${DEVELOPER_SETTINGS_ITEM}           accessibility_id=settings_item_developer_settings
${NODE_SETTINGS_ITEM}                accessibility_id=developer_settings_node_item
${TESTNET_OPTION}                    accessibility_id=node_settings_testnet_radio
${BACK_BUTTON}                       accessibility_id=icon back
${HOME_BUTTON}                       xpath=//XCUIElementTypeButton[@name="Home"]

# ── Algorand Secure Backup (ASB) ───────────────────────────────────────────────
${ASB_XPATH}                         xpath=//XCUIElementTypeStaticText[@name="Algorand Secure Backup"]
${ASB_SELECT_FILE_BUTTON}            xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther
${FILES_BROWSE_BUTTON}               xpath=//XCUIElementTypeButton[@name="Browse"]

# ── Account list (for rekeyed account rescan tests) ────────────────────────────
${HOME_ACCOUNT_ITEM}                 xpath=//XCUIElementTypeCollectionView/XCUIElementTypeCell[5]/XCUIElementTypeOther
${SELECT_ACCOUNT}                    xpath=//XCUIElementTypeApplication[@name="Pera Algo Wallet"]/XCUIElementTypeWindow[1]/XCUIElementTypeOther[2]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeCollectionView/XCUIElementTypeCell[5]/XCUIElementTypeOther
${SELECT_ACCOUNT1}                   xpath=//XCUIElementTypeApplication[@name="Pera Algo Wallet"]/XCUIElementTypeWindow[1]/XCUIElementTypeOther[2]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeCollectionView/XCUIElementTypeCell[6]/XCUIElementTypeOther/XCUIElementTypeOther[1]
