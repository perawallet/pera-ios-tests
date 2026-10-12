*** Settings ***
Documentation       PERA-4283 Duress PIN keywords (iOS).
...
...                 The PIN sheet is a small state machine: `setup` takes six digits and advances
...                 to `confirm`; `confirm` takes six more and calls the save handler. A rejected
...                 save (duress equal to the regular PIN, or a mismatched confirmation) returns
...                 the sheet to `setup` rather than closing it — which is what the negative cases
...                 assert.
...
...                 iOS reads a switch through its `value` ("1"/"0"), where Android uses `checked`
...                 ("true"/"false"). Get Toggle State normalises that so the cases read the same
...                 on both platforms.

Library             AppiumLibrary
Resource            ../locators/settings.resource
Resource            ./common.resource
Resource            ./settings.resource


*** Variables ***
# Single source of truth for the PIN fixtures. These live here, not only in the suites, because
# the keywords take them as argument defaults — a default that referenced a suite variable broke
# the keyword for any suite that did not happen to define it. Suites may still override.
# The bundle id lives here, not borrowed from locators/multisig.resource: that file is not
# imported by this one, so ${DURESS_BUNDLE_ID} silently resolved to nothing and every
# Terminate/Activate in this file was a no-op inside Run Keyword And Ignore Error — the relaunch
# recovery never actually relaunched.
${DURESS_BUNDLE_ID}             com.algorandllc.perarn.staging
# Home's anchor. Defined here for the same reason as the bundle id: it lives in
# locators/multisig.resource, which this file does not import, so it resolved to nothing.
${ACCOUNT_SELECTION_BUTTON}     accessibility_id=account_selection_button
${REGULAR_PIN}                  123456
${DURESS_PIN}                   654321
${OTHER_PIN}                    112233
${NEW_REGULAR_PIN}              445566
${NEW_DURESS_PIN}               778899


*** Keywords ***
Get Toggle State
    [Documentation]    Returns ${True}/${False} for a switch. iOS exposes "1"/"0" via `value`.
    [Arguments]    ${locator}
    ${raw}=    Get Element Attribute    ${locator}    value
    ${state}=    Evaluate    str($raw).strip().lower() in ('1', 'true')
    RETURN    ${state}

Assert Duress Feature Available
    [Documentation]    Duress PIN is gated behind the Firebase Remote Config flag
    ...                `enable_duress_pin`, whose built-in default is false. An absent toggle means
    ...                the feature is off for this build — a real reason to skip. But the Security
    ...                screen must still be on display: if the rest of the Advanced Security panel
    ...                is gone too, we are not where we think we are, and that is a broken test,
    ...                not a disabled feature.
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_PIN_TOGGLE}    timeout=30s
    Run Keyword And Ignore Error    Expand Advanced Security Panel
    ${duress}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${SETTINGS_SECURITY_DURESS_TOGGLE}
    IF    not ${duress}
        ${anchored}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${SETTINGS_SECURITY_REKEY_TOGGLE}
        Run Keyword If
        ...    not ${anchored}
        ...    Fail
        ...    Advanced Security panel is not showing its toggles — navigation broke, the feature flag is not the cause.
        ${why}=    Catenate
        ...    Duress PIN is not exposed on this build: the Firebase Remote Config flag
        ...    enable_duress_pin is off (its built-in default is false). The rest of the
        ...    Advanced Security panel renders, so this is the flag, not a stale locator.
        Skip    ${why}
    END

Get Duress Toggle State
    [Documentation]    Reads the duress switch. iOS exposes it through `value` ("1"/"0").
    ${state}=    Get Toggle State    ${SETTINGS_SECURITY_DURESS_TOGGLE}
    RETURN    ${state}

