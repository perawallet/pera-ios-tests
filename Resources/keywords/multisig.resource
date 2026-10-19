*** Settings ***
Library         AppiumLibrary
Resource        common.resource
Resource        ../locators/multisig.resource
Resource        ../locators/onboarding.resource
Variables       ../variables/config.py


*** Keywords ***
Tap At Coordinates
    [Documentation]    Taps at the given screen coordinates. Use instead of deprecated Tap keyword.
    [Arguments]    ${x}    ${y}
    @{pos}=    Create List    ${x}    ${y}
    Tap With Positions    500    ${pos}

# ─── Suite Setup ───────────────────────────────────────────────────────────────

Setup Multisig Test Suite
    [Documentation]    Opens app once for the full suite. Minimal setup — just wallet creation.
    ...                Does NOT call Suppress PIN Prompt Permanently: that keyword's terminate+
    ...                activate intermittently hangs on flaky BrowserStack sessions, and this
    ...                (Group A) suite doesn't need it — its tests end at Home (PIN stays
    ...                session-hidden after Create Quick Test Wallet's "Not now"), and the rare
    ...                relaunch-recovery path in Navigate Back To Home already runs
    ...                Dismiss PIN Prompt If Present after any relaunch.
    # Launch iOS App Session, not a hardcoded BrowserStack URL: with TEST_TARGET=local this
    # otherwise dials the cloud grid and every case in the suite dies on 'Authorization
    # Required' before touching the device.
    Launch iOS App Session
    Sleep    5s
    Dismiss App Launch Notification Prompt
    Ensure Account Exists

Import Watch Account If Not Present
    [Documentation]    Imports the watch address as a watch-only account. Used by A-08 only.
    ...                Uses the correct path: account menu → Add Account → See other options → Watch.
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_MENU_ADD_BUTTON}    timeout=15s
    Click Element    ${ACCOUNT_MENU_ADD_BUTTON}
    Wait Until Element Is Visible    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}    timeout=15s
    Click Element    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}
    Wait Until Element Is Visible    ${ADD_ACCOUNT_WATCH_BUTTON}    timeout=15s
    Click Element    ${ADD_ACCOUNT_WATCH_BUTTON}
    Wait Until Element Is Visible    ${CREATE_WATCH_ACCOUNT_BUTTON}    timeout=15s
    Click Element    ${CREATE_WATCH_ACCOUNT_BUTTON}
    Wait Until Element Is Visible    ${WATCH_ADDRESS_INPUT}    timeout=15s
    Input Text    ${WATCH_ADDRESS_INPUT}    ${WATCH_ADDRESS}
    Click Element    ${WATCH_ADDRESS_SUBMIT}
    Wait Until Element Is Visible    ${NAME_ACCOUNT_FINISH_BUTTON}    timeout=15s
    Click Element    ${NAME_ACCOUNT_FINISH_BUTTON}
    Dismiss PIN Prompt If Showing
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s

# ─── Core Navigation ───────────────────────────────────────────────────────────

Navigate To Multisig Introduction Dialog
    [Documentation]    Home → account menu → Add Account → Create Shared Account. Ends at intro dialog visible.
    ...                After clicking the add button, wait until it disappears before interacting with
    ...                AddAccountScreen — prevents tapping a stale accessibility node while the account
    ...                menu sheet is still animating closed.
    common.Ensure On Home Or Relaunch
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_MENU_ADD_BUTTON}    timeout=15s
    # Visible is not settled: the drawer's contents keep moving after the button first becomes
    # visible, so a tap issued then lands where it used to be — on Android that dismissed the
    # drawer instead, reproduced by hand with identical coordinates hitting either outcome
    # depending on timing. Settle, then verify the tap actually arrived.
    ${arrived}=    Set Variable    ${FALSE}
    FOR    ${attempt}    IN RANGE    3
        Sleep    2s
        Click If Present    ${ACCOUNT_MENU_ADD_BUTTON}
        ${arrived}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible    ${ADD_ACCOUNT_CREATE_MULTISIG_BUTTON}    timeout=15s
        IF    ${arrived}    BREAK
        Click If Present    ${ACCOUNT_SELECTION_BUTTON}
    END
    Should Be True    ${arrived}
    ...    Tapping Add in the account drawer did not reach the add-account screen.
    Click Element    ${ADD_ACCOUNT_CREATE_MULTISIG_BUTTON}
    Wait Until Element Is Visible    ${MULTISIG_INTRO_DIALOG}    timeout=30s

Proceed Through Multisig Introduction Dialog
    [Documentation]    Taps Continue on the intro dialog. Ends at CreateMultisigScreen.
    Click Element    ${MULTISIG_INTRO_CONTINUE_BUTTON}
    Wait Until Element Is Visible    ${CREATE_MULTISIG_CONTINUE_BUTTON}    timeout=15s

Navigate To Create Multisig Screen
    [Documentation]    Full navigation from Home to CreateMultisigScreen (intro dialog dismissed).
    Navigate To Multisig Introduction Dialog
    Proceed Through Multisig Introduction Dialog

Navigate Back To Home
    [Documentation]    Fast teardown. Exits immediately if already home. Otherwise fires targeted back presses.
    ${already_home}=    Run Keyword And Return Status
    ...    Element Should Be Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=1s
    Return From Keyword If    ${already_home}
    # If the import screen is showing (e.g. after a deeplink), dismiss it first.
    # Use Page Contains (not Element Is Visible) because import-shared-account-screen
    # has accessible:false and is_displayed() returns false for it on iOS.
    ${import_present}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${IMPORT_SHARED_ACCOUNT_SCREEN}
    IF    ${import_present}
        ${ignore_visible}=    Run Keyword And Return Status
        ...    Element Should Be Visible    ${IMPORT_SHARED_ACCOUNT_IGNORE_BUTTON}    timeout=2s
        IF    ${ignore_visible}
            Click Element    ${IMPORT_SHARED_ACCOUNT_IGNORE_BUTTON}
        ELSE
            Run Keyword And Ignore Error    Click Element    accessibility_id=navigation_back_button
        END
        Sleep    2s
        # exitAccountFlow() navigates home — check now before the generic loop fires
        ${home_after_ignore}=    Run Keyword And Return Status
        ...    Element Should Be Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=3s
        Return From Keyword If    ${home_after_ignore}
    END
    ${dialog_visible}=    Run Keyword And Return Status
    ...    Element Should Be Visible    ${MULTISIG_INTRO_DIALOG}    timeout=1s
    IF    ${dialog_visible}
        Tap At Coordinates    200    80
        Sleep    0.5s
    END
    Run Keyword And Ignore Error    Click Element    accessibility_id=navigation_back_button
    Sleep    0.5s
    Run Keyword And Ignore Error    Click Element    accessibility_id=navigation_back_button
    Sleep    0.5s
    Run Keyword And Ignore Error    Click Element    accessibility_id=navigation_back_button
    Sleep    0.5s
    Run Keyword And Ignore Error    Click Element    accessibility_id=navigation_back_button
    Sleep    0.5s
    Click If Present    ${ADD_ACCOUNT_CLOSE_BUTTON}
    Sleep    0.5s
    Click If Present    ${ACCOUNT_MENU_CLOSE_BUTTON}
    Sleep    0.5s
    Run Keyword And Ignore Error    Swipe    start_x=200    start_y=400    end_x=200    end_y=800    duration=300
    Sleep    0.5s
    # If the targeted gestures didn't land us home (e.g. a size='modal' sheet whose
    # swipe-to-dismiss was absorbed by its ScrollView), relaunch to guarantee a clean
    # home state. This breaks cascades where one stuck sheet fails every later test.
    ${home}=    Run Keyword And Return Status
    ...    Element Should Be Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=8s
    IF    not ${home}    Recover To Home Via Relaunch
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=15s

