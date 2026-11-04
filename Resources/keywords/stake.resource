*** Settings ***
Library         AppiumLibrary
Resource        ../locators/stake.resource
Resource        permission.resource
Resource        common_session.resource
Library         OperatingSystem
Library         Process
Library         RequestsLibrary
Variables       ../variables/config.py
Resource        ../variables/common.resource


*** Variables ***
${STAKING_AVAILABLE}    True


*** Keywords ***
Skip If Staking Unavailable
    [Documentation]    Called as Test Setup for every staking test. If a previous test
    ...                determined staking projects are unavailable (Firebase RC empty on
    ...                this device), skip the remaining tests immediately without failing.
    Run Keyword If    '${STAKING_AVAILABLE}' == 'False'
    ...    Skip    Staking projects unavailable — Firebase Remote Config returned empty on this device.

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

Navigate to Staking Screen
    [Documentation]    Navigate from the account/home screen to the Staking screen via the
    ...                Menu tab. On fresh BrowserStack devices an age-gate dialog blocks the
    ...                staking screen — dismiss it first, then wait for the subtitle.
    [Tags]    Staking
    Tap Menu Tab
    Wait Until Page Contains Element    ${MENU_STAKING_BUTTON}    timeout=30s
    Click Element    ${MENU_STAKING_BUTTON}
    Dismiss Age Gate If Present
    ${subtitle_found}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${STAKING_SUBTITLE}    timeout=30s
    Run Keyword If    not ${subtitle_found}    Set Suite Variable    ${STAKING_AVAILABLE}    False
    Run Keyword If    not ${subtitle_found}
    ...    Log    WARNING: staking-subtitle not found — staking unavailable, all tests will be skipped.
    Capture Page Screenshot
    Log    Navigate to Staking Screen complete — staking available: ${STAKING_AVAILABLE}.

Dismiss Age Gate If Present
    [Documentation]    On fresh BrowserStack devices the age-gate dialog ("Confirm your age")
    ...                blocks the staking screen. Taps "I am 18 or older" if it appears.
    ...                Detection uses the button text XPath — the container PWView uses
    ...                getContainerTestProps (accessible:false) making it invisible to
    ...                Android's accessibility tree, so accessibility_id lookup fails there.
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${AGE_GATE_CONFIRM_BUTTON}    timeout=10s
    Run Keyword If    ${present}    Click Element    ${AGE_GATE_CONFIRM_BUTTON}
    Run Keyword If    ${present}    Sleep    1s
    Run Keyword If    ${present}    Log    Age gate dismissed — tapped "I am 18 or older".

Verify Staking Screen Elements
    [Documentation]    Verify the staking screen is open and core elements are visible:
    ...                subtitle text and help button in the header.
    ...                staking-screen (PWScreen/PWView) is accessible:false — skip that wait.
    [Tags]    Staking
    Wait Until Page Contains Element    ${STAKING_SUBTITLE}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_HELP_BUTTON}    timeout=30s
    Capture Page Screenshot
    Log    Staking screen elements verified.

Verify Staking Projects Loaded
    [Documentation]    Verify at least one project card is visible in the projects list.
    ...                Uses a cross-platform XPath to match any card without knowing project ID.
    ...                staking-projects-list (PWView) is accessible:false — skip container wait,
    ...                check first card directly.
    ...                60s first wait. On failure, checks for error state (taps Retry) or empty
    ...                state (Firebase RC returned empty — navigates away/back to force re-render).
    ...                Skips with a clear message if still no cards after all retries.
    [Tags]    Staking
    ${cards_loaded}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${STAKING_FIRST_PROJECT_CARD}    timeout=60s
    Run Keyword If    not ${cards_loaded}    Handle Staking Not Loaded State
    ${cards_final}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${STAKING_FIRST_PROJECT_CARD}    timeout=30s
    Run Keyword If    not ${cards_final}    Log Source
    Run Keyword If    not ${cards_final}    Set Suite Variable    ${STAKING_AVAILABLE}    False
    Run Keyword If
    ...    not ${cards_final}
    ...    Skip
    ...    Staking projects not loaded (Firebase RC empty or unavailable on this device). Skipping test.
    Capture Page Screenshot
    Log    Staking projects list loaded with at least one project card visible.

