*** Settings ***
Library         AppiumLibrary
Library         OperatingSystem
Resource        ../locators/send_receive.resource
Variables       ../variables/config.py


*** Variables ***
# iOS system-permission dialog buttons. These were referenced throughout this file but never
# defined anywhere, so `Handle iOS Notification Permission` threw "Variable not found",
# silently failed to dismiss the launch notification prompt, and the prompt then covered the
# create-wallet button — breaking Suite Setup for every suite using common_session (Contacts,
# Stake). All three system prompts use a button titled "Allow" on iOS.
${ALLOW_BUTTON_iOS}                             xpath=//XCUIElementTypeButton[@name="Allow"]
${CAMERA_PERMISSION_ALLOW_BUTTON_iOS}           xpath=//XCUIElementTypeButton[@name="Allow" or @name="OK"]
${PHOTOS_PERMISSION_ALLOW_BUTTON_iOS}           xpath=//XCUIElementTypeButton[@name="Allow" or @name="Allow Access to All Photos"]
# Android siblings (dead code in this iOS repo — the Android branch never runs — but defined so the
# file has no dangling variables). Standard Android permission-controller allow button.
${ALLOW_BUTTON_ANDROID}                         id=com.android.permissioncontroller:id/permission_allow_button
${CAMERA_PERMISSION_ALLOW_BUTTON_ANDROID}       id=com.android.permissioncontroller:id/permission_allow_foreground_only_button
${PHOTOS_PERMISSION_ALLOW_BUTTON_ANDROID}       id=com.android.permissioncontroller:id/permission_allow_button


*** Keywords ***
Handle Notification Permission
    [Documentation]    Handles notification permission pop-up for both iOS and Android
    [Arguments]    ${timeout}=10s
    ${platform}=    Get Platform
    Run Keyword If    '${platform}' == 'iOS'    Handle iOS Notification Permission    ${timeout}
    Run Keyword If    '${platform}' == 'Android'    Handle Android Notification Permission    ${timeout}

Handle iOS Notification Permission
    [Documentation]    Handles iOS notification permission pop-up
    [Arguments]    ${timeout}=10s
    ${notification_exists}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${ALLOW_BUTTON_iOS}
    ...    5s
    Run Keyword If    ${notification_exists}    Click Element    ${ALLOW_BUTTON_iOS}
    # Wait Until Page Contains Element    ${ALLOW_BUTTON_iOS}    ${timeout}
    # Click Element    ${ALLOW_BUTTON_iOS}
    Capture Page Screenshot
    Log    iOS notification permission allowed

Handle Android Notification Permission
    [Documentation]    Handles Android notification permission pop-up
    [Arguments]    ${timeout}=10s
    ${notification_exists}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${ALLOW_BUTTON_ANDROID}
    ...    5s
    Run Keyword If    ${notification_exists}    Click Element    ${ALLOW_BUTTON_ANDROID}
    # Wait Until Page Contains Element    ${ALLOW_BUTTON_ANDROID}    ${timeout}
    # Click Element    ${ALLOW_BUTTON_ANDROID}
    Capture Page Screenshot
    Log    Android notification permission allowed

Handle All Permissions
    [Documentation]    Handles all common permission pop-ups (notifications, camera, photos)
    [Arguments]    ${timeout}=10s
    ${platform}=    Get Platform
    Run Keyword If    '${platform}' == 'iOS'    Handle iOS All Permissions    ${timeout}
    Run Keyword If    '${platform}' == 'Android'    Handle Android All Permissions    ${timeout}

Handle iOS All Permissions
    [Documentation]    Handles all iOS permission pop-ups (non-blocking)
    [Arguments]    ${timeout}=10s
    # Handle notification permission (non-blocking)
    ${notification_exists}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${ALLOW_BUTTON_iOS}
    ...    5s
    Run Keyword If    ${notification_exists}    Click Element    ${ALLOW_BUTTON_iOS}

    # Handle camera permission (non-blocking)
    ${camera_exists}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${CAMERA_PERMISSION_ALLOW_BUTTON_iOS}
    ...    5s
    Run Keyword If    ${camera_exists}    Click Element    ${CAMERA_PERMISSION_ALLOW_BUTTON_iOS}

    # Handle photos permission (non-blocking)
    ${photos_exists}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${PHOTOS_PERMISSION_ALLOW_BUTTON_iOS}
    ...    5s
    Run Keyword If    ${photos_exists}    Click Element    ${PHOTOS_PERMISSION_ALLOW_BUTTON_iOS}

    # Log result regardless of permissions found
    ${any_permission_found}=    Set Variable If
    ...    ${notification_exists} or ${camera_exists} or ${photos_exists}
    ...    True
    ...    False
    Run Keyword If    ${any_permission_found}    Log    iOS permissions handled
    Run Keyword If    not ${any_permission_found}    Log    No iOS permissions found - proceeding
    Capture Page Screenshot

