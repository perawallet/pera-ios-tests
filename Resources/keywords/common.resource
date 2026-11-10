*** Settings ***
Library         AppiumLibrary
Variables       ../variables/config.py
Resource        appium_session.resource
# Ensure On Home Or Relaunch anchors on ACCOUNT_SELECTION_BUTTON, which is defined here. Without
# this import the keyword resolved only in suites that already imported the onboarding locators
# and failed at run time everywhere else — which a dry run cannot catch, because Robot resolves
# variables when the keyword runs.
Resource        ../locators/onboarding.resource


*** Variables ***
# The launch splash. Named here rather than in a feature locator file because the launch guard
# that uses it runs before any feature's setup.
${SPLASH_SCREEN_LOGO}       accessibility_id=SplashScreenLogo
# Terms & Conditions acceptance gate (PERA-4468) — bottom sheet shown after tapping Create/Import
# on a fresh install. Defined here (not in onboarding locators) so every suite that reaches a
# wallet via common setup keywords can resolve it. testID -> name/label on iOS.
# accessibility_id, not a wildcard xpath: the sheet renders the whole legal document and an //*[...]
# scan over that tree does not resolve, so the gate silently stayed up and onboarding never advanced.
${TERMS_AGREE_BUTTON}       accessibility_id=terms_agree_button


*** Keywords ***
Handle Terms Gate If Present
    [Documentation]    PERA-4468: tapping Create/Import on a fresh install opens a Terms &
    ...                Conditions bottom sheet that must be accepted before the flow proceeds.
    ...                Tolerant no-op once the current terms version is already accepted.
    ...
    ...                30s, not 8s: the sheet renders the whole legal document and a cold first
    ...                install can take far longer than 8s, after which the flow used to continue
    ...                silently with the gate still up. The settle sleep matters too — the button
    ...                enters the tree while the sheet is still animating, and a tap at its final
    ...                position then lands on the BACKDROP, dismissing the gate without accepting
    ...                it. Retried until the button is genuinely gone.
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${TERMS_AGREE_BUTTON}    timeout=30s
    Return From Keyword If    not ${shown}
    Sleep    3s
    FOR    ${i}    IN RANGE    3
        Run Keyword And Ignore Error    Click Element Center    ${TERMS_AGREE_BUTTON}
        Sleep    2s
        ${still_up}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${TERMS_AGREE_BUTTON}
        Return From Keyword If    not ${still_up}
        Sleep    1s
    END

Click Element Center
    [Documentation]    Taps the centre of an element by coordinates.
    ...                Some RN nodes accept a raw tap but not Click Element, which reports success
    ...                while nothing happens — the T&C agree button is one of them.
    [Arguments]    ${locator}
    Wait Until Page Contains Element    ${locator}    timeout=30s
    ${loc}=    Get Element Location    ${locator}
    ${size}=    Get Element Size    ${locator}
    # $loc / $size (no braces) pass the Python objects into Evaluate. With ${loc}['x'] Robot does its
    # own lookup and the key becomes the literal "'x'" including quotes, which fails.
    ${x}=    Evaluate    int($loc['x']) + int($size['width']) // 2
    ${y}=    Evaluate    int($loc['y']) + int($size['height']) // 2
    @{pos}=    Create List    ${x}    ${y}
    Tap With Positions    ${300}    ${pos}

Close app
    [Documentation]    Closes the current application session.
    Close Application

Open Test Application
    [Documentation]    Opens the app and creates/navigates to an account for non-onboarding tests.
    Launch iOS App Session
    Sleep    5s
    Wait For App To Leave Splash
    Dismiss App Launch Notification Prompt
    # Names a non-launching build HERE, instead of letting every case below fail on its own
    # locator and look like testID drift.
    Assert App Reached A First Screen
    Ensure Account Exists
    Dismiss Random Overlays
    # The prompts that matter arrive AFTER Home, so the one-shot sweep above cannot see them.
    # Without this the first tap of the first case is swallowed and the suite reports whatever
    # that tap was meant to reveal - which is how the overlay detector kept firing on
    # account_selection_button.
    Wait Clear Of Startup Prompts

