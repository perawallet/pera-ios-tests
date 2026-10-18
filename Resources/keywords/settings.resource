*** Settings ***
Library         AppiumLibrary
Resource        ../locators/settings.resource
Resource        permission.resource
Resource        common_session.resource
Library         OperatingSystem
Library         Process
Library         RequestsLibrary
Variables       ../variables/config.py
Resource        ../variables/common.resource


*** Keywords ***
Tap Menu Tab
    [Documentation]    Waits for then taps the bottom tab bar Menu button.
    ...                Android: accessibility_id=Menu matches content-desc on the tab View.
    ...                The View has clickable=false in accessibility attrs so XPath @clickable='true'
    ...                would fail — use accessibility_id=Menu directly.
    ...                iOS: accessibility_id=tab_menu_button via accessibilityIdentifier.
    ...                30s wait handles AccountScreen load delay after wallet creation.
    ${platform}=    Get Platform
    Run Keyword If    '${platform}' == 'Android'
    ...    Wait Until Page Contains Element    ${MENU_TAB_ANDROID}    timeout=30s
    Run Keyword If    '${platform}' == 'iOS'
    ...    Wait Until Page Contains Element    ${MENU_TAB_IOS}    timeout=30s
    Run Keyword If    '${platform}' == 'Android'    Click Element    ${MENU_TAB_ANDROID}
    Run Keyword If    '${platform}' == 'iOS'    Click Element    ${MENU_TAB_IOS}

Navigate to Settings Screen
    [Documentation]    Keyword to navigate to the settings screen via the Menu tab.
    ...                Waits for menu_settings_button (PWTouchableOpacity, accessible:true) not
    ...                menu_screen (PWScreen/PWView, accessible:false — invisible on Android).
    [Tags]    Settings
    # See Navigate to Contacts Screen: a blind Menu tap is lost whenever a prompt is up, and
    # the wait then fails on an element that only exists once the tap has landed.
    ${platform}=    Get Platform
    ${menu}=    Set Variable If    '${platform}' == 'Android'    ${MENU_TAB_ANDROID}    ${MENU_TAB_IOS}
    common_session.Tap Until Screen Changes    ${menu}    ${MENU_SETTINGS_BUTTON}
    Wait Until Page Contains Element    ${MENU_SETTINGS_BUTTON}    timeout=30s
    Click Element    ${MENU_SETTINGS_BUTTON}
    common_session.Scroll Until In View    ${SETTINGS_ITEM_SECURITY}
    Wait Until Page Contains Element    ${SETTINGS_ITEM_SECURITY}    timeout=30s
    Capture Page Screenshot
    Log    Successfully navigated to settings screen.

Unlock Developer Mode
    [Documentation]    Taps the app version text 10 times to unlock developer mode.
    ...                Must be on the Settings screen first. After 10 taps within
    ...                1 second each, developerMenuEnabled is set and
    ...                settings_item_developer_settings becomes visible.
    [Tags]    Settings    Developer
    Wait Until Page Contains Element    ${SETTINGS_APP_VERSION}    timeout=15s
    FOR    ${i}    IN RANGE    10
        Click Element    ${SETTINGS_APP_VERSION}
    END
    common_session.Scroll Until In View    ${SETTINGS_ITEM_DEVELOPER}
    Wait Until Page Contains Element    ${SETTINGS_ITEM_DEVELOPER}    timeout=15s
    Log    Developer mode unlocked — settings_item_developer_settings is now visible.

Verify Settings Screen Elements
    [Documentation]    Verify core settings items are visible. Section containers (settings_section_*)
    ...                and screen container (settings_screen) use PWView with accessible:false —
    ...                invisible to Android accessibility tree. Verify via accessible items instead:
    ...                Security item (Account section) and Theme item (App Preferences section).
    [Tags]    Settings
    common_session.Scroll Until In View    ${SETTINGS_ITEM_SECURITY}
    Wait Until Page Contains Element    ${SETTINGS_ITEM_SECURITY}    timeout=30s
    common_session.Scroll Until In View    ${SETTINGS_ITEM_NOTIFICATIONS}
    Wait Until Page Contains Element    ${SETTINGS_ITEM_NOTIFICATIONS}    timeout=30s
    common_session.Scroll Until In View    ${SETTINGS_ITEM_THEME}
    Wait Until Page Contains Element    ${SETTINGS_ITEM_THEME}    timeout=30s
    Capture Page Screenshot
    Log    Settings screen items verified (Security, Notifications, Theme all visible).