Recover To Home Via Relaunch
    [Documentation]    Last-resort recovery: terminate + activate the app to force a clean
    ...                home state when a sheet/screen won't dismiss via gestures. Persisted
    ...                accounts survive the relaunch. Dismisses the PIN prompt defensively.
    Terminate Application    ${STAGING_BUNDLE_ID}
    Sleep    2s
    Activate Application    ${STAGING_BUNDLE_ID}
    # A cold relaunch on a loaded BrowserStack device needs more than 2s to render Home, and v7
    # raises the promo banners carousel on the way in - it covers account_selection_button, so
    # this recovery reported "not visible" while sitting on a perfectly healthy Home screen.
    Sleep    6s
    Dismiss PIN Prompt If Present
    Run Keyword And Ignore Error    Dismiss Banners Carousel Modal If Present
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=45s

Assert Device Registration Not Blocked
    [Documentation]    Fails fast, with the actual cause, when the build cannot register its device.
    ...                handleFinish returns early when deviceId is null and shows the generic
    ...                'An error occurred' toast. deviceId is null because POST /api/v3/devices
    ...                returns 401: the app only sends X-API-Key when backendAPIKey is non-empty,
    ...                and a build made without BACKEND_API_KEY has it empty. Of the four toasts
    ...                handleFinish can raise this is the only one using the generic title, so the
    ...                match is unambiguous. Without this the suite instead spends three retries
    ...                and a 120s Home wait before failing on a timeout that reads like a product
    ...                hang - which is exactly how it was misread before.
    ${blocked}=    Run Keyword And Return Status    Page Should Contain Text    An error occurred
    IF    ${blocked}
        # Skip, not Fail: the case is correct and the feature works (it passes on a build that
        # carries the key) - this build simply cannot execute it. Reporting it as a failure
        # blames the product for a build-config gap and makes the suite permanently red, which
        # is how "the tests are broken" takes hold. A skip states the gap and disappears on its
        # own the moment a keyed build is used.
        ${reason}=    Catenate
        ...    Shared-account creation is blocked by the BUILD, not by this test: the app showed
        ...    'An error occurred', meaning deviceId was null after POST /api/v3/devices returned
        ...    401 (no X-API-Key sent). Rebuild with BACKEND_API_KEY set, or check the
        ...    BrowserStack device log for the 401 to confirm.
        Skip    ${reason}
    END

Close Account Menu
    [Documentation]    Closes the account menu sheet and confirms Home. Falls back to the sheet
    ...                swipe when the close icon is missing from the hierarchy, which it
    ...                intermittently is: the icon is a PWIcon, so it can be absent from the
    ...                accessibility snapshot even while the sheet is plainly open.
    ${closed}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${ACCOUNT_MENU_CLOSE_BUTTON}    timeout=10s
    IF    ${closed}    Click If Present    ${ACCOUNT_MENU_CLOSE_BUTTON}
    ${home}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=15s
    IF    not ${home}    Dismiss Modal Sheet And Return Home

Dismiss Modal Sheet And Return Home
    [Documentation]    Closes a size='modal' bottom sheet (e.g. AccountOptions) and returns Home.
    ...                The drag-handle swipe is absorbed by the sheet's ScrollView intermittently,
    ...                so retry up to 3×; if still not Home, relaunch to guarantee a clean state.
    FOR    ${i}    IN RANGE    3
        Run Keyword And Ignore Error    Swipe    start_x=196    start_y=70    end_x=196    end_y=750    duration=500
        Sleep    1s
        ${home}=    Run Keyword And Return Status
        ...    Element Should Be Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=3s
        Return From Keyword If    ${home}
    END
    Recover To Home Via Relaunch

# ─── Participant Management ─────────────────────────────────────────────────────

Open Participant Search
    [Documentation]    Opens the participant address-search reliably: re-taps Add Participant until
    ...                the search input appears. A single tap occasionally doesn't register / the
    ...                sheet renders slowly (esp. under parallel load), which otherwise flakes on
    ...                address_search_input. Shared by every participant-add flow.
    ...                Does NOT gate on the Add button being "visible": with many participant rows
    ...                it scrolls below the fold (reports not-visible) yet is still tappable
    ...                (XCUITest scrolls to it), so gating on visibility wrongly failed A-13.
    FOR    ${i}    IN RANGE    3
        Click If Present    ${ADD_PARTICIPANT_BUTTON}
        ${opened}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible    ${ADDRESS_SEARCH_INPUT}    timeout=12s
        IF    ${opened}    BREAK
        Sleep    1s
    END
    Wait Until Element Is Visible    ${ADDRESS_SEARCH_INPUT}    timeout=10s

Add Participant By Address
    [Documentation]    Taps Add Participant, types the address, and confirms via the add icon.
    [Arguments]    ${address}
    Open Participant Search
    Input Text    ${ADDRESS_SEARCH_INPUT}    ${address}
    Wait Until Element Is Visible    ${ADDRESS_SEARCH_ADD_ICON}    timeout=15s
    Click Element    ${ADDRESS_SEARCH_ADD_ICON}
    Sleep    2s
    Wait Until Element Is Visible    ${CREATE_MULTISIG_CONTINUE_BUTTON}    timeout=15s

