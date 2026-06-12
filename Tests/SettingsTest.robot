# *** Settings ***
# Resource    ../keywords/common_keywords.robot
# Resource    ../keywords/settings_keywords.robot
# Test Setup      Open Test Application
# Test Teardown   Close app
# 
# *** Test Cases ***
# 
# # ─── Settings — Navigation & Entry Point ────────────────────────────────────────
# 
# Test User can open Settings and see all main setting sections
#     [Tags]    smoke    settings    navigation
#     [Documentation]    The Settings icon from the account home must open the settings screen
#     ...    and display all top-level sections: Security, Theme, Notifications, Passkeys,
#     ...    Wallet Connect, and Developer. This is the entry-point smoke test.
#     Navigate to Settings Screen
#     Verify Settings Screen Elements
# 
# Test User can dismiss Settings and return to the account screen
#     [Tags]    smoke    settings    navigation
#     [Documentation]    Settings must be dismissible via the back button, returning the user
#     ...    cleanly to the account home screen without any residual state.
#     Navigate to Settings Screen
#     Go Back From Settings
# 
# # ─── Security Settings ───────────────────────────────────────────────────────────
# 
# Test User can open Security Settings and see all security controls
#     [Tags]    regression    settings    security
#     [Documentation]    The Security settings screen must display all available security
#     ...    controls: PIN toggle, Change PIN button, biometric toggle, advanced security
#     ...    toggle, rekey toggle, and asset freeze toggle.
#     Navigate to Settings Screen
#     Navigate to Security Settings
#     Verify Security Settings Elements
# 
# Test Tapping PIN toggle opens the PIN setup view
#     [Tags]    regression    settings    security    critical
#     [Documentation]    Tapping the PIN security toggle must reveal the PIN edit/setup view.
#     ...    This verifies the PIN security gate can be configured by the user.
#     Navigate to Settings Screen
#     Navigate to Security Settings
#     Tap PIN Security Toggle
# 
# Test Change PIN button is accessible from Security Settings
#     [Tags]    regression    settings    security
#     [Documentation]    The Change PIN button must be present and tappable from Security Settings,
#     ...    allowing users to update their PIN without disabling and re-enabling it.
#     Navigate to Settings Screen
#     Navigate to Security Settings
#     Tap Change PIN Button
# 
# Test User can navigate back from Security Settings to main Settings
#     [Tags]    regression    settings    security    navigation
#     [Documentation]    The back button on the Security Settings screen must return the user
#     ...    to the main Settings screen (not all the way back to home).
#     Navigate to Settings Screen
#     Navigate to Security Settings
#     Go Back From Sub Settings
# 
# # ─── Theme Settings ──────────────────────────────────────────────────────────────
# 
# Test Theme Settings displays Light Dark and System options
#     [Tags]    regression    settings    theme
#     [Documentation]    The Theme Settings screen must present all three appearance options —
#     ...    Light, Dark, and System — as selectable radio buttons.
#     Navigate to Settings Screen
#     Navigate to Theme Settings
#     Verify Theme Options Are Displayed
# 
# Test User can switch the app appearance to Light theme
#     [Tags]    regression    settings    theme
#     [Documentation]    Selecting the Light theme radio button must apply the light colour
#     ...    scheme. The radio button must show as selected after tapping.
#     Navigate to Settings Screen
#     Navigate to Theme Settings
#     Select Light Theme
# 
# Test User can switch the app appearance to Dark theme
#     [Tags]    regression    settings    theme
#     [Documentation]    Selecting the Dark theme radio button must apply the dark colour
#     ...    scheme. The radio button must show as selected after tapping.
#     Navigate to Settings Screen
#     Navigate to Theme Settings
#     Select Dark Theme
# 
# Test User can restore System theme to follow OS appearance
#     [Tags]    regression    settings    theme
#     [Documentation]    Selecting the System theme option must set the app to follow the
#     ...    device's system-wide Dark/Light preference. This is the default state.
#     Navigate to Settings Screen
#     Navigate to Theme Settings
#     Select System Theme
# 
# # ─── Notifications Passkeys and Other Sections ──────────────────────────────────
# 
# Test User can navigate to Notifications Settings
#     [Tags]    regression    settings    notifications
#     [Documentation]    Tapping the Notifications item in Settings must open the
#     ...    Notifications settings screen. Coverage: notification preference access.
#     Navigate to Settings Screen
#     Navigate to Notifications Settings
# 
# Test User can navigate to Passkeys Settings
#     [Tags]    regression    settings    passkeys
#     [Documentation]    Tapping the Passkeys item in Settings must open the Passkeys
#     ...    settings screen. Coverage: passkey management entry point.
#     Navigate to Settings Screen
#     Navigate to Passkeys Settings
# 
# # ─── Developer Settings ──────────────────────────────────────────────────────────
# 
# Test Developer Settings screen shows Node Dispenser and Menu options
#     [Tags]    regression    settings    developer
#     [Documentation]    The Developer Settings screen must display the Node, Dispenser,
#     ...    and Menu items so that developers and testers can configure the app environment.
#     Navigate to Settings Screen
#     Navigate to Developer Settings
#     Verify Developer Settings Elements
# 
# Test User can navigate to Node Settings to switch networks
#     [Tags]    regression    settings    developer    node
#     [Documentation]    Tapping Node Settings from Developer Settings must open the node
#     ...    selection screen where the user can switch between Mainnet and Testnet.
#     Navigate to Settings Screen
#     Navigate to Developer Settings
#     Navigate to Node Settings
# 
# # ─── Wallet Connect ──────────────────────────────────────────────────────────────
# 
# Test Wallet Connect details screen shows URL and Delete option
#     [Tags]    regression    settings    walletconnect
#     [Documentation]    The Wallet Connect details screen must display the connected dApp URL
#     ...    and a Delete button so the user can review and remove the connection.
#     Navigate to Settings Screen
#     Navigate to Wallet Connect Details
#     Verify Wallet Connect Details Elements
# 
# Test User can initiate Wallet Connect deletion and then cancel safely
#     [Tags]    regression    settings    walletconnect    critical
#     [Documentation]    Tapping Delete must show a confirmation sheet with both Confirm and
#     ...    Cancel options. Tapping Cancel must abort the deletion and leave the connection
#     ...    intact — verifying the two-step safety guard on connection removal.
#     Navigate to Settings Screen
#     Navigate to Wallet Connect Details
#     Initiate Wallet Connect Deletion
#     Cancel Wallet Connect Deletion
