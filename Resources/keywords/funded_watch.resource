*** Settings ***
Documentation     iOS funded read-only via a WATCH account of KQB4. Full mnemonic import is walled on
...               iOS (Appium Input Text truncates the 25-word phrase; setValue won't fire onChangeText),
...               but the funded read-only cases only need the account's DATA, not its key — so a watch
...               account of KQB4 (address-only) shows the same testnet balance / assets / tx history.
...               Address entry is a single no-space token, so it does NOT hit the mnemonic-truncation
...               bug (contacts enter addresses the same way). No sends — the KQB4<->46BWX-only rule holds.
Library           AppiumLibrary
Resource          ./common.resource
Resource          ./onboarding.resource

*** Variables ***
# KQB4 — the funded testnet account (address only; watch = read-only, no key on device).
${KQB4_WATCH_ADDRESS}     KQB4IQTGUEICQYGBTUGCROPYEG5JPK25ACFUJUKWFPWFS3FUUZGCVHACII
${IOS_HOME_TAB}           xpath=//XCUIElementTypeButton[@name="Home"]
# Funded read-only locators (testID -> accessibility_id on iOS).
${IOS_ACC_PORTFOLIO}         accessibility_id=account_portfolio
${IOS_ACC_PORTFOLIO_VALUE}   accessibility_id=portfolio_primary_value

*** Keywords ***
Reach Funded Watch Account
    [Documentation]    Create a throwaway wallet (to enter the app), switch to Testnet, add a watch
    ...                account of KQB4, and select it so the overview shows KQB4's funded testnet data.
    Set Suite Variable    ${WATCH_ACCOUNT_ADDRESS}    ${KQB4_WATCH_ADDRESS}
    Open Test Application For Onboarding
    Create Throwaway Wallet
    Switch To Testnet Via Menu
    Add KQB4 Watch Account
    Select KQB4 Watch Account

Create Throwaway Wallet
    Wait Until Element Is Visible    ${CREATE_ACCOUNT_BUTTON}    timeout=45s
    Click Element    ${CREATE_ACCOUNT_BUTTON}
    Handle Terms Gate If Present
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Run Keyword And Ignore Error    Dismiss Notification Prompt If Present
    Run Keyword And Ignore Error    Dismiss PIN Security Prompt If Present
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s

Switch To Testnet Via Menu
    [Documentation]    Menu -> Settings -> Developer -> Node -> Testnet, then back to the account home.
    Wait Until Element Is Visible    ${MENU_BUTTON}    timeout=30s
    Click Element    ${MENU_BUTTON}
    Wait Until Element Is Visible    ${SETTINGS_ICON}    timeout=30s
    Click Element    ${SETTINGS_ICON}
    Run Keyword And Ignore Error    Scroll Down    ${DEVELOPER_SETTINGS_ITEM}
    Wait Until Element Is Visible    ${DEVELOPER_SETTINGS_ITEM}    timeout=30s
    Click Element    ${DEVELOPER_SETTINGS_ITEM}
    Wait Until Element Is Visible    ${NODE_SETTINGS_ITEM}    timeout=30s
    Click Element    ${NODE_SETTINGS_ITEM}
    Wait Until Element Is Visible    ${TESTNET_OPTION}    timeout=30s
    Click Element    ${TESTNET_OPTION}
    Sleep    2s
    # Back to the account home (Home tab; tolerant of it being off-screen mid-settings).
    Run Keyword And Ignore Error    Click Element    ${IOS_HOME_TAB}
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s

Add KQB4 Watch Account
    [Documentation]    Switcher -> Add -> Watch flow with KQB4's address (reuses the onboarding watch
    ...                sub-flow, which reads ${WATCH_ACCOUNT_ADDRESS} — set to KQB4 in the setup).
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_MENU_ADD_BUTTON}    timeout=15s
    Click Element    ${ACCOUNT_MENU_ADD_BUTTON}
    Create a watch an wallet to recover the account

Select KQB4 Watch Account
    [Documentation]    Make the KQB4 watch account the active one so the overview shows its funded data.
    ...                Best-effort: if adding the watch account already selected it, this is a no-op;
    ...                otherwise open the switcher and tap the row whose label carries the KQB4 prefix.
    ${on_kqb4}=    Run Keyword And Return Status    Page Should Contain Element    ${IOS_ACC_PORTFOLIO}
    Return From Keyword If    ${on_kqb4}
    Run Keyword And Ignore Error    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Run Keyword And Ignore Error    Click Element    xpath=//*[contains(@name,'KQB4') or contains(@label,'KQB4')]
    Sleep    2s
    Run Keyword And Ignore Error    Click Element    ${IOS_HOME_TAB}
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