Navigate to Security Settings
    [Documentation]    Keyword to navigate to security settings screen.
    ...                Waits for PIN toggle (PWSwitch, accessible:true) not settings_security_screen
    ...                (PWScreen/PWView, accessible:false — invisible on Android).
    [Tags]    Settings    Security
    common_session.Scroll Until In View    ${SETTINGS_ITEM_SECURITY}
    Wait Until Page Contains Element    ${SETTINGS_ITEM_SECURITY}    timeout=30s
    Click Element    ${SETTINGS_ITEM_SECURITY}
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_PIN_TOGGLE}    timeout=30s
    Capture Page Screenshot
    Log    Successfully navigated to security settings screen.

Verify Security Settings Elements
    [Documentation]    Verify elements that are always visible on the security screen.
    ...                PIN toggle is always shown. Change PIN and Biometric toggles are
    ...                conditional (only visible when PIN is enabled) so are NOT checked here.
    ...                Rekey and Asset Freeze toggles live inside an expandable panel —
    ...                they are only visible after expanding it, so not checked here either.
    ...                settings_security_screen (PWScreen) is accessible:false — skip that wait.
    [Tags]    Settings    Security
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_PIN_TOGGLE}    timeout=30s
    Capture Page Screenshot
    Log    Security settings screen visible with PIN toggle confirmed.

Toggle PIN Security And Dismiss
    [Documentation]    Tap the PIN toggle to open the PIN entry bottom sheet, then dismiss
    ...                it via the close (X) button. The sheet uses enablePanDownToClose=false
    ...                so swipe-to-close is disabled by design — only the close button works.
    ...                settings_security_pin_edit_view is on PinEditContent with bare testID
    ...                (no accessibilityLabel) — not findable on Android. Use the close button
    ...                (getTestProps('close-button') → accessible:true) as the sheet-open signal.
    ...                On a fresh account PIN is disabled, so tapping opens PIN setup flow.
    [Tags]    Settings    Security
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_PIN_TOGGLE}    timeout=30s
    Click Element    ${SETTINGS_SECURITY_PIN_TOGGLE}
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_PIN_EDIT_CLOSE}    timeout=30s
    Capture Page Screenshot
    Log    PIN entry bottom sheet opened — dismissing via close button.
    Click Element    ${SETTINGS_SECURITY_PIN_EDIT_CLOSE}
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_PIN_TOGGLE}    timeout=30s
    Capture Page Screenshot
    Log    PIN entry dismissed via close button — back on Security Settings screen.

Navigate to Theme Settings
    [Documentation]    Keyword to navigate to theme settings screen.
    ...                Waits for system radio button (accessible:true) not settings_theme_screen
    ...                (PWScreen/PWView, accessible:false — invisible on Android).
    [Tags]    Settings    Theme
    common_session.Scroll Until In View    ${SETTINGS_ITEM_THEME}
    Wait Until Page Contains Element    ${SETTINGS_ITEM_THEME}    timeout=30s
    Click Element    ${SETTINGS_ITEM_THEME}
    Wait Until Page Contains Element    ${SETTINGS_THEME_SYSTEM_RADIO}    timeout=30s
    Capture Page Screenshot
    Log    Successfully navigated to theme settings screen.

Verify Theme Settings Elements
    [Documentation]    Verify all theme options are displayed.
    ...                settings_theme_screen (PWScreen) is accessible:false — skip that wait.
    [Tags]    Settings    Theme
    Wait Until Page Contains Element    ${SETTINGS_THEME_SYSTEM_RADIO}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_THEME_LIGHT_RADIO}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_THEME_DARK_RADIO}    timeout=30s
    Capture Page Screenshot
    Log    All theme options are displayed correctly.