Handle Android All Permissions
    [Documentation]    Handles all Android permission pop-ups (non-blocking)
    [Arguments]    ${timeout}=10s
    # Handle notification permission (non-blocking)
    ${notification_exists}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${ALLOW_BUTTON_ANDROID}
    ...    5s
    Run Keyword If    ${notification_exists}    Click Element    ${ALLOW_BUTTON_ANDROID}

    # Handle camera permission (non-blocking)
    ${camera_exists}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${CAMERA_PERMISSION_ALLOW_BUTTON_ANDROID}
    ...    5s
    Run Keyword If    ${camera_exists}    Click Element    ${CAMERA_PERMISSION_ALLOW_BUTTON_ANDROID}

    # Handle photos permission (non-blocking)
    ${photos_exists}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${PHOTOS_PERMISSION_ALLOW_BUTTON_ANDROID}
    ...    5s
    Run Keyword If    ${photos_exists}    Click Element    ${PHOTOS_PERMISSION_ALLOW_BUTTON_ANDROID}

    # Log result regardless of permissions found
    ${any_permission_found}=    Set Variable If
    ...    ${notification_exists} or ${camera_exists} or ${photos_exists}
    ...    True
    ...    False
    Run Keyword If    ${any_permission_found}    Log    Android permissions handled
    Run Keyword If    not ${any_permission_found}    Log    No Android permissions found - proceeding
    Capture Page Screenshot

Get Platform
    [Documentation]    Gets the current platform (iOS or Android)
    ${platform}=    Get Appium Platform
    RETURN    ${platform}

Get Appium Platform
    [Documentation]    Gets platform from Appium capabilities
    ${platform}=    Get Capability    platformName
    RETURN    ${platform}

Handle Permission If Present
    [Documentation]    Handles permission pop-up only if present (non-blocking)
    [Arguments]    ${permission_type}=notification    ${timeout}=5s
    ${platform}=    Get Platform

    # Handle notification permission
    ${notification_exists}=    Run Keyword And Return Status
    ...    Run Keyword And Ignore Error
    ...    Wait Until Page Contains Element
    ...    ${ALLOW_BUTTON_iOS}
    ...    ${timeout}
    Run Keyword If    ${notification_exists} and '${platform}' == 'iOS'    Click Element    ${ALLOW_BUTTON_iOS}

    ${notification_exists_android}=    Run Keyword And Return Status
    ...    Run Keyword And Ignore Error
    ...    Wait Until Page Contains Element
    ...    ${ALLOW_BUTTON_ANDROID}
    ...    ${timeout}
    Run Keyword If
    ...    ${notification_exists_android} and '${platform}' == 'Android'
    ...    Click Element
    ...    ${ALLOW_BUTTON_ANDROID}

    # Handle camera permission
    ${camera_exists}=    Run Keyword And Return Status
    ...    Run Keyword And Ignore Error
    ...    Wait Until Page Contains Element
    ...    ${CAMERA_PERMISSION_ALLOW_BUTTON_iOS}
    ...    ${timeout}
    Run Keyword If
    ...    ${camera_exists} and '${platform}' == 'iOS'
    ...    Click Element
    ...    ${CAMERA_PERMISSION_ALLOW_BUTTON_iOS}

    ${camera_exists_android}=    Run Keyword And Return Status
    ...    Run Keyword And Ignore Error
    ...    Wait Until Page Contains Element
    ...    ${CAMERA_PERMISSION_ALLOW_BUTTON_ANDROID}
    ...    ${timeout}
    Run Keyword If
    ...    ${camera_exists_android} and '${platform}' == 'Android'
    ...    Click Element
    ...    ${CAMERA_PERMISSION_ALLOW_BUTTON_ANDROID}

    # Handle photos permission
    ${photos_exists}=    Run Keyword And Return Status
    ...    Run Keyword And Ignore Error
    ...    Wait Until Page Contains Element
    ...    ${PHOTOS_PERMISSION_ALLOW_BUTTON_iOS}
    ...    ${timeout}
    Run Keyword If
    ...    ${photos_exists} and '${platform}' == 'iOS'
    ...    Click Element
    ...    ${PHOTOS_PERMISSION_ALLOW_BUTTON_iOS}

    ${photos_exists_android}=    Run Keyword And Return Status
    ...    Run Keyword And Ignore Error
    ...    Wait Until Page Contains Element
    ...    ${PHOTOS_PERMISSION_ALLOW_BUTTON_ANDROID}
    ...    ${timeout}
    Run Keyword If
    ...    ${photos_exists_android} and '${platform}' == 'Android'
    ...    Click Element
    ...    ${PHOTOS_PERMISSION_ALLOW_BUTTON_ANDROID}