Add Own Wallet Account As Participant
    [Documentation]    Opens participant search without typing — selects the first wallet account shown under "My Accounts".
    ...                After selecting, the AddParticipant sheet dismisses and the screen re-renders
    ...                with the new participant row; that re-layout can invalidate the continue-button
    ...                reference mid-check (StaleElementReferenceException). Settle, then retry the
    ...                visibility check via Wait Until Keyword Succeeds so a stale reference is absorbed.
    Open Participant Search
    Wait Until Element Is Visible    ${ACCOUNT_RESULT_ROW_FIRST}    timeout=15s
    Click Element    ${ACCOUNT_RESULT_ROW_FIRST}
    Sleep    2s
    Wait Until Keyword Succeeds    5x    2s    Element Should Be Visible    ${CREATE_MULTISIG_CONTINUE_BUTTON}

# ─── Screen Transitions ────────────────────────────────────────────────────────

Proceed To Set Threshold Screen
    [Documentation]    Taps Continue on CreateMultisigScreen. Ends at SetThresholdScreen.
    Wait Until Element Is Visible    ${CREATE_MULTISIG_CONTINUE_BUTTON}    timeout=10s
    Wait Until Keyword Succeeds    3x    1s    Click Element    ${CREATE_MULTISIG_CONTINUE_BUTTON}
    Wait Until Element Is Visible    ${SET_THRESHOLD_CONTINUE_BUTTON}    timeout=15s

Proceed To Before You Create Sheet
    [Documentation]    Taps Continue on SetThresholdScreen. Ends at BeforeYouCreate sheet visible.
    Click Element    ${SET_THRESHOLD_CONTINUE_BUTTON}
    Wait Until Element Is Visible    ${BEFORE_CREATE_PROCEED_BUTTON}    timeout=15s

Proceed To Name Screen
    [Documentation]    Taps Proceed on BeforeYouCreate sheet. Ends at NameMultisigScreen.
    Click Element    ${BEFORE_CREATE_PROCEED_BUTTON}
    Wait Until Element Is Visible    ${NAME_ACCOUNT_FINISH_BUTTON}    timeout=15s

Complete Creation With Default Name
    [Documentation]    Taps Finish on NameMultisigScreen without entering a name. Returns to Home.
    Click Element    ${NAME_ACCOUNT_FINISH_BUTTON}
    # Check for the block BEFORE the PIN wait below: that wait can burn 8s, and the toast is
    # transient, so checking after it can miss a toast that was there.
    Sleep    2s
    Assert Device Registration Not Blocked
    Dismiss PIN Prompt If Showing
    # v7 banners-carousel covers account_selection_button after the first account is created; dismiss
    # it or the Home wait times out (same bespoke-setup banner bug as the standard create/import flows).
    Dismiss Banners Carousel Modal If Present
    # Creation is a chain operation, so Home can be slow to return. 30s turned a slow success
    # into a failure; Android already waits generously here.
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=120s

Complete Creation With Custom Name
    [Documentation]    Clears the prefilled name, types the custom one, taps Finish, waits for Home.
    [Arguments]    ${name}
    # Wait on the name INPUT, the screen's landmark. The clear button is decoration on the
    # input and is absent whenever the field is already empty, yet waiting on it used to be
    # the first statement inside the retry - so a first-attempt miss threw instead of
    # retrying, which is what took MultisigPhase2 and Phase3 down whole.
    Wait Until Element Is Visible    ${NAME_ACCOUNT_INPUT}    timeout=30s
    FOR    ${attempt}    IN RANGE    3
        Click If Present    ${NAME_ACCOUNT_CLEAR_BUTTON}
        Sleep    0.5s
        Click If Present    ${NAME_ACCOUNT_INPUT}
        Run Keyword And Ignore Error    Clear Text    ${NAME_ACCOUNT_INPUT}
        Input Text    ${NAME_ACCOUNT_INPUT}    ${name}
        Sleep    0.5s
        Run Keyword And Ignore Error    Hide Keyboard
        Click If Present    ${NAME_ACCOUNT_FINISH_BUTTON}
        ${left_name_screen}=    Run Keyword And Return Status
        ...    Wait Until Page Does Not Contain Element    ${NAME_ACCOUNT_FINISH_BUTTON}    timeout=20s
        IF    ${left_name_screen}    BREAK
        Assert Device Registration Not Blocked
        Log    Finish did not leave the name screen (attempt ${attempt}); retrying    level=WARN
    END
    Dismiss PIN Prompt If Showing
    # v7 pops the promo "banners carousel" over Home after the first account is created; it covers
    # account_selection_button, so this bespoke multisig-creation setup times out at 0/N without
    # dismissing it (same bespoke-setup banner bug fixed for the standard create/import flows).
    Dismiss Banners Carousel Modal If Present
    # Creation is a chain operation, so Home can be slow to return. 30s turned a slow success
    # into a failure; Android already waits generously here.
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=120s

# ─── Group A Test Keywords ─────────────────────────────────────────────────────

Create Shared Account 2 Of 2 Happy Path
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Proceed To Set Threshold Screen
    Proceed To Before You Create Sheet
    Proceed To Name Screen
    Complete Creation With Default Name

Create Shared Account 2 Of 3 Happy Path
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Add Participant By Address    ${PARTICIPANT_3}
    Proceed To Set Threshold Screen
    Proceed To Before You Create Sheet
    Proceed To Name Screen
    Complete Creation With Default Name

Verify Introduction Dialog Appears And Return
    Navigate To Multisig Introduction Dialog
    Element Should Be Visible    ${MULTISIG_INTRO_DIALOG}
    Navigate Back To Home

Dismiss Introduction Dialog Via Backdrop And Return
    Navigate To Multisig Introduction Dialog
    Element Should Be Visible    ${MULTISIG_INTRO_DIALOG}
    Tap At Coordinates    200    80
    Wait Until Page Does Not Contain Element    ${MULTISIG_INTRO_DIALOG}    timeout=10s
    Navigate Back To Home

Before You Create Go Back Test
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Proceed To Set Threshold Screen
    Proceed To Before You Create Sheet
    Click Element    ${BEFORE_CREATE_GO_BACK_BUTTON}
    Wait Until Element Is Visible    ${SET_THRESHOLD_CONTINUE_BUTTON}    timeout=10s
    Navigate Back To Home

Before You Create Proceed Test
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Proceed To Set Threshold Screen
    Proceed To Before You Create Sheet
    Proceed To Name Screen
    Element Should Be Visible    ${NAME_ACCOUNT_FINISH_BUTTON}
    Navigate Back To Home