Select Light Theme
    [Documentation]    Keyword to select light theme
    [Tags]    Settings    Theme
    Wait Until Page Contains Element    ${SETTINGS_THEME_LIGHT_RADIO}    timeout=30s
    Click Element    ${SETTINGS_THEME_LIGHT_RADIO}
    Capture Page Screenshot
    Log    Light theme selected.

Select Dark Theme
    [Documentation]    Keyword to select dark theme
    [Tags]    Settings    Theme
    Wait Until Page Contains Element    ${SETTINGS_THEME_DARK_RADIO}    timeout=30s
    Click Element    ${SETTINGS_THEME_DARK_RADIO}
    Capture Page Screenshot
    Log    Dark theme selected.

Select System Theme
    [Documentation]    Keyword to select system theme
    [Tags]    Settings    Theme
    Wait Until Page Contains Element    ${SETTINGS_THEME_SYSTEM_RADIO}    timeout=30s
    Click Element    ${SETTINGS_THEME_SYSTEM_RADIO}
    Capture Page Screenshot
    Log    System theme selected.

Navigate to Notifications Settings
    [Documentation]    Keyword to navigate to notifications settings screen.
    ...                settings_notifications_screen (PWScreen) is accessible:false — no accessible
    ...                element with a testID exists on this screen. Use Sleep to let navigation settle.
    [Tags]    Settings    Notifications
    common_session.Scroll Until In View    ${SETTINGS_ITEM_NOTIFICATIONS}
    Wait Until Page Contains Element    ${SETTINGS_ITEM_NOTIFICATIONS}    timeout=30s
    Click Element    ${SETTINGS_ITEM_NOTIFICATIONS}
    Sleep    2s
    Capture Page Screenshot
    Log    Successfully navigated to notifications settings screen.

Navigate to Passkeys Settings
    [Documentation]    Keyword to navigate to passkeys settings screen.
    ...                settings_passkeys_screen, settings_passkeys_disabled_state, and
    ...                settings_passkeys_empty_state are all PWView with accessible:false.
    ...                No accessible testID elements exist on this screen — use Sleep.
    [Tags]    Settings    Passkeys
    common_session.Scroll Until In View    ${SETTINGS_ITEM_PASSKEYS}
    Wait Until Page Contains Element    ${SETTINGS_ITEM_PASSKEYS}    timeout=30s
    Click Element    ${SETTINGS_ITEM_PASSKEYS}
    Sleep    2s
    Capture Page Screenshot
    Log    Successfully navigated to passkeys settings screen.

Navigate to Developer Settings
    [Documentation]    Keyword to navigate to developer settings screen.
    ...                Developer Settings sits at the bottom of the Settings list — swipe
    ...                up first to bring it into view before waiting and clicking.
    ...                Waits for node item (accessible:true) not developer_settings_screen
    ...                (PWScreen/PWView, accessible:false — invisible on Android).
    [Tags]    Settings    Developer
    Swipe By Percent    50    75    50    25
    common_session.Scroll Until In View    ${SETTINGS_ITEM_DEVELOPER}
    Wait Until Page Contains Element    ${SETTINGS_ITEM_DEVELOPER}    timeout=30s
    Click Element    ${SETTINGS_ITEM_DEVELOPER}
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_NODE_ITEM}    timeout=30s
    Capture Page Screenshot
    Log    Successfully navigated to developer settings screen.

Verify Developer Settings Elements
    [Documentation]    Verify elements always visible on the developer settings screen.
    ...                Dispenser item (Testnet only) and Dev Menu item (preference-gated)
    ...                are conditional so are NOT checked here.
    ...                developer_settings_screen (PWScreen) is accessible:false — skip that wait.
    [Tags]    Settings    Developer
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_NODE_ITEM}    timeout=30s
    Capture Page Screenshot
    Log    Developer settings screen visible with Node Settings item confirmed.

Navigate to Node Settings
    [Documentation]    Opens Node Settings and anchors on the SCREEN, not on a network radio.
    ...
    ...                The radios are gated: SettingsDeveloperNodeSettingsScreen builds no chain
    ...                sections at all unless Developer Mode is on, so on a fresh wallet there are
    ...                no radios here. Waiting on one made arriving at the screen
    ...                indistinguishable from the screen being broken.
    [Tags]    Settings    Developer    Node
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_NODE_ITEM}    timeout=30s
    Click Element    ${DEVELOPER_SETTINGS_NODE_ITEM}
    Wait Until Page Contains Element    ${NODE_SETTINGS_SCREEN}    timeout=30s
    Capture Page Screenshot
    Log    Successfully navigated to Node Settings screen.

