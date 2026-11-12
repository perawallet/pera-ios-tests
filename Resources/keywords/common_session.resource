*** Settings ***
Library         AppiumLibrary
Resource        ../variables/common.resource
Resource        permission.resource
Resource        appium_session.resource
Variables       ../variables/config.py


*** Variables ***
# Terms & Conditions acceptance gate (PERA-4468) — bottom sheet shown after tapping Create/Import
# on a fresh install. Defined here so the common_session suites (Contacts/Settings/Stake) resolve it.
# accessibility_id, not a wildcard xpath: the T&C sheet renders the whole legal document and
# an //*[...] scan over that tree does not resolve, so the gate silently stayed up.
${TERMS_AGREE_BUTTON}       accessibility_id=terms_agree_button


*** Keywords ***
Handle Terms Gate If Present
    [Documentation]    PERA-4468: tapping Create/Import on a fresh install opens a Terms &
    ...                Conditions bottom sheet that must be accepted before the flow proceeds.
    ...                Tolerant no-op once the current terms version is already accepted.
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${TERMS_AGREE_BUTTON}    timeout=8s
    IF    ${shown}
        Click Element    ${TERMS_AGREE_BUTTON}
        Sleep    1s
    END

Close app
    [Documentation]    Closes the current application session.
    Close Application

Open Test Application
    [Documentation]    Opens a fresh-state session locally or the configured BrowserStack session.
    Log To Console    Attempting to open app...
    Reset Local App To Welcome
    Launch iOS App Session
    Sleep    3s    # Wait for app to fully load
    Handle Notification Permission    10s    # Handle all permission pop-ups
    Sleep    2s    # Wait for permissions to be processed
    # Name a build that does not finish launching HERE, once. Most suites import this file rather
    # than common.resource, so a guard that lives only there never runs for them: on 2026-10-11
    # the iOS repo scored 0/200 and only 14 of 32 suites said why, the rest reporting whichever
    # locator their first case wanted - which reads like testID drift and is nothing of the kind.
    Run Keyword And Ignore Error    Dismiss Session Blocking Overlays
    Assert Session App Reached A First Screen

Open Test Application Without Permissions
    [Documentation]    Opens the application without handling permissions (for testing).
    [Arguments]    ${platform}=auto
    Log To Console    Attempting to open app for platform: ${platform}
    Launch iOS App Session

Setup Test Account
    [Documentation]    Creates or imports a test account and navigates to account screen
    [Arguments]    ${account_type}=create    # Options: create, import
    Log To Console    Setting up test account with type: ${account_type} (Cross-Platform)...
    # Check if we're on welcome screen or already have an account
    ${welcome_visible}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    accessibility_id=create_wallet_button
    ...    timeout=10s
    Run Keyword If    ${welcome_visible} and '${account_type}' == 'create'    Create New Test Account
    Run Keyword If    ${welcome_visible} and '${account_type}' == 'import'    Import Test Account
    Run Keyword If    not ${welcome_visible}    Navigate To Account Screen
    Log To Console    Test account setup completed (Cross-Platform).

Create New Test Account
    [Documentation]    Creates a new test wallet account
    Wait Until Page Contains Element    accessibility_id=create_wallet_button    timeout=30s
    Click Element    accessibility_id=create_wallet_button
    Handle Terms Gate If Present
    Wait Until Page Contains Element    accessibility_id=account_name_input    timeout=30s
    Input Text    accessibility_id=account_name_input    Test Account
    Wait Until Page Contains Element    accessibility_id=finish_button    timeout=30s
    Click Element    accessibility_id=finish_button
    Wait Until Page Contains Element    accessibility_id=account_screen    timeout=30s
    Log To Console    New test account created successfully.

Navigate To Account Screen
    [Documentation]    Navigates to the main account screen
    Wait Until Page Contains Element    accessibility_id=account_screen    timeout=30s
    Log To Console    Already on account screen or navigated successfully.

Open Test Application For Onboarding
    [Documentation]    Opens the application for onboarding tests (without account setup).
    [Arguments]    ${platform}=android
    Log To Console    Attempting to open app for onboarding tests: ${platform}
    Reset Local App To Welcome
    Launch iOS App Session
    Sleep    3s    # Wait for app to fully load
    Handle All Permissions    10s    # Handle all permission pop-ups
    Sleep    2s    # Wait for permissions to be processed
    Log To Console    App opened for onboarding tests - no account setup performed.

Import Test Account
    [Documentation]    Imports a test account using mnemonic from .env file (Cross-Platform version)
    Log To Console    Importing test account using mnemonic (Cross-Platform)...
    # Check platform and use appropriate import method
    ${is_ios}=    Run Keyword And Return Status    Should Be Equal    ${platform}    ios
    Run Keyword If    ${is_ios}    Import Test Account iOS
    Run Keyword If    not ${is_ios}    Import Test Account Android
    Wait Until Page Contains Element    accessibility_id=account_screen    timeout=30s
    Log To Console    Test account imported successfully (Cross-Platform).

Import Test Account iOS
    [Documentation]    iOS-specific import using existing iOS functionality
    Import An Account    ${24_WORD_MNEMONIC}