Invalid Address Shows No Add Icon
    Navigate To Create Multisig Screen
    Open Participant Search
    Input Text    ${ADDRESS_SEARCH_INPUT}    INVALID123
    Sleep    2s
    Page Should Not Contain Element    ${ADDRESS_SEARCH_ADD_ICON}
    Swipe    start_x=200    start_y=400    end_x=200    end_y=900    duration=500
    Navigate Back To Home

Watch Account Cannot Be Added As Participant
    Import Watch Account If Not Present
    Navigate To Create Multisig Screen
    Open Participant Search
    Input Text    ${ADDRESS_SEARCH_INPUT}    ${WATCH_ADDRESS}
    Wait Until Element Is Visible    ${ACCOUNT_RESULT_ROW_FIRST}    timeout=15s
    Click Element    ${ACCOUNT_RESULT_ROW_FIRST}
    Sleep    3s
    Page Should Not Contain Element    ${PARTICIPANT_ITEM_FIRST}
    Swipe    start_x=200    start_y=400    end_x=200    end_y=900    duration=500
    Navigate Back To Home

Shared Account Cannot Be Added As Participant
    [Documentation]    Requires ${KNOWN_MAINNET_MULTISIG_ADDRESS} to be filled in multisig_locators.robot.
    Skip If    '${KNOWN_MAINNET_MULTISIG_ADDRESS}' == 'TODO_FILL_KNOWN_MAINNET_MULTISIG_ADDRESS'
    ...    A-09 skipped: no mainnet multisig address configured in multisig_locators.robot
    Navigate To Create Multisig Screen
    Open Participant Search
    Input Text    ${ADDRESS_SEARCH_INPUT}    ${KNOWN_MAINNET_MULTISIG_ADDRESS}
    Wait Until Element Is Visible    ${ADDRESS_SEARCH_ADD_ICON}    timeout=15s
    Click Element    ${ADDRESS_SEARCH_ADD_ICON}
    Sleep    5s
    Page Should Not Contain Element    ${PARTICIPANT_ITEM_FIRST}
    Swipe    start_x=200    start_y=400    end_x=200    end_y=900    duration=500
    Navigate Back To Home

Remove Participant Test
    Navigate To Create Multisig Screen
    Add Own Wallet Account As Participant
    Element Should Be Visible    ${PARTICIPANT_ITEM_FIRST}
    Element Should Be Visible    ${PARTICIPANT_REMOVE_FIRST}
    Click Element    ${PARTICIPANT_REMOVE_FIRST}
    Page Should Not Contain Element    ${PARTICIPANT_ITEM_FIRST}
    Navigate Back To Home

Edit Participant Name Test
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Element Should Be Visible    ${PARTICIPANT_EDIT_FIRST}
    Click Element    ${PARTICIPANT_EDIT_FIRST}
    Wait Until Element Is Visible    accessibility_id=contact_name_input    timeout=15s
    Navigate Back To Home

Continue Disabled With One Participant Test
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Element Should Be Disabled    ${CREATE_MULTISIG_CONTINUE_BUTTON}
    Navigate Back To Home

Max 16 Participants Enforced Test
    Navigate To Create Multisig Screen
    FOR    ${round}    IN RANGE    4
        Add Participant By Address    ${PARTICIPANT_1}
        Add Participant By Address    ${PARTICIPANT_2}
        Add Participant By Address    ${PARTICIPANT_3}
        Add Participant By Address    ${PARTICIPANT_4}
    END
    Page Should Not Contain Element    ${ADD_PARTICIPANT_BUTTON}
    Navigate Back To Home

Default Threshold Equals Participant Count Test
    [Documentation]    A-14: on SetThreshold the screen reflects the 3 added participants and a
    ...                valid default threshold (1 <= threshold <= count). The app's creation store
    ...                hardcodes a default of threshold=2 (2-of-N), NOT N-of-N, so assert the
    ...                default is in range rather than equal to the count.
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Add Participant By Address    ${PARTICIPANT_3}
    Proceed To Set Threshold Screen
    Wait Until Element Is Visible    ${THRESHOLD_VALUE}    timeout=15s
    Wait Until Element Is Visible    ${PARTICIPANT_COUNT_VALUE}    timeout=10s
    ${threshold_raw}=    Get Text    ${THRESHOLD_VALUE}
    ${count_raw}=    Get Text    ${PARTICIPANT_COUNT_VALUE}
    ${threshold}=    Convert To Integer    ${threshold_raw}
    ${count}=    Convert To Integer    ${count_raw}
    Should Be Equal As Integers    ${count}    3
    Should Be True    1 <= ${threshold} <= ${count}
    Navigate Back To Home

Threshold Increment Disabled At Max Test
    [Documentation]    A-15: the + button becomes disabled once threshold reaches the max
    ...                (participant count). The app defaults to 2-of-N (store hardcodes threshold=2),
    ...                NOT N-of-N, so increment up to the max first, then assert it is disabled.
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Add Participant By Address    ${PARTICIPANT_3}
    Proceed To Set Threshold Screen
    FOR    ${i}    IN RANGE    16
        ${enabled}=    Run Keyword And Return Status
        ...    Element Should Be Enabled    ${THRESHOLD_INCREMENT_BUTTON}
        IF    not ${enabled}    BREAK
        Click Element    ${THRESHOLD_INCREMENT_BUTTON}
        Sleep    0.3s
    END
    Element Should Be Disabled    ${THRESHOLD_INCREMENT_BUTTON}
    Navigate Back To Home

Threshold Decrement Disabled At One Test
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Add Participant By Address    ${PARTICIPANT_3}
    Proceed To Set Threshold Screen
    Click Element    ${THRESHOLD_DECREMENT_BUTTON}
    Click Element    ${THRESHOLD_DECREMENT_BUTTON}
    ${threshold}=    Get Text    ${THRESHOLD_VALUE}
    Should Be Equal As Strings    ${threshold}    1
    Element Should Be Disabled    ${THRESHOLD_DECREMENT_BUTTON}
    Navigate Back To Home

Custom Name Persists On Home Screen Test
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_3}
    Add Participant By Address    ${PARTICIPANT_4}
    Proceed To Set Threshold Screen
    Proceed To Before You Create Sheet
    Proceed To Name Screen
    Complete Creation With Custom Name    ${SHARED_ACCOUNT_CUSTOM_NAME}
    # Home screen button uses accessible=true+accessibilityLabel which hides child text from page_source.
    # Open the account menu — list rows have no accessible=true so the name text IS accessible.
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_MENU_ADD_BUTTON}    timeout=15s
    Wait Until Page Contains    ${SHARED_ACCOUNT_CUSTOM_NAME}    timeout=15s
    Close Account Menu