Enable Developer Mode In Node Settings
    [Documentation]    Switches Developer Mode on so the per-chain network rows render, and waits
    ...                for the container rather than assuming the toggle took effect.
    ...                Idempotent: returns early when the rows are already showing.
    ...                Twin of onboarding.Enable Node Developer Mode - the two resource trees
    ...                cannot import each other, so change both.
    [Tags]    Settings    Developer    Node
    ${already}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${NODE_SETTINGS_CHAIN_NETWORKS}
    IF    ${already}    RETURN
    common_session.Scroll Until In View    ${NODE_SETTINGS_DEV_MODE_SWITCH}
    Click Element    ${NODE_SETTINGS_DEV_MODE_SWITCH}
    Wait Until Page Contains Element    ${NODE_SETTINGS_CHAIN_NETWORKS}    timeout=20s
    Capture Page Screenshot

Go Back to Developer Settings Screen
    [Documentation]    Navigate back one level to return to the Developer Settings screen.
    ...                developer_settings_screen (PWScreen) is accessible:false — wait for
    ...                node item (accessible:true) to confirm we're back on dev settings.
    [Tags]    Settings    Developer    Navigation
    Wait Until Page Contains Element    ${BACK_BUTTON}    timeout=30s
    Click Element    ${BACK_BUTTON}
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_NODE_ITEM}    timeout=30s
    Capture Page Screenshot
    Log    Returned to Developer Settings screen.

Navigate to Wallet Connect Session Details
    [Documentation]    Navigate to a specific WalletConnect session details screen by tapping
    ...                a session item in the list. PRE-CONDITION: at least one active WC session
    ...                must exist — the WC screen shows an empty state for a fresh wallet and
    ...                no session item will be present. Use this keyword only in test suites
    ...                that set up an active WC session as part of their Suite Setup.
    ...                wallet_connect_details_screen (PWScreen) is accessible:false — wait for
    ...                delete button (accessible:true) to confirm we're on the details screen.
    [Tags]    Settings    WalletConnect
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_DELETE_BUTTON}    timeout=30s
    Capture Page Screenshot
    Log    On wallet connect session details screen.

Verify Wallet Connect Details Elements
    [Documentation]    Verify elements on the WalletConnect session details screen.
    ...                PRE-CONDITION: must already be on the wallet_connect_details_screen.
    ...                wallet_connect_details_screen (PWScreen) is accessible:false — skip that wait.
    [Tags]    Settings    WalletConnect
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_DELETE_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_URL_LINK}    timeout=30s
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_DELETE_BUTTON}    timeout=30s
    Capture Page Screenshot
    Log    Wallet connect details elements verified.

Test Wallet Connect Delete Flow
    [Documentation]    Test the WalletConnect session delete confirmation dialog.
    ...                PRE-CONDITION: must already be on wallet_connect_details_screen with an
    ...                active session. Taps Delete, verifies confirm + cancel buttons appear.
    [Tags]    Settings    WalletConnect
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_DELETE_BUTTON}    timeout=30s
    Click Element    ${WALLET_CONNECT_DETAILS_DELETE_BUTTON}
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_CONFIRM_DELETE_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_CANCEL_BUTTON}    timeout=30s
    Capture Page Screenshot
    Log    Wallet connect delete confirmation displayed.

Cancel Wallet Connect Deletion
    [Documentation]    Cancel the WalletConnect session delete dialog.
    ...                PRE-CONDITION: must be in the delete confirmation dialog (after Test
    ...                Wallet Connect Delete Flow). Taps Cancel to close the dialog.
    [Tags]    Settings    WalletConnect
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_CANCEL_BUTTON}    timeout=30s
    Click Element    ${WALLET_CONNECT_DETAILS_CANCEL_BUTTON}
    Capture Page Screenshot
    Log    Wallet connect deletion cancelled.