Tap Sheet Backdrop On iOS
    [Documentation]    Taps the BottomSheetBackdrop (pressBehavior=close) in the scrim area
    ...                above a modal bottom sheet to dismiss it.
    ...                For 96%-height sheets on iPhone 15 Pro (852pt, topInset≈59pt):
    ...                sheet top ≈ 91pt (~11%) from top; Dynamic Island ends at ~59pt (~7%).
    ...                Taps at y=8% (≈68pt) — safely in the backdrop region above the sheet.
    ${w}=    Get Window Width
    ${h}=    Get Window Height
    ${x}=    Evaluate    int(${w} * 0.5)
    ${y}=    Evaluate    int(${h} * 0.08)
    Execute Script    mobile: tap    x=${x}    y=${y}

Import Test Account Android
    [Documentation]    Android-specific import using existing Android functionality.
    ...
    ...                DEAD IN THIS REPO. `import_a_wallet_button` and `algo25_wallet_button` are
    ...                Android ids and are not rendered by the iOS app — verified against app
    ...                source 2026-11-12. The only caller guards it with
    ...                `Run Keyword If not ${is_ios}`, so it never executes here; that guard is the
    ...                only reason these three 30s waits have never cost a run.
    ...
    ...                Kept rather than deleted because the guard is load-bearing: removing the
    ...                keyword means touching the shared session setup. Flagged so nobody reads
    ...                these ids as evidence that iOS renders them.
    Wait Until Page Contains Element    accessibility_id=import_a_wallet_button    timeout=30s
    Click Element    accessibility_id=import_a_wallet_button
    Wait Until Page Contains Element    accessibility_id=recover_wallet_button    timeout=30s
    Click Element    accessibility_id=recover_wallet_button
    Wait Until Page Contains Element    accessibility_id=algo25_wallet_button    timeout=30s
    Click Element    accessibility_id=algo25_wallet_button
    Wait Until Page Contains Element    accessibility_id=import_account_word_input_0    timeout=30s
    Input Text    accessibility_id=import_account_word_input_0    ${25_WORD_MNEMONIC}
    Wait Until Page Contains Element    accessibility_id=import_account_import_button    timeout=30s
    Click Element    accessibility_id=import_account_import_button
    Wait Until Page Contains Element    accessibility_id=finish_button    timeout=30s
    Click Element    accessibility_id=finish_button

Assert Session App Reached A First Screen
    [Documentation]    Fail ONCE, here, when a build launches but renders nothing usable.
    ...
    ...                Deliberately duplicated rather than imported from common.resource: that file
    ...                defines Open Test Application, Close app and Handle Terms Gate If Present
    ...                under the same names as this one, so importing it makes every suite that
    ...                uses either file fail with "Multiple keywords with name ... found".
    ...
    ...                A launched app is on ONE of two screens: onboarding when there is no wallet,
    ...                Home when there is. Neither present means the build did not finish
    ...                rendering, and no locator below is worth reading. Without this, the iOS run
    ...                of 2026-10-11 reported 200 failures naming 30 different locators for one
    ...                cause.
    ...
    ...                Locators are LITERAL, not variables: this file is imported by suites that do
    ...                not import onboarding.resource, and a CREATE_A_NEW_WALLET variable here resolved
    ...                to nothing for ContactsTest - the variable-scope gate caught it before it
    ...                shipped. A guard that fails on an undefined variable is worse than no guard.
    [Arguments]    ${timeout}=45s
    ${onboarding}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    accessibility_id=onboarding_create_wallet_button    timeout=${timeout}
    IF    ${onboarding}    RETURN    onboarding
    ${home}=    Run Keyword And Return Status
    ...    Page Should Contain Element    accessibility_id=account_selection_button
    IF    ${home}    RETURN    home
    Fail
    ...    The app launched but rendered neither the onboarding screen nor Home within ${timeout}. This build does not finish launching on this device, so nothing below is a test failure - check the build before any locator.

Dismiss Session Blocking Overlays
    [Documentation]    Local copy of the generic overlay sweep. Duplicated rather than imported:
    ...                common.resource defines Open Test Application, Close app and Handle Terms
    ...                Gate If Present under the same names as this file, so importing it breaks
    ...                every suite with "Multiple keywords with name ... found".
    ...
    ...                ONE combined query, not one per suffix. The suffix loop that used to be here
    ...                built the SAME locator on every pass - it ignored its loop variable entirely
    ...                - so it ran four identical queries per round and up to twelve per call,
    ...                each paying the implicit timeout on the common case where no prompt is up.
    [Arguments]    ${rounds}=3
    FOR    ${i}    IN RANGE    ${rounds}
        ${loc}=    Set Variable
        ...    xpath=//*[contains(@name,'_decline_button') or contains(@name,'_dont_ask_button') or contains(@name,'_not_now_button') or contains(@name,'_dismiss') or contains(@name,'_skip')]
        ${found}=    Session Element Is Present    ${loc}
        IF    not ${found}    BREAK
        ${tapped}=    Run Keyword And Return Status    Click Element    ${loc}
        IF    not ${tapped}    BREAK
        Sleep    1s
    END

