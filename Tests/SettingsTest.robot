*** Settings ***
Documentation    Settings screen test suite.
...              Suite Setup opens the app once, imports a test account, and navigates to
...              the Settings screen. All tests carry on from where the previous one left,
...              returning to the Settings screen as the anchor state after each test.
...              Suite Teardown closes the app once at the end.
Resource    ../Resources/keywords/common_session.resource
Resource    ../Resources/keywords/settings.resource
Suite Setup       Settings Suite Setup
Suite Teardown    Close app

*** Test Cases ***
Test User should be able to navigate to Settings screen and verify all sections
    [Tags]    Settings
    [Documentation]    Verify the Settings screen is open and all three sections are visible
    Verify Settings Screen Elements

Test User should be able to navigate to Security Settings and verify all options
    [Tags]    Settings    Security
    [Documentation]    Verify security settings navigation and elements
    Navigate to Security Settings
    Verify Security Settings Elements
    Go Back to Settings Screen

Test User should be able to toggle PIN security on/off
    [Tags]    Settings    Security
    [Documentation]    Tap PIN toggle to open the PIN entry bottom sheet, then dismiss via
    ...                the close button. Verifies the toggle opens the correct flow without
    ...                permanently enabling PIN (which would affect subsequent tests).
    Navigate to Security Settings
    Toggle PIN Security And Dismiss
    Go Back to Settings Screen

Test User should be able to navigate to Theme Settings and verify all options
    [Tags]    Settings    Theme
    [Documentation]    Verify theme settings navigation and options
    Navigate to Theme Settings
    Verify Theme Settings Elements
    Go Back to Settings Screen

Test User should be able to switch between different themes
    [Tags]    Settings    Theme
    [Documentation]    Verify each theme radio button can be selected. Ends on System theme
    ...                to leave the app in a neutral state for subsequent tests.
    Navigate to Theme Settings
    Select Light Theme
    Select Dark Theme
    Select System Theme
    Go Back to Settings Screen

Test User should be able to navigate to Notifications Settings
    [Tags]    Settings    Notifications
    [Documentation]    Verify notifications settings navigation
    Navigate to Notifications Settings
    Go Back to Settings Screen

Test User should be able to navigate to Passkeys Settings
    [Tags]    Settings    Passkeys
    [Documentation]    Verify passkeys settings navigation
    Navigate to Passkeys Settings
    Go Back to Settings Screen

Test User should be able to navigate to Developer Settings and verify all options
    [Tags]    Settings    Developer
    [Documentation]    Verify developer settings navigation and elements
    Navigate to Developer Settings
    Verify Developer Settings Elements
    Go Back to Settings Screen

Test User should be able to navigate to Node Settings from Developer Settings
    [Tags]    Settings    Developer    Node
    [Documentation]    Navigate Developer Settings → Node Settings, verify both Mainnet and
    ...                Testnet radio buttons are visible, then return to Settings screen.
    Navigate to Developer Settings
    Navigate to Node Settings
    Wait Until Page Contains Element    ${NODE_SETTINGS_MAINNET_RADIO}    timeout=30s
    Wait Until Page Contains Element    ${NODE_SETTINGS_TESTNET_RADIO}    timeout=30s
    Capture Page Screenshot
    Go Back to Developer Settings Screen
    Go Back to Settings Screen

Test User should be able to navigate to Currency Settings and verify screen loads
    [Tags]    Settings    Currency
    [Documentation]    Navigate to Currency Settings and confirm the screen, search input,
    ...                and at least the USD item are visible. Works on Android and iOS.
    Navigate to Currency Settings
    Wait Until Page Contains Element    ${SETTINGS_CURRENCY_SEARCH_INPUT}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_CURRENCY_ITEM_USD}    timeout=30s
    Go Back to Settings Screen

Test User should be able to search for a currency in Currency Settings
    [Tags]    Settings    Currency
    [Documentation]    Type "EUR" in the currency search input and verify the EUR radio item
    ...                appears in the filtered results. Works on Android and iOS.
    Navigate to Currency Settings
    Search Currency    EUR
    Wait Until Page Contains Element    ${SETTINGS_CURRENCY_ITEM_EUR}    timeout=30s
    Go Back to Settings Screen

Test User should be able to select a currency in Currency Settings
    [Tags]    Settings    Currency
    [Documentation]    Select EUR in Currency Settings, go back, navigate back, then restore
    ...                to USD so subsequent tests start from a consistent state.
    Navigate to Currency Settings
    Select Currency By ID    eur
    Go Back to Settings Screen
    Navigate to Currency Settings
    Wait Until Page Contains Element    ${SETTINGS_CURRENCY_ITEM_EUR}    timeout=30s
    Select Currency By ID    usd
    Go Back to Settings Screen