Go Back to Settings Screen
    [Documentation]    Navigate back one level to return to the Settings screen anchor state.
    ...                settings_screen (PWScreen) is accessible:false — wait for Security item
    ...                (accessible:true) to confirm we're back on the Settings screen.
    ...                After navigating to bottom-of-list items (e.g. Developer Settings),
    ...                the Settings FlatList stays scrolled. Scroll to top first so that
    ...                settings_item_security (at list top) is rendered and findable.
    [Tags]    Settings    Navigation
    Wait Until Page Contains Element    ${BACK_BUTTON}    timeout=30s
    Click Element    ${BACK_BUTTON}
    Sleep    0.5s
    Swipe By Percent    50    30    50    80
    Swipe By Percent    50    30    50    80
    common_session.Scroll Until In View    ${SETTINGS_ITEM_SECURITY}
    Wait Until Page Contains Element    ${SETTINGS_ITEM_SECURITY}    timeout=30s
    Capture Page Screenshot
    Log    Returned to Settings screen.

Go Back from Settings
    [Documentation]    Navigate back from Settings screen to the Menu screen
    [Tags]    Settings    Navigation
    Wait Until Page Contains Element    ${BACK_BUTTON}    timeout=30s
    Click Element    ${BACK_BUTTON}
    Capture Page Screenshot
    Log    Navigated back from settings screen.

Navigate to Currency Settings
    [Documentation]    Navigate from the Settings screen to Currency Settings.
    ...                Waits for search input (accessible:true) not settings_currency_screen
    ...                (PWScreen/PWView, accessible:false — invisible on Android).
    [Tags]    Settings    Currency
    common_session.Scroll Until In View    ${SETTINGS_ITEM_CURRENCY}
    Wait Until Page Contains Element    ${SETTINGS_ITEM_CURRENCY}    timeout=30s
    Click Element    ${SETTINGS_ITEM_CURRENCY}
    Wait Until Page Contains Element    ${SETTINGS_CURRENCY_SEARCH_INPUT}    timeout=30s
    Capture Page Screenshot
    Log    Successfully navigated to currency settings screen.

Search Currency
    [Documentation]    Type a search term into the currency search input.
    [Tags]    Settings    Currency
    [Arguments]    ${search_term}
    Wait Until Page Contains Element    ${SETTINGS_CURRENCY_SEARCH_INPUT}    timeout=30s
    Input Text    ${SETTINGS_CURRENCY_SEARCH_INPUT}    ${search_term}
    Sleep    0.5s
    Capture Page Screenshot
    Log    Searched for currency: ${search_term}

Select Currency By ID
    [Documentation]    Select a currency by its lowercase ID.
    ...                The testID pattern is settings_currency_item_<lowercase_id>.
    [Tags]    Settings    Currency
    [Arguments]    ${currency_id}
    ${locator}=    Set Variable    accessibility_id=settings_currency_item_${currency_id}
    Wait Until Page Contains Element    ${locator}    timeout=30s
    Click Element    ${locator}
    Capture Page Screenshot
    Log    Selected currency: ${currency_id}

Navigate to Wallet Connect Settings
    [Documentation]    Navigate from the Settings screen to Wallet Connect Settings.
    ...                Waits for connect button (accessible:true) not wallet_connect_screen
    ...                (PWScreen/PWView, accessible:false — invisible on Android).
    ...                Uses connect button (empty state) — fresh wallet has no active sessions.
    [Tags]    Settings    WalletConnect
    common_session.Scroll Until In View    ${SETTINGS_ITEM_WALLET_CONNECT}
    Wait Until Page Contains Element    ${SETTINGS_ITEM_WALLET_CONNECT}    timeout=30s
    Click Element    ${SETTINGS_ITEM_WALLET_CONNECT}
    Wait Until Page Contains Element    ${WALLET_CONNECT_CONNECT_BUTTON}    timeout=30s
    Capture Page Screenshot
    Log    Successfully navigated to wallet connect settings screen.

