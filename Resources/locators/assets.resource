*** Settings ***
Documentation       Locators for the Assets feature — iOS. Mirrors the Android assets suite. Fund-free
...                 surface: add-asset search + opt-in CONFIRMATION sheet (assert-only). On iOS raw
...                 testIDs surface as accessibility_id directly. Entry controls (Add Asset button,
...                 asset rows) have no testID, so they use name/label xpath.

Library             AppiumLibrary


*** Variables ***
${AST_ACCOUNT_SELECTION_BUTTON}     accessibility_id=account_selection_button
${AST_MORE_BUTTON}                  accessibility_id=more_button
# Add-asset "+" button — no testID; carries the visible label "Add Asset".
${AST_ADD_ASSET_BUTTON}             accessibility_id=add_asset_button
${AST_SEARCH_INPUT}                 accessibility_id=searchable-list-search-input
# Add-asset result rows have no testID -> match the USDC result cell by its name/label.
# AssetItemView renders testID `asset_row_<assetId>` on the pressable row — target that instead
# of matching on the asset's display text, which hits label-bearing descendants rather than the
# row itself. First row after a USDC search; tapping the row requests the opt-in confirmation.
# Target USDC by its asset id (mainnet 31566704). Taking the first asset_row_ on screen was
# wrong: the add-asset list can show other rows above the search hit, so the tap landed on
# a different asset and the opt-in sheet for USDC never opened.
${AST_USDC_RESULT}                  xpath=//*[@name='asset_row_31566704']
${AST_ASSET_ROW_ANY}                xpath=(//*[starts-with(@name,'asset_row_')])[1]
# Opt-in confirmation sheet (real testIDs -> accessibility_id on iOS).
${AST_OPT_IN_CONFIRM}               accessibility_id=opt_in_confirm
${AST_OPT_IN_FEE}                   accessibility_id=opt_in_fee
${AST_OPT_IN_COPY_ID}               accessibility_id=opt_in_copy_id
# Asset detail screen (fund-dependent case).
${AST_ASSET_DETAILS_SCREEN}         accessibility_id=asset_details_screen
${AST_ALGO_ROW}                     xpath=//*[contains(@name,'Algo') or contains(@label,'Algo')]
${AST_BOTTOM_SHEET_BACKDROP}        xpath=//*[@label='Bottom sheet backdrop' or @name='Bottom sheet backdrop']

# --- Manage sheet + sort/filter/remove (PERA-4686 manage button + existing inner testIDs; iOS accessibility_id) ---
${AST_MANAGE_BUTTON}                accessibility_id=manage_assets_button
${AST_MANAGE_SORT}                  accessibility_id=manage_assets_sort
${AST_MANAGE_FILTER}                accessibility_id=manage_assets_filter
${AST_MANAGE_REMOVE}                accessibility_id=manage_assets_remove
${AST_SORT_OPTION_ANY}              xpath=//*[starts-with(@name,'asset_sort_option_') or starts-with(@label,'asset_sort_option_')]
${AST_FILTER_HIDE_ZERO}             accessibility_id=asset_filter_hide_zero_balance
${AST_FILTER_DISPLAY_NFTS}          accessibility_id=asset_filter_display_nfts
${AST_REMOVE_ASSETS_SCREEN}         accessibility_id=remove_assets_screen
# --- Phase-2 (PERA-4686) NEW testIDs: sort/filter Apply + asset-detail action buttons + select-all ---
${AST_SORT_APPLY_BUTTON}            accessibility_id=asset_sort_apply_button
${AST_FILTER_APPLY_BUTTON}          accessibility_id=asset_filter_apply_button
${AST_SELECT_ALL_BUTTON}            accessibility_id=remove_assets_select_all_button
${AST_DETAIL_SWAP_BUTTON}           accessibility_id=asset_detail_swap_button
${AST_DETAIL_SEND_BUTTON}           accessibility_id=asset_detail_send_button
${AST_DETAIL_RECEIVE_BUTTON}        accessibility_id=asset_detail_receive_button
${AST_DETAIL_COPY_BUTTON}           accessibility_id=asset_detail_copy_address_button
