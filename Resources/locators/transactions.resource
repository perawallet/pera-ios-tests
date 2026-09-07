*** Settings ***
Documentation       Locators for Transactions/Activity + Notifications — iOS. Mirrors Android. Fund-free
...                 surface: account History tab empty-state, tab switching, notifications center.
...                 iOS raw testIDs surface as accessibility_id. Tab buttons / empty states have no
...                 testID (tapped by label / asserted by text).

Library             AppiumLibrary


*** Variables ***
${TX_ACCOUNT_SELECTION}     accessibility_id=account_selection_button
${TX_MORE_BUTTON}           accessibility_id=more_button
# Account tabs are a PWPager, which derives each tab's id as tab_<key lowercased>. Matching the
# visible label instead broke when the navigator was replaced: the other two tabs were moved to
# the id and Overview was left behind on text.
${TX_OVERVIEW_TAB}          accessibility_id=tab_overview
${TX_NFTS_TAB}              accessibility_id=tab_nfts
${TX_HISTORY_TAB}           accessibility_id=tab_history
${TX_HISTORY_EMPTY_TEXT}    xpath=//*[contains(@name,'No transactions found') or contains(@label,'No transactions found')]
# NFT tab empty state — body "Welcome to your NFT Gallery! ..." (distinctive; title is just "NFTs").
${TX_NFT_EMPTY_TEXT}        xpath=//*[contains(@name,'NFT Gallery') or contains(@label,'NFT Gallery')]
${TX_NOTIFICATIONS_ICON}    accessibility_id=notifications_icon
${TX_INBOX_SCREEN}          accessibility_id=inbox_screen
${TX_INBOX_EMPTY}           accessibility_id=inbox_empty_state
# v7.0.1: Messages is a material-top tab pager (Inbox | Notifications). The default tab can be
# Notifications when there are unread notifications, which pushes inbox_screen off-screen (dropped
# from the iOS a11y tree). Tap tab_inbox to bring it on-screen. Tab bar is always present.
${TX_INBOX_TAB}             accessibility_id=tab_inbox
${TX_NOTIF_TAB}             accessibility_id=tab_notifications
${TX_NOTIF_EMPTY_TEXT}      xpath=//*[contains(@name,'No current notifications') or contains(@label,'No current notifications')]
${TX_MESSAGES_ANY}          xpath=//*[@name='inbox_screen' or @name='inbox_empty_state' or contains(@name,'Notifications') or contains(@name,'Inbox') or contains(@label,'Inbox')]

# --- Transaction detail (PERA-4686 transaction_row_* + existing transaction_details_screen; iOS) ---
${TX_ROW_ANY}               xpath=//*[starts-with(@name,'transaction_row_') or starts-with(@label,'transaction_row_')]
${TX_DETAILS_SCREEN}        accessibility_id=transaction_details_screen
