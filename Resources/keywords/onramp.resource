*** Settings ***
Library     AppiumLibrary
Resource    ../locators/onramp.resource
Resource    ../keywords/common.resource


*** Keywords ***
Dismiss Onramp Age Gate If Present
    [Documentation]    Onramp is age-gated (shared AgeGate). On first open a declaration sheet may
    ...                appear — accept "I am 18 or older". Tolerant no-op once already accepted.
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ONRAMP_AGE_CONFIRM}    timeout=10s
    Run Keyword If    ${present}    Click Element    ${ONRAMP_AGE_CONFIRM}
    Run Keyword If    ${present}    Sleep    1s

Dismiss Onramp Introduction If Present
    [Documentation]    First visit shows a one-time onramp introduction; tap "start" to reach the
    ...                buy form. Tolerant no-op once the introduction has been seen.
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ONRAMP_INTRO_START}    timeout=10s
    Run Keyword If    ${present}    Click Element    ${ONRAMP_INTRO_START}
    Run Keyword If    ${present}    Sleep    1s

Open Fund Tab
    [Documentation]    Tap the Fund (Buy/onramp) tab, then clear the age gate + one-time intro so the
    ...                buy surface is reached. Default network is Mainnet, where the buy form renders.
    ...
    ...                Re-taps and sweeps, and does BOTH. Measured on Android v7.2.0-alpha.2: a
    ...                device probe showed pin_security_prompt over Home from the first tab tap
    ...                onwards, still there three taps and thirty seconds later - it does not
    ...                auto-dismiss. Clearing it is not enough on its own (the tap that happened
    ...                while it was up did nothing) and re-tapping is not enough either (every
    ...                repeat hits the same prompt). It took Onramp to 0/3 and Discover to 0/2.
    ...
    ...                An explicit loop rather than common.Tap Until Screen Changes: the buy
    ...                surface sits BEHIND the age gate, and that keyword ends in a hard wait for
    ...                the destination, so it would raise on a gate this keyword is about to clear.
    ...                Its sweep could not clear it either - the age gate is an ACCEPT, and the
    ...                sweep only ever taps dismissals, deliberately, so a test run can never agree
    ...                to something on the user's behalf.
    Wait Until Page Contains Element    ${ONRAMP_FUND_TAB}    timeout=40s
    FOR    ${i}    IN RANGE    3
        Run Keyword And Ignore Error    common.Dismiss PIN Prompt If Showing
        Run Keyword And Ignore Error    common.Dismiss Blocking Overlays
        Run Keyword And Ignore Error    Click Element    ${ONRAMP_FUND_TAB}
        Dismiss Onramp Age Gate If Present
        Dismiss Onramp Introduction If Present
        ${reached}=    common.Element Is Present    ${ONRAMP_TAB_FUND}    probe_timeout=5
        IF    ${reached}    RETURN
        Log    Fund tab did not open on attempt ${i}; a prompt swallowed the tap. Retrying.    level=WARN
    END
    Wait Until Page Contains Element    ${ONRAMP_TAB_FUND}    timeout=20s

Verify Onramp Buy Screen Loads
    [Documentation]    ONR-01: opening the Fund tab reaches the Buy surface. The Fund header tab is
    ...                the stable anchor (rendered immediately, independent of provider-quote loading).
    Open Fund Tab
    Wait Until Page Contains Element    ${ONRAMP_TAB_FUND}    timeout=40s
    Page Should Contain Element    ${ONRAMP_TAB_FUND}
    Capture Page Screenshot

Verify Onramp Header Tabs Switch
    [Documentation]    ONR-02: the buy surface exposes Fund + History header tabs; the pager switches
    ...                between them. No purchase is attempted (KYC/payment is out of automatable scope).
    Wait Until Page Contains Element    ${ONRAMP_TAB_HISTORY}    timeout=30s
    Click Element    ${ONRAMP_TAB_HISTORY}
    Sleep    1s
    Wait Until Page Contains Element    ${ONRAMP_TAB_FUND}    timeout=30s
    Click Element    ${ONRAMP_TAB_FUND}
    Sleep    1s
    Page Should Contain Element    ${ONRAMP_TAB_FUND}
    Capture Page Screenshot

Verify Onramp Region Chip Shown
    [Documentation]    ONR-03: the buy form header shows the region/country chip (region indicator
    ...                renders immediately, before any quote loads).
    Wait Until Page Contains Element    ${ONRAMP_COUNTRY_CHIP}    timeout=30s
    Page Should Contain Element    ${ONRAMP_COUNTRY_CHIP}
    Capture Page Screenshot

Return To Home From Fund
    [Documentation]    Test teardown: return to Home so the next case starts from the tab bar.
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ONRAMP_HOME_TAB}    timeout=15s
    Run Keyword If    ${present}    Click Element    ${ONRAMP_HOME_TAB}