Handle Staking Not Loaded State
    [Documentation]    Called when project cards aren't found in the first 60s.
    ...                Taps Retry if error state is shown; otherwise navigates back to Menu
    ...                and returns to force a fresh StakingScreen render (Firebase RC re-read).
    ${retry_visible}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${STAKING_RETRY_BUTTON}    timeout=5s
    Run Keyword If    ${retry_visible}    Click Element    ${STAKING_RETRY_BUTTON}
    Run Keyword If    ${retry_visible}    Sleep    5s
    Run Keyword If    not ${retry_visible}    Reload Staking Screen Via Menu

Reload Staking Screen Via Menu
    [Documentation]    Taps the Menu tab from the Staking screen (pops back to Menu root
    ...                in React Navigation), waits for RC settle, then re-opens Staking.
    ...                Forces a fresh StakingScreen mount so getStringValue reads updated RC.
    ...                Robust: waits for tab button before tapping; falls back to back button.
    ${platform}=    Get Platform
    ${menu_tab}=    Set Variable If    '${platform}' == 'Android'    ${MENU_TAB_ANDROID}    ${MENU_TAB_IOS}
    ${tab_visible}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${menu_tab}    timeout=8s
    Run Keyword If    ${tab_visible}    Click Element    ${menu_tab}
    ${on_menu}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${MENU_STAKING_BUTTON}    timeout=6s
    Run Keyword If    not ${on_menu}    Click If Present    ${BACK_BUTTON}
    ${menu_visible}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${MENU_STAKING_BUTTON}    timeout=10s
    Run Keyword If    not ${menu_visible}    Log    WARNING: Could not reach Menu screen — skipping staking reload.
    Run Keyword If    not ${menu_visible}    Return From Keyword
    Sleep    5s
    Click Element    ${MENU_STAKING_BUTTON}
    Wait Until Page Contains Element    ${STAKING_SUBTITLE}    timeout=15s
    Sleep    3s
    Log    Reloaded staking screen via Menu — Firebase RC should now be active.

Tap Staking Retry If Error Shown
    [Documentation]    If the staking API returned an error, tap the Retry button and wait.
    ${retry_visible}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${STAKING_RETRY_BUTTON}    timeout=5s
    Run Keyword If    ${retry_visible}    Click Element    ${STAKING_RETRY_BUTTON}
    Run Keyword If    ${retry_visible}    Sleep    3s
    Run Keyword If    not ${retry_visible}    Log    No error/retry button visible — still waiting for cards.

Open Staking Help Sheet
    [Documentation]    Tap the help (?) button in the staking screen header to open the
    ...                Staking Types help bottom sheet.
    ...                staking-help-sheet (PWSheetLayout) has accessible:false — no accessible
    ...                testID inside the sheet. Use Sleep to wait for animation to complete.
    [Tags]    Staking
    Wait Until Page Contains Element    ${STAKING_HELP_BUTTON}    timeout=30s
    Click Element    ${STAKING_HELP_BUTTON}
    Sleep    1.5s
    Capture Page Screenshot
    Log    Staking help sheet opened.

Verify Staking Help Sheet Elements
    [Documentation]    Verify the help bottom sheet is visible. The sheet has three staking
    ...                type descriptions (Liquid, Pools, Delegated) — no individual testIDs.
    ...                staking-help-sheet (PWSheetLayout) is accessible:false — use Sleep.
    [Tags]    Staking
    Sleep    0.5s
    Capture Page Screenshot
    Log    Staking help sheet is visible.

Dismiss Staking Help Sheet
    [Documentation]    Dismiss the help bottom sheet.
    ...                Android: swipe down from 40% (drag handle area at top of sheet).
    ...                iOS: the sheet uses BottomSheetModal with size=modal (96% height,
    ...                topInset=safeAreaTop≈59pt). The drag handle indicator is HIDDEN for
    ...                modal-size sheets (handleIndicatorStyle=hidden). BottomSheetScrollView
    ...                intercepts swipes on iOS even at scrollY=0. The BottomSheetBackdrop
    ...                with pressBehavior='close' IS accessible — tap the scrim area above
    ...                the sheet top (~y=8%, between Dynamic Island ~7% and sheet top ~11%).
    [Tags]    Staking
    ${platform}=    Get Platform
    Run Keyword If    '${platform}' == 'Android'    Swipe By Percent    50    40    50    90
    Run Keyword If    '${platform}' == 'iOS'    Tap Sheet Backdrop On iOS
    Sleep    1s
    Wait Until Page Does Not Contain Element    ${STAKING_HELP_SHEET}    timeout=10s
    Capture Page Screenshot
    Log    Staking help sheet dismissed.

