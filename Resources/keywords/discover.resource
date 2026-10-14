*** Settings ***
Library     AppiumLibrary
Resource    ../locators/discover.resource
Resource    ../keywords/common.resource


*** Keywords ***
Dismiss Discover Age Gate If Present
    [Documentation]    Discover is age-gated (shared AgeGate). Accept "I am 18 or older" if the
    ...                declaration sheet appears; tolerant no-op once already accepted.
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${DISCOVER_AGE_CONFIRM}    timeout=10s
    Run Keyword If    ${present}    Click Element    ${DISCOVER_AGE_CONFIRM}
    Run Keyword If    ${present}    Sleep    1s

Open Discover Tab
    [Documentation]    Tap the Discover tab (always in the bottom tab bar, regardless of current
    ...                screen) + clear the age gate. Does NOT gate on a Home element (the full-screen
    ...                Discover WebView hides Home, which broke re-navigation in D-03).
    ...
    ...                Same shape as Open Fund Tab, for the same reason: the WebView is behind the
    ...                age gate, and v7.2.0's pin_security_prompt comes up over Home on the first
    ...                tab tap and never auto-dismisses, so without the sweep every later tap lands
    ...                on it.
    Wait Until Page Contains Element    ${DISCOVER_TAB}    timeout=40s
    FOR    ${i}    IN RANGE    3
        Run Keyword And Ignore Error    common.Dismiss PIN Prompt If Showing
        Run Keyword And Ignore Error    common.Dismiss Blocking Overlays
        Run Keyword And Ignore Error    Click Element    ${DISCOVER_TAB}
        Dismiss Discover Age Gate If Present
        ${reached}=    common.Element Is Present    ${DISCOVER_WEBVIEW}    probe_timeout=5
        IF    ${reached}    RETURN
        Log    Discover did not open on attempt ${i}; a prompt swallowed the tap. Retrying.    level=WARN
    END

Verify Discover WebView Loaded
    [Documentation]    D-01: the Discover tab mounts the full-screen WebView (remote Pera discover site).
    Open Discover Tab
    Wait Until Page Contains Element    ${DISCOVER_WEBVIEW}    timeout=60s
    Page Should Contain Element    ${DISCOVER_WEBVIEW}
    Page Should Not Contain Element    ${DISCOVER_AGE_RETRY}
    Capture Page Screenshot

Verify Discover Age Declaration Flow
    [Documentation]    D-02: first Discover open shows the age-declaration sheet; accepting proceeds
    ...                to the WebView. Skip if age already accepted.
    Wait Until Page Contains Element    ${DISCOVER_TAB}    timeout=20s
    Click Element    ${DISCOVER_TAB}
    ${decl}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${DISCOVER_AGE_CONFIRM}    timeout=10s
    Run Keyword If    not ${decl}    Skip    Age already accepted this session (no declaration sheet).
    Click Element    ${DISCOVER_AGE_CONFIRM}
    Wait Until Page Contains Element    ${DISCOVER_WEBVIEW}    timeout=60s
    Capture Page Screenshot

Verify Discover Reloads After Tab Switch
    [Documentation]    D-03: Discover survives navigating away and back (WebView re-mounts/loads).
    ...                Re-taps the Discover tab directly after Home (no account-button gate, which the
    ...                full-screen WebView can delay).
    Verify Discover WebView Loaded
    Wait Until Page Contains Element    ${DISCOVER_HOME_TAB}    timeout=20s
    Click Element    ${DISCOVER_HOME_TAB}
    Sleep    2s
    Wait Until Page Contains Element    ${DISCOVER_TAB}    timeout=20s
    Click Element    ${DISCOVER_TAB}
    Dismiss Discover Age Gate If Present
    Wait Until Page Contains Element    ${DISCOVER_WEBVIEW}    timeout=60s
    Capture Page Screenshot