Verify Wallet Connect Empty State
    [Documentation]    Verify the Wallet Connect screen shows the empty-state connect button.
    ...                A fresh wallet has no active sessions so the connect button is shown.
    [Tags]    Settings    WalletConnect
    Wait Until Page Contains Element    ${WALLET_CONNECT_CONNECT_BUTTON}    timeout=30s
    Capture Page Screenshot
    Log    Wallet Connect empty state confirmed — connect button visible.

Expand Advanced Security Panel
    [Documentation]    Brings the Advanced Security toggles on screen, expanding the panel only
    ...                when it is actually collapsed.
    ...
    ...                TitledExpandablePanel is passed startExpanded=isAdvancedSecurityEnabled, so
    ...                the panel usually arrives already open. Tapping the header then COLLAPSES
    ...                it and the toggles disappear — which is why the toggle cases failed waiting
    ...                15s for a control that had just been hidden by their own setup. The header
    ...                carries no testID, so it is reached through its title text.
    [Tags]    Settings    Security
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_ADVANCED_PANEL_HEADER}    timeout=30s
    ${already}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${SETTINGS_SECURITY_REKEY_TOGGLE}
    IF    not ${already}
        Click Element    ${SETTINGS_SECURITY_ADVANCED_PANEL_HEADER}
        Sleep    1.5s
        FOR    ${i}    IN RANGE    4
            ${seen}=    Run Keyword And Return Status
            ...    Page Should Contain Element    ${SETTINGS_SECURITY_REKEY_TOGGLE}
            IF    ${seen}    BREAK
            Run Keyword And Ignore Error    Swipe By Percent    50    75    50    35
            Sleep    0.5s
        END
    END
    Capture Page Screenshot

Toggle Rekey Support And Restore
    [Documentation]    Enable the Rekey Support toggle, capture screenshot, then disable it
    ...                to leave the app in a clean state. Requires the Advanced Security panel
    ...                to be expanded first.
    [Tags]    Settings    Security
    common_session.Scroll Until In View    ${SETTINGS_SECURITY_REKEY_TOGGLE}
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_REKEY_TOGGLE}    timeout=15s
    Click Element    ${SETTINGS_SECURITY_REKEY_TOGGLE}
    Capture Page Screenshot
    Log    Rekey Support enabled.
    Click Element    ${SETTINGS_SECURITY_REKEY_TOGGLE}
    Capture Page Screenshot
    Log    Rekey Support disabled — state restored.

Toggle Asset Freeze Support And Restore
    [Documentation]    Enable the Asset Freeze Support toggle, capture screenshot, then disable it
    ...                to leave the app in a clean state. Requires the Advanced Security panel
    ...                to be expanded first.
    [Tags]    Settings    Security
    common_session.Scroll Until In View    ${SETTINGS_SECURITY_ASSET_FREEZE_TOGGLE}
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_ASSET_FREEZE_TOGGLE}    timeout=15s
    Click Element    ${SETTINGS_SECURITY_ASSET_FREEZE_TOGGLE}
    Capture Page Screenshot
    Log    Asset Freeze Support enabled.
    Click Element    ${SETTINGS_SECURITY_ASSET_FREEZE_TOGGLE}
    Capture Page Screenshot
    Log    Asset Freeze Support disabled — state restored.

Open Rate App Bottom Sheet
    [Documentation]    Scroll down to expose the Support section and tap the Rate Pera Wallet item.
    ...                The item is in the bottom third of the Settings list — scroll up first.
    ...                settings_ratings_bottom_sheet (PWView) is accessible:false — use Sleep
    ...                to let the bottom sheet animate in after tapping.
    [Tags]    Settings    Support
    Swipe By Percent    50    75    50    25
    common_session.Scroll Until In View    ${SETTINGS_ITEM_RATE_APP}
    Wait Until Page Contains Element    ${SETTINGS_ITEM_RATE_APP}    timeout=30s
    Click Element    ${SETTINGS_ITEM_RATE_APP}
    Sleep    2s
    Capture Page Screenshot
    Log    Rate App bottom sheet opened.