Enter Pin Digits
    [Documentation]    Types a 6-digit PIN on the numpad. The sheet advances by itself on the
    ...                sixth digit — there is no confirm button to press.
    [Arguments]    ${pin}
    FOR    ${digit}    IN    @{{ list($pin) }}
        Wait Until Element Is Visible    accessibility_id=numpad_key_${digit}    timeout=15s
        Click Element    accessibility_id=numpad_key_${digit}
        Sleep    0.2s
    END
    Sleep    1s

Set Regular Pin
    [Documentation]    Turns the regular PIN on and sets it (setup then confirm).
    [Arguments]    ${pin}
    Wait Until Element Is Visible    ${SETTINGS_SECURITY_PIN_TOGGLE}    timeout=30s
    Click Element    ${SETTINGS_SECURITY_PIN_TOGGLE}
    Wait Until Element Is Visible    ${PIN_SETUP_TITLE}    timeout=20s
    Enter Pin Digits    ${pin}
    Wait Until Element Is Visible    ${PIN_CONFIRM_TITLE}    timeout=20s
    Enter Pin Digits    ${pin}
    Wait Until Page Does Not Contain Element    ${SETTINGS_SECURITY_PIN_EDIT_VIEW}    timeout=20s

Start Duress Pin Setup
    [Documentation]    Taps the duress toggle and waits for the SETUP step of the PIN sheet.
    ...
    ...                The toggle is context-sensitive: OFF opens setup ("Choose your"), ON opens
    ...                the disable flow ("Enter your PIN"). If the tap lands on an ON toggle we
    ...                answer the verify step to clear it and tap again, rather than waiting out a
    ...                title that is never coming — and if neither step appears, we say so instead
    ...                of reporting a bare timeout that names no cause.
    [Arguments]    ${regular_pin}=${REGULAR_PIN}
    # A sheet left open by a previous case swallows the toggle tap (it cannot be dismissed by
    # backdrop or swipe), so clear it before tapping rather than tapping into it.
    Run Keyword And Ignore Error    Close Pin Sheet If Open
    Click Element    ${SETTINGS_SECURITY_DURESS_TOGGLE}
    ${setup}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${PIN_SETUP_TITLE}    timeout=15s
    Return From Keyword If    ${setup}
    ${verify}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${PIN_VERIFY_TITLE}
    IF    ${verify}
        # The toggle was ON: this is the disable flow. Clear it, then start setup properly.
        Enter Pin Digits    ${regular_pin}
        Run Keyword And Ignore Error
        ...    Wait Until Page Does Not Contain Element    ${SETTINGS_SECURITY_PIN_EDIT_VIEW}    timeout=20s
        Run Keyword And Ignore Error    Close Pin Sheet If Open
        Click Element    ${SETTINGS_SECURITY_DURESS_TOGGLE}
    END
    ${open}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${SETTINGS_SECURITY_PIN_EDIT_VIEW}
    Run Keyword If    not ${open}    Fail
    ...    Tapping the duress toggle opened no PIN sheet at all — the toggle is not reachable or not responding.
    # Name the step we actually landed on. A bare wait reported only "Choose your did not
    # appear", which is true of every wrong state and says nothing about which one.
    ${on_setup}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${PIN_SETUP_TITLE}    timeout=20s
    Return From Keyword If    ${on_setup}
    ${confirm}=    Run Keyword And Return Status    Page Should Contain Element    ${PIN_CONFIRM_TITLE}
    ${verify2}=    Run Keyword And Return Status    Page Should Contain Element    ${PIN_VERIFY_TITLE}
    Fail    PIN sheet is open but not on the setup step (confirm=${confirm} verify=${verify2}) —
    ...    the duress flow started from an unexpected state.

Set Duress Pin
    [Documentation]    Full happy-path duress setup: setup digits, confirm digits, sheet closes.
    [Arguments]    ${pin}
    Start Duress Pin Setup
    Enter Pin Digits    ${pin}
    Wait Until Element Is Visible    ${PIN_CONFIRM_TITLE}    timeout=20s
    Enter Pin Digits    ${pin}
    Wait Until Page Does Not Contain Element    ${SETTINGS_SECURITY_PIN_EDIT_VIEW}    timeout=20s

