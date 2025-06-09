*** Settings ***
Library    AppiumLibrary
# Library    OperatingSystem

*** Variables ***

# iOS elements
${CREATE_ACCOUNT_BUTTON_IOS}    accessibility_id=Create a new wallet
${IMPORT_ACCOUNT_BUTTON_IOS}    accessibility_id=Import an account
${skip_button_on_import_account_IOS}    xpath=//XCUIElementTypeStaticText[@name="Skip"]
${Clear_Text_IOS}       accessibility_id=Clear text
${Skip_button_IOS}       xpath=//XCUIElementTypeStaticText[@name="Skip for now"]
${ACCOUNT_NAME_FIELD_IOS}       xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeTextField[2]
${FINISH_BUTTON_IOS}           xpath=//XCUIElementTypeStaticText[@name="Finish Account Creation"]
${TEST_ACCOUNT_NAME_IOS}       Ashish
${Pin_Not_Now_button_IOS}        xpath=//XCUIElementTypeStaticText[@name="Not now"]
${Start_Using_Pera_Wallet}        xpath=//XCUIElementTypeButton[@name="Start Using Pera Wallet"]
${Allow_Notification}        xpath=//XCUIElementTypeButton[@name="Allow"]
${Plus_button_IOS}        xpath=//XCUIElementTypeButton[@name="icon management add"]
${Cross_icon_ios}        xpath=//XCUIElementTypeButton[@name="icon close"]
${Recover_Account_IOS}        accessibility_id=Recover an account
${Recover_Acccount_With_QR_IOS}    accessibility_id=Recover an account with QR code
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

# Recovery Passphrase values for 24 words Universal wallet
${24Recovery_Passphrase1_IOS}    slogan
${24Recovery_Passphrase2_IOS}    annual
${24Recovery_Passphrase3_IOS}    enact
${24Recovery_Passphrase4_IOS}    like
${24Recovery_Passphrase5_IOS}    rude
${24Recovery_Passphrase6_IOS}    collect
${24Recovery_Passphrase7_IOS}    spy
${24Recovery_Passphrase8_IOS}    gold
${24Recovery_Passphrase9_IOS}    opinion
${24Recovery_Passphrase10_IOS}    high
${24Recovery_Passphrase11_IOS}    arrange
${24Recovery_Passphrase12_IOS}    vessel
${24Recovery_Passphrase13_IOS}    another
${24Recovery_Passphrase14_IOS}    jazz
${24Recovery_Passphrase15_IOS}    wash
${24Recovery_Passphrase16_IOS}    primary
${24Recovery_Passphrase17_IOS}    surge
${24Recovery_Passphrase18_IOS}    empower
${24Recovery_Passphrase19_IOS}    raw
${24Recovery_Passphrase20_IOS}    tattoo
${24Recovery_Passphrase21_IOS}    capital
${24Recovery_Passphrase22_IOS}    dog
${24Recovery_Passphrase23_IOS}    inner
${24Recovery_Passphrase24_IOS}    broom

# Recovery Passphrase values for 25 words Algo25 wallet
${25Recovery_Passphrase1_IOS}    uniform
${25Recovery_Passphrase2_IOS}    jelly
${25Recovery_Passphrase3_IOS}    humor
${25Recovery_Passphrase4_IOS}    manage
${25Recovery_Passphrase5_IOS}    crystal
${25Recovery_Passphrase6_IOS}    prosper
${25Recovery_Passphrase7_IOS}    enemy
${25Recovery_Passphrase8_IOS}    express
${25Recovery_Passphrase9_IOS}    merry
${25Recovery_Passphrase10_IOS}    amateur
${25Recovery_Passphrase11_IOS}    ridge
${25Recovery_Passphrase12_IOS}    apology
${25Recovery_Passphrase13_IOS}    fabric
${25Recovery_Passphrase14_IOS}    area
${25Recovery_Passphrase15_IOS}    place
${25Recovery_Passphrase16_IOS}    drill
${25Recovery_Passphrase17_IOS}    winter
${25Recovery_Passphrase18_IOS}    reward
${25Recovery_Passphrase19_IOS}    elite
${25Recovery_Passphrase20_IOS}    canoe
${25Recovery_Passphrase21_IOS}    shoot
${25Recovery_Passphrase22_IOS}    rug
${25Recovery_Passphrase23_IOS}    afraid
${25Recovery_Passphrase24_IOS}    about
${25Recovery_Passphrase25_IOS}    edge

# Recovery Passphrase values for Rekeyed wallets
${Recovery_Passphrase1}     noodle
${Recovery_Passphrase2}     limit
${Recovery_Passphrase3}     lobster
${Recovery_Passphrase4}     bitter
${Recovery_Passphrase5}     harbor
${Recovery_Passphrase6}     dish
${Recovery_Passphrase7}     radar
${Recovery_Passphrase8}     shallow
${Recovery_Passphrase9}     helmet
${Recovery_Passphrase10}    bubble
${Recovery_Passphrase11}    human
${Recovery_Passphrase12}    tourist
${Recovery_Passphrase13}    purpose
${Recovery_Passphrase14}    steak
${Recovery_Passphrase15}    car
${Recovery_Passphrase16}    mother
${Recovery_Passphrase17}    test
${Recovery_Passphrase18}    mutual
${Recovery_Passphrase19}    fringe
${Recovery_Passphrase20}    buffalo
${Recovery_Passphrase21}    behave
${Recovery_Passphrase22}    reject
${Recovery_Passphrase23}    tilt
${Recovery_Passphrase24}    news

${Recover_button_after_passphrase_IOS}    xpath=//XCUIElementTypeStaticText[@name="Recover"]
${Select_all_accounts_to_recover_IOS}    xpath=//XCUIElementTypeButton[@name="Select all"]
${Continue_button_no_rekey_account_screen_IOS}    xpath=//XCUIElementTypeButton[@name="Continue"]
${Countine_button_Congratulations_screen_IOS}    xpath=//XCUIElementTypeStaticText[@name="Continue"]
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
