*** Settings ***
Library    AppiumLibrary
# Library    OperatingSystem

*** Variables ***

# elements — testID-based identifiers (new app build)
${CREATE_A_NEW_WALLET}    accessibility_id=onboarding_create_wallet_button
${CREATE_ACCOUNT_BUTTON_IOS}    accessibility_id=onboarding_create_wallet_button
${IMPORT_ACCOUNT_BUTTON_IOS}    accessibility_id=onboarding_import_account_button
${IMPORT_AN_ACCOUNT}    accessibility_id=onboarding_import_account_button
${CLEAR_TEXT}    accessibility_id=Clear text
${skip_button_on_import_account_IOS}    xpath=//XCUIElementTypeStaticText[@name="Skip"]
${Clear_Text_IOS}       accessibility_id=Clear text
${Skip_button_IOS}       xpath=//XCUIElementTypeStaticText[@name="Skip for now"]
${ACCOUNT_NAME_FIELD_IOS}       accessibility_id=name_account_name_input
${FINISH_BUTTON_IOS}            accessibility_id=name_account_finish_button
${NOT_NOW_BUTTON_PIN_IOS}    xpath=//XCUIElementTypeButton[@name="Not now"]
${TEST_ACCOUNT_NAME_IOS}       Ashish
${Pin_Not_Now_button_IOS}        xpath=//XCUIElementTypeStaticText[@name="Not now"]
${Start_Using_Pera_Wallet}        xpath=//XCUIElementTypeButton[@name="Start Using Pera Wallet"]
${Allow_Notification}        xpath=//XCUIElementTypeButton[@name="Allow"]
${Allow_Camera_IOS}        xpath=//XCUIElementTypeButton[@name="Allow"]
${CONFETTI_ANIMATION}        xpath=//XCUIElementTypeOther[@name="home.animation.confetti"]/XCUIElementTypeOther
${Don’t_Allow_IOS}        accessibility_id=Don’t Allow
${PORTFOLIO_VALUE}        accessibility_id=Portfolio Value
${PLUS_ADD_BUTTON}              accessibility_id=account_menu_add_account_button
${ADD_A_NEW_ACCOUNT}            accessibility_id=account_menu_add_account_button
${Plus_button_IOS}              accessibility_id=account_selection_button
${Cross_icon_ios}               xpath=//XCUIElementTypeButton[@name="icon close"]
${ACCOUNT_SELECTION_BUTTON}     accessibility_id=account_selection_button
${ACCOUNT_MENU_ADD_BUTTON}      accessibility_id=account_menu_add_account_button
${ACCOUNT_MENU_CLOSE_BUTTON}    accessibility_id=account_menu_close_button
${PIN_PROMPT_NOT_NOW_BUTTON}    accessibility_id=pin_security_prompt_not_now_button
${Recover_Account_IOS}        accessibility_id=Recover an account
${RECOVER_AN_ACCOUNT}        accessibility_id=Recover an account
${Recover_An_Account__IOS}        xpath=//XCUIElementTypeStaticText[@name="Recover an account"]
${Recover_Acccount_With_QR_IOS}    accessibility_id=Recover an account with QR code
${RECOVER_AN_ACCOUNT_WITH_QR_CODE}        accessibility_id=Recover an account with QR code
${PAIR_LEDGER_DEVICE}        accessibility_id=Pair Ledger Device
${IMPORT_FROM_PERA_WEB}        accessibility_id=Import from Pera Web
${Universal_Wallet24_IOS}    accessibility_id=Universal Wallet
${ALGO25_Wallet_IOS}    accessibility_id=ALGO25
${Recover_Algorand_Universal_Wallet_IOS}    xpath=(//XCUIElementTypeStaticText[@name="Recover an Algorand Wallet"])[2]
${Recover_Algorand_Algo25_Wallet_IOS}    xpath=(//XCUIElementTypeStaticText[@name="Recover an Algorand Account"])[2]

# Recovery Passphrase locators up to 12 fields are same for both 24 and 25 words Universal & Algo25 wallets
${Enter_Recovery_Passphrase1_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[1]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase2_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[2]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase3_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[3]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase4_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[4]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase5_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[5]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase6_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[6]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase7_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[7]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase8_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[8]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase9_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[9]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase10_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[10]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase11_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[11]/XCUIElementTypeTextField
${Enter_Recovery_Passphrase12_IOS}    xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther[12]/XCUIElementTypeTextField

# 24 words Recovery Passphrase locators from 13 to 24 fields for Univeral wallet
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

# 25 words Recovery Passphrase locators from 13 to 25 for Algo25 wallet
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

${Recover_button_after_passphrase_IOS}    xpath=//XCUIElementTypeStaticText[@name="Recover"]
${SELECT_ALL_ADDRESS}    xpath=//XCUIElementTypeStaticText[@name="Select all"]
${SELECT_ALL_ADDRESS_CHECKBOX}    xpath=//XCUIElementTypeButton[@name="Select all"]
${Select_all_accounts_to_recover_IOS}    xpath=/XCUIElementTypeApplication/XCUIElementTypeWindow[1]/XCUIElementTypeOther[3]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeButton
${SELECT_ADDRESS}    xpath=//XCUIElementTypeImage
${Continue_button_no_rekey_account_screen_IOS}    xpath=//XCUIElementTypeButton[@name="Continue"]
${Countinue_button_Congratulations_screen_IOS}    xpath=//XCUIElementTypeStaticText[@name="Continue"]
${CONTINUE_BUTTON}    accessibility_id=Continue
${Import_wallet_IOS}    accessibility_id=Import a wallet
${Start_Using_Pera_Wallet_button_IOS}    xpath=//XCUIElementTypeStaticText[@name="Start Using Pera Wallet"]
${Setting_button_IOS}    xpath=//XCUIElementTypeButton[@name="Settings"]
${Get_Help_IOS}    accessibility_id=Get Help
${Developer_Settings_IOS}    xpath=//XCUIElementTypeStaticText[@name="Developer Settings"]
${Node_Settings_IOS}    accessibility_id=Node Settings
${TestNet_IOS}    accessibility_id=TestNet
${TestNeet_radio_button_IOS}    accessibility_id=icon-radio-unselected
${Back_button_IOS}    accessibility_id=icon back
${Home_IOS}    xpath=//XCUIElementTypeButton[@name="Home"]
${Select_Rekey_Accounts_IOS}    xpath=//XCUIElementTypeButton[@name="icon-checkbox-unselected"]
${Choose_Rekeyed_Account_IOS}    accessibility_id=Choose accounts to add
${Skip_Rekeyed_Account_IOS}    accessibility_id=Skip for now
${Portfolio_Value_Home_IOS}    accessibility_id=Portfolio Value
${Icon_rekeyed_account_IOS}    accessibility_id=Rekeyed Account
${More_button_IOS}    xpath=//XCUIElementTypeButton[@name="More"]
${Rekey_Standard_Account_IOS}    accessibility_id=Rekey to Standard Account
${Start_Rekey_Process_IOS}    xpath=//XCUIElementTypeStaticText[@name="Start process"]
${Select_Account_To_Rekey_IOS}    xpath=//XCUIElementTypeApplication[@name="Pera Algo Wallet"]/XCUIElementTypeWindow[1]/XCUIElementTypeOther[3]/XCUIElementTypeOther[2]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeCollectionView/XCUIElementTypeCell/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther/XCUIElementTypeOther[1]
${Confirm_Rekeying_IOS}    xpath=//XCUIElementTypeStaticText[@name="Confirm"]
${Confirm_Rekeying_Again_IOS}    xpath=(//XCUIElementTypeStaticText[@name="Confirm"])[2]
${Done_Button_Acount_Rekeyed_Account_IOS}    xpath=//XCUIElementTypeStaticText[@name="Done"]

${Recover_account_with_QR_code_IOS}    accessibility_id=Recover an account with QR code
${QR_SCANNER_VIEW_IOS}    xpath=//XCUIElementTypeImage
#     //XCUIElementTypeImage[@name="img-qr-overlay-center"]
${Scan_QR_Code_IOS}    accessibility_id=img-qr-overlay-center
${QR_CODE_IMAGE_PATH}    /Users/anshoo/robot-appium-app-browserstack/Resources/test_data/qr_codes/QR.png
${Account_locators_on_Home_IOS}    xpath=//XCUIElementTypeCollectionView/XCUIElementTypeCell[5]/XCUIElementTypeOther
${Rescan_Rekeyed_Accounts_IOS}    accessibility_id=Rescan Rekeyed Accounts

${UPLOAD_FROM_GALLERY_BUTTON}    accessibility_id=Upload from Gallery
${GALLERY_IMAGE}                 xpath=//XCUIElementTypeCell[1]  # First image in gallery
${CONFIRM_BUTTON}               accessibility_id=Confirm

${Create_New_Wallet_IOS}        xpath=//XCUIElementTypeStaticText[@name="Create a new wallet"]
${ImportAccount_IOS}        xpath=//XCUIElementTypeStaticText[@name="Import an account"]
${Watch_An_Address_IOS}        xpath=//XCUIElementTypeStaticText[@name="Watch an address"]
${WATCH_AN_ADDRESS}        accessibility_id=Watch an address
${Create_Watch_Account_IOS}        xpath=//XCUIElementTypeStaticText[@name="Create a Watch Account"]
${Input_Field_Create_Watch_Account_IOS}        xpath=//XCUIElementTypeTextView
${Value_Watch_Account_Address_IOS}        UUZB34HTTJ6GM2XB44YSL333AWASFH7K3HSAK7R2AOJ4POGUXQSZIUM5XM
${WATCH_ACCOUNT_SHORT_NAME}        ashish.algo
${SELECT_WATCH_ACCOUNT}        xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther


${Algorand_Secure_Backup_IOS}        xpath=//XCUIElementTypeStaticText[@name="Algorand Secure Backup"]
${ALGORAND_SECURE_BACKUP}        accessibility_id=Algorand Secure Backup
${Select_Your_Backup_File_Button_IOS}        xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther
${Browser_Button_In_Files_IOS}        xpath=//XCUIElementTypeButton[@name="Browse"]
${Menu_Button_IOS}        xpath=//XCUIElementTypeButton[@name="Menu"]
${Setting_Icon_IOS}        accessibility_id=tabbar icon settings selected

${SELECT_ACCOUNT}        xpath=//XCUIElementTypeApplication[@name="Pera Algo Wallet"]/XCUIElementTypeWindow[1]/XCUIElementTypeOther[2]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeCollectionView/XCUIElementTypeCell[5]/XCUIElementTypeOther
${SELECT_ACCOUNT1}       xpath=//XCUIElementTypeApplication[@name="Pera Algo Wallet"]/XCUIElementTypeWindow[1]/XCUIElementTypeOther[2]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther[1]/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeOther/XCUIElementTypeCollectionView/XCUIElementTypeCell[6]/XCUIElementTypeOther/XCUIElementTypeOther[1]
${SELECT_ACCOUNT_YAIHLZ...ZY7HJY}       xpath=//XCUIElementTypeStaticText[@name="YAIHLZ...ZY7HJY"]

# AddAccountScreen testID-based locators
${ADD_ACCOUNT_ADD_BUTTON}                accessibility_id=add_account_add_button
${ADD_ACCOUNT_CREATE_ALGO25_BUTTON}      accessibility_id=add_account_create_algo25_button
${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}  accessibility_id=add_account_see_other_options_button
${ADD_ACCOUNT_CLOSE_BUTTON}              accessibility_id=add_account_close_button
${ADD_ACCOUNT_IMPORT_BUTTON}             accessibility_id=add_account_import_button
${ADD_ACCOUNT_WATCH_BUTTON}              accessibility_id=add_account_watch_button
${ADD_ACCOUNT_CREATE_UNIVERSAL_BUTTON}   accessibility_id=add_account_create_universal_wallet_button
${ADD_ACCOUNT_CREATE_MULTISIG_BUTTON}    accessibility_id=add_account_create_multisig_button

# WatchAccountScreen testID-based locators
${WATCH_ADDRESS_INPUT_TESTID}    accessibility_id=watch_account_address_input
${WATCH_ADDRESS_SUBMIT_TESTID}   accessibility_id=watch_account_submit_button

# ImportAccountOptionsScreen testID-based locators
${IMPORT_OPTION_RECOVER_WALLET}   accessibility_id=import_account_options_recover_wallet_button
${IMPORT_OPTION_RECOVER_QR}       accessibility_id=import_account_options_recover_qr_button
${IMPORT_OPTION_PAIR_LEDGER}      accessibility_id=import_account_options_pair_ledger_button
${IMPORT_OPTION_PERA_WEB}         accessibility_id=import_account_options_pera_web_button
${IMPORT_OPTION_ASB}              accessibility_id=import_account_options_asb_button

# OnboardingScreen testID-based locators
${ONBOARDING_CREATE_WALLET_TESTID}   accessibility_id=onboarding_create_wallet_button
${ONBOARDING_IMPORT_ACCOUNT_TESTID}  accessibility_id=onboarding_import_account_button