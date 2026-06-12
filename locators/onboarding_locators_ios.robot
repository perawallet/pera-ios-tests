*** Settings ***
Library    AppiumLibrary

*** Variables ***

# ── Welcome Screen ────────────────────────────────────────────────────────────
${CREATE_A_NEW_WALLET}               accessibility_id=onboarding_create_wallet_button
${CREATE_ACCOUNT_BUTTON_IOS}         accessibility_id=onboarding_create_wallet_button
${IMPORT_AN_ACCOUNT}                 accessibility_id=onboarding_import_account_button
${IMPORT_ACCOUNT_BUTTON_IOS}         accessibility_id=onboarding_import_account_button

# ── Name Account Screen ────────────────────────────────────────────────────────
${ACCOUNT_NAME_FIELD_IOS}            accessibility_id=name_account_name_input
${FINISH_BUTTON_IOS}                 accessibility_id=name_account_finish_button
${TEST_ACCOUNT_NAME_IOS}             Ashish

# ── Post-creation prompts ──────────────────────────────────────────────────────
${PIN_PROMPT_NOT_NOW_BUTTON}         accessibility_id=pin_security_prompt_not_now_button
${Allow_Notification}                xpath=//XCUIElementTypeButton[@name="Allow"]

# ── Home Screen ────────────────────────────────────────────────────────────────
${ACCOUNT_SELECTION_BUTTON}          accessibility_id=account_selection_button
${Plus_button_IOS}                   accessibility_id=account_selection_button
${PORTFOLIO_VALUE}                   accessibility_id=Portfolio Value
${Portfolio_Value_Home_IOS}          accessibility_id=Portfolio Value
${CONFETTI_ANIMATION}                xpath=//XCUIElementTypeOther[@name="home.animation.confetti"]/XCUIElementTypeOther

# ── Account Selection Bottom Sheet ────────────────────────────────────────────
${ACCOUNT_MENU_ADD_BUTTON}           accessibility_id=account_menu_add_account_button
${ADD_A_NEW_ACCOUNT}                 accessibility_id=account_menu_add_account_button
${PLUS_ADD_BUTTON}                   accessibility_id=account_menu_add_account_button
${ACCOUNT_MENU_CLOSE_BUTTON}         accessibility_id=account_menu_close_button

# ── AddAccount Screen ──────────────────────────────────────────────────────────
${ADD_ACCOUNT_ADD_BUTTON}            accessibility_id=add_account_add_button
${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}  accessibility_id=add_account_see_other_options_button
${ADD_ACCOUNT_CLOSE_BUTTON}          accessibility_id=add_account_close_button
${ADD_ACCOUNT_IMPORT_BUTTON}         accessibility_id=add_account_import_button
${ADD_ACCOUNT_WATCH_BUTTON}          accessibility_id=add_account_watch_button
${ADD_ACCOUNT_CREATE_ALGO25_BUTTON}  accessibility_id=add_account_create_algo25_button
${ADD_ACCOUNT_CREATE_UNIVERSAL_BUTTON}  accessibility_id=add_account_create_universal_wallet_button
${ADD_ACCOUNT_CREATE_MULTISIG_BUTTON}   accessibility_id=add_account_create_multisig_button