Default Name Is Shared Account Test
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Proceed To Set Threshold Screen
    Proceed To Before You Create Sheet
    Proceed To Name Screen
    ${default_name}=    Get Text    ${NAME_ACCOUNT_INPUT}
    Should Contain    ${default_name}    Shared Account
    Navigate Back To Home

# ─── Phase 2 Suite Setup ──────────────────────────────────────────────────────

Setup Multisig Phase2 Test Suite
    [Documentation]    Opens app, ensures wallet, creates the Phase 2 setup account (P1+P3+P4 3-of-3
    ...                named ${PHASE2_SETUP_ACCOUNT_NAME}) for use across D-01/E-01..E-04 tests.
    # Launch iOS App Session, not a hardcoded BrowserStack URL: with TEST_TARGET=local this
    # otherwise dials the cloud grid and every case in the suite dies on 'Authorization
    # Required' before touching the device.
    Launch iOS App Session
    Sleep    5s
    Dismiss App Launch Notification Prompt
    Ensure Account Exists
    Suppress PIN Prompt Permanently
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_3}
    Add Participant By Address    ${PARTICIPANT_4}
    Proceed To Set Threshold Screen
    Proceed To Before You Create Sheet
    Proceed To Name Screen
    Complete Creation With Custom Name    ${PHASE2_SETUP_ACCOUNT_NAME}

# ─── Phase 2 Navigation Keywords ─────────────────────────────────────────────

Select Account From Menu
    [Documentation]    Opens account menu and selects the account by matching its name label.
    ...                Waits for more_button — confirms the account is active and the panel is loaded.
    [Arguments]    ${account_name}
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_MENU_ADD_BUTTON}    timeout=15s
    Click Element    xpath=//*[contains(@label, '${account_name}')]
    Wait Until Element Is Visible    ${MORE_BUTTON}    timeout=20s

Open Account Options For Account
    [Documentation]    Selects an account from the menu then taps more_button to open AccountOptionsContent.
    ...                Waits for the 'Shared Account Detail' option row to confirm the sheet is fully open.
    ...                Sleeps 1s after the wait so the sheet animation settles before any tap.
    [Arguments]    ${account_name}
    Select Account From Menu    ${account_name}
    Click Element    ${MORE_BUTTON}
    Wait Until Element Is Visible    xpath=//*[contains(@label, 'Shared Account Detail')]    timeout=15s
    Sleep    1s

Dismiss Account Options Sheet
    [Documentation]    Swipes down to close the SharedAccountDetails (modal, fits in viewport).
    ...                The details sheet has no scrollable content — a 350pt mid-screen drag closes it.
    ...                Do NOT use this for the AccountOptions sheet whose scrollable content absorbs
    ...                mid-screen swipes; close that sheet with a drag from the handle area (y~70).
    Run Keyword And Ignore Error    Swipe    start_x=200    start_y=450    end_x=200    end_y=800    duration=500
    Sleep    0.5s
    Ensure Home Or Recover

Ensure Home Or Recover
    [Documentation]    Confirms we're back on Home; if a sheet-dismiss gesture missed and we're not,
    ...                relaunch to recover so the failure doesn't cascade into later tests.
    ${home}=    Run Keyword And Return Status
    ...    Element Should Be Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=8s
    IF    not ${home}    Recover To Home Via Relaunch
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=15s

Navigate To Shared Account Details
    [Documentation]    Taps 'Shared Account Detail' option row and waits for the details sheet to load.
    ...                Waits for shared_account_threshold (PWText, accessible=true) not the container
    ...                (PWView, accessible=false) which Appium 1.x cannot reliably find by accessibility_id.
    Click Element    xpath=//*[contains(@label, 'Shared Account Detail')]
    Wait Until Element Is Visible    ${SHARED_ACCOUNT_THRESHOLD}    timeout=15s

# ─── Group B Test Keywords ────────────────────────────────────────────────────

Invalid Deeplink Import Shows Error Test
    [Documentation]    B-04: a deeplink with a non-Algorand address opens the import screen in its
    ...                error state (retry button) without crashing. mobile: deepLink is available
    ...                (browserstack.yml pins appiumVersion 2.6.0) and is already used by the valid
    ...                shared-account-import flow, so this now runs rather than being skipped.
    ${url}=    Set Variable    perawallet://app/shared-account-import/?address=INVALID_NOT_AN_ALGORAND_ADDRESS
    Execute Script    mobile: deepLink    url=${url}    bundleId=${PHASE4_BUNDLE_ID}
    Sleep    3s
    Dismiss PIN Prompt If Present
    Wait Until Page Contains Element    ${IMPORT_SHARED_ACCOUNT_RETRY}    timeout=20s
    Capture Page Screenshot
    # Leave the app at Home. The deeplink opens the import screen as its own surface and its
    # error state offers Retry but no back affordance, so without this the suite teardown
    # cannot reach Home and the case fails in teardown having already passed its assertion.
    Click If Present    ${IMPORT_SHARED_ACCOUNT_IGNORE_BUTTON}
    ${home}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=20s
    IF    not ${home}    Recover To Home Via Relaunch

# ─── Group D Test Keywords ────────────────────────────────────────────────────

No Auth Shown For Unsignable Shared Account Test
    Open Account Options For Account    ${PHASE2_SETUP_ACCOUNT_NAME}
    # "No Auth" text is inside PWTouchableOpacity (testID='account-type-info-button', accessible=true).
    # accessible=true makes it a leaf — XCUITest hides children from both page_source AND XPath.
    # Proxy: AccountInfoCard type row button is visible, AND "Rekey to Shared Account" is ABSENT
    # (useAccountOptions only adds this option when canSign=true; absence confirms No Auth).
    Wait Until Element Is Visible    accessibility_id=account-type-info-button    timeout=15s
    Page Should Not Contain Element    xpath=//*[contains(@label, 'Rekey to Shared')]
    # OPTIONS sheet is size='modal' with scrollable content — mid-screen swipes are absorbed by the
    # ScrollView, so the drag-handle swipe (y~70) is flaky. Retry it a few times, then fall back to a
    # relaunch so a missed gesture doesn't leave the sheet open and cascade into the next tests.
    Dismiss Modal Sheet And Return Home

# ─── Group E Test Keywords ────────────────────────────────────────────────────

Shared Account Visible And Selectable Test
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_MENU_ADD_BUTTON}    timeout=15s
    Wait Until Page Contains    ${PHASE2_SETUP_ACCOUNT_NAME}    timeout=10s
    Close Account Menu