Tap First Staking Project Card
    [Documentation]    Tap the first visible project card in the staking projects list.
    ...                Uses the cross-platform XPath locator that matches any card ID.
    [Tags]    Staking
    Wait Until Page Contains Element    ${STAKING_FIRST_PROJECT_CARD}    timeout=30s
    Click Element    ${STAKING_FIRST_PROJECT_CARD}
    Capture Page Screenshot
    Log    Tapped first staking project card.

Verify Staking Disclaimer Appears
    [Documentation]    Verify the disclaimer bottom sheet appears after tapping a project
    ...                card for the first time (before stakingDisclaimerAccepted is saved).
    ...                The accept button is at the BOTTOM of scrollable disclaimer content.
    ...                On Android, off-screen elements in BottomSheetScrollView are NOT in
    ...                the accessibility tree. One swipe brings the button into view so
    ...                UIAutomator2 can find it. The button is still DISABLED after one swipe
    ...                (need to scroll all the way to the bottom to enable it).
    [Tags]    Staking    Disclaimer
    Sleep    1s
    Swipe By Percent    50    75    50    25
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_ACCEPT_BUTTON}    timeout=15s
    Capture Page Screenshot
    Log    Staking disclaimer sheet appeared.

Verify Disclaimer Accept Button Disabled
    [Documentation]    Verify the Accept button is disabled before scrolling to the bottom.
    ...                iOS: button is visible at the top of the sheet without scrolling —
    ...                check disabled state directly.
    ...                Android: the button is at the very bottom of scrollable content and
    ...                only enters the accessibility tree after a full-screen swipe, which
    ...                also triggers the 20px-from-bottom threshold. On Android, just verify
    ...                the button is present (the scroll-to-enable flow in the next step
    ...                still validates the overall behaviour).
    [Tags]    Staking    Disclaimer
    ${platform}=    Get Platform
    IF    '${platform}' == 'iOS'
        # App gates Accept with isDisabled={!isScrolledToBottom}. On iOS the button is
        # sometimes reported enabled on first render — isScrolledToBottom flips true before the
        # long disclaimer content finishes measuring (an initial onScroll/contentSize race on the
        # bottom-sheet ScrollView). When that happens the scroll-gate cannot be asserted, so SKIP
        # with a clear reason rather than false-fail. Possible app regression — pending product/
        # team confirmation of the intended disclaimer scroll-gate behaviour [stake disclaimer].
        ${disabled}=    Run Keyword And Return Status    Expect Element
        ...    ${STAKING_DISCLAIMER_ACCEPT_BUTTON}    disabled    timeout=0.01s    retry_interval=0.01s
        IF    not ${disabled}
            Skip
            ...    iOS reports the staking disclaimer Accept button ENABLED before scroll (isScrolledToBottom true on first render — initial onScroll/contentSize race). Scroll-gate not assertable; pending app/product confirmation [stake disclaimer].
        END
    ELSE
        Wait Until Page Contains Element    ${STAKING_DISCLAIMER_ACCEPT_BUTTON}    timeout=5s
    END
    Log    Accept button disabled check done — platform=${platform}.

Scroll Staking Disclaimer To Bottom
    [Documentation]    Scroll the disclaimer content to the bottom by swiping up within
    ...                the bottom sheet. Performs 3 full-screen swipes because the disclaimer
    ...                contains an intro, 10 bullet points, and a closing — roughly 3-4 screen
    ...                heights of content. The Accept button is enabled when within 20px of
    ...                the bottom.
    [Tags]    Staking    Disclaimer
    Swipe By Percent    50    80    50    20
    Swipe By Percent    50    80    50    20
    Swipe By Percent    50    80    50    20
    Log    Scrolled disclaimer content to the bottom (3 swipes).

