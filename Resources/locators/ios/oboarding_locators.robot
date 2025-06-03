*** Settings ***
Library    AppiumLibrary
# Library    OperatingSystem

*** Variables ***

# iOS elements
${CREATE_ACCOUNT_BUTTON_IOS}    accessibility_id=Create a new wallet
${IMPORT_ACCOUNT_BUTTON_IOS}    accessibility_id=Import an account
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