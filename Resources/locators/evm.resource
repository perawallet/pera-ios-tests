*** Settings ***
Documentation       EVM / multichain locators (iOS). testIDs map to accessibilityIdentifier, so
...                 accessibility_id works directly. Chain-suffixed rows use the literal chain id.


*** Variables ***
# --- Account options → Networks section ---
${EVM_NETWORKS_TITLE}               accessibility_id=account_networks_title
${EVM_NET_ALGO_ROW}                 accessibility_id=account_network_algorand
${EVM_NET_ALGO_COPY}                accessibility_id=account_network_algorand_copy
${EVM_NET_ALGO_QR}                  accessibility_id=account_network_algorand_qr
${EVM_NET_ALGO_EXPAND}              accessibility_id=account_network_algorand_expand
${EVM_NET_ETH_ROW}                  accessibility_id=account_network_ethereum
${EVM_NET_ETH_ADD}                  accessibility_id=account_network_ethereum_add
${EVM_NET_ETH_COPY}                 accessibility_id=account_network_ethereum_copy
${EVM_NET_ETH_QR}                   accessibility_id=account_network_ethereum_qr
${EVM_ALGO_MIN_BALANCE}             accessibility_id=account_algorand_min_balance
${EVM_OPT_REKEY}                    accessibility_id=account_option_rekey-account

# --- Account-type info sheet ---
${EVM_TYPE_INFO_BUTTON}             accessibility_id=account-type-info-button
${EVM_TYPE_INFO_LEARN_MORE}         accessibility_id=account-type-info-learn-more-button
${EVM_UNREACHABLE_NOTE}             accessibility_id=account_networks_unreachable_note
${EVM_UNREACHABLE_LEARN_MORE}       accessibility_id=account_networks_unreachable_learn_more

# --- Wallet structure (multichain) ---
# 'See wallet structure' toggle has no testID — tap by its label.
${EVM_SEE_WALLET_STRUCTURE}         xpath=//*[@name='See wallet structure' or @label='See wallet structure']
${EVM_STRUCTURE_ROW_ANY}            xpath=//*[starts-with(@name,'account_structure_row_') or starts-with(@label,'account_structure_row_')]
${EVM_STRUCTURE_ADDR_ETH}           accessibility_id=account_structure_address_ethereum
${EVM_CHAIN_ICON_ETH}               xpath=//*[@name='chain_icon_ethereum' or @name='chain_icon_stack_ethereum' or @label='chain_icon_ethereum']

# --- Asset network filter (home assets list) ---
${EVM_ASSET_FILTER}                 accessibility_id=asset_network_filter
${EVM_ASSET_FILTER_ALL}             accessibility_id=asset_network_filter_all
${EVM_ASSET_FILTER_ALGO}            accessibility_id=asset_network_filter_algorand
${EVM_ASSET_FILTER_ETH}             accessibility_id=asset_network_filter_ethereum

# --- Add-asset network chips (Add Asset search; from build config, fund-free) ---
${EVM_ADD_ASSET_FILTER_ALGO}        accessibility_id=add_asset_network_filter_algorand
${EVM_ADD_ASSET_FILTER_ETH}         accessibility_id=add_asset_network_filter_ethereum

# The add-network success toast carries no testID — assert by text.
${EVM_TOAST_ETH_ADDED}              Ethereum added

# --- Phase 3: EVM dApp transaction review (needs wc-harness + a funded EVM account) ---
${EVM_REVIEW_AMOUNT}                accessibility_id=ethereum_review_amount
${EVM_REVIEW_SENDER}                accessibility_id=ethereum_review_sender
${EVM_REVIEW_ASSET}                 accessibility_id=ethereum_review_asset
${EVM_REVIEW_FEE}                   accessibility_id=ethereum_review_fee
${EVM_REVIEW_VIEW_DETAILS}          accessibility_id=ethereum_view_details
${EVM_REVIEW_PREVIEW_ROW}           accessibility_id=transaction_preview_row
${EVM_APPROVAL_ASSET}               accessibility_id=ethereum_approval_asset
${EVM_APPROVAL_SPENDER}             accessibility_id=ethereum_approval_spender
${EVM_APPROVAL_REVOKE_NOTE}         accessibility_id=ethereum_approval_revoke_note
${EVM_CONTRACT_CALL_WARNING}        accessibility_id=ethereum_contract_call_warning
