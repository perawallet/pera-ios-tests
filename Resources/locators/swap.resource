*** Settings ***
Library     AppiumLibrary


*** Variables ***
# Swap testIDs are cross-platform (accessibility id == testID). iOS-specific entries noted.
${SWAP_STAGING_BUNDLE_ID}               com.algorandllc.perarn.staging

# ── Entry / navigation ───────────────────────────────────────────────────────
# The Swap tab has no explicit tabBarButtonTestID, so it falls back to its label.
${SWAP_TAB}                             accessibility_id=Swap
${SWAP_AGE_GATE_CONFIRM}                xpath=//*[@label='I am 18 or older' or @name='I am 18 or older' or @text='I am 18 or older']
${SWAP_ACCOUNT_SELECTION_BUTTON}        accessibility_id=account_selection_button
# @gorhom bottom-sheet chrome — used by the teardown to dismiss a covering sheet.
${SWAP_BOTTOM_SHEET_BACKDROP}           xpath=//*[@label='Bottom sheet backdrop' or @name='Bottom sheet backdrop']
${SWAP_BOTTOM_SHEET_HANDLE}             xpath=//*[@label='Bottom sheet handle' or @name='Bottom sheet handle']

# ── Introduction sheet (first-time only) ─────────────────────────────────────
${SWAP_INTRO_START_BUTTON}              accessibility_id=swap-intro-start-button

# ── Asset selection (S-C — PERA-4441 testIDs) ────────────────────────────────
${SWAP_PAY_ASSET_SELECTOR}              accessibility_id=swap-pay-asset-selector
${SWAP_RECEIVE_ASSET_SELECTOR}          accessibility_id=swap-receive-asset-selector
${SWAP_FLIP_BUTTON}                     accessibility_id=swap-flip-button
${SWAP_ASSET_SEARCH}                    accessibility_id=searchable-list-search-input
# Asset rows: pay picker = asset-list-item-<id> (shared list), receive picker = swap-asset-item-<id>.
${SWAP_PAY_ASSET_ROW_ANY}               xpath=//*[starts-with(@name,'asset-list-item-')]
# Receive ("to") rows are swap-asset-item-<id>; accept the generic asset-list-item-<id> too, since the
# shared row view can surface either depending on the asset source.
${SWAP_RECEIVE_ASSET_ROW_ANY}           xpath=//*[starts-with(@name,'swap-asset-item-') or starts-with(@name,'asset-list-item-')]

# ── Swap form ────────────────────────────────────────────────────────────────
${SWAP_PAY_INPUT}                       accessibility_id=swap-pay-input
${SWAP_RECEIVE_AMOUNT}                  accessibility_id=swap-receive-amount
${SWAP_BUTTON}                          accessibility_id=swap-button
${SWAP_MAX_BUTTON}                      accessibility_id=swap-max-button
${SWAP_CONFIGURE_BUTTON}                accessibility_id=swap-configure-button
${SWAP_PROVIDER_ROW}                    accessibility_id=swap-provider-row

# ── Configuration sheet ──────────────────────────────────────────────────────
${SWAP_CONFIG_SLIPPAGE_INPUT}           accessibility_id=swap-config-slippage-input
${SWAP_CONFIG_SLIPPAGE_CUSTOM}          accessibility_id=swap-config-slippage-chip-custom
${SWAP_CONFIG_APPLY}                    accessibility_id=swap-config-apply

# ── Provider sheet ───────────────────────────────────────────────────────────
${SWAP_PROVIDER_OPTION_AUTO}            accessibility_id=swap-provider-option-auto
${SWAP_PROVIDER_APPLY}                  accessibility_id=swap-provider-apply

# ── Confirmation sheet (Tier 2 — funds-gated; skip-guarded in Tier-1) ────────
${SWAP_CONFIRM_SLIDE}                   accessibility_id=swap-confirm-slide
${SWAP_CONFIRM_WARNING}                 accessibility_id=swap-confirm-warning

# ── History & pairs ──────────────────────────────────────────────────────────
${SWAP_PAIR_HISTORY_WIDGET}             accessibility_id=swap-pair-history-widget
${SWAP_PAIR_HISTORY_SEE_ALL}            accessibility_id=swap-pair-history-see-all
${SWAP_HISTORY_LIST}                    accessibility_id=swap-history-list

