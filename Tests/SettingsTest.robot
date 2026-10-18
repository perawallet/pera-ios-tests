*** Settings ***
Documentation       Settings screen test suite.
...                 Suite Setup opens the app once, imports a test account, and navigates to
...                 the Settings screen. All tests carry on from where the previous one left,
...                 returning to the Settings screen as the anchor state after each test.
...                 Suite Teardown closes the app once at the end.

Resource            ../Resources/keywords/common_session.resource
Resource            ../Resources/keywords/settings.resource

Suite Setup         Settings Suite Setup
Suite Teardown      Close app
Test Setup          Ensure On Settings Root


*** Test Cases ***
Test User should be able to navigate to Settings screen and verify all sections
    [Documentation]    Verify the Settings screen is open and all three sections are visible
    [Tags]    Settings    p2    severity:minor    reliability:stable
    Verify Settings Screen Elements

Test User should be able to navigate to Security Settings and verify all options
    [Documentation]    Verify security settings navigation and elements
    [Tags]    Settings    Security    p1    severity:blocker    reliability:stable
    Navigate to Security Settings
    Verify Security Settings Elements
    Go Back to Settings Screen

Test User should be able to toggle PIN security on/off
    [Documentation]    Tap PIN toggle to open the PIN entry bottom sheet, then dismiss via
    ...                the close button. Verifies the toggle opens the correct flow without
    ...                permanently enabling PIN (which would affect subsequent tests).
    [Tags]    Settings    Security    p1    severity:blocker    reliability:stable
    Navigate to Security Settings
    Toggle PIN Security And Dismiss
    Go Back to Settings Screen

Test User should be able to navigate to Theme Settings and verify all options
    [Documentation]    Verify theme settings navigation and options
    [Tags]    Settings    Theme    p1    severity:major    reliability:stable
    Navigate to Theme Settings
    Verify Theme Settings Elements
    Go Back to Settings Screen

Test User should be able to switch between different themes
    [Documentation]    Verify each theme radio button can be selected. Ends on System theme
    ...                to leave the app in a neutral state for subsequent tests.
    [Tags]    Settings    Theme    p1    severity:major    reliability:stable
    Navigate to Theme Settings
    Select Light Theme
    Select Dark Theme
    Select System Theme
    Go Back to Settings Screen

Test User should be able to navigate to Notifications Settings
    [Documentation]    Verify notifications settings navigation
    [Tags]    Settings    Notifications    p1    severity:major    reliability:stable
    Navigate to Notifications Settings
    Go Back to Settings Screen

Test User should be able to navigate to Passkeys Settings
    [Documentation]    Verify passkeys settings navigation
    [Tags]    Settings    Passkeys    p1    severity:blocker    reliability:stable
    Navigate to Passkeys Settings
    Go Back to Settings Screen

Test User should be able to navigate to Developer Settings and verify all options
    [Documentation]    Verify developer settings navigation and elements
    [Tags]    Settings    Developer    p1    severity:major    reliability:stable
    Navigate to Developer Settings
    Verify Developer Settings Elements
    Go Back to Settings Screen

Test User should be able to navigate to Node Settings from Developer Settings
    [Documentation]    Navigate Developer Settings → Node Settings, switch Developer Mode on and
    ...                verify the alternative-network radios are offered, then return to Settings.
    ...                There is no mainnet radio: mainnet is the non-developer default, so only
    ...                the testnet-tier networks get a row.
    [Tags]    Settings    Developer    Node    p1    severity:major    reliability:stable
    Navigate to Developer Settings
    Navigate to Node Settings
    Enable Developer Mode In Node Settings
    Wait Until Page Contains Element    ${NODE_SETTINGS_TESTNET_RADIO}    timeout=30s
    Wait Until Page Contains Element    ${NODE_SETTINGS_BETANET_RADIO}    timeout=30s
    Capture Page Screenshot
    Go Back to Developer Settings Screen
    Go Back to Settings Screen

Test User should be able to navigate to Currency Settings and verify screen loads
    [Documentation]    Navigate to Currency Settings and confirm the screen, search input,
    ...                and at least the USD item are visible. Works on Android and iOS.
    [Tags]    Settings    Currency    p2    severity:minor    reliability:stable
    Navigate to Currency Settings
    Wait Until Page Contains Element    ${SETTINGS_CURRENCY_SEARCH_INPUT}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_CURRENCY_ITEM_USD}    timeout=30s
    Go Back to Settings Screen

Test User should be able to search for a currency in Currency Settings
    [Documentation]    Type "EUR" in the currency search input and verify the EUR radio item
    ...                appears in the filtered results. Works on Android and iOS.
    [Tags]    Settings    Currency    p1    severity:major    reliability:stable
    Navigate to Currency Settings
    Search Currency    EUR
    Wait Until Page Contains Element    ${SETTINGS_CURRENCY_ITEM_EUR}    timeout=30s
    Go Back to Settings Screen

