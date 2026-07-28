*** Settings ***
Documentation     Locators for Transactions/Activity + Notifications — iOS. Mirrors Android. Fund-free
...               surface: account History tab empty-state, tab switching, notifications center.
...               iOS raw testIDs surface as accessibility_id. Tab buttons / empty states have no
...               testID (tapped by label / asserted by text).
Library           AppiumLibrary

*** Variables ***
${TX_ACCOUNT_SELECTION}       accessibility_id=account_selection_button
${TX_MORE_BUTTON}             accessibility_id=more_button
# iOS material-top tabs expose a DOUBLED aggregated label ("History, History" — active+inactive
# layer text, like the bottom PWTabBar), so match with contains, not exact.
${TX_OVERVIEW_TAB}            xpath=//*[contains(@name,'Overview') or contains(@label,'Overview')]
${TX_NFTS_TAB}                xpath=//*[contains(@name,'NFTs') or contains(@label,'NFTs')]
${TX_HISTORY_TAB}             xpath=//*[contains(@name,'History') or contains(@label,'History')]
${TX_HISTORY_EMPTY_TEXT}      xpath=//*[contains(@name,'No transactions found') or contains(@label,'No transactions found')]
# NFT tab empty state — body "Welcome to your NFT Gallery! ..." (distinctive; title is just "NFTs").
${TX_NFT_EMPTY_TEXT}          xpath=//*[contains(@name,'NFT Gallery') or contains(@label,'NFT Gallery')]
${TX_NOTIFICATIONS_ICON}      accessibility_id=notifications_icon
${TX_INBOX_SCREEN}            accessibility_id=inbox_screen
${TX_INBOX_EMPTY}             accessibility_id=inbox_empty_state
${TX_NOTIF_EMPTY_TEXT}        xpath=//*[contains(@name,'No current notifications') or contains(@label,'No current notifications')]
${TX_MESSAGES_ANY}            xpath=//*[@name='inbox_screen' or @name='inbox_empty_state' or contains(@name,'Notifications') or contains(@name,'Inbox') or contains(@label,'Inbox')]

# --- Transaction detail (PERA-4686 transaction_row_* + existing transaction_details_screen; iOS) ---
${TX_ROW_ANY}                 xpath=//*[starts-with(@name,'transaction_row_') or starts-with(@label,'transaction_row_')]
${TX_DETAILS_SCREEN}          accessibility_id=transaction_details_screen