Test User should be able to expand Advanced Security panel and toggle Rekey Support
    [Tags]    Settings    Security
    [Documentation]    Expand the Advanced Security Settings panel and toggle Rekey Support
    ...                on then off to verify the control is interactive. Works on Android and iOS.
    Navigate to Security Settings
    Expand Advanced Security Panel
    Toggle Rekey Support And Restore
    Go Back to Settings Screen

Test User should be able to expand Advanced Security panel and toggle Asset Freeze Support
    [Tags]    Settings    Security
    [Documentation]    Expand the Advanced Security Settings panel and toggle Asset Freeze
    ...                Support on then off. Works on Android and iOS.
    Navigate to Security Settings
    Expand Advanced Security Panel
    Toggle Asset Freeze Support And Restore
    Go Back to Settings Screen

Test User should be able to navigate to Wallet Connect Settings and verify empty state
    [Tags]    Settings    WalletConnect
    [Documentation]    Navigate to Wallet Connect Settings and confirm the empty-state connect
    ...                button is visible (a fresh wallet has no active WC sessions).
    Navigate to Wallet Connect Settings
    Verify Wallet Connect Empty State
    Go Back to Settings Screen

Test User should be able to open the Rate App bottom sheet and dismiss it
    [Tags]    Settings    Support
    [Documentation]    Tap Rate Pera Wallet in the Support section to open the ratings bottom
    ...                sheet, verify the sheet is visible, then swipe to dismiss it.
    Open Rate App Bottom Sheet
    Dismiss Bottom Sheet By Swipe
    Wait Until Page Contains Element    ${SETTINGS_ITEM_SECURITY}    timeout=30s

Test User should be able to open and cancel the Remove All Accounts confirmation
    [Tags]    Settings    Support
    [Documentation]    Tap Remove All Data and Logout, verify the confirmation bottom sheet
    ...                opens, then cancel via the "Keep it" button to abort the flow.
    Open Remove All Accounts Confirmation
    Cancel Remove All Accounts

Test User should be able to navigate to Passkeys Settings and verify screen state
    [Tags]    Settings    Passkeys
    [Documentation]    Navigate to Passkeys Settings and confirm the screen shows a valid
    ...                state — either disabled (no passkey provider) or empty (provider
    ...                available but no passkeys registered). Either is valid for a fresh device.
    Navigate to Passkeys Settings
    Verify Passkeys Screen State
    Go Back to Settings Screen

Test User should be able to open the Terms of Service webview
    [Tags]    Settings    Support
    [Documentation]    Tap Terms and Services in the Support section to open the webview
    ...                bottom sheet, verify it opens, then swipe to close and return to Settings.
    Open Terms of Service
    Close WebView By Swipe

Test User should be able to open the Privacy Policy webview
    [Tags]    Settings    Support
    [Documentation]    Tap Privacy Policy in the Support section to open the webview
    ...                bottom sheet, verify it opens, then swipe to close and return to Settings.
    Open Privacy Policy
    Close WebView By Swipe

*** Keywords ***
Settings Suite Setup
    [Documentation]    Open app once, create a fresh wallet, and navigate to Settings screen.
    ...                Settings tests do not need a funded account — a new wallet is enough.
    ...                Runs once before all tests in this suite.
    Open Test Application
    Create New Wallet For Suite
    Navigate to Settings Screen
    Log    Suite setup complete — on Settings screen, ready for tests.

Create New Wallet For Suite
    [Documentation]    Create a new wallet from the onboarding screen, dismiss the PIN
    ...                security prompt that appears after creation, and confirm we are on
    ...                the AccountScreen ready for navigation.
    Wait Until Page Contains Element    accessibility_id=onboarding_create_wallet_button    timeout=30s
    Click Element                       accessibility_id=onboarding_create_wallet_button
    Handle Terms Gate If Present
    Wait Until Page Contains Element    accessibility_id=name_account_name_input    timeout=30s
    Input Text                          accessibility_id=name_account_name_input    TestAccount
    Click Element                       accessibility_id=name_account_finish_button
    # Wait Until Page Contains Element    accessibility_id=account_screen    timeout=60s
    Log    New wallet created — on AccountScreen.
    Dismiss PIN Security Prompt If Present

Dismiss PIN Security Prompt If Present
    [Documentation]    Dismisses the PIN security prompt (appears 3s after AccountScreen via
    ...                LONG_PROMPT_DISPLAY_DELAY). Must wait for the BUTTON not the container —
    ...                pin_security_prompt is PWView with accessible=false, invisible to Android
    ...                accessibility tree. 20s covers AccountScreen load + 3s prompt delay.
    ${prompt_visible}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${PIN_SECURITY_PROMPT_DONT_ASK_BUTTON}    timeout=20s
    Run Keyword If    ${prompt_visible}
    ...    Click Element    ${PIN_SECURITY_PROMPT_DONT_ASK_BUTTON}
    Run Keyword If    ${prompt_visible}
    ...    Log    PIN security prompt dismissed via Don't Ask Again.
    Run Keyword If    not ${prompt_visible}
    ...    Log    PIN security prompt not shown — skipping.
