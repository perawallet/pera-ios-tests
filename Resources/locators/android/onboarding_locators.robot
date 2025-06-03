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