Wait For App To Leave Splash
    [Documentation]    Fail once, here, when the build does not finish launching.
    ...
    ...                The fixed sleep above is not a guarantee: a build that hangs on the splash
    ...                screen leaves every case in the suite to fail on its own element wait, which
    ...                produces a page of identical 30s timeouts naming whichever locator each case
    ...                wanted and saying nothing about the cause. Waiting here turns that into one
    ...                failure that names it.
    [Arguments]    ${timeout}=120s
    ${gone}=    Run Keyword And Return Status
    ...    Wait Until Page Does Not Contain Element    ${SPLASH_SCREEN_LOGO}    timeout=${timeout}
    Run Keyword If
    ...    not ${gone}
    ...    Fail
    ...    The app never left the splash screen within ${timeout}: this build does not finish launching on this device, so nothing below is a test failure.

Open Test Application For Onboarding
    [Documentation]    Opens the app on a clean welcome screen when running locally.
    Reset Local App To Welcome
    Launch iOS App Session
    Sleep    3s
    Dismiss App Launch Notification Prompt

Dismiss App Launch Notification Prompt
    [Documentation]    Dismisses the system notification permission dialog if shown at launch.
    # Polled rather than waited on: the blocking 8s is paid IN FULL on every launch that raises
    # no dialog at all, which is most of them, and this runs in the setup of every suite.
    FOR    ${i}    IN RANGE    8
        ${allow_visible}=    Element Is Visible Now    xpath=//XCUIElementTypeButton[@name="Allow"]
        IF    ${allow_visible}    BREAK
        Sleep    1s
    END
    IF    ${allow_visible}
        Click Element    xpath=//XCUIElementTypeButton[@name="Allow"]
        Sleep    2s
    END

