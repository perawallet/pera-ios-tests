*** Settings ***
Documentation       Turning a remote-config flag on from the device, for suites whose feature is
...                 flag-gated off by default.

Library             AppiumLibrary
Library             ../libraries/FastTap.py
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
    ...
    ...                The ten taps go in ONE round trip. A Robot loop of Click Element cannot meet
    ...                the app's 1000ms window against a remote grid: each call is its own HTTP
    ...                round trip, measured on BrowserStack at 0.73s-1.94s, so the counter resets
    ...                long before it reaches ten and the unlock can never fire however many times
    ...                the suite retries. It passes on a local simulator (~50ms), which is exactly
    ...                the trap - harness latency wearing an app bug's clothes.
    ...
    ...                Measured on iOS 2026-10-17, once a patched build let these suites run:
    ...                CloudBackupTest 0/18 and FeatureFlagsTest 0/4, both reporting
    ...                "settings_item_developer_settings ... every tap delivery method failed".
    ...                That tap was landing. Debug Tools simply was not there to open, because the
    ...                unlock above it had never happened.
    settings.Navigate To Settings Screen
    common.Scroll Until Element Present    ${SETTINGS_APP_VERSION}
    Wait Until Page Contains Element    ${SETTINGS_APP_VERSION}    timeout=30s
    ${loc}=    Get Element Location    ${SETTINGS_APP_VERSION}
    ${size}=    Get Element Size    ${SETTINGS_APP_VERSION}
    # $loc / $size without braces: with ${loc}[x] Robot does its own item lookup first and the key
    # becomes the literal "'x'".
    ${x}=    Evaluate    int($loc['x']) + int($size['width']) // 2
    ${y}=    Evaluate    int($loc['y']) + int($size['height']) // 2
    # ELEVEN, not ten. iOS swallows the FIRST press of a W3C pointer sequence: a burst of ten
    # left the app asking for one more, twice, and a burst of one moved the counter not at all.
    # A settle pause after move_to_location was tried and made it worse - with it a probe showed
    # the screen completely unchanged after ten taps, so the sequence stopped delivering at all.
    # One extra tap is the measured compensation, and the loop below is the net if it ever drifts.
    Rapid Tap    ${x}    ${y}    taps=11    interval_ms=120
    Sleep    2s
    # Ten taps land as nine. A device probe on 2026-10-17 caught the app still showing
    # "Debug tools will enable in 1 taps" after a ten-tap burst - the first pointer_down of a
    # W3C sequence does not always register as a tap on iOS. Rather than hardcode eleven and
    # hope, read what the app is asking for and give it exactly that: the counter is on screen,
    # and over-tapping restarts it toward a second unlock, leaving a toast that can cover the
    # next target.
    FOR    ${attempt}    IN RANGE    3
        ${short}=    common_session.Session Element Is Present    ${DEBUG_TOOLS_COUNTDOWN}
        IF    not ${short}    BREAK
        ${text}=    Get Text    ${DEBUG_TOOLS_COUNTDOWN}
        ${remaining}=    Evaluate    next(int(w) for w in '''${text}'''.split() if w.isdigit())
        # No regex on purpose: a backslash class like \d has to survive this file, Robot's own
        # escaping and Evaluate, and it did not - it reached the device as (d+), matched nothing,
        # and the keyword died on NoneType.group while having read the countdown correctly.
        Log    App reports ${remaining} more tap(s) needed: "${text}"    level=WARN
        Rapid Tap    ${x}    ${y}    taps=${remaining}    interval_ms=120
        Sleep    2s
    END
    Capture Page Screenshot

Open Feature Flags Screen
    [Documentation]    Settings -> Developer -> Debug Tools -> Feature Flags.
    Unlock Debug Tools
    # Developer Settings sits near the bottom of a long list, so it can be in the tree and
    # below the fold at once - the state in which every tap silently fails.
    common.Scroll Until Element Present    ${SETTINGS_ITEM_DEVELOPER}
    common.Robust Tap    ${SETTINGS_ITEM_DEVELOPER}    ${FF_DEBUG_TOOLS_ITEM}
    # Every rung needs the same treatment, not just the first: each of these screens is a list,
    # and a row can be in the tree and below the fold at once. FF-02 failed on
    # debug_tools_feature_flags_item reporting visible and enabled while no tap reached it.
    common.Scroll Until Element Present    ${FF_DEBUG_TOOLS_ITEM}
    common.Robust Tap    ${FF_DEBUG_TOOLS_ITEM}    ${FF_FEATURE_FLAGS_ITEM}
    Wait Until Page Contains Element    ${FF_FEATURE_FLAGS_ITEM}    timeout=20s
    common.Scroll Until Element Present    ${FF_FEATURE_FLAGS_ITEM}
    # Anchor on a row of the screen this OPENS, not on the row being tapped. Tapping Feature
    # Flags navigates away, so the item cannot still be there afterwards, and asking for it as
    # the post-condition made Robust Tap exhaust every delivery method and report "every tap
    # delivery method failed" on a tap that had worked every time. FF-02 and CB-01 both spent
    # several runs looking like a tap problem because of it.
    common.Robust Tap    ${FF_FEATURE_FLAGS_ITEM}    accessibility_id=feature_flag_expand_${FF_CLOUD_BACKUP_KEY}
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

Read Switch State
    [Documentation]    Returns "on" or "off" for a switch, on either platform.
    ...
    ...                The platforms disagree on where the state lives. Android exposes `checked`
    ...                as "true"/"false"; iOS exposes `value` as "1"/"0" and REJECTS a request for
    ...                `checked` rather than returning false, so a case written against Android
    ...                fails on iOS with "Attribute 'checked' is not valid for element" - which
    ...                reads like a broken locator rather than a platform difference.
    [Arguments]    ${locator}
    # $ok / $checked without braces: with '${checked}' Robot pastes the value INTO the expression,
    # and on iOS that value is an error message containing its own quotes, which made the
    # condition unparseable. Passing the Python objects keeps the text out of the syntax.
    ${ok}    ${checked}=    Run Keyword And Ignore Error    Get Element Attribute    ${locator}    checked
    IF    $ok == 'PASS' and $checked is not None
        ${state}=    Set Variable If    $checked.lower() == 'true'    on    off
        RETURN    ${state}
    END
    ${value}=    Get Element Attribute    ${locator}    value
    ${state}=    Set Variable If    '${value}' == '1' or '${value}'.lower() == 'true'    on    off
    RETURN    ${state}