Lock App
    [Documentation]    Backgrounds the app long enough for the auto-lock to expire, then asserts
    ...                the lock screen (by its title — the overlay carries no testID).
    ...
    ...                125s is not padding: AUTO_LOCK_TIMEOUT_MS is 2 minutes
    ...                (packages/security/src/constants.ts), and usePinCode only reports the lock
    ...                as expired when the elapsed background time EXCEEDS it. Measured on Android:
    ...                3s and 12s backgrounds do not lock at all. Each call therefore costs just
    ...                over two minutes of wall clock — the reason this suite is split in two.
    FOR    ${attempt}    IN RANGE    3
        Background Application    125
        ${locked}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible    ${PIN_VERIFY_TITLE}    timeout=40s
        IF    ${locked}    BREAK
        Log    App did not lock on attempt ${attempt}; backgrounding again    level=WARN
    END
    # The lock only arms if React Native actually saw the background transition:
    # setAutoLockStartedAt runs on that event, and checkAutoLock returns false while it is null.
    # Appium's backgrounding does not always produce it, which is why this retries rather than
    # trusting one hop — measured on Android, the same keyword locks on some runs and not others.
    Wait Until Element Is Visible    ${PIN_VERIFY_TITLE}    timeout=40s

Unlock If Locked
    [Documentation]    Enters the PIN when the lock screen is up; a no-op otherwise.
    [Arguments]    ${pin}
    ${locked}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${PIN_VERIFY_TITLE}
    IF    ${locked}
        Enter Pin Digits    ${pin}
        Sleep    3s
    END

Unlock With Pin
    [Documentation]    Enters a PIN at the lock screen. Does not assert the outcome — the caller
    ...                decides whether it expects Home, a wipe, or a rejection.
    [Arguments]    ${pin}
    Wait Until Element Is Visible    ${PIN_VERIFY_TITLE}    timeout=30s
    Enter Pin Digits    ${pin}

Complete Duress Unlock
    [Documentation]    Enters the duress PIN at the lock screen and waits for the wipe to finish.
    ...
    ...                The duress branch is deliberately slow and silent: useLockScreen raises a
    ...                "Logging in" overlay, runs performDuressWipe (wipe, then provision a decoy
    ...                HD account), and only then unlocks. Treating it like a normal unlock races
    ...                the wipe and lands on a half-built Home.
    [Arguments]    ${pin}
    Unlock With Pin    ${pin}
    # The overlay may come and go quickly; its absence is not an error, so only its persistence
    # is waited on.
    Run Keyword And Ignore Error
    ...    Wait Until Page Does Not Contain Element    ${PIN_LOGGING_IN}    timeout=120s
    Wait Until Page Does Not Contain Element    ${PIN_VERIFY_TITLE}    timeout=60s
    Settle On Home After Unlock
    # Relaunch once the wipe has finished. performDuressWipe clears every store and then
    # provisions a decoy account, so the tree is still rebuilding when Home first appears —
    # measured on Android: account_selection_button is present but the Menu tab's contents are
    # not, and navigating to Settings times out on a wallet that is actually fine.
    Run Keyword And Ignore Error    Terminate Application    ${DURESS_BUNDLE_ID}
    Sleep    2s
    Run Keyword And Ignore Error    Activate Application    ${DURESS_BUNDLE_ID}
    Sleep    5s
    Settle On Home After Unlock

Settle After Normal Unlock
    [Documentation]    Waits out a NORMAL unlock, which returns you where you were rather than to
    ...                Home. The lock overlay simply lifts, so a case that backgrounded from the
    ...                Security screen is back on the Security screen — waiting for
    ...                account_selection_button there times out on a perfectly healthy app. Only
    ...                the duress path lands on Home, because the wipe resets navigation.
    Wait Until Page Does Not Contain Element    ${PIN_VERIFY_TITLE}    timeout=45s
    Run Keyword And Ignore Error    Dismiss PIN Prompt If Showing
    Wait Until Element Is Visible    ${SETTINGS_SECURITY_PIN_TOGGLE}    timeout=30s