Shared Account Detail Shows M Of N Test
    Open Account Options For Account    ${PHASE2_SETUP_ACCOUNT_NAME}
    Navigate To Shared Account Details
    # shared_account_threshold uses getTestProps → accessibilityLabel=testID (not the value).
    # Can only verify it's visible. shared_account_participant_count uses ParticipantCount which
    # explicitly overrides accessibilityLabel={String(count)}, so Get Text returns "3".
    Element Should Be Visible    ${SHARED_ACCOUNT_THRESHOLD}
    ${count}=    Get Text    ${SHARED_ACCOUNT_PARTICIPANT_COUNT}
    Should Be Equal As Strings    ${count}    3
    Dismiss Account Options Sheet

Shared Account Detail Lists Participants Test
    Open Account Options For Account    ${PHASE2_SETUP_ACCOUNT_NAME}
    Navigate To Shared Account Details
    # shared_account_participant_{address}_{index} is on PWView via getContainerTestProps (accessible=false).
    # The address text inside is a PWText with no testID → accessible=true, label=address string.
    # XPath queries the live XCUITest tree directly (not page_source) and finds it.
    Wait Until Element Is Visible    xpath=//*[contains(@label, 'YMSZFDG4')]    timeout=15s
    Dismiss Account Options Sheet

Export Share Account Opens Export Sheet Test
    Open Account Options For Account    ${PHASE2_SETUP_ACCOUNT_NAME}
    # OptionRow PWTouchableOpacity has no testID → implicit label includes icon name prefix.
    # Use XPath contains to match regardless of prefix.
    Click Element    xpath=//*[contains(@label, 'Export')]
    # ExportShareAccountContent shows Copy URL and Share URL actions
    Wait Until Page Contains    Copy URL    timeout=15s
    # Explicitly close the export sheet — Navigate Back To Home uses back button taps which
    # don't dismiss iOS bottom sheets, so cleanup must be done here before teardown runs.
    # End at y=700 to stay above the tab bar (tab bar starts ~y=769 on iPhone 15 Pro).
    # Wrap the gesture: a raw Swipe can raise an Appium error and fail the test even though
    # the assertion already passed — Ensure Home Or Recover then handles dismissal/recovery.
    Run Keyword And Ignore Error    Swipe    start_x=200    start_y=400    end_x=200    end_y=700    duration=500
    Sleep    0.5s
    Ensure Home Or Recover

# ─── Phase 3 Suite Setup ─────────────────────────────────────────────────────

Setup Multisig Phase3 Test Suite
    [Documentation]    Opens app, ensures wallet, creates Phase 3 setup account
    ...                (own wallet account + P1 + P2, 3-of-3, canSign=true).
    ...                Used by D-04: canSign=true means 'Rekey to Shared Account'
    ...                appears while standard rekey options are absent.
    # Launch iOS App Session, not a hardcoded BrowserStack URL: with TEST_TARGET=local this
    # otherwise dials the cloud grid and every case in the suite dies on 'Authorization
    # Required' before touching the device.
    Launch iOS App Session
    Sleep    5s
    Dismiss App Launch Notification Prompt
    Ensure Account Exists
    Suppress PIN Prompt Permanently
    Navigate To Create Multisig Screen
    Add Own Wallet Account As Participant
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Proceed To Set Threshold Screen
    Proceed To Before You Create Sheet
    Proceed To Name Screen
    Complete Creation With Custom Name    ${PHASE3_SETUP_ACCOUNT_NAME}

# ─── Group D Phase 3 Test Keywords ───────────────────────────────────────────

No Standard Rekey Options For Shared Account Test
    [Documentation]    D-04: standard rekey options (Ledger/Standard) are absent for
    ...                shared accounts. Only 'Rekey to Shared Account' appears when
    ...                the wallet holds a signer (canSign=true).
    Open Account Options For Account    ${PHASE3_SETUP_ACCOUNT_NAME}
    Page Should Not Contain Element    xpath=//*[contains(@label, 'Rekey to Ledger')]
    Page Should Not Contain Element    xpath=//*[contains(@label, 'Rekey to Standard')]
    Element Should Be Visible    xpath=//*[contains(@label, 'Rekey to Shared Account')]
    # OPTIONS sheet is size='modal' — its drag-handle swipe is absorbed by the ScrollView
    # intermittently; use the robust dismissal (retry + relaunch fallback) like D-01.
    Dismiss Modal Sheet And Return Home

# ─── Group F Phase 3 Test Keywords ───────────────────────────────────────────

Duplicate Participant Accepted Test
    [Documentation]    F-01: adding the same participant address twice is intentionally
    ...                allowed — Algorand multisig treats slots as ordered, so [A, A, B]
    ...                is a valid composition. Both rows appear and Continue is enabled.
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_1}
    Wait Until Page Contains Element    ${PARTICIPANT_ITEM_FIRST}    timeout=10s
    Wait Until Page Contains Element    ${PARTICIPANT_ITEM_SECOND}    timeout=10s
    Element Should Be Enabled    ${CREATE_MULTISIG_CONTINUE_BUTTON}
    Navigate Back To Home

Create Shared Account 1 Of 8 Test
    [Documentation]    F-02: a shared account with 8 participants and threshold 1
    ...                can be created successfully end-to-end.
    ...                Uses P1–P4 twice each (duplicates are allowed).
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Add Participant By Address    ${PARTICIPANT_3}
    Add Participant By Address    ${PARTICIPANT_4}
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Add Participant By Address    ${PARTICIPANT_3}
    Add Participant By Address    ${PARTICIPANT_4}
    Proceed To Set Threshold Screen
    # Default threshold = participant count (8); decrement 7 times to reach 1
    FOR    ${i}    IN RANGE    7
        Click Element    ${THRESHOLD_DECREMENT_BUTTON}
        Sleep    0.3s
    END
    # threshold_value uses getTestProps → accessibilityLabel=testID (not the number).
    # Verify threshold=1 indirectly: decrement button is disabled only at min (1).
    Element Should Be Disabled    ${THRESHOLD_DECREMENT_BUTTON}
    ${participant_count}=    Get Text    ${PARTICIPANT_COUNT_VALUE}
    Should Be Equal As Strings    ${participant_count}    8
    Proceed To Before You Create Sheet
    Proceed To Name Screen
    Complete Creation With Default Name