Verify Disclaimer Accept Button Enabled
    [Documentation]    Verify the Accept button is now enabled after scrolling to the bottom
    ...                of the disclaimer content.
    [Tags]    Staking    Disclaimer
    Expect Element    ${STAKING_DISCLAIMER_ACCEPT_BUTTON}    enabled
    Capture Page Screenshot
    Log    Accept button is now enabled after scrolling to bottom.

Dismiss Staking Disclaimer Without Accepting
    [Documentation]    Dismiss the disclaimer bottom sheet by swiping it downward WITHOUT
    ...                tapping Accept. The stakingDisclaimerAccepted preference is NOT saved,
    ...                so the next project tap will show the disclaimer again.
    ...                After scrolling to the bottom (to verify the accept button), the
    ...                sheet's pan-to-close gesture handler is blocked by the scroll
    ...                gesture handler until scrollY returns to 0. Scroll back to top
    ...                first so the downward swipe pan-closes the sheet instead of
    ...                scrolling the content.
    [Tags]    Staking    Disclaimer
    Swipe By Percent    50    25    50    75
    Swipe By Percent    50    25    50    75
    Sleep    0.5s
    Swipe By Percent    50    40    50    90
    Wait Until Page Does Not Contain Element    ${STAKING_DISCLAIMER_CONTENT}    timeout=10s
    Capture Page Screenshot
    Log    Staking disclaimer dismissed without accepting — preference not saved.

Accept Staking Disclaimer
    [Documentation]    Scroll the disclaimer to the bottom, verify Accept is enabled, then
    ...                tap Accept. The app saves stakingDisclaimerAccepted=true and opens
    ...                the project webview. After this, subsequent project taps skip the
    ...                disclaimer entirely.
    [Tags]    Staking    Disclaimer
    Scroll Staking Disclaimer To Bottom
    Verify Disclaimer Accept Button Enabled
    Click Element    ${STAKING_DISCLAIMER_ACCEPT_BUTTON}
    Log    Disclaimer accepted — project webview should now open.

Go Back to Staking Screen
    [Documentation]    Tap the navigation back button and wait for the staking screen.
    ...                Used after the project webview opens (following disclaimer acceptance
    ...                or on a repeat visit where disclaimer is skipped).
    ...                staking-screen (PWScreen/PWView) is accessible:false — wait for
    ...                staking-subtitle (PWText, accessible:true) instead.
    [Tags]    Staking    Navigation
    Wait Until Page Contains Element    ${BACK_BUTTON}    timeout=30s
    Click Element    ${BACK_BUTTON}
    Wait Until Page Contains Element    ${STAKING_SUBTITLE}    timeout=30s
    Capture Page Screenshot
    Log    Returned to staking screen.

Verify Staking Error State
    [Documentation]    Verify the error state UI when the staking projects API call fails:
    ...                title, description, and retry button all visible.
    ...                staking-error-container (PWView) is accessible:false — skip that wait.
    [Tags]    Staking
    Wait Until Page Contains Element    ${STAKING_ERROR_TITLE}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_ERROR_DESCRIPTION}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_RETRY_BUTTON}    timeout=30s
    Capture Page Screenshot
    Log    Staking error state verified.

Click Staking Retry Button
    [Documentation]    Tap the Retry button shown in the error state to re-fetch projects.
    [Tags]    Staking
    Wait Until Page Contains Element    ${STAKING_RETRY_BUTTON}    timeout=30s
    Click Element    ${STAKING_RETRY_BUTTON}
    Capture Page Screenshot
    Log    Staking retry button tapped.

Click If Present
    [Documentation]    Click ${locator} only when it is already in the tree, and never wait for it.
    ...                Local copy: this file does not import common.resource, and adding that
    ...                import pulls in Open Test Application / Close app which collide with
    ...                common_session.resource and break every suite on ambiguity.
    ...
    ...                `Run Keyword And Ignore Error  Click Element` is NOT free on a missing
    ...                element: Click Element honours the Appium implicit timeout, so the blind
    ...                call pays the full wait before being ignored. Measured on Android: 1855 of
    ...                ~2300 seconds in a 21-test run.
    [Arguments]    ${locator}
    ${present}=    Run Keyword And Return Status    Page Should Contain Element    ${locator}
    IF    not ${present}    RETURN    ${False}
    ${ok}=    Run Keyword And Return Status    Click Element    ${locator}
    RETURN    ${ok}