Session Element Is Present
    [Documentation]    Fast presence probe. Duplicated from common.resource for the same reason as
    ...                everything else in this file: importing that file collides on three keyword
    ...                names and breaks every suite that uses either.
    ...
    ...                Page Should Contain Element pays the implicit timeout when the element is
    ...                ABSENT, which is the answer an overlay sweep gets almost every time.
    ...                Restores the previous timeout even when the probe throws.
    [Arguments]    ${locator}    ${probe_timeout}=1
    ${old}=    Get Appium Timeout
    ${prev_failure_kw}=    Register Keyword To Run On Failure    No Operation
    Set Appium Timeout    ${probe_timeout}
    ${found}=    Run Keyword And Return Status    Page Should Contain Element    ${locator}
    Set Appium Timeout    ${old}
    Register Keyword To Run On Failure    ${prev_failure_kw}
    RETURN    ${found}

Tap Until Screen Changes
    [Documentation]    Tap ${trigger} until ${expected} appears, clearing prompts between attempts.
    ...
    ...                Duplicated from common.resource for the reason the rest of this file is:
    ...                importing that file collides on three keyword names and breaks every suite
    ...                using either. The suites that navigate through the Menu tab import THIS file.
    ...
    ...                Clearing an overlay is not enough on its own: the tap that happened WHILE the
    ...                prompt was up did nothing, so dismissing it afterwards and waiting again waits
    ...                on a screen the app never left. Measured on the first real iOS run against a
    ...                BrowserStack-patched build, 2026-10-17: CloudBackupTest 0/18 and ContactsTest
    ...                0/13, every leaf naming menu_settings_button or menu_contacts_button - items
    ...                that only exist once the Menu tap has actually landed. The same shape took
    ...                four Android suites to zero the week before.
    [Arguments]    ${trigger}    ${expected}    ${attempts}=3    ${timeout}=12s
    FOR    ${i}    IN RANGE    ${attempts}
        Run Keyword And Ignore Error    Dismiss Session Blocking Overlays
        Run Keyword And Ignore Error    Click Element    ${trigger}
        ${ok}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${expected}    timeout=${timeout}
        IF    ${ok}    RETURN    ${True}
        Log    ${trigger} did not reach ${expected} on attempt ${i}; a prompt swallowed the tap.    level=WARN
    END
    Wait Until Page Contains Element    ${expected}    timeout=10s
    RETURN    ${True}

Scroll Until In View
    [Documentation]    Swipe the screen until ${locator} ENTERS the accessibility tree, then return.
    ...
    ...                Different problem from waiting for something slow. Settings is a virtualised
    ...                list: a row below the fold is not in the tree AT ALL, so no timeout can ever
    ...                find it. Measured on the first real iOS run against a patched build,
    ...                2026-10-17: SettingsTest 8/20, every failure naming a settings_item_* that
    ...                sits further down the list - currency, passkeys, walletconnect-sessions,
    ...                rate-pera-wallet, terms. The suite waited 30s each time for rows that were
    ...                never going to render where it was looking.
    ...
    ...                Returns quietly when the element is already there, so it is safe to put in
    ...                front of any row lookup. Leaves the caller's own wait to do the asserting.
    ...
    ...                Presence is NOT enough, and that distinction is the whole point. An element
    ...                can sit in the tree and report visible and enabled while lying below the
    ...                viewport, where a tap lands on nothing the app owns. Measured 2026-10-17:
    ...                settings_item_developer_settings reported visible=true enabled=true and
    ...                every tap delivery method failed, which took CloudBackupTest to 0/18 - CB-01
    ...                died on that tap and the other seventeen are a chained suite behind it. An
    ...                earlier version of this keyword returned as soon as the element was PRESENT
    ...                and so changed nothing for exactly this case.
    ...
    ...                Compare the element's own bounds against the window height instead, as the
    ...                Android harness does.
    [Arguments]    ${locator}    ${max_swipes}=8
    ${h}=    Get Window Height
    FOR    ${i}    IN RANGE    ${max_swipes}
        ${found}=    Session Element Is Present    ${locator}
        IF    ${found}
            ${loc}=    Get Element Location    ${locator}
            ${size}=    Get Element Size    ${locator}
            ${bottom}=    Evaluate    ${loc}[y] + ${size}[height]
            ${onscreen}=    Evaluate    ${loc}[y] >= 0 and ${bottom} <= ${h}
            IF    ${onscreen}    RETURN    ${True}
            Log    ${locator} sits at y=${loc}[y]..${bottom} on a ${h}px screen; scrolling.    level=WARN
        END
        Swipe By Percent    50    75    50    35
        Sleep    0.5s
    END
    RETURN    ${False}

Scroll Settings To Top
    [Documentation]    Settings rows are reached by swiping down the list, so a case that left it
    ...                scrolled strands the next one on a row it can no longer see. Cheap to do
    ...                before looking for anything near the top.
    FOR    ${i}    IN RANGE    4
        Swipe By Percent    50    35    50    75
        Sleep    0.3s
    END
