*** Settings ***
Library    AppiumLibrary
# Library    OperatingSystem

*** Variables ***

# Android elements
${CREATE_ACCOUNT_BUTTON}    xpath=//android.widget.TextView[@text="Create a new account"]
${ACCOUNT_NAME_FIELD}       xpath=//android.widget.EditText[@resource-id="com.algorand.android:id/textInputEditText"]
${FINISH_BUTTON}           xpath=//android.widget.Button[@resource-id="com.algorand.android:id/nextButton"]
${TEST_ACCOUNT_NAME}       Ashish
${Plus_button_}        xpath=//android.widget.Button[@resource-id="com.algorand.android:id/secondaryButton"]
${Import_Account_Android}        xpath=//android.widget.TextView[@text="Import an account"]
${Recover_Account_Android}        xpath=//android.widget.TextView[@text="Recover an account"]
${Recover_Algorand_Account_Android}        xpath=(//android.widget.TextView[@text="Recover an Algorand Account"])[2]


${Enter_Recovery_Passphrase1_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[1]