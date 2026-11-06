*** Settings ***
Library     AppiumLibrary


*** Variables ***
# Menu Screen (entry point to Settings)
${MENU_SCREEN}                                      accessibility_id=menu_screen
# Menu tab — platform-specific:
#    Android: content-desc="Menu" on android.view.View — accessible:true via React Navigation.
#    The View has clickable=false in accessibility attrs so @clickable='true' XPath fails.
#    Use accessibility_id=Menu directly (content-desc match).
#    iOS: tabBarButtonTestID="tab_menu_button" sets accessibilityIdentifier → accessibility_id=tab_menu_button
#    Use Tap Menu Tab keyword (in settings_keywords.robot) which selects the right locator via Get Platform.
${MENU_TAB_ANDROID}                                 accessibility_id=Menu
${MENU_TAB_IOS}                                     accessibility_id=tab_menu_button
${MENU_SETTINGS_BUTTON}                             accessibility_id=menu_settings_button

# Settings Screen Elements
${SETTINGS_SCREEN}                                  accessibility_id=settings_screen
# Sections are dynamically named from i18n titles: Account, App Preferences, Support
${SETTINGS_SECTION_ACCOUNT}                         accessibility_id=settings_section_account
${SETTINGS_SECTION_APP_PREFERENCES}                 accessibility_id=settings_section_app_preferences
${SETTINGS_SECTION_SUPPORT}                         accessibility_id=settings_section_support

# Settings Menu Items (testID = settings_item_<title.toLowerCase().replace(/\s+/g,'_')>)
${SETTINGS_ITEM_SECURITY}                           accessibility_id=settings_item_security
${SETTINGS_ITEM_NOTIFICATIONS}                      accessibility_id=settings_item_notifications
${SETTINGS_ITEM_WALLET_CONNECT}                     accessibility_id=settings_item_walletconnect_sessions
${SETTINGS_ITEM_PASSKEYS}                           accessibility_id=settings_item_passkeys
${SETTINGS_ITEM_CURRENCY}                           accessibility_id=settings_item_currency
${SETTINGS_ITEM_THEME}                              accessibility_id=settings_item_theme
${SETTINGS_ITEM_DEVELOPER}                          accessibility_id=settings_item_developer_settings
${SETTINGS_APP_VERSION}                             accessibility_id=settings_app_version

# Security Settings Screen
${SETTINGS_SECURITY_SCREEN}                         accessibility_id=settings_security_screen
${SETTINGS_SECURITY_PIN_TOGGLE}                     accessibility_id=settings_security_pin_toggle
${SETTINGS_SECURITY_CHANGE_PIN_BUTTON}              accessibility_id=settings_security_change_pin_button
${SETTINGS_SECURITY_BIOMETRIC_TOGGLE}               accessibility_id=settings_security_biometric_toggle
# Advanced Security panel has no testID on its expand button — click the title text which
# bubbles up to the parent PWTouchableOpacity. Android uses @content-desc; iOS uses @name.
${SETTINGS_SECURITY_ADVANCED_PANEL_HEADER}          xpath=//*[@content-desc='Advanced Security Settings' or @name='Advanced Security Settings']
${SETTINGS_SECURITY_REKEY_TOGGLE}                   accessibility_id=settings_security_rekey_toggle
${SETTINGS_SECURITY_ASSET_FREEZE_TOGGLE}            accessibility_id=settings_security_asset_freeze_toggle
${SETTINGS_SECURITY_PIN_EDIT_VIEW}                  accessibility_id=settings_security_pin_edit_view

