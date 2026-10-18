*** Settings ***
Documentation       iOS funded read-only via a WATCH account of KQB4. Full mnemonic import is walled on
...                 iOS (Appium Input Text truncates the 25-word phrase; setValue won't fire onChangeText),
...                 but the funded read-only cases only need the account's DATA, not its key — so a watch
...                 account of KQB4 (address-only) shows the same testnet balance / assets / tx history.
...                 Address entry is a single no-space token, so it does NOT hit the mnemonic-truncation
...                 bug (contacts enter addresses the same way). No sends — the KQB4<->46BWX-only rule holds.

Library             AppiumLibrary
Resource            ./common.resource
Resource            ./onboarding.resource


*** Variables ***
# KQB4 — the funded testnet account (address only; watch = read-only, no key on device).
${KQB4_WATCH_ADDRESS}           KQB4IQTGUEICQYGBTUGCROPYEG5JPK25ACFUJUKWFPWFS3FUUZGCVHACII
${IOS_HOME_TAB}                 xpath=//XCUIElementTypeButton[@name="Home"]
# Funded read-only locators (testID -> accessibility_id on iOS).
${IOS_ACC_PORTFOLIO}            accessibility_id=account_portfolio
${IOS_ACC_PORTFOLIO_VALUE}      accessibility_id=portfolio_primary_value
# ALGO holding row (asset id 0) — present only when the account holds ALGO (funded signal).
${IOS_ALGO_ROW}                 accessibility_id=asset_row_0
${IOS_ASSET_DETAILS_SCREEN}     accessibility_id=asset_details_screen
# History tab — the account-detail material-top tab exposes a stable testID (tab_history).
${IOS_HISTORY_TAB}              accessibility_id=tab_history
${IOS_TX_ROW_ANY}               xpath=//*[starts-with(@name,'transaction_row_') or starts-with(@label,'transaction_row_')]
${IOS_TX_ROW_0}                 accessibility_id=transaction_row_0
${IOS_TX_ROW_1}                 accessibility_id=transaction_row_1
${IOS_TX_DETAILS_SCREEN}        accessibility_id=transaction_details_screen
${IOS_TX_DETAIL_AMOUNT}         accessibility_id=transaction_detail_amount
${IOS_TX_DETAIL_FROM}           accessibility_id=transaction_detail_from
${IOS_TX_DETAIL_TO}             accessibility_id=transaction_detail_to
${IOS_TX_DETAIL_FEE}            accessibility_id=transaction_detail_fee
${IOS_BUNDLE_ID}                com.algorandllc.perarn.staging
# NFTs / collectibles (KQB4 is opted into 3 testnet NFTs: Drizzy, PakTani@arc3, Algo Pixelboard).
${IOS_NFT_TAB}                  accessibility_id=tab_nfts
${IOS_COLLECTIBLE_ROW_ANY}      xpath=//*[starts-with(@name,'collectible_row_') or starts-with(@label,'collectible_row_')]
${IOS_COLLECTIBLE_DETAIL}       accessibility_id=collectible_detail_screen


*** Keywords ***
Reach Funded Watch Account
    [Documentation]    Create a throwaway wallet (via the proven Open Test Application flow) to enter
    ...                the app, switch to Testnet, add a watch account of KQB4, and select it so the
    ...                overview shows KQB4's funded testnet data.
    Set Suite Variable    ${WATCH_ACCOUNT_ADDRESS}    ${KQB4_WATCH_ADDRESS}
    Open Test Application
    Switch To Testnet Via Menu
    Add KQB4 Watch Account
    Select KQB4 Watch Account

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
    Enable Node Developer Mode
    Wait Until Element Is Visible    ${TESTNET_OPTION}    timeout=30s
    Click Element    ${TESTNET_OPTION}
    Sleep    2s
    # Settings is a pushed screen that HIDES the tab bar (no Home tab to tap), so relaunch to get a
    # clean home — the Testnet node setting persists across the relaunch.
    Terminate Application    com.algorandllc.perarn.staging
    Sleep    2s
    Activate Application    com.algorandllc.perarn.staging
    Sleep    3s
    Run Keyword And Ignore Error    Dismiss PIN Security Prompt If Present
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
    Click If Present    ${ACCOUNT_SELECTION_BUTTON}
    Run Keyword And Ignore Error    Click Element    xpath=//*[contains(@name,'KQB4') or contains(@label,'KQB4')]
    Sleep    2s
    Click If Present    ${IOS_HOME_TAB}
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s

Return To Funded Overview
    [Documentation]    Test teardown for the shared funded session: relaunch to a clean KQB4 overview
    ...                (the watch account + Testnet setting + last-selected account all persist). More
    ...                reliable than back-navigation across pushed detail/history screens on iOS.
    Terminate Application    ${IOS_BUNDLE_ID}
    Sleep    2s
    Activate Application    ${IOS_BUNDLE_ID}
    Sleep    3s
    Run Keyword And Ignore Error    Dismiss PIN Security Prompt If Present
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s

Click If Present
    [Documentation]    Click ${locator} only when it is already in the tree, and never wait for it.
    ...                Local copy: this file does not import common.resource, and adding that
    ...                import pulls in Open Test Application / Close app which collide with
    ...                common_session.resource and break every suite on ambiguity.
    ...
    ...                `Run Keyword And Ignore Error  Click Element` is NOT free on a missing
    ...                element: Click Element honours the Appium implicit timeout, so the blind
    ...                call pays the full wait before being ignored. Measured on Android: 1855 of
    ...                ~2300 seconds in a 21-test run.
    [Arguments]    ${locator}
    ${present}=    Run Keyword And Return Status    Page Should Contain Element    ${locator}
    IF    not ${present}    RETURN    ${False}
    ${ok}=    Run Keyword And Return Status    Click Element    ${locator}
    RETURN    ${ok}