# ── Watch Account Screen ───────────────────────────────────────────────────────
${WATCH_AN_ADDRESS}                  accessibility_id=add_account_watch_button
${WATCH_ADDRESS_INPUT_TESTID}        accessibility_id=watch_account_address_input
${WATCH_ADDRESS_SUBMIT_TESTID}       accessibility_id=watch_account_submit_button
${Value_Watch_Account_Address_IOS}   UUZB34HTTJ6GM2XB44YSL333AWASFH7K3HSAK7R2AOJ4POGUXQSZIUM5XM
${Create_Watch_Account_IOS}          xpath=//XCUIElementTypeStaticText[@name="Create a Watch Account"]
${Input_Field_Create_Watch_Account_IOS}  xpath=//XCUIElementTypeTextView
${WATCH_ACCOUNT_SHORT_NAME}          ashish.algo
${SELECT_WATCH_ACCOUNT}              xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther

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
${Universal_Wallet24_IOS}            accessibility_id=Universal Wallet
${ALGO25_Wallet_IOS}                 accessibility_id=ALGO25
${Recover_Algorand_Universal_Wallet_IOS}    xpath=(//XCUIElementTypeStaticText[@name="Recover an Algorand Wallet"])[2]
${Recover_Algorand_Algo25_Wallet_IOS}       xpath=(//XCUIElementTypeStaticText[@name="Recover an Algorand Account"])[2]
${Recover_button_after_passphrase_IOS}      xpath=//XCUIElementTypeStaticText[@name="Recover"]

# ── Recovery — Account Selection ──────────────────────────────────────────────
${SELECT_ALL_ADDRESS_CHECKBOX}       xpath=//XCUIElementTypeButton[@name="Select all"]
${Select_all_accounts_to_recover_IOS}    xpath=/XCUIElementTypeApplication/XCUIElementTypeWindow[1]/XCUIElementTypeOther[3]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeButton
${Continue_button_no_rekey_account_screen_IOS}    xpath=//XCUIElementTypeButton[@name="Continue"]
${Countinue_button_Congratulations_screen_IOS}    xpath=//XCUIElementTypeStaticText[@name="Continue"]
${CONTINUE_BUTTON}                   accessibility_id=Continue
${Import_wallet_IOS}                 accessibility_id=Import a wallet
${ImportAccount_IOS}                 xpath=//XCUIElementTypeStaticText[@name="Import an account"]
${Start_Using_Pera_Wallet_button_IOS}    xpath=//XCUIElementTypeStaticText[@name="Start Using Pera Wallet"]
${NOT_NOW_BUTTON_PIN_IOS}            xpath=//XCUIElementTypeButton[@name="Not now"]

# ── Rekeyed Accounts ───────────────────────────────────────────────────────────
${Select_Rekey_Accounts_IOS}         xpath=//XCUIElementTypeButton[@name="icon-checkbox-unselected"]
${Choose_Rekeyed_Account_IOS}        accessibility_id=Choose accounts to add
${Skip_Rekeyed_Account_IOS}          accessibility_id=Skip for now
${Rescan_Rekeyed_Accounts_IOS}       accessibility_id=Rescan Rekeyed Accounts
${More_button_IOS}                   xpath=//XCUIElementTypeButton[@name="More"]

# ── Recovery Passphrase Fields — shared words 1–12 ────────────────────────────
${Enter_Recovery_Passphrase1_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[1]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase2_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[2]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase3_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[3]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase4_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[4]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase5_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[5]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase6_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[6]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase7_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[7]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase8_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[8]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase9_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[9]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase10_IOS}   xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[10]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase11_IOS}   xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[11]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase12_IOS}   xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[12]/XCUIElementTypeTextField

# ── Recovery Passphrase — Universal Wallet words 13–24 ────────────────────────
${Enter_24Recovery_Passphrase13_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[1]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase14_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[2]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase15_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[3]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase16_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[4]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase17_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[5]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase18_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[6]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase19_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[7]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase20_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[8]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase21_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[9]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase22_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[10]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase23_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[11]/XCUIElementTypeTextField
${Enter_24Recovery_Passphrase24_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[12]/XCUIElementTypeTextField

# ── Recovery Passphrase — Algo25 wallet words 13–25 ───────────────────────────
${Enter_25Recovery_Passphrase13_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[13]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase14_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[1]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase15_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[2]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase16_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[3]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase17_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[4]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase18_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[5]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase19_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[6]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase20_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[7]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase21_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[8]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase22_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[9]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase23_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[10]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase24_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[11]/XCUIElementTypeTextField
${Enter_25Recovery_Passphrase25_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther[12]/XCUIElementTypeTextField

# ── Settings / Navigation ──────────────────────────────────────────────────────
${Menu_Button_IOS}                   xpath=//XCUIElementTypeButton[@name="Menu"]
${Setting_Icon_IOS}                  accessibility_id=tabbar icon settings selected
${Get_Help_IOS}                      accessibility_id=Get Help
${Developer_Settings_IOS}            xpath=//XCUIElementTypeStaticText[@name="Developer Settings"]
${Node_Settings_IOS}                 accessibility_id=Node Settings
${TestNet_IOS}                       accessibility_id=TestNet
${Back_button_IOS}                   accessibility_id=icon back
${Home_IOS}                          xpath=//XCUIElementTypeButton[@name="Home"]

# ── Algorand Secure Backup (ASB) ───────────────────────────────────────────────
${Algorand_Secure_Backup_IOS}        xpath=//XCUIElementTypeStaticText[@name="Algorand Secure Backup"]
${Select_Your_Backup_File_Button_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther
${Browser_Button_In_Files_IOS}       xpath=//XCUIElementTypeButton[@name="Browse"]

# ── Account list (for rekeyed account rescan tests) ────────────────────────────
${Account_locators_on_Home_IOS}      xpath=//XCUIElementTypeCollectionView/XCUIElementTypeCell[5]/XCUIElementTypeOther
${SELECT_ACCOUNT}                    xpath=//XCUIElementTypeApplication[@name="Pera Algo Wallet"]/XCUIElementTypeWindow[1]/XCUIElementTypeOther[2]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeCollectionView/XCUIElementTypeCell[5]/XCUIElementTypeOther
${SELECT_ACCOUNT1}                   xpath=//XCUIElementTypeApplication[@name="Pera Algo Wallet"]/XCUIElementTypeWindow[1]/XCUIElementTypeOther[2]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeCollectionView/XCUIElementTypeCell[6]/XCUIElementTypeOther/XCUIElementTypeOther[1]