# ─── PERA-4283 Duress PIN / shake-to-lock ────────────────────────────────────
# Both toggles sit behind the Firebase Remote Config flag `enable_duress_pin` (local
# default false), so their ABSENCE means the flag is off for this build rather than a
# stale locator — the keywords must distinguish the two.
${SETTINGS_SECURITY_DURESS_TOGGLE}                  accessibility_id=settings_security_duress_pin_toggle
${SETTINGS_SECURITY_SHAKE_TOGGLE}                   accessibility_id=settings_security_shake_to_lock_toggle
# The PIN sheet carries one testID for the whole view and none per step, so the step is
# identified by its title. iOS exposes text as name/label (not @text), and the titles
# contain a newline ("Choose your\n6-digit PIN"), so match the first line only.
${PIN_SETUP_TITLE}                                  xpath=//*[contains(@name,'Choose your') or contains(@label,'Choose your')]
${PIN_CONFIRM_TITLE}                                xpath=//*[contains(@name,'Re-enter your') or contains(@label,'Re-enter your')]
${PIN_VERIFY_TITLE}                                 xpath=//*[contains(@name,'Enter your PIN') or contains(@label,'Enter your PIN')]
${PIN_LOGGING_IN}                                   xpath=//*[contains(@name,'Logging in') or contains(@label,'Logging in')]
# After MAX_PIN_ATTEMPTS_BEFORE_LOCKOUT (5) wrong PINs the app swaps the PIN pad for a
# LockoutView — so the unlock title is GONE during a lockout, and asserting it there is
# asserting the wrong screen.
${PIN_LOCKOUT_VIEW}                                 xpath=//*[contains(@name,'Too many incorrect PIN attempts') or contains(@label,'Too many incorrect PIN attempts')]
${PIN_LOCKOUT_RESET_BUTTON}                         xpath=//*[contains(@name,'Reset All Data') or contains(@label,'Reset All Data')]
${PIN_CHANGE_OLD_TITLE}                             xpath=//*[contains(@name,'Enter your old') or contains(@label,'Enter your old')]
${DURESS_MATCHES_REGULAR_ERROR}                     xpath=//*[contains(@name,'must be different from your regular PIN') or contains(@label,'must be different from your regular PIN')]
# Close button inside the PIN entry bottom sheet (cross icon, top-left)
# PWIcon renders SVG — bare testID only sets accessibilityIdentifier on iOS, not accessibilityLabel.
# XPath @name/@content-desc works once PinEditContent.tsx uses getTestProps('close-button').
${SETTINGS_SECURITY_PIN_EDIT_CLOSE}                 xpath=//*[@content-desc='close-button' or @name='close-button']

# Currency Settings Screen
${SETTINGS_CURRENCY_SCREEN}                         accessibility_id=settings_currency_screen
${SETTINGS_CURRENCY_SEARCH_INPUT}                   accessibility_id=settings_currency_search_input
${SETTINGS_CURRENCY_ITEM_USD}                       accessibility_id=settings_currency_item_usd
${SETTINGS_CURRENCY_ITEM_EUR}                       accessibility_id=settings_currency_item_eur

# Theme Settings Screen
${SETTINGS_THEME_SCREEN}                            accessibility_id=settings_theme_screen
${SETTINGS_THEME_SYSTEM_RADIO}                      accessibility_id=settings_theme_system_radio
${SETTINGS_THEME_LIGHT_RADIO}                       accessibility_id=settings_theme_light_radio
${SETTINGS_THEME_DARK_RADIO}                        accessibility_id=settings_theme_dark_radio

# Notifications Settings Screen
${SETTINGS_NOTIFICATIONS_SCREEN}                    accessibility_id=settings_notifications_screen

# Passkeys Settings Screen
${SETTINGS_PASSKEYS_SCREEN}                         accessibility_id=settings_passkeys_screen
# State indicators shown inside the Passkeys screen depending on device configuration
${SETTINGS_PASSKEYS_DISABLED_STATE}                 accessibility_id=settings_passkeys_disabled_state
${SETTINGS_PASSKEYS_EMPTY_STATE}                    accessibility_id=settings_passkeys_empty_state

# Wallet Connect Settings Screen (empty-state UI; populated UI uses WalletConnectDetails locators)
${WALLET_CONNECT_SCREEN}                            accessibility_id=wallet_connect_screen
${WALLET_CONNECT_CONNECT_BUTTON}                    accessibility_id=wallet_connect_connect_button
${WALLET_CONNECT_CLEAR_ALL_BUTTON}                  accessibility_id=wallet_connect_clear_all_button

# Developer Settings Screen
${DEVELOPER_SETTINGS_SCREEN}                        accessibility_id=developer_settings_screen
${DEVELOPER_SETTINGS_NODE_ITEM}                     accessibility_id=developer_settings_node_item
# NOTE: dispenser_item only shows on Testnet; menu_item only shows when developerMenuEnabled preference is on
${DEVELOPER_SETTINGS_DISPENSER_ITEM}                accessibility_id=developer_settings_dispenser_item

# Support section settings items
# testID pattern: settings_item_${page.title.toLowerCase().replace(/\s+/g,'_')}
${SETTINGS_ITEM_RATE_APP}                           accessibility_id=settings_item_rate_pera_wallet
${SETTINGS_ITEM_TERMS}                              accessibility_id=settings_item_terms_and_services
${SETTINGS_ITEM_PRIVACY}                            accessibility_id=settings_item_privacy_policy

# Settings main screen action button
${SETTINGS_REMOVE_ALL_ACCOUNTS_BUTTON}              accessibility_id=settings_remove_all_accounts_button
# Buttons in the delete-all confirmation bottom sheet
${SETTINGS_DELETE_ALL_CONFIRM_BUTTON}               accessibility_id=settings_delete_all_confirm_button
${SETTINGS_DELETE_ALL_CANCEL_BUTTON}                accessibility_id=settings_delete_all_cancel_button

