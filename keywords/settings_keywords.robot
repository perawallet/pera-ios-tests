*** Settings ***
Library    AppiumLibrary
Resource    ../locators/settings_locators.robot
Resource    ../utils_and_variables/common_vars.robot

*** Keywords ***

# ─── Navigation ─────────────────────────────────────────────────────────────────

Navigate to Settings Screen
    [Documentation]    Opens Settings from the account screen via the settings icon.
    Wait Until Page Contains Element    ${ACCOUNT_SCREEN_SETTINGS_BUTTON}    timeout=30s
    Click Element    ${ACCOUNT_SCREEN_SETTINGS_BUTTON}
    Wait Until Page Contains Element    ${SETTINGS_SCREEN}    timeout=30s
    Capture Page Screenshot

Go Back From Settings
    [Documentation]    Navigates back from the Settings screen to the account screen.
    Wait Until Page Contains Element    ${BACK_BUTTON}    timeout=30s
    Click Element    ${BACK_BUTTON}
    Capture Page Screenshot

Go Back From Sub Settings
    [Documentation]    Navigates back one level from any settings sub-screen (e.g. Security → Settings).
    Wait Until Page Contains Element    ${BACK_BUTTON}    timeout=30s
    Click Element    ${BACK_BUTTON}
    Wait Until Page Contains Element    ${SETTINGS_SCREEN}    timeout=30s
    Capture Page Screenshot

# ─── Main Settings Screen ────────────────────────────────────────────────────────

Verify Settings Screen Elements
    [Documentation]    Confirms all main settings sections are present on the settings screen.
    Wait Until Page Contains Element    ${SETTINGS_SCREEN}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECTION_SECURITY}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECTION_THEME}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECTION_NOTIFICATIONS}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECTION_PASSKEYS}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECTION_WALLET_CONNECT}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECTION_DEVELOPER}    timeout=30s
    Capture Page Screenshot

# ─── Security Settings ───────────────────────────────────────────────────────────

Navigate to Security Settings
    [Documentation]    Taps the Security item from the Settings screen and waits for the security screen.
    Wait Until Page Contains Element    ${SETTINGS_ITEM_SECURITY}    timeout=30s
    Click Element    ${SETTINGS_ITEM_SECURITY}
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_SCREEN}    timeout=30s
    Capture Page Screenshot

Verify Security Settings Elements
    [Documentation]    Confirms all security controls are visible: PIN toggle, change PIN, biometric,
    ...    advanced, rekey, and asset freeze toggles.
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_SCREEN}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_PIN_TOGGLE}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_CHANGE_PIN_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_BIOMETRIC_TOGGLE}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_ADVANCED_TOGGLE}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_REKEY_TOGGLE}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_ASSET_FREEZE_TOGGLE}    timeout=30s
    Capture Page Screenshot

Tap PIN Security Toggle
    [Documentation]    Taps the PIN security toggle and confirms the PIN edit/setup view appears.
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_PIN_TOGGLE}    timeout=30s
    Click Element    ${SETTINGS_SECURITY_PIN_TOGGLE}
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_PIN_EDIT_VIEW}    timeout=30s
    Capture Page Screenshot

Tap Change PIN Button
    [Documentation]    Taps the Change PIN button from the security screen.
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_CHANGE_PIN_BUTTON}    timeout=30s
    Click Element    ${SETTINGS_SECURITY_CHANGE_PIN_BUTTON}
    Capture Page Screenshot

# ─── Theme Settings ──────────────────────────────────────────────────────────────

Navigate to Theme Settings
    [Documentation]    Taps the Theme item from the Settings screen and waits for the theme screen.
    Wait Until Page Contains Element    ${SETTINGS_ITEM_THEME}    timeout=30s
    Click Element    ${SETTINGS_ITEM_THEME}
    Wait Until Page Contains Element    ${SETTINGS_THEME_SCREEN}    timeout=30s
    Capture Page Screenshot

Verify Theme Options Are Displayed
    [Documentation]    Confirms Light, Dark, and System theme radio buttons are all visible.
    Wait Until Page Contains Element    ${SETTINGS_THEME_SCREEN}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_THEME_SYSTEM_RADIO}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_THEME_LIGHT_RADIO}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_THEME_DARK_RADIO}    timeout=30s
    Capture Page Screenshot