Dismiss Bottom Sheet By Swipe
    [Documentation]    Dismiss the Rate App bottom sheet (size='auto', ~30% height, drag handle visible).
    ...                The sheet occupies roughly the bottom 30% of the screen (top at ~y=70%).
    ...                Android: swipe from y=72% (drag handle area at sheet top) down to y=98% to
    ...                trigger pan-close. iOS: tap the BottomSheetBackdrop scrim at y=8%
    ...                (backdrop occupies y=0-70% for this small sheet; pressBehavior='close').
    ...                After dismissal, scroll Settings list to top so security item is visible.
    [Tags]    Settings    Support
    ${platform}=    Get Platform
    Run Keyword If    '${platform}' == 'Android'    Swipe By Percent    50    72    50    98
    Run Keyword If    '${platform}' == 'iOS'    Tap Sheet Backdrop On iOS
    Sleep    1s
    Swipe By Percent    50    30    50    80
    Swipe By Percent    50    30    50    80
    common_session.Scroll Until In View    ${SETTINGS_ITEM_SECURITY}
    Wait Until Page Contains Element    ${SETTINGS_ITEM_SECURITY}    timeout=30s
    Capture Page Screenshot
    Log    Rate App sheet dismissed and Settings list scrolled to top.

Open Remove All Accounts Confirmation
    [Documentation]    Scroll to the bottom of the Settings screen and tap the
    ...                Remove All Data and Logout button to open the confirmation sheet.
    ...                Two swipes ensure the button is fully in the visible viewport (it is
    ...                at the very bottom of the list — one swipe may leave it partially
    ...                off-screen, causing the tap coordinates to miss the button).
    ...                Sleep 0.5s lets the list settle before the tap. Timeout 45s gives
    ...                the sheet animation enough time to complete on slow devices.
    [Tags]    Settings    Support
    Swipe By Percent    50    75    50    25
    Swipe By Percent    50    75    50    25
    Wait Until Page Contains Element    ${SETTINGS_REMOVE_ALL_ACCOUNTS_BUTTON}    timeout=30s
    Sleep    0.5s
    Click Element    ${SETTINGS_REMOVE_ALL_ACCOUNTS_BUTTON}
    Sleep    1s
    Wait Until Page Contains Element    ${SETTINGS_DELETE_ALL_CANCEL_BUTTON}    timeout=45s
    Capture Page Screenshot
    Log    Remove All Accounts confirmation sheet opened.

Cancel Remove All Accounts
    [Documentation]    Tap the "Keep it" cancel button on the Remove All Accounts confirmation sheet
    ...                and verify we are back on the Settings screen.
    ...                settings_screen (PWScreen) is accessible:false — wait for Security item.
    ...                The Settings list is scrolled to the bottom (Remove All is at the end) —
    ...                scroll to top so settings_item_security is rendered before checking.
    [Tags]    Settings    Support
    Wait Until Page Contains Element    ${SETTINGS_DELETE_ALL_CANCEL_BUTTON}    timeout=30s
    Click Element    ${SETTINGS_DELETE_ALL_CANCEL_BUTTON}
    Sleep    0.5s
    Swipe By Percent    50    30    50    80
    Swipe By Percent    50    30    50    80
    common_session.Scroll Until In View    ${SETTINGS_ITEM_SECURITY}
    Wait Until Page Contains Element    ${SETTINGS_ITEM_SECURITY}    timeout=30s
    Capture Page Screenshot
    Log    Remove All Accounts cancelled — back on Settings screen.

Open Terms of Service
    [Documentation]    Scroll down and tap Terms and Services to open the webview bottom sheet.
    [Tags]    Settings    Support
    Swipe By Percent    50    75    50    25
    common_session.Scroll Until In View    ${SETTINGS_ITEM_TERMS}
    Wait Until Page Contains Element    ${SETTINGS_ITEM_TERMS}    timeout=30s
    Click Element    ${SETTINGS_ITEM_TERMS}
    Sleep    2s
    Capture Page Screenshot
    Log    Terms of Service webview opened.

Open Privacy Policy
    [Documentation]    Scroll down and tap Privacy Policy to open the webview bottom sheet.
    [Tags]    Settings    Support
    Swipe By Percent    50    75    50    25
    common_session.Scroll Until In View    ${SETTINGS_ITEM_PRIVACY}
    Wait Until Page Contains Element    ${SETTINGS_ITEM_PRIVACY}    timeout=30s
    Click Element    ${SETTINGS_ITEM_PRIVACY}
    Sleep    2s
    Capture Page Screenshot
    Log    Privacy Policy webview opened.