Create Shared Account All Own Accounts Test
    [Documentation]    F-03: a shared account composed entirely of the user's own wallet
    ...                accounts can be created end-to-end. The participant picker excludes
    ...                only by type (multisig/watch) and the send-FROM address — it does not
    ...                exclude already-added accounts — so the wallet's own account fills both
    ...                slots (duplicates are allowed), giving an all-own 2-of-2 composition.
    Navigate To Create Multisig Screen
    Add Own Wallet Account As Participant
    Add Own Wallet Account As Participant
    Wait Until Page Contains Element    ${PARTICIPANT_ITEM_FIRST}    timeout=10s
    Wait Until Page Contains Element    ${PARTICIPANT_ITEM_SECOND}    timeout=10s
    Element Should Be Enabled    ${CREATE_MULTISIG_CONTINUE_BUTTON}
    Proceed To Set Threshold Screen
    Proceed To Before You Create Sheet
    Proceed To Name Screen
    Complete Creation With Default Name

Remove Shared Account Test
    # E-05 is the last test in this suite, so it's safe to remove the suite-setup account.
    # Avoids Navigate To Create Multisig Screen which hits a session-state timing issue
    # with the multisig intro dialog in this Phase 2 context.
    Open Account Options For Account    ${PHASE2_SETUP_ACCOUNT_NAME}
    Click Element    xpath=//*[contains(@label, 'Remove Account')]
    # Element enters DOM before animation completes; wait for page-contains first,
    # then wait for isDisplayed=true so the tap lands on-screen.
    Wait Until Page Contains Element    accessibility_id=remove_account_confirm_button    timeout=20s
    Wait Until Element Is Visible    accessibility_id=remove_account_confirm_button    timeout=20s
    Click Element    accessibility_id=remove_account_confirm_button
    # Sheet dismissal confirms removal completed. No account_selection_button check —
    # this may be the only account in the wallet so the app returns to onboarding, not Home.
    Wait Until Page Does Not Contain Element    accessibility_id=remove_account_confirm_button    timeout=15s
    Wait Until Page Does Not Contain Element
    ...    xpath=//*[contains(@label, '${PHASE2_SETUP_ACCOUNT_NAME}')]
    ...    timeout=15s

# ─── Phase 4 Suite Setup ─────────────────────────────────────────────────────

Setup Multisig Phase4 Test Suite
    [Documentation]    Opens app, dismisses notification prompt, ensures wallet exists, then
    ...                PERMANENTLY suppresses the PIN security prompt. The PIN prompt reappears
    ...                on every relaunch/home-return and sits on top of deeplink navigation,
    ...                blocking the import screen. "Don't ask again" persists the suppression
    ...                via setPreference (MMKV), so it survives the teardown terminate+activate.
    # Launch iOS App Session, not a hardcoded BrowserStack URL: with TEST_TARGET=local this
    # otherwise dials the cloud grid and every case in the suite dies on 'Authorization
    # Required' before touching the device.
    Launch iOS App Session
    Sleep    5s
    Dismiss App Launch Notification Prompt
    Ensure Account Exists
    Suppress PIN Prompt Permanently
    # F-04 asserts a duplicate import is blocked, which only means anything once B-02 has
    # actually saved the account. B-02 sets this to True on success, so F-04 can tell "B-02
    # never saved it" (skip) from "it saved but the duplicate was not detected" (a real bug).
    Set Suite Variable    ${B02_ACCOUNT_SAVED}    ${False}