Settle On Home After Unlock
    [Documentation]    Waits out the post-unlock transition and clears what can sit over Home.
    ...                A successful unlock does not land on Home instantly — the overlay tears
    ...                down, and on the wipe path a decoy account is provisioned first — so a
    ...                bare wait for account_selection_button times out on a perfectly healthy
    ...                app. Dismiss while polling instead.
    FOR    ${i}    IN RANGE    6
        # The duress wipe clears preferences, so the app comes back in a fresh-install state and
        # re-shows the onboarding Terms sheet. Measured on Android: post-wipe the tree carries
        # terms_agree_button and "I Agree" ON TOP of a perfectly normal Home — the Menu tab is
        # present but the sheet swallows the tap, which is why navigating to Settings kept timing
        # out after a wipe. Clear the gate, not just the banners.
        Run Keyword And Ignore Error    common.Handle Terms Gate If Present
        Run Keyword And Ignore Error    Dismiss PIN Prompt If Showing
        Run Keyword And Ignore Error    Dismiss Banners Carousel Modal If Present
        ${home}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=10s
        IF    ${home}    BREAK
    END
    Run Keyword And Ignore Error    common.Handle Terms Gate If Present
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s

Ensure Security Screen With Regular Pin
    [Documentation]    Idempotent test anchor: unlock if locked, reach the Security screen, and
    ...                guarantee a regular PIN is set. Must be idempotent because the duress cases
    ...                wipe preferences — after one runs, the PIN is gone and the next case has to
    ...                re-establish it rather than fail on state its predecessor destroyed.
    [Arguments]    ${pin}
    ${locked}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${PIN_VERIFY_TITLE}
    IF    ${locked}
        Enter Pin Digits    ${pin}
        Sleep    2s
    END
    Run Keyword And Ignore Error    Dismiss Banners Carousel Modal If Present
    # Get back to Home BEFORE navigating. Navigate to Settings Screen starts from the Menu tab,
    # which only exists on a tabbed screen — so once a case ends on the Security screen (or any
    # pushed screen), every later setup failed on tab_menu_button. Android's anchor already did
    # this; iOS's did not, which is why the first case passed and the rest died in setup.
    FOR    ${i}    IN RANGE    3
        ${home}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=8s
        IF    ${home}    BREAK
        Run Keyword And Ignore Error    Close Pin Sheet If Open
        Run Keyword And Ignore Error    Terminate Application    ${DURESS_BUNDLE_ID}
        Sleep    2s
        Run Keyword And Ignore Error    Activate Application    ${DURESS_BUNDLE_ID}
        Sleep    5s
        Run Keyword And Ignore Error    Unlock If Locked    ${pin}
        Run Keyword And Ignore Error    Dismiss Banners Carousel Modal If Present
    END
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
    ...    error=Never reached Home, so Settings cannot be opened — the Menu tab only exists on a tabbed screen.
    Navigate to Settings Screen
    Navigate to Security Settings
    ${pin_on}=    Get Toggle State    ${SETTINGS_SECURITY_PIN_TOGGLE}
    IF    not ${pin_on}    Set Regular Pin    ${pin}
    # Normalise the duress toggle to OFF as well. Tapping it is context-sensitive: OFF opens the
    # setup flow, ON opens the disable flow. Leaving it ON from a previous case means the next
    # case taps for "setup" and gets "verify", then waits for a title that never comes.
    Ensure Duress Pin Disabled    ${pin}

Close Pin Sheet If Open
    [Documentation]    The PIN sheet sets enablePanDownToClose and enableCloseOnBackdropPress to
    ...                false, so its close button is the only way out. A negative case that leaves
    ...                the sheet standing would strand every case after it.
    ${open}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${SETTINGS_SECURITY_PIN_EDIT_VIEW}
    IF    ${open}
        Click If Present    ${SETTINGS_SECURITY_PIN_EDIT_CLOSE}
        Run Keyword And Ignore Error
        ...    Wait Until Page Does Not Contain Element    ${SETTINGS_SECURITY_PIN_EDIT_VIEW}    timeout=10s
    END

