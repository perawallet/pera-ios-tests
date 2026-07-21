*** Settings ***
Documentation     Locators for the Assets feature — iOS. Mirrors the Android assets suite. Fund-free
...               surface: add-asset search + opt-in CONFIRMATION sheet (assert-only). On iOS raw
...               testIDs surface as accessibility_id directly. Entry controls (Add Asset button,
...               asset rows) have no testID, so they use name/label xpath.
Library           AppiumLibrary

*** Variables ***
${AST_ACCOUNT_SELECTION_BUTTON}   accessibility_id=account_selection_button
${AST_MORE_BUTTON}                accessibility_id=more_button
# Add-asset "+" button — no testID; carries the visible label "Add Asset".
${AST_ADD_ASSET_BUTTON}           xpath=//*[@name='Add Asset' or @label='Add Asset']
${AST_SEARCH_INPUT}               accessibility_id=searchable-list-search-input
# Add-asset result rows have no testID -> match the USDC result cell by its name/label.
${AST_USDC_RESULT}                xpath=//*[contains(@name,'USDC') or contains(@label,'USDC') or contains(@name,'USD Coin') or contains(@label,'USD Coin')]
# Opt-in confirmation sheet (real testIDs -> accessibility_id on iOS).
${AST_OPT_IN_CONFIRM}             accessibility_id=opt_in_confirm
${AST_OPT_IN_FEE}                 accessibility_id=opt_in_fee
${AST_OPT_IN_COPY_ID}             accessibility_id=opt_in_copy_id
# Asset detail screen (fund-dependent case).
${AST_ASSET_DETAILS_SCREEN}       accessibility_id=asset_details_screen
${AST_ALGO_ROW}                   xpath=//*[contains(@name,'Algo') or contains(@label,'Algo')]
${AST_BOTTOM_SHEET_BACKDROP}      xpath=//*[@label='Bottom sheet backdrop' or @name='Bottom sheet backdrop']