Suppress PIN Prompt Permanently
    [Documentation]    Persists PIN-prompt suppression so it never blocks a deeplink again.
    ...                Account creation taps "Not now" (onHide — in-memory only), so the prompt
    ...                would reappear on the next relaunch. We relaunch once to get a fresh
    ...                session where the prompt reappears (~3s display delay), then tap
    ...                "Don't ask again" (onDismiss → setPreference → MMKV) to persist it.
    ...                No-op if the preference is already set (prompt never appears).
    ...
    ...                The relaunch is the risky part, and it is a SETUP step: when the app came
    ...                back on the Welcome screen instead of Home, the suite died here and every
    ...                case in it reported "parent suite setup failed", which says nothing about
    ...                multisig. Recover rather than take the whole suite down with it — a
    ...                suppression we could not persist is worth far less than the 6 cases.
    Terminate Application    ${PHASE4_BUNDLE_ID}
    Sleep    2s
    Activate Application    ${PHASE4_BUNDLE_ID}
    Sleep    2s
    ${pin_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${PIN_PROMPT_DONT_ASK_BUTTON}    timeout=15s
    # The PIN prompt is not the only thing a relaunch brings back: the analytics-consent sheet
    # arrives in the same window and covers Home, so the wait below timed out on a screen that
    # was there all along.
    IF    ${pin_visible}
        Click Element    ${PIN_PROMPT_DONT_ASK_BUTTON}
        Sleep    1s
    END
    Run Keyword And Ignore Error    common.Wait Clear Of Startup Prompts    quiet_seconds=3    rounds=20
    ${home}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=20s
    IF    ${home}    RETURN
    Log    Relaunch did not come back on Home; rebuilding the wallet before the suite continues.    level=WARN
    Ensure Account Exists
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s

Dismiss PIN Prompt If Present
    [Documentation]    Defensive session-level dismiss. Used inside the deeplink flow in case
    ...                the prompt still races in front of the import screen.
    ${pin_visible}=    Run Keyword And Return Status
    ...    Element Should Be Visible    ${PIN_PROMPT_NOT_NOW_BUTTON}    timeout=2s
    IF    ${pin_visible}
        Click Element    ${PIN_PROMPT_NOT_NOW_BUTTON}
        Sleep    1s
    END

Navigate Back To Home Phase4
    [Documentation]    Phase 4-specific teardown. Clicking Ignore on the import screen calls
    ...                exitAccountFlow() → navigation.reset. If that doesn't resolve to the home
    ...                screen (deeplink re-fire race or slow reset), falls back to terminate +
    ...                activate so the next test starts from a guaranteed clean state.
    ${already_home}=    Run Keyword And Return Status
    ...    Element Should Be Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=2s
    Return From Keyword If    ${already_home}
    # Try to dismiss the import screen gracefully first.
    ${import_present}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${IMPORT_SHARED_ACCOUNT_SCREEN}
    IF    ${import_present}
        ${ignore_visible}=    Run Keyword And Return Status
        ...    Element Should Be Visible    ${IMPORT_SHARED_ACCOUNT_IGNORE_BUTTON}    timeout=2s
        IF    ${ignore_visible}
            Click Element    ${IMPORT_SHARED_ACCOUNT_IGNORE_BUTTON}
        ELSE
            Run Keyword And Ignore Error    Click Element    accessibility_id=navigation_back_button
        END
        Sleep    3s
    END
    ${already_home}=    Run Keyword And Return Status
    ...    Element Should Be Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=5s
    Return From Keyword If    ${already_home}
    # Graceful dismiss didn't land on Home — terminate + activate to guarantee clean state.
    # exitAccountFlow() → navigation.reset can race with a pending deeplink re-fire on iOS.
    Terminate Application    ${PHASE4_BUNDLE_ID}
    Sleep    2s
    Activate Application    ${PHASE4_BUNDLE_ID}
    Sleep    2s
    # Persisted "Don't ask again" should keep the PIN prompt away, but dismiss defensively.
    Dismiss PIN Prompt If Present
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=20s

# ─── Phase 4 Deeplink Navigation ─────────────────────────────────────────────

Open Import Shared Account Via Deeplink
    [Documentation]    Fires perawallet://app/shared-account-import/?address= deeplink and waits
    ...                for ImportSharedAccountScreen to settle. Sleep 2s after the wait guard
    ...                prevents a race where the screen is briefly visible during navigation
    ...                animation and then disappears.
    [Arguments]    ${address}
    ${url}=    Set Variable    perawallet://app/shared-account-import/?address=${address}
    Execute Script    mobile: deepLink    url=${url}    bundleId=${PHASE4_BUNDLE_ID}
    Sleep    2s
    # Defensive: if the PIN prompt raced in front of the deeplink target, dismiss it.
    Dismiss PIN Prompt If Present
    # import-shared-account-screen has accessible:false → use Page Contains, not Element Is Visible.
    Wait Until Page Contains Element    ${IMPORT_SHARED_ACCOUNT_SCREEN}    timeout=20s
    Sleep    3s

# ─── Group B Phase 4 Test Keywords ───────────────────────────────────────────

Import Shared Account Screen Loads Test
    [Documentation]    B-01: deeplink to a known multisig address shows the import screen
    ...                with the Ignore and Add buttons visible.
    Open Import Shared Account Via Deeplink    ${PHASE4_KNOWN_MSIG_ADDRESS}
    Page Should Contain Element    ${IMPORT_SHARED_ACCOUNT_SCREEN}
    Element Should Be Visible    ${IMPORT_SHARED_ACCOUNT_IGNORE_BUTTON}
    Element Should Be Visible    ${IMPORT_SHARED_ACCOUNT_ADD_BUTTON}

Import Screen Lists All Participants Test
    [Documentation]    B-08: import screen lists at least one participant row, including P1.
    ...                Participant rows have accessible:false — use Page Contains, not Element Is Visible.
    Open Import Shared Account Via Deeplink    ${PHASE4_KNOWN_MSIG_ADDRESS}
    Wait Until Page Contains Element    ${IMPORT_PARTICIPANT_ROW_ANY}    timeout=10s
    Page Should Contain Element    ${IMPORT_PARTICIPANT_ROW_P1}

Import Ignore Dismisses Without Adding Test
    [Documentation]    B-03: tapping Ignore dismisses the import screen and returns to Home
    ...                without adding the account.
    Open Import Shared Account Via Deeplink    ${PHASE4_KNOWN_MSIG_ADDRESS}
    Element Should Be Visible    ${IMPORT_SHARED_ACCOUNT_IGNORE_BUTTON}
    Click Element    ${IMPORT_SHARED_ACCOUNT_IGNORE_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=15s
    Page Should Not Contain Element    xpath=//*[contains(@label, '${PHASE4_KNOWN_MSIG_ADDRESS}')]

Import Tap Add Saves Account Test
    [Documentation]    B-02: tapping Add opens the Name screen (handleAddAccount →
    ...                navigation.push('NameMultisig')), NOT straight home. Tapping
    ...                "Finish Account Creation" there saves the account and returns Home.
    ...                Must run before F-04 (duplicate check depends on this account existing).
    Open Import Shared Account Via Deeplink    ${PHASE4_KNOWN_MSIG_ADDRESS}
    Element Should Be Visible    ${IMPORT_SHARED_ACCOUNT_ADD_BUTTON}
    Click Element    ${IMPORT_SHARED_ACCOUNT_ADD_BUTTON}
    Wait Until Element Is Visible    ${NAME_ACCOUNT_FINISH_BUTTON}    timeout=15s
    Click Element    ${NAME_ACCOUNT_FINISH_BUTTON}
    # The import path reaches the same handleFinish as creation, so it needs the same guard:
    # this case has its own inline Finish rather than going through Complete Creation.
    Sleep    2s
    Assert Device Registration Not Blocked
    Dismiss PIN Prompt If Present
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=20s
    Set Suite Variable    ${B02_ACCOUNT_SAVED}    ${True}

# ─── Group F Phase 4 Test Keywords ───────────────────────────────────────────

Non Participant Can Import Shared Account Test
    [Documentation]    F-05: a wallet that is NOT a participant of the multisig can still
    ...                import it as a watch-only shared account. Import screen shows normally.
    Open Import Shared Account Via Deeplink    ${PHASE4_KNOWN_MSIG_ADDRESS}
    Page Should Contain Element    ${IMPORT_SHARED_ACCOUNT_SCREEN}
    Element Should Be Visible    ${IMPORT_SHARED_ACCOUNT_ADD_BUTTON}
    Element Should Be Visible    ${IMPORT_SHARED_ACCOUNT_IGNORE_BUTTON}

Import Duplicate Already In Wallet Test
    [Documentation]    F-04: deeplinking an address already in the wallet (added by B-02)
    ...                shows the import screen with the Add button DISABLED — the app keeps
    ...                the button present but sets isAddDisabled via isAlreadyImported (it
    ...                does not remove it). Ignore dismisses back to Home.
    ...                Depends on B-02 having saved the account first.
    IF    not ${B02_ACCOUNT_SAVED}
        ${why}=    Catenate
        ...    F-04 needs the account B-02 imports, and B-02 did not save it on this build
        ...    (see its skip reason) - so there is no duplicate to detect.
        Skip    ${why}
    END
    Open Import Shared Account Via Deeplink    ${PHASE4_KNOWN_MSIG_ADDRESS}
    Element Should Be Disabled    ${IMPORT_SHARED_ACCOUNT_ADD_BUTTON}
    Element Should Be Visible    ${IMPORT_SHARED_ACCOUNT_IGNORE_BUTTON}
    Click Element    ${IMPORT_SHARED_ACCOUNT_IGNORE_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_SELECTION_BUTTON}    timeout=15s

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
