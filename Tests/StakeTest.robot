*** Settings ***
Documentation       Staking screen test suite.
...
...                 Suite Setup opens the app ONCE, creates a fresh test wallet, and navigates
...                 to the Staking screen. All tests share the same app session so that
...                 disclaimer acceptance in Test 5 persists into Test 6 (which verifies the
...                 disclaimer is NOT shown on a repeat project tap).
...
...                 Anchor state: staking-screen. Each test returns to staking-screen at the
...                 end so the next test starts from the same point.
...
...                 Suite Teardown closes the app once at the end.

Resource            ../Resources/keywords/common_session.resource
Resource            ../Resources/keywords/stake.resource
Resource            ../Resources/locators/settings.resource

Suite Setup         Staking Suite Setup
Suite Teardown      Close app


*** Test Cases ***
Test User should be able to navigate to Staking screen and verify all sections
    [Documentation]    Verify that the Staking screen is open after Suite Setup and all core
    ...                elements are visible: screen container, subtitle text, help button in
    ...                the header, projects list, and at least one project card loaded.
    [Tags]    Staking    p2    severity:minor    reliability:stable
    [Setup]    Skip If Staking Unavailable
    Verify Staking Screen Elements
    Verify Staking Projects Loaded

Test User should be able to see first project card on the staking screen
    [Documentation]    Verify at least one staking project card is visible in the projects
    ...                list. Project card IDs are dynamic (from the API) so we use a
    ...                cross-platform XPath to match any card without hardcoding an ID.
    [Tags]    Staking    p2    severity:minor    reliability:stable
    [Setup]    Skip If Staking Unavailable
    Wait Until Page Contains Element    ${STAKING_FIRST_PROJECT_CARD}    timeout=30s
    Capture Page Screenshot
    Log    First project card is visible on the staking screen.

Test User should be able to open staking help sheet and verify content
    [Documentation]    Tap the help (?) button in the Staking screen header to open the
    ...                Staking Types help bottom sheet, verify the sheet appears, then
    ...                dismiss it by swiping down. Returns to staking-screen anchor state.
    [Tags]    Staking    Help    p2    severity:minor    reliability:stable
    [Setup]    Skip If Staking Unavailable
    Open Staking Help Sheet
    Verify Staking Help Sheet Elements
    Dismiss Staking Help Sheet

Test User should see disclaimer on first project tap and accept button should require scroll
    [Documentation]    Tap a project card for the first time. Verify:
    ...                1. Disclaimer bottom sheet appears (stakingDisclaimerAccepted not yet set)
    ...                2. Accept button is DISABLED before scrolling
    ...                3. Accept button becomes ENABLED after scrolling to the bottom
    ...                Dismiss without accepting to keep disclaimer state unset for the next test.
    [Tags]    Staking    Disclaimer    p1    severity:major    reliability:stable
    [Setup]    Skip If Staking Unavailable
    Tap First Staking Project Card
    Verify Staking Disclaimer Appears
    Verify Disclaimer Accept Button Disabled
    Scroll Staking Disclaimer To Bottom
    Verify Disclaimer Accept Button Enabled
    Dismiss Staking Disclaimer Without Accepting

Test User should be able to accept staking disclaimer and open project
    [Documentation]    Tap a project card, scroll the disclaimer to the bottom, and accept it.
    ...                The app saves stakingDisclaimerAccepted=true and opens the project
    ...                webview. Navigate back to the staking screen after the webview opens.
    [Tags]    Staking    Disclaimer    p2    severity:minor    reliability:stable
    [Setup]    Skip If Staking Unavailable
    Tap First Staking Project Card
    Verify Staking Disclaimer Appears
    Accept Staking Disclaimer
    Go Back to Staking Screen

Test User should be able to open staking project directly after disclaimer is accepted
    [Documentation]    After disclaimer is accepted (previous test saved the preference),
    ...                tapping a project card must open the webview DIRECTLY without showing
    ...                the disclaimer sheet again. Verifies the preference is persisted within
    ...                the same session.
    [Tags]    Staking    Disclaimer    p2    severity:minor    reliability:stable
    [Setup]    Skip If Staking Unavailable
    Tap First Staking Project Card
    Wait Until Page Contains Element    ${BACK_BUTTON}    timeout=30s
    Capture Page Screenshot
    Log    Project webview opened directly — disclaimer sheet was not shown.
    Go Back to Staking Screen


*** Keywords ***
Staking Suite Setup
    [Documentation]    Open the app once, clear stale Android state, create a fresh wallet,
    ...                and navigate to the Staking screen. Runs once before all tests.
    ...                Android: mobile: clearApp (pm clear equivalent) wipes AsyncStorage
    ...                (incl. stakingDisclaimerAccepted) then restarts the app.
    ...                iOS: no reset — fresh session state is sufficient.
    Open Test Application
    ${platform}=    Get Platform
    Run Keyword If    '${platform}' == 'Android'    Clear And Restart Android App
    Create New Wallet For Staking Suite
    Navigate to Staking Screen
    Log    Suite setup complete — on Staking screen, ready for tests.

Clear And Restart Android App
    [Documentation]    Clears all app data via mobile: clearApp (UIAutomator2), then
    ...                relaunches. Equivalent to adb pm clear — wipes AsyncStorage,
    ...                preferences, and all stored state without reinstalling.
    Execute Script    mobile: clearApp    appId=com.algorand.perarn.staging
    Sleep    2s
    Activate Application    com.algorand.perarn.staging
    Sleep    3s
    Handle Notification Permission    10s
    Sleep    2s

Create New Wallet For Staking Suite
    [Documentation]    Create a new wallet from the onboarding screen, dismiss the PIN
    ...                security prompt that appears after creation, and confirm we land on
    ...                the account screen ready for further navigation.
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
    Dismiss Banners Carousel Modal If Present For Staking Suite

Dismiss Banners Carousel Modal If Present For Staking Suite
    [Documentation]    v7.0.x shows a promo "banners carousel" modal over Home after the first
    ...                wallet creation; it occludes the whole surface (including the bottom tab bar)
    ...                so the next Menu-tab tap is swallowed and menu_staking_button never appears.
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
