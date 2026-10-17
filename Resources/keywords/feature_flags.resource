*** Settings ***
Documentation       Turning a remote-config flag on from the device, for suites whose feature is
...                 flag-gated off by default.

Library             AppiumLibrary
Resource            ../locators/feature_flags.resource
Resource            ../locators/settings.resource
Resource            ../keywords/common.resource
Resource            ../keywords/settings.resource


*** Keywords ***
Unlock Debug Tools
    [Documentation]    Debug Tools is hidden until the app-version row is tapped REQUIRED_TAPS (10)
    ...                times - the standard Android easter-egg unlock. The preference persists, so
    ...                this is idempotent in effect: tapping again on an already-unlocked build is
    ...                harmless.
    ...
    ...                Deliberately taps the exact count the app asks for rather than "plenty":
    ...                the counter resets once it fires, so an over-tap starts a second run toward
    ...                a second unlock and leaves a toast on screen that can cover the next target.
    settings.Navigate To Settings Screen
    Wait Until Page Contains Element    ${SETTINGS_APP_VERSION}    timeout=30s
    FOR    ${i}    IN RANGE    10
        Click Element    ${SETTINGS_APP_VERSION}
    END
    Sleep    1s
    Capture Page Screenshot

Open Feature Flags Screen
    [Documentation]    Settings -> Developer -> Debug Tools -> Feature Flags.
    Unlock Debug Tools
    # Developer Settings sits near the bottom of a long list, so it can be in the tree and
    # below the fold at once - the state in which every tap silently fails.
    common.Scroll Until Element Present    ${SETTINGS_ITEM_DEVELOPER}
    common.Robust Tap    ${SETTINGS_ITEM_DEVELOPER}    ${FF_DEBUG_TOOLS_ITEM}
    common.Robust Tap    ${FF_DEBUG_TOOLS_ITEM}    ${FF_FEATURE_FLAGS_ITEM}
    Wait Until Page Contains Element    ${FF_FEATURE_FLAGS_ITEM}    timeout=20s
    common.Robust Tap    ${FF_FEATURE_FLAGS_ITEM}    ${FF_FEATURE_FLAGS_ITEM}
    Capture Page Screenshot

Enable Feature Flag
    [Documentation]    Expands a boolean flag's row and switches its override on.
    ...
    ...                Two switches, not one. The first (feature_flag_expand_<key>) only REVEALS the
    ...                override row; the second (feature_flag_override_<key>) is the value. Tapping
    ...                only the first looks like it worked and changes nothing - which is exactly
    ...                the kind of silent no-op a flag test must not have.
    [Arguments]    ${key}
    ${expand}=    Set Variable    accessibility_id=feature_flag_expand_${key}
    ${override}=    Set Variable    accessibility_id=feature_flag_override_${key}
    common.Robust Tap    ${expand}    ${override}
    Wait Until Page Contains Element    ${override}    timeout=15s
    common.Robust Tap    ${override}    ${override}
    Sleep    1s
    Capture Page Screenshot