Test User should be able to select a currency in Currency Settings
    [Documentation]    Select EUR in Currency Settings, go back, navigate back, then restore
    ...                to USD so subsequent tests start from a consistent state.
    [Tags]    Settings    Currency    p1    severity:major    reliability:stable
    Navigate to Currency Settings
    Select Currency By ID    eur
    Go Back to Settings Screen
    Navigate to Currency Settings
    Wait Until Page Contains Element    ${SETTINGS_CURRENCY_ITEM_EUR}    timeout=30s
    Select Currency By ID    usd
    Go Back to Settings Screen

Test User should be able to expand Advanced Security panel and toggle Rekey Support
    [Documentation]    Expand the Advanced Security Settings panel and toggle Rekey Support
    ...                on then off to verify the control is interactive. Works on Android and iOS.
    [Tags]    Settings    Security    p1    severity:blocker    reliability:stable
    Navigate to Security Settings
    Expand Advanced Security Panel
    Toggle Rekey Support And Restore
    Go Back to Settings Screen

Test User should be able to expand Advanced Security panel and toggle Asset Freeze Support
    [Documentation]    Expand the Advanced Security Settings panel and toggle Asset Freeze
    ...                Support on then off. Works on Android and iOS.
    [Tags]    Settings    Security    p1    severity:blocker    reliability:stable
    Navigate to Security Settings
    Expand Advanced Security Panel
    Toggle Asset Freeze Support And Restore
    Go Back to Settings Screen

Test User should be able to navigate to Wallet Connect Settings and verify empty state
    [Documentation]    Navigate to Wallet Connect Settings and confirm the empty-state connect
    ...                button is visible (a fresh wallet has no active WC sessions).
    [Tags]    Settings    WalletConnect    p2    severity:minor    reliability:stable
    Navigate to Wallet Connect Settings
    Verify Wallet Connect Empty State
    Go Back to Settings Screen

Test User should be able to open the Rate App bottom sheet and dismiss it
    [Documentation]    Tap Rate Pera Wallet in the Support section to open the ratings bottom
    ...                sheet, verify the sheet is visible, then swipe to dismiss it.
    [Tags]    Settings    Support    p2    severity:minor    reliability:stable
    Open Rate App Bottom Sheet
    Dismiss Bottom Sheet By Swipe
    Wait Until Page Contains Element    ${SETTINGS_ITEM_SECURITY}    timeout=30s

Test User should be able to open and cancel the Remove All Accounts confirmation
    [Documentation]    Tap Remove All Data and Logout, verify the confirmation bottom sheet
    ...                opens, then cancel via the "Keep it" button to abort the flow.
    [Tags]    Settings    Support    p2    severity:minor    reliability:stable
    Open Remove All Accounts Confirmation
    Cancel Remove All Accounts

Test User should be able to navigate to Passkeys Settings and verify screen state
    [Documentation]    Navigate to Passkeys Settings and confirm the screen shows a valid
    ...                state — either disabled (no passkey provider) or empty (provider
    ...                available but no passkeys registered). Either is valid for a fresh device.
    [Tags]    Settings    Passkeys    p2    severity:blocker    reliability:stable
    Navigate to Passkeys Settings
    Verify Passkeys Screen State
    Go Back to Settings Screen

Test User should be able to open the Terms of Service webview
    [Documentation]    Tap Terms and Services in the Support section to open the webview
    ...                bottom sheet, verify it opens, then swipe to close and return to Settings.
    [Tags]    Settings    Support    p2    severity:minor    reliability:stable
    Open Terms of Service
    Close WebView By Swipe

Test User should be able to open the Privacy Policy webview
    [Documentation]    Tap Privacy Policy in the Support section to open the webview
    ...                bottom sheet, verify it opens, then swipe to close and return to Settings.
    [Tags]    Settings    Support    p2    severity:minor    reliability:stable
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
    Click Element    accessibility_id=onboarding_create_wallet_button
    Handle Terms Gate If Present
    Wait Until Page Contains Element    accessibility_id=name_account_name_input    timeout=30s
    Input Text    accessibility_id=name_account_name_input    TestAccount
    Click Element    accessibility_id=name_account_finish_button
    # account_screen is a PWScreen with accessible=false, which is why the check here was
    # commented out and replaced by a Log that simply asserted success. A setup that only
    # CLAIMS the wallet was created reports its failure several keywords later, somewhere
    # that looks like a different bug. account_selection_button is the real arrival signal,
    # and it is what Create Quick Test Wallet already waits for.
    Wait Until Page Contains Element    accessibility_id=account_selection_button    timeout=60s
    Dismiss PIN Security Prompt If Present
    Dismiss Banners Carousel Modal If Present For Suite

Dismiss Banners Carousel Modal If Present For Suite
    [Documentation]    v7.0.x shows a promo "banners carousel" modal over Home after the first
    ...                wallet creation; it occludes the whole surface (including the bottom tab bar)
    ...                so the next Menu-tab tap is swallowed and menu_settings_button never appears.
    ...                This bespoke setup (unlike Create Quick Test Wallet) never dismissed it.
    ...                Close it if present; no-op on later launches / when absent.
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    accessibility_id=banners_carousel_modal_close    timeout=8s
    IF    ${shown}
        Click Element    accessibility_id=banners_carousel_modal_close
        Sleep    1s
    END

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