Ensure Account Exists
    [Documentation]    Returns to home or welcome before ensuring an account exists.
    Navigate To Known State
    ${welcome_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible
    ...    accessibility_id=onboarding_create_wallet_button
    ...    timeout=10s
    IF    ${welcome_visible}    Create Quick Test Wallet

Ensure On Home Or Relaunch
    [Documentation]    Land on Home, recovering once by relaunch if the first attempt misses.
    ...
    ...                A bare wait on account_selection_button fails the case for the app being
    ...                somewhere else — a residual sheet, a PIN prompt, a slow render — rather than
    ...                for the behaviour under test. Suites that open from Home lost whole blocks
    ...                of cases that way.
    Run Keyword And Ignore Error    Dismiss PIN Prompt If Showing
    Run Keyword And Ignore Error    Dismiss Banners Carousel Modal If Present
    ${ok}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=20s
    IF    not ${ok}
        Run Keyword And Ignore Error    Terminate Application    ${IOS_BUNDLE_ID}
        Sleep    2s
        Run Keyword And Ignore Error    Activate Application    ${IOS_BUNDLE_ID}
        Sleep    4s
        # A relaunch re-arms the whole first-run prompt sequence, and those prompts arrive a
        # few seconds after Home renders - so checking for them once, here, usually checks
        # before they exist. Wait the arrival window out instead.
        Run Keyword And Ignore Error    Wait Clear Of Startup Prompts    quiet_seconds=3    rounds=20
        Run Keyword And Ignore Error    Dismiss Banners Carousel Modal If Present
        Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
    END

Navigate To Known State
    [Documentation]    Bounded recovery from screens or sheets left by an earlier local test.
    FOR    ${i}    IN RANGE    8
        Dismiss Random Overlays
        ${home}=    Run Keyword And Return Status
        ...    Element State Is    accessibility_id=account_selection_button    visible
        ${welcome}=    Run Keyword And Return Status
        ...    Element State Is    accessibility_id=onboarding_create_wallet_button    visible
        IF    ${home} or ${welcome}    RETURN
        ${backed}=    Run Keyword And Return Status    Click Element    accessibility_id=navigation_back_button
        IF    not ${backed}
            ${home_tab}=    Run Keyword And Return Status    Click Element    accessibility_id=Home
            IF    not ${home_tab}
                ${width}=    Get Window Width
                ${center_x}=    Evaluate    int(${width}) // 2
                Run Keyword And Ignore Error
                ...    Swipe    start_x=${center_x}    start_y=180    end_x=${center_x}    end_y=700    duration=400
            END
        END
        Sleep    0.6s
    END

Create Quick Test Wallet
    [Documentation]    Creates a wallet with the default auto-generated name for test setup purposes.
    # Retried as a unit: the T&C gate is animated, and a tap that lands on its backdrop dismisses it
    # WITHOUT accepting, leaving us back on welcome with nothing to wait for. Re-tapping Create
    # re-raises the gate, so the next pass recovers instead of failing the whole suite.
    FOR    ${attempt}    IN RANGE    3
        Click Element    accessibility_id=onboarding_create_wallet_button
        Handle Terms Gate If Present
        ${reached}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible    accessibility_id=name_account_finish_button
        ...    timeout=25s
        IF    ${reached}    BREAK
        Log    Create-wallet attempt ${attempt} did not reach the name screen; retrying    WARN
    END
    Wait Until Element Is Visible    accessibility_id=name_account_finish_button    timeout=30s
    Click Element    accessibility_id=name_account_finish_button
    Dismiss PIN Prompt If Showing
    Dismiss Banners Carousel Modal If Present
    Wait Until Page Contains Element    accessibility_id=account_selection_button    timeout=30s

Dismiss PIN Prompt If Showing
    [Documentation]    Dismisses the PIN security prompt that appears after first wallet creation in new app builds.
    FOR    ${i}    IN RANGE    8
        ${pin_visible}=    Element Is Visible Now    accessibility_id=pin_security_prompt_not_now_button
        IF    ${pin_visible}    BREAK
        Sleep    1s
    END
    IF    ${pin_visible}
        # Tolerate the click: the prompt can auto-dismiss between the check above and the tap,
        # and a vanished prompt is the outcome this keyword wanted anyway.
        Run Keyword And Ignore Error    Click Element    accessibility_id=pin_security_prompt_not_now_button
        Sleep    2s
    END

Dismiss Random Overlays
    [Documentation]    Clears known first-run overlays without waiting when absent.
    ...
    ...                One pass only. A prompt that has not arrived yet is not cleared by looking
    ...                for it once — see Wait Clear Of Startup Prompts, which is what a suite setup
    ...                should use.
    # The LABEL match is the one that works. AgeDeclarationContent sets testID='age-gate-declaration'
    # on the ConfirmActionContent, and ConfirmActionLayout only gives the confirm button a testID
    # when an explicit `confirmTestID` is passed — the age gate passes none, so there is no
    # `age-gate-declaration-confirm` element and never was. Kept first so it starts working the day
    # the app adds that prop; until then it is a no-op and the label below does the dismissing.
    Dismiss Overlay If Present    accessibility_id=age-gate-declaration-confirm
    Dismiss Overlay If Present    accessibility_id=I am 18 or older
    Dismiss Overlay If Present    accessibility_id=pin_security_prompt_not_now_button
    # "Help improve Pera" is a full-height bottom sheet, so while it is up Home is present
    # but not visible - which reads as "the wallet is gone" and sent several suites looking
    # for a lost account that was sitting right behind it.
    Dismiss Overlay If Present    accessibility_id=analytics_consent_prompt_decline_button
    Dismiss Overlay If Present    xpath=//XCUIElementTypeButton[@name="Allow"]

Wait Clear Of Startup Prompts
    [Documentation]    Dismiss first-run prompts until none has appeared for several seconds.
    ...
    ...                The PIN, analytics-consent and banner prompts arrive about three seconds
    ...                AFTER Home renders, so a setup that checks for them once has usually
    ...                finished checking before they exist. They then sit over the screen and
    ...                swallow the first tap of whatever runs next, and the suite reports whichever
    ...                element that tap was supposed to reveal.
    ...
    ...                Waiting out the arrival window is the only check that cannot miss them: keep
    ...                dismissing until a few seconds pass with nothing new. One combined probe per
    ...                round, so a quiet round costs a single driver call.
    [Arguments]    ${quiet_seconds}=4    ${rounds}=40
    ${any}=    Set Variable
    ...    xpath=//*[@name='pin_security_prompt_not_now_button' or @name='pin_security_prompt_dont_ask_button' or @name='analytics_consent_prompt_decline_button' or @name='banners_carousel_modal_close' or @name='age-gate-declaration-confirm']
    ${quiet_since}=    Evaluate    time.time()    modules=time
    FOR    ${i}    IN RANGE    ${rounds}
        ${shown}=    Element Is Present    ${any}
        IF    ${shown}
            Run Keyword And Ignore Error    Click Element    ${any}
            ${quiet_since}=    Evaluate    time.time()    modules=time
        ELSE IF    ${{time.time() - $quiet_since}} > ${quiet_seconds}
            RETURN
        END
        Sleep    0.5s
    END
    Log    Startup prompts kept reappearing; continuing anyway.    level=WARN

Dismiss Overlay If Present
    [Arguments]    ${locator}
    ${present}=    Element Is Visible Now    ${locator}
    IF    ${present}
        Run Keyword And Ignore Error    Click Element    ${locator}
        Sleep    0.3s
    END

Dismiss Banners Carousel Modal If Present
    [Documentation]    v7.0.1 shows a promo "banners carousel" modal over Home after the first wallet
    ...                creation; it occludes account_selection_button so a Wait-Until-Visible on Home
    ...                fails. Close it if present. No-op on later launches / when absent.
    FOR    ${i}    IN RANGE    5
        ${shown}=    Element Is Visible Now    accessibility_id=banners_carousel_modal_close
        IF    ${shown}    BREAK
        Sleep    1s
    END
    IF    ${shown}
        Run Keyword And Ignore Error    Click Element    accessibility_id=banners_carousel_modal_close
        Sleep    1s
    END
    # v7.1.0-rc.2 adds an in-page banner strip on Home (home_banners_strip) carrying a
    # BannerPrompt (banner_prompt_close) and/or a BannerCard (banner_card_dismiss, a
    # dynamic `${testID}_dismiss`). Neither matches the carousel close id, so they were
    # never dismissed and sat over account_selection_button - which is why the multisig
    # suite setups timed out on "account_selection_button not visible" while Home looked
    # perfectly healthy. Diagnosed from the Android page source captured at failure
    # (same RN components, same testIDs on both platforms).
    FOR    ${closer}    IN
    ...    accessibility_id\=banner_prompt_close
    ...    accessibility_id\=banner_card_dismiss
        ${present}=    Element Is Visible Now    ${closer}
        IF    ${present}
            Run Keyword And Ignore Error    Click Element    ${closer}
            Sleep    1s
        END
    END

Diagnose Touch Blocking Overlay
    [Documentation]    Turns the PERA-4851 failure mode into an immediate, self-explaining
    ...                error instead of a bare 15s "element did not appear" timeout.
    ...
    ...                Signature (measured on the 07-Aug build, iPhone 15 Pro / iOS 17): an
    ...                unnamed full-screen XCUIElementTypeOther is rendered as a SIBLING after
    ...                account_screen, so it paints on top; controls beneath it report
    ...                visible="false" while still present and enabled. Taps land on the
    ...                overlay, so every delivery method no-ops - verified across Click
    ...                Element, includeNonModalElements, W3C pointer actions and mobile:tap by
    ...                coordinates, and it survives terminate+relaunch.
    ...
    ...                Discriminator is the TAP TARGET's own visibility, deliberately NOT
    ...                account_screen: account_screen legitimately reports visible=false
    ...                whenever any bottom sheet is open, which made an earlier version of
    ...                this keyword fire on healthy builds. Window count is useless too - a
    ...                healthy iOS tree also reports 2 windows.
    ...
    ...                Visibility is sampled BEFORE the first tap and passed in: once a rung
    ...                succeeds in opening a sheet, the target is legitimately covered, so
    ...                sampling afterwards reports visible=false on a perfectly healthy app.
    ...                All three traps were caught by running this against a known-good build
    ...                before trusting it.
    [Arguments]    ${locator}    ${visible}    ${enabled}
    IF    '${visible}' == 'false' and '${enabled}' == 'true'
        ${hint}=    Catenate
        ...    TOUCH-BLOCKING OVERLAY DETECTED (PERA-4851 signature):
        ...    ${locator} is present and enabled but reports visible=false, so a full-screen
        ...    element is painted above it and every synthetic tap is absorbed. This is NOT a
        ...    locator or timing fault - no tap strategy can bypass it. Check whether the app
        ...    build predates the fix for the orphaned prompt window.
        Fail    ${hint}
    END
    ${hint2}=    Catenate
    ...    ${locator} reports visible=${visible} enabled=${enabled} yet every tap delivery
    ...    method failed to produce the expected result. Not the PERA-4851 overlay signature -
    ...    investigate as a genuine app or test-logic failure.
    Fail    ${hint2}

Robust Tap
    [Documentation]    Taps ${locator} and verifies ${expected} actually appears, escalating
    ...                through progressively lower-level delivery methods. Each rung is
    ...                verified by its post-condition, so a silently-swallowed tap is never
    ...                reported as success.
    ...
    ...                Rungs: element click -> coordinate click (Click A Point). If both fail,
    ...                Diagnose Touch Blocking Overlay explains why rather than timing out.
    [Arguments]    ${locator}    ${expected}    ${timeout}=10s
    Wait Until Page Contains Element    ${locator}    timeout=30s
    # Sample BEFORE tapping: a successful rung can open a sheet that legitimately
    # covers the target, which would otherwise look identical to the overlay fault.
    ${v}=    Run Keyword And Ignore Error    Get Element Attribute    ${locator}    visible
    ${e}=    Run Keyword And Ignore Error    Get Element Attribute    ${locator}    enabled
    ${pre_visible}=    Set Variable    ${v}[1]
    ${pre_enabled}=    Set Variable    ${e}[1]

    ${ok}=    Run Keyword And Return Status    Click Element    ${locator}
    ${done}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${expected}    timeout=${timeout}
    Return From Keyword If    ${done}

    # Second rung: AppiumLibrary's Tap delivers a touch-action gesture (distinct from the W3C
    # element click above), so it can land when the element click was silently absorbed. This
    # replaces an earlier coordinate-based rung that referenced non-existent keywords
    # (Click Element At Coordinates / Click A Point) and a mis-argumented Execute Script mobile:tap
    # — all three were dead (Ignore-Error-swallowed) and only surfaced under --dryrun.
    Run Keyword And Ignore Error    Tap    ${locator}
    ${done}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${expected}    timeout=${timeout}
    Return From Keyword If    ${done}

    # Third rung: clear the dismissible prompts and tap again. On v7.2.0 the PIN security
    # prompt sits over Home from the first tap and never auto-dismisses, and it produces
    # exactly the PERA-4851 signature below - present, enabled, visible=false. Without this
    # rung a prompt anyone can close gets reported as an unfixable app defect that "no tap
    # strategy can bypass", which sends the reader somewhere there is nothing to find.
    Run Keyword And Ignore Error    Wait Clear Of Startup Prompts    quiet_seconds=2    rounds=8
    Run Keyword And Ignore Error    Dismiss Banners Carousel Modal If Present
    Run Keyword And Ignore Error    Click Element    ${locator}
    ${done}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${expected}    timeout=${timeout}
    Return From Keyword If    ${done}

    Diagnose Touch Blocking Overlay    ${locator}    ${pre_visible}    ${pre_enabled}

Swipe Back From Pushed Screen
    [Documentation]    Pop a pushed screen with the iOS left-edge back swipe, falling back to the
    ...                nav-bar back button. iOS has no hardware back, and the swipe is the more
    ...                reliable of the two across pushed detail screens.
    ${tapped}=    Run Keyword And Return Status
    ...    Click Element    accessibility_id=navigation_back_button
    IF    not ${tapped}
        Run Keyword And Ignore Error    Swipe    start_x=5    start_y=350    end_x=325    end_y=350    duration=500
    END
    Sleep    1s

Scroll Until Element Present
    [Documentation]    Swipes up until ${locator} ENTERS the accessibility tree.
    ...
    ...                Different problem from waiting for an element that is merely off-screen: on
    ...                a virtualised list the rows below the fold are not in the tree AT ALL, so a
    ...                plain wait can never succeed however long it runs. Ported from the Android
    ...                suite, where settings_app_version and the Cloud Backup quiz options both
    ...                behaved this way.
    ...
    ...                iOS has no Bring Element Onscreen; Robust Tap already verifies its own
    ...                post-condition, so this only has to get the element into the tree.
    ...
    ...                Also brings it into the VIEWPORT, which presence does not imply. An element
    ...                can sit in the tree reporting visible and enabled while lying below the
    ...                fold, and a tap there lands on nothing the app owns. Measured 2026-10-17:
    ...                settings_item_developer_settings reported visible=true enabled=true and
    ...                every tap delivery method failed, which took CloudBackupTest to 0/18 — CB-01
    ...                died on that tap and the other seventeen are a chained suite behind it.
    ...                The earlier note here said Robust Tap's post-condition made this unnecessary;
    ...                it does not, because retrying a tap that lands off-viewport changes nothing.
    [Arguments]    ${locator}    ${max_swipes}=8
    ${h}=    Get Window Height
    FOR    ${i}    IN RANGE    ${max_swipes}
        ${found}=    Run Keyword And Return Status    Page Should Contain Element    ${locator}
        IF    ${found}
            ${loc}=    Get Element Location    ${locator}
            ${size}=    Get Element Size    ${locator}
            ${bottom}=    Evaluate    ${loc}[y] + ${size}[height]
            ${onscreen}=    Evaluate    ${loc}[y] >= 0 and ${bottom} <= ${h}
            IF    ${onscreen}    RETURN    ${True}
            Log    ${locator} sits at y=${loc}[y]..${bottom} on a ${h}px screen; scrolling.    level=WARN
        END
        Swipe By Percent    50    75    50    35
        Sleep    0.6s
    END
    Wait Until Page Contains Element    ${locator}    timeout=10s
    RETURN    ${True}

Assert App Reached A First Screen
    [Documentation]    Fail ONCE, here, when a build launches but never renders anything usable.
    ...
    ...                Wait For App To Leave Splash is not enough on its own. On the iOS rc.3 run
    ...                of 2026-10-11 the whole repo scored 0/200: fourteen suites failed with the
    ...                splash message, but the rest left splash and then failed on whichever
    ...                locator their first case happened to want - SettingsTest and ContactsTest
    ...                reported "onboarding_create_wallet_button did not appear", which reads like
    ...                a stale testID and is nothing of the kind. That is exactly the page of
    ...                misleading timeouts the splash guard exists to prevent, reappearing one step
    ...                later.
    ...
    ...                A launched app is on ONE of two screens: onboarding (no wallet yet) or Home
    ...                (wallet exists). Neither present means the build did not finish rendering,
    ...                and no locator below this point is worth reading.
    [Arguments]    ${timeout}=45s
    ${onboarding}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${CREATE_A_NEW_WALLET}    timeout=${timeout}
    IF    ${onboarding}    RETURN    onboarding
    ${home}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${ACCOUNT_SELECTION_BUTTON}
    IF    ${home}    RETURN    home
    Fail
    ...    The app left the splash screen but rendered neither the onboarding screen nor Home within ${timeout}. This build does not finish launching on this device, so nothing below is a test failure - check the build before any locator.

Dismiss Blocking Overlays
    [Documentation]    Dismiss ANY first-run overlay sitting over Home, including ones that do not
    ...                exist yet.
    ...
    ...                Every release adds one - the banners carousel in v7.0, the T&C gate in
    ...                PERA-4468, the analytics consent prompt in v7.2.0 - and each time the suite
    ...                broke until someone wrote another bespoke keyword. On Android v7.2.0-alpha.1
    ...                that cost 154 failures naming menu_contacts_button, menu_settings_button and
    ...                swap-pay-input, none of which had changed.
    ...
    ...                Matches the SHAPE of a dismissal rather than one known id: anything ending
    ...                _decline_button, _close, _dismiss or _skip is a way out of a prompt whatever
    ...                the prompt is called. Decline over accept on purpose - a test run must never
    ...                opt a device into analytics, and decline leaves no state behind.
    ...
    ...                ONE combined query, not one per suffix. The suffix loop that used to be here
    ...                built the SAME locator on every pass - it ignored its loop variable entirely
    ...                - so it ran four identical queries per round and up to twelve per call,
    ...                each paying the implicit timeout on the common case where no prompt is up. The
    ...                fast probe makes the "nothing to dismiss" answer cost about a second.
    [Arguments]    ${rounds}=3
    FOR    ${i}    IN RANGE    ${rounds}
        ${loc}=    Set Variable
        ...    xpath=//*[contains(@name,'_decline_button') or contains(@name,'_dont_ask_button') or contains(@name,'_not_now_button') or contains(@name,'_dismiss') or contains(@name,'_skip')]
        ${found}=    Element Is Present    ${loc}
        IF    not ${found}    BREAK
        ${tapped}=    Run Keyword And Return Status    Click Element    ${loc}
        IF    not ${tapped}    BREAK
        Sleep    1s
    END

Element Is Visible Now
    [Documentation]    Fast visibility probe: True/False in about a second, whatever the answer.
    ...
    ...                Element State Is resolves the element through the same finder as
    ...                every other assertion, so it honours the implicit timeout and a NEGATIVE
    ...                answer costs the full wait. Dropping the timeout for the probe and restoring
    ...                it afterwards makes "no prompt is up" - by far the common case in a launch
    ...                sweep - cost the same as "one is".
    ...
    ...                Also suppresses the on-failure screenshot for the duration of the probe.
    ...                AppiumLibrary runs `Capture Page Screenshot` on EVERY keyword failure, and a
    ...                probe whose answer is "no" IS a failure - caught by Run Keyword And Return
    ...                Status, but only after the screenshot has been taken. Measured on the Android
    ...                18-case Cloud Backup run of 2026-10-14: 161 screenshots, 613 seconds, 37% of
    ...                a 27-minute run, almost none from a case that actually failed.
    [Arguments]    ${locator}    ${probe_timeout}=1
    ${old}=    Get Appium Timeout
    ${prev_failure_kw}=    Register Keyword To Run On Failure    No Operation
    Set Appium Timeout    ${probe_timeout}
    ${visible}=    Run Keyword And Return Status    Element State Is    ${locator}    visible
    Set Appium Timeout    ${old}
    Register Keyword To Run On Failure    ${prev_failure_kw}
    RETURN    ${visible}

Element State Is
    [Documentation]    One immediate check of whether ${locator} is ${state}, with no retrying.
    ...
    ...                Expect Element replaces the deprecated Element Should Be * keywords, but it
    ...                is not a drop-in for a probe: it retries until its timeout, while the old
    ...                keywords answered once. A probe's caller is already deciding what to do with
    ...                a False, so retrying inside it only delays that decision.
    ...
    ...                retry_interval is deliberately EQUAL to timeout, and must stay >= it. The
    ...                retry loop sleeps the interval and only THEN re-checks the elapsed time, so
    ...                an interval of 0 does not mean "do not retry" - it spins, re-finding the
    ...                element until the timeout is up. Measured at 151032 finds in 0.1s against an
    ...                instant finder. Equal values give exactly one attempt, which is what the
    ...                keyword this replaced did, at a cost of ~10ms of dead time on a negative and
    ...                nothing at all when the state matches.
    ...
    ...                This does NOT make a negative answer cheap: the element finder still pays the
    ...                implicit Appium timeout, so a "no" costs the full wait. Element Is Visible Now
    ...                is the keyword that drops the timeout for the probe and restores it after.
    ...
    ...                ${state} is visible, not visible, enabled or disabled.
    [Arguments]    ${locator}    ${state}
    Expect Element    ${locator}    ${state}    timeout=0.01s    retry_interval=0.01s

Element Is Present
    [Documentation]    Fast presence probe: True/False in about a second, whatever the answer.
    ...
    ...                Both AppiumLibrary assertions pay the implicit timeout on the UNWANTED
    ...                outcome. `Page Should Contain Element` waits the full timeout when the
    ...                element is absent; `Page Should Not Contain Element` waits it when the
    ...                element is present. Wrapping either in Run Keyword And Return Status hides
    ...                the error, never the wait - which is why "cheap" probes dominate the clock.
    ...
    ...                Restores the previous timeout even when the probe throws, so a missing
    ...                element can never leave the suite running on a 1s timeout.
    [Arguments]    ${locator}    ${probe_timeout}=1
    ${old}=    Get Appium Timeout
    ${prev_failure_kw}=    Register Keyword To Run On Failure    No Operation
    Set Appium Timeout    ${probe_timeout}
    ${found}=    Run Keyword And Return Status    Page Should Contain Element    ${locator}
    Set Appium Timeout    ${old}
    Register Keyword To Run On Failure    ${prev_failure_kw}
    RETURN    ${found}

Element Is Absent
    [Documentation]    Inverse of Element Is Present, and just as fast. Prefer this over
    ...                `Page Should Not Contain Element` in loops: that assertion pays the full
    ...                implicit timeout every time the element is still there, which is exactly the
    ...                case a dismissal loop keeps hitting.
    [Arguments]    ${locator}    ${probe_timeout}=1
    ${found}=    Element Is Present    ${locator}    ${probe_timeout}
    ${absent}=    Evaluate    not ${found}
    RETURN    ${absent}

Tap Until Screen Changes
    [Documentation]    Tap ${trigger} until ${expected} appears, clearing prompts between attempts.
    ...
    ...                Clearing an overlay is not enough on its own: the tap that happened WHILE
    ...                the prompt was up did nothing, so dismissing it afterwards and waiting again
    ...                waits on a screen the app never left. Measured on Android v7.2.0 - the PIN
    ...                security prompt appears right after the menu tab is tapped, swallows that
    ...                tap, and the destination then never arrives however long the wait or however
    ...                thoroughly the prompt is dismissed. The tap has to be REPEATED once the way
    ...                is clear. Ported from the Android repo, where it took ContactsTest from
    ...                0/13 to 13/13 in 4.2 minutes.
    [Arguments]    ${trigger}    ${expected}    ${attempts}=3    ${timeout}=12s
    FOR    ${i}    IN RANGE    ${attempts}
        Run Keyword And Ignore Error    Dismiss Blocking Overlays
        Run Keyword And Ignore Error    Click Element    ${trigger}
        ${ok}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${expected}    timeout=${timeout}
        IF    ${ok}    RETURN    ${True}
    END
    Wait Until Page Contains Element    ${expected}    timeout=10s
    RETURN    ${True}

Click If Present
    [Documentation]    Click ${locator} only when it is already in the tree, and never wait for it.
    ...
    ...                `Run Keyword And Ignore Error  Click Element` on a missing element is NOT
    ...                free: Click Element honours the Appium implicit timeout, so every blind
    ...                click on an absent element pays the full wait before being ignored. Ignoring
    ...                the error hides the failure, not the cost.
    ...
    ...                Measured on Android 2026-10-12: three such calls in one teardown accounted
    ...                for 1855 of ~2300 seconds in a 21-test run - 80% of the wall clock spent
    ...                waiting for things that were deliberately optional.
    [Arguments]    ${locator}
    ${present}=    Element Is Present    ${locator}
    IF    not ${present}    RETURN    ${False}
    # Same reason as the probe: a click that loses a race to a disappearing prompt is a TOLERATED
    # failure, and AppiumLibrary still takes an on-failure screenshot on the way out.
    ${prev_failure_kw}=    Register Keyword To Run On Failure    No Operation
    ${ok}=    Run Keyword And Return Status    Click Element    ${locator}
    Register Keyword To Run On Failure    ${prev_failure_kw}
    RETURN    ${ok}

# ─── Reading a rendered value on iOS ─────────────────────────────────────────
# These live here rather than beside the swap keywords that first needed them: any suite that
# has to assert a number on iOS needs the same three steps, and importing swap to borrow them
# would be a nonsense dependency.

Extract First Number
    [Documentation]    Pull the first number out of a display string, tolerating thousands
    ...                separators and a currency prefix. Returns None when there is none.
    [Arguments]    ${raw}
    # [.] rather than \. — a backslash does not survive the trip into Evaluate, and an
    # unescaped dot matches a SPACE, so "Vestige V4 0.09" yielded "4 0" and crashed float().
    ${num}=    Evaluate
    ...    (lambda m: float(m.group(0).replace(',', '')) if m else None)(__import__('re').search(r'[0-9][0-9,]*(?:[.][0-9]+)?', r'''${raw}'''))
    RETURN    ${num}

Get Displayed Amount
    [Documentation]    Read the number a value element actually shows on iOS.
    ...
    ...                Get Text on these returns the element's `name`, which is the testID — so a
    ...                case asserting on the amount received the literal string
    ...                "swap-receive-amount" and failed for the wrong reason. The rendered number
    ...                lives in `value`/`label`, or in a descendant static text when the node is a
    ...                container.
    [Arguments]    ${locator}
    ${v}=    Run Keyword And Ignore Error    Get Element Attribute    ${locator}    value
    ${status}    ${text}=    Set Variable    ${v}[0]    ${v}[1]
    Run Keyword If    '${status}' == 'PASS' and $text and '${text}' != '${EMPTY}'
    ...    Return From Keyword    ${text}
    ${l}=    Run Keyword And Ignore Error    Get Element Attribute    ${locator}    label
    ${status}    ${text}=    Set Variable    ${l}[0]    ${l}[1]
    Run Keyword If    '${status}' == 'PASS' and $text and '${text}' != '${EMPTY}'
    ...    Return From Keyword    ${text}
    # Fall back to a descendant static text: when the node is a plain container the number
    # lives in a child, and Get Text on the container returns its `name` — the testID — which
    # is what made this assert on the literal string "swap-receive-amount".
    ${d}=    Run Keyword And Ignore Error    Get Text    ${locator}/XCUIElementTypeStaticText[1]
    ${status}    ${text}=    Set Variable    ${d}[0]    ${d}[1]
    Run Keyword If    '${status}' == 'PASS' and $text and '${text}' != '${EMPTY}'
    ...    Return From Keyword    ${text}
    ${t}=    Run Keyword And Ignore Error    Get Text    ${locator}
    ${status}    ${text}=    Set Variable    ${t}[0]    ${t}[1]
    Run Keyword If    '${status}' == 'PASS'    Return From Keyword    ${text}
    RETURN    ${EMPTY}

Amount Is Masked By Its Test Id
    [Documentation]    True when the only text an element exposes is its own testID.
    ...
    ...                getTestProps sets accessibilityLabel to the testID, and on iOS that
    ...                overrides value, name AND label — on the element and its child alike. A
    ...                device dump shows all three reading "swap-receive-amount", so the rendered
    ...                number is not in the accessibility tree at all and no locator can reach it.
    ...                Reading the id back as if it were a value is what made these assert on the
    ...                literal string.
    [Arguments]    ${text}    ${test_id}
    ${masked}=    Evaluate    '${text}'.strip() == '${test_id}'
    RETURN    ${masked}