Ensure Duress Pin Disabled
    [Documentation]    Leaves the duress toggle OFF. Disabling is gated on the regular PIN, so the
    ...                verify step has to be answered before the toggle actually clears.
    [Arguments]    ${pin}
    ${present}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${SETTINGS_SECURITY_DURESS_TOGGLE}
    Return From Keyword If    not ${present}
    ${on}=    Get Toggle State    ${SETTINGS_SECURITY_DURESS_TOGGLE}
    Return From Keyword If    not ${on}
    Click Element    ${SETTINGS_SECURITY_DURESS_TOGGLE}
    ${verify}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${PIN_VERIFY_TITLE}    timeout=15s
    IF    ${verify}
        Enter Pin Digits    ${pin}
        Run Keyword And Ignore Error
        ...    Wait Until Page Does Not Contain Element    ${SETTINGS_SECURITY_PIN_EDIT_VIEW}    timeout=20s
    END
    Run Keyword And Ignore Error    Close Pin Sheet If Open

Restore Regular Pin
    [Documentation]    Changes the regular PIN back after a case that altered it, so the suite
    ...                returns to the state every other case and the shared anchor assume. A test
    ...                that changes global state and leaves it changed breaks its successors, not
    ...                itself — which is exactly how this showed up: the next case failed in setup.
    [Arguments]    ${current}    ${target}
    Run Keyword And Ignore Error    Unlock If Locked    ${current}
    Run Keyword And Ignore Error    Close Pin Sheet If Open
    ${on_security}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${SETTINGS_SECURITY_CHANGE_PIN_BUTTON}
    IF    not ${on_security}
        Run Keyword And Ignore Error    Ensure Security Screen With Regular Pin    ${current}
    END
    Click If Present    ${SETTINGS_SECURITY_CHANGE_PIN_BUTTON}
    ${asked}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${PIN_CHANGE_OLD_TITLE}    timeout=20s
    IF    ${asked}
        Enter Pin Digits    ${current}
        Run Keyword And Ignore Error
        ...    Wait Until Page Contains Element    ${PIN_SETUP_TITLE}    timeout=20s
        Enter Pin Digits    ${target}
        Run Keyword And Ignore Error
        ...    Wait Until Page Contains Element    ${PIN_CONFIRM_TITLE}    timeout=20s
        Enter Pin Digits    ${target}
        Run Keyword And Ignore Error
        ...    Wait Until Page Does Not Contain Element    ${SETTINGS_SECURITY_PIN_EDIT_VIEW}    timeout=20s
    END
    Run Keyword And Ignore Error    Close Pin Sheet If Open

Assert Regular Pin Is Still Set
    [Documentation]    Proves no wipe occurred. A duress wipe clears preferences, so the PIN would
    ...                be gone; asserting it is still on is stronger than "we reached Home", which
    ...                is equally true after a wipe — the decoy wallet lands on Home too.
    ${pin_on}=    Get Toggle State    ${SETTINGS_SECURITY_PIN_TOGGLE}
    Should Be True    ${pin_on}
    ...    msg=Regular PIN is no longer set — preferences were cleared, so a wipe ran when it should not have.

Assert Wallet Was Wiped
    [Documentation]    Proves the duress wipe ran, using state this suite owns. The wipe clears
    ...                preferences, so the regular PIN must be gone. Reading account addresses
    ...                would prove nothing: the decoy wallet also lands on Home with an account.
    ${pin_on}=    Get Toggle State    ${SETTINGS_SECURITY_PIN_TOGGLE}
    Should Not Be True    ${pin_on}
    ...    msg=Regular PIN survived the duress PIN entry — the wipe did not run.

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