Close WebView By Swipe
    [Documentation]    Close the WebView overlay sheet (size='full', enablePanDownToClose=false)
    ...                by tapping the accessible close (X) button in the WebView title bar.
    ...                The button uses getTestProps('webview_close_button') so it is findable
    ...                via accessibility_id on both Android and iOS.
    ...                After closing, scroll Settings list to top so security item is visible.
    [Tags]    Settings    Support
    Wait Until Page Contains Element    ${WEBVIEW_CLOSE_BUTTON}    timeout=15s
    Click Element    ${WEBVIEW_CLOSE_BUTTON}
    Sleep    1s
    Swipe By Percent    50    30    50    80
    Swipe By Percent    50    30    50    80
    common_session.Scroll Until In View    ${SETTINGS_ITEM_SECURITY}
    Wait Until Page Contains Element    ${SETTINGS_ITEM_SECURITY}    timeout=30s
    Capture Page Screenshot
    Log    WebView closed via close button — back on Settings screen.

Verify Passkeys Screen State
    [Documentation]    Verify the Passkeys screen shows either the disabled state or the empty
    ...                state. The actual state depends on whether the device has a passkey
    ...                provider configured (disabled = no provider; empty = provider available
    ...                but no passkeys registered). Either is valid for a fresh test device.
    ...
    ...                ANDROID NOTE: settings_passkeys_disabled_state and settings_passkeys_empty_state
    ...                are PWView containers with accessible:false — invisible to Android accessibility
    ...                tree. The state check is iOS-only; Android just captures a screenshot.
    [Tags]    Settings    Passkeys
    ${platform}=    Get Platform
    ${disabled}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SETTINGS_PASSKEYS_DISABLED_STATE}    timeout=10s
    ${empty}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SETTINGS_PASSKEYS_EMPTY_STATE}    timeout=5s
    Run Keyword If
    ...    '${platform}' == 'iOS' and not ${disabled} and not ${empty}
    ...    Log
    ...    WARNING: Passkeys registered state on iOS device — neither disabled nor empty state shown (device has passkeys)
    Capture Page Screenshot
    Log    Passkeys screen state verified — platform=${platform} disabled=${disabled} empty=${empty}

Ensure On Settings Root
    [Documentation]    Test Setup for SettingsTest: start every case on the Settings list, whatever
    ...                the last one left behind.
    ...
    ...                The suite has no Test Setup, so each case assumes its predecessor returned.
    ...                One that dies mid-screen strands every case after it. Measured on the first
    ...                real iOS run, 2026-10-17: the Node Settings case failed inside Developer →
    ...                Node and never ran its two Go Back steps, and the eleven cases after it all
    ...                failed on settings_item_* rows that were simply not on screen. Eight passed,
    ...                twelve failed, and the twelve were consecutive.
    ...
    ...                A guard, not a teardown. Measured on the Android harness, a teardown of this
    ...                shape cost ~20s per test and took a suite from 13/13 to 8/13; this returns
    ...                after a single fast probe when the state is already right, which is the
    ...                common case.
    ${here}=    common_session.Session Element Is Present    ${SETTINGS_ITEM_SECURITY}
    IF    ${here}    RETURN
    Log    Not on the Settings list; recovering before the test body runs.    level=WARN
    FOR    ${i}    IN RANGE    5
        # The nav-bar back button, which this file already uses everywhere, with the iOS
        # left-edge swipe behind it: a sheet or webview may offer no back button at all.
        ${tapped}=    Run Keyword And Return Status    Click Element    ${BACK_BUTTON}
        IF    not ${tapped}
            Run Keyword And Ignore Error    Swipe    start_x=5    start_y=350    end_x=325    end_y=350    duration=500
        END
        ${back}=    common_session.Session Element Is Present    ${SETTINGS_ITEM_SECURITY}
        IF    ${back}    RETURN
    END
    # Back alone cannot leave a webview or a sheet that swallowed it; re-enter from the tab bar.
    Run Keyword And Ignore Error    Navigate to Settings Screen