Select Light Theme
    [Documentation]    Selects the Light theme option.
    Wait Until Page Contains Element    ${SETTINGS_THEME_LIGHT_RADIO}    timeout=30s
    Click Element    ${SETTINGS_THEME_LIGHT_RADIO}
    Capture Page Screenshot

Select Dark Theme
    [Documentation]    Selects the Dark theme option.
    Wait Until Page Contains Element    ${SETTINGS_THEME_DARK_RADIO}    timeout=30s
    Click Element    ${SETTINGS_THEME_DARK_RADIO}
    Capture Page Screenshot

Select System Theme
    [Documentation]    Selects the System (OS default) theme option.
    Wait Until Page Contains Element    ${SETTINGS_THEME_SYSTEM_RADIO}    timeout=30s
    Click Element    ${SETTINGS_THEME_SYSTEM_RADIO}
    Capture Page Screenshot

# ─── Notifications Settings ──────────────────────────────────────────────────────

Navigate to Notifications Settings
    [Documentation]    Taps the Notifications item from Settings and waits for the notifications screen.
    Wait Until Page Contains Element    ${SETTINGS_ITEM_NOTIFICATIONS}    timeout=30s
    Click Element    ${SETTINGS_ITEM_NOTIFICATIONS}
    Wait Until Page Contains Element    ${SETTINGS_NOTIFICATIONS_SCREEN}    timeout=30s
    Capture Page Screenshot

# ─── Passkeys Settings ───────────────────────────────────────────────────────────

Navigate to Passkeys Settings
    [Documentation]    Taps the Passkeys item from Settings and waits for the passkeys screen.
    Wait Until Page Contains Element    ${SETTINGS_ITEM_PASSKEYS}    timeout=30s
    Click Element    ${SETTINGS_ITEM_PASSKEYS}
    Wait Until Page Contains Element    ${SETTINGS_PASSKEYS_SCREEN}    timeout=30s
    Capture Page Screenshot

# ─── Developer Settings ──────────────────────────────────────────────────────────

Navigate to Developer Settings
    [Documentation]    Taps the Developer item from Settings and waits for the developer screen.
    Wait Until Page Contains Element    ${SETTINGS_ITEM_DEVELOPER}    timeout=30s
    Click Element    ${SETTINGS_ITEM_DEVELOPER}
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_SCREEN}    timeout=30s
    Capture Page Screenshot

Verify Developer Settings Elements
    [Documentation]    Confirms Node, Dispenser, and Menu items are all visible on the developer screen.
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_SCREEN}    timeout=30s
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_NODE_ITEM}    timeout=30s
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_DISPENSER_ITEM}    timeout=30s
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_MENU_ITEM}    timeout=30s
    Capture Page Screenshot

Navigate to Node Settings
    [Documentation]    Opens Node Settings from within Developer Settings.
    Navigate to Developer Settings
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_NODE_ITEM}    timeout=30s
    Click Element    ${DEVELOPER_SETTINGS_NODE_ITEM}
    Capture Page Screenshot

# ─── Wallet Connect ──────────────────────────────────────────────────────────────

Navigate to Wallet Connect Details
    [Documentation]    Taps the Wallet Connect item from Settings and waits for the details screen.
    Wait Until Page Contains Element    ${SETTINGS_ITEM_WALLET_CONNECT}    timeout=30s
    Click Element    ${SETTINGS_ITEM_WALLET_CONNECT}
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_SCREEN}    timeout=30s
    Capture Page Screenshot

Verify Wallet Connect Details Elements
    [Documentation]    Confirms URL link and Delete button are visible on the Wallet Connect details screen.
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_SCREEN}    timeout=30s
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_URL_LINK}    timeout=30s
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_DELETE_BUTTON}    timeout=30s
    Capture Page Screenshot

Initiate Wallet Connect Deletion
    [Documentation]    Taps Delete, then confirms the confirmation sheet appears with Confirm and Cancel options.
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_DELETE_BUTTON}    timeout=30s
    Click Element    ${WALLET_CONNECT_DETAILS_DELETE_BUTTON}
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_CONFIRM_DELETE_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_CANCEL_BUTTON}    timeout=30s
    Capture Page Screenshot

Cancel Wallet Connect Deletion
    [Documentation]    Taps Cancel on the deletion confirmation sheet to abort the delete action.
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_CANCEL_BUTTON}    timeout=30s
    Click Element    ${WALLET_CONNECT_DETAILS_CANCEL_BUTTON}
    Capture Page Screenshot