# ── Swap-V2 gap coverage: provider manual-select + Top-5 ─────────────────────
${SWAP_PROVIDER_OPTION_NONAUTO}         xpath=//*[starts-with(@name,'swap-provider-option-') and @name!='swap-provider-option-auto']
# The swap form's pair strip is the user's OWN swap history on the selected chain
# (useDistinctPairsHistoryQuery), not a global top-5: PERA-5921 replaced swap-top-pairs /
# swap-top-pair-N with swap-pair-history-widget / swap-pair-chip-<assetIn>-<assetOut>.
# The widget renders nothing at all when that history is empty, which is every fund-free run.
${SWAP_PAIR_CHIP_FIRST}                 xpath=(//*[starts-with(@name,'swap-pair-chip-')])[1]
${SWAP_PAIR_CHIP_ANY}                   xpath=//*[starts-with(@name,'swap-pair-chip-')]

# ── Swap-V2 Batch-2 (need app testIDs shipping via swap-ui-testids PR) ────────
${SWAP_INFO_BUTTON}                     accessibility_id=swap_info_button
${SWAP_QUOTE_ERROR}                     accessibility_id=swap_quote_error
${SWAP_LOCAL_CURRENCY_TOGGLE}           accessibility_id=swap_local_currency_toggle
${SWAP_ACCOUNT_SELECT_TITLE}            xpath=//*[contains(@name,'Select') or contains(@label,'Select') or contains(@name,'Account') or contains(@label,'Account')]
${SWAP_BALANCE_LABEL}                   xpath=//*[contains(@name,'Balance') or contains(@label,'Balance')]
${SWAP_CHOOSE_ASSET}                    xpath=//*[contains(@name,'Choose an asset') or contains(@label,'Choose an asset')]

# ── Swap-V2 gap coverage (PERA-2795) ─────────────────────────────────────────
# Confirmation detail values. Labels were already matchable by text; these read the
# VALUE node, which is what an assertion on a money amount actually needs.
${SWAP_CONFIRM_RATE_VALUE}              accessibility_id=swap-confirm-rate
${SWAP_CONFIRM_PROVIDER_VALUE}          accessibility_id=swap-confirm-provider
${SWAP_CONFIRM_SLIPPAGE_VALUE}          accessibility_id=swap-confirm-slippage
${SWAP_CONFIRM_PRICE_IMPACT_VALUE}      accessibility_id=swap-confirm-price-impact
${SWAP_CONFIRM_MIN_RECEIVED_VALUE}      accessibility_id=swap-confirm-min-received
${SWAP_CONFIRM_PERA_FEE_VALUE}          accessibility_id=swap-confirm-pera-fee
${SWAP_RECEIVE_AMOUNT_VALUE}            accessibility_id=swap-receive-amount

# Empty / insufficient states (exact en.json strings).
${SWAP_EMPTY_STATE_ANY}                 xpath=//*[@name='Nothing to swap' or @label='Nothing to swap' or @name='Balance too low' or @label='Balance too low']
${SWAP_INSUFFICIENT_BALANCE}            accessibility_id=swap_insufficient_balance
${SWAP_NO_MATCHING_ASSETS}              xpath=//*[@name='No Matching Assets' or @label='No Matching Assets']
${SWAP_HISTORY_EMPTY_TITLE}             xpath=//*[@name='No swaps yet' or @label='No swaps yet']
${SWAP_PAIR_HISTORY_TITLE}              xpath=//*[@name='Swap History' or @label='Swap History']

# History rows are swap-history-item-<uuid> — match by prefix, the id is server-side.
${SWAP_HISTORY_ROW_ANY}                 xpath=(//*[starts-with(@name,'swap-history-item-')])[1]

# Configuration: custom balance percentage.
${SWAP_CONFIG_BALANCE_INPUT}            accessibility_id=swap-config-balance-input
# There is no custom balance CHIP - BALANCE_PRESETS is [25,50,75,100] and the free-form value goes
# straight into the input above. Only slippage has a custom chip. A swap-config-balance-chip-custom
# locator sat here and has never matched anything.
${SWAP_CONFIG_BALANCE_ERROR}            xpath=//*[contains(@name,'Balance percentage must be between') or contains(@label,'Balance percentage must be between')]

# Account-selection rows, for the balance-sort assertion.
${SWAP_ACCOUNT_ROW_ANY}                 xpath=//*[starts-with(@name,'account_switcher_row_')]

# USDC (mainnet 31566704) is verified and pooled against ALGO — a stable probe for the
# receive picker listing trusted, in-pool assets.
${SWAP_USDC_RECEIVE_ROW}                xpath=//*[@name='swap-asset-item-31566704' or @name='asset-list-item-31566704']