# Developer sub-screens (accessible via Developer Settings → Dev Menu, requires developer unlock)
${MANAGE_CACHE_SCREEN}                              accessibility_id=manage_cache_screen
${MANAGE_CACHE_REFRESH_BUTTON}                      accessibility_id=manage_cache_refresh_button
${MANAGE_CACHE_RESET_BANNERS_BUTTON}                accessibility_id=manage_cache_reset_banners_button
${MANAGE_CACHE_CLEAR_FLAGS_BUTTON}                  accessibility_id=manage_cache_clear_flags_button
${APP_INTEGRITY_SCREEN}                             accessibility_id=app_integrity_screen
${APP_INTEGRITY_RUN_HANDSHAKE_BUTTON}               accessibility_id=app_integrity_run_handshake_button
${APP_INTEGRITY_VERIFY_TOKEN_BUTTON}                accessibility_id=app_integrity_verify_token_button

# Node Settings Screen
${NODE_SETTINGS_SCREEN}                             accessibility_id=node_settings_screen
# The radios carry the CHAIN in their id now - node_settings_<chainId>_<networkId>_radio, e.g.
# node_settings_algorand_testnet_radio - since the screen became a per-chain network list
# (NodeSettingsChainNetworks). There is no MAINNET radio on any build: the screen filters to
# network.tier == 'testnet', because mainnet is the non-developer default and only the
# alternative networks get a row. Waiting on a _mainnet_radio suffix waited for something that
# cannot render.
#
# The list is also gated - SettingsDeveloperNodeSettingsScreen returns no sections at all unless
# Developer Mode is on - so the switch must be flipped before any radio can be asserted.
${NODE_SETTINGS_DEV_MODE_SWITCH}                    accessibility_id=node_settings_developer_mode_switch
${NODE_SETTINGS_CHAIN_NETWORKS}                     accessibility_id=node_settings_chain_networks
${NODE_SETTINGS_TESTNET_RADIO}                      accessibility_id=node_settings_algorand_testnet_radio
${NODE_SETTINGS_BETANET_RADIO}                      accessibility_id=node_settings_algorand_betanet_radio

# Wallet Connect Details Screen
${WALLET_CONNECT_DETAILS_SCREEN}                    accessibility_id=wallet_connect_details_screen
${WALLET_CONNECT_DETAILS_URL_LINK}                  accessibility_id=wallet_connect_details_url_link
${WALLET_CONNECT_DETAILS_DELETE_BUTTON}             accessibility_id=wallet_connect_details_delete_button
${WALLET_CONNECT_DETAILS_CONFIRM_DELETE_BUTTON}     accessibility_id=wallet_connect_details_confirm_delete_button
${WALLET_CONNECT_DETAILS_CANCEL_BUTTON}             accessibility_id=wallet_connect_details_cancel_button

# Bottom Sheets
${SETTINGS_DELETE_ALL_CONFIRM_BOTTOM_SHEET}         accessibility_id=settings_delete_all_confirm_bottom_sheet
${SETTINGS_DELETE_ALL_SUCCESS_BOTTOM_SHEET}         accessibility_id=settings_delete_all_success_bottom_sheet
${SETTINGS_RATINGS_BOTTOM_SHEET}                    accessibility_id=settings_ratings_bottom_sheet
${WEBVIEW_CLOSE_BUTTON}                             accessibility_id=webview_close_button

# PIN Security Prompt (appears after account creation)
${PIN_SECURITY_PROMPT}                              accessibility_id=pin_security_prompt
${PIN_SECURITY_PROMPT_NOT_NOW_BUTTON}               accessibility_id=pin_security_prompt_not_now_button
${PIN_SECURITY_PROMPT_SET_PIN_BUTTON}               accessibility_id=pin_security_prompt_set_pin_button
${PIN_SECURITY_PROMPT_DONT_ASK_BUTTON}              accessibility_id=pin_security_prompt_dont_ask_button

# Navigation Elements
# BACK_BUTTON is defined in contacts/settings/stake (navigation_back_button) AND in
# multisig/onboarding ('icon back'). Robot resolves a colliding variable from the FIRST
# imported resource file, so which back button a suite got depended on its import order -
# six suites (CloudBackup, the four Duress ones, FeatureFlags) import both. All five
# definitions now match EITHER id, which is the union of what the two forms matched, so the
# order no longer decides and each screen still finds its own back button.
${BACK_BUTTON}                                      xpath=//*[@name='navigation_back_button' or @name='icon back']
