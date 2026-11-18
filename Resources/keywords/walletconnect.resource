*** Settings ***
Library     AppiumLibrary
Library     Process
Library     OperatingSystem
Library     String
Library     Collections
Resource    ./common.resource


*** Variables ***
${WC_HARNESS}               http://localhost:8899
${WC_HARNESS_DIR}           ${EXECDIR}${/}wc-harness
${WC_BUNDLE_ID}             com.algorandllc.perarn.staging
# #1072 + PERA-4741 testIDs. On iOS a testID surfaces as the element's name/label, so
# accessibility_id resolves it directly; xpath name/label forms stay tolerant to either.
${WC_CONNECT_BUTTON}        accessibility_id=wc_connect_button
${WC_REJECT_BUTTON}         accessibility_id=wc_reject_button
${WC_SUCCESS}               accessibility_id=wc_connection_success
# Account rows carry a per-address suffix (wc_account_row_<ADDRESS>), so match by prefix.
${WC_ACCOUNT_ROW_ANY}       xpath=//*[starts-with(@name,'wc_account_row_') or starts-with(@label,'wc_account_row_')]
${WC_CLOSE_TEXT}            xpath=//*[@name='Close' or @label='Close']
# Signing-request sheet (PERA-4740 signing_reject_button + pre-existing sign-request-view /
# signing-confirm-slide) — defined for WC-03/04 parity with Android; not exercised by WC-01/02.
${WC_SIGN_REJECT}           accessibility_id=signing_reject_button
${WC_SIGN_SLIDE}            accessibility_id=signing-confirm-slide
${WC_SIGN_SHEET_ANY}        xpath=//*[@name='sign-request-view' or @name='signing_transaction_review' or @name='signing-confirm-slide' or @name='signing_reject_button' or @label='sign-request-view' or @label='signing-confirm-slide' or @label='signing_reject_button']
# WC-07/09 — distinct signing surfaces via algo_signData (arbitrary-data) + grouped algo_signTxn.
${WC_ARBITRARY_SHEET}       xpath=//*[@name='arbitrary-data-confirm-slide' or @label='arbitrary-data-confirm-slide']
${WC_ARBITRARY_REJECT}      xpath=//*[@name='arbitrary-data-reject-button' or @label='arbitrary-data-reject-button']
${WC_GROUP_SHEET}           xpath=//*[@name='signing-confirm-slide' or @label='signing-confirm-slide' or @name='signing_reject_button' or @label='signing_reject_button' or @name='group_detail_screen' or @label='group_detail_screen']
${WC_GROUP_ROW}             xpath=//*[@name='group_preview_item' or @label='group_preview_item']
${WC_GROUP_DETAIL}          xpath=//*[@name='group_detail_screen' or @label='group_detail_screen']
# --- Settings -> WalletConnect session list (WC-05/06). On iOS a testID surfaces as the element's
#    accessibilityIdentifier, so accessibility_id resolves each directly. Container PWScreens
#    (wallet_connect_screen / _details_screen) are visible=false -> anchor on the row/buttons. ---
${WC_MENU_TAB}              accessibility_id=tab_menu_button
${WC_MENU_SETTINGS}         accessibility_id=menu_settings_button
${WC_SETTINGS_ITEM}         accessibility_id=settings_item_walletconnect_sessions
${WC_SESSION_ITEM}          accessibility_id=wallet_connect_session_item
${WC_EMPTY_CONNECT}         accessibility_id=wallet_connect_connect_button
${WC_CLEAR_ALL}             accessibility_id=wallet_connect_clear_all_button
${WC_DETAILS_DELETE}        accessibility_id=wallet_connect_details_delete_button
${WC_DETAILS_CONFIRM}       accessibility_id=wallet_connect_details_confirm_delete_button
${WC_DETAILS_CANCEL}        accessibility_id=wallet_connect_details_cancel_button
# The clear-all (delete all) confirm dialog is a native @rneui Dialog.Button with NO testID -> match label.
${WC_DELETE_ALL_CONFIRM}    xpath=//*[@name='Delete' or @label='Delete']


*** Keywords ***
Start WC Harness
    [Documentation]    Launch the host-side WC v1 dApp harness (localhost:8899) that opens sessions on
    ...                Pera's bridge. Host-side and platform-agnostic — the app reaches the public
    ...                bridge, the test reaches the harness over localhost. Waits until it answers.
    ${proc}=    Start Process
    ...    node
    ...    harness.cjs
    ...    cwd=${WC_HARNESS_DIR}
    ...    stdout=/tmp/wc_harness_run_ios.log
    ...    stderr=STDOUT
    Set Suite Variable    ${WC_HARNESS_PROC}    ${proc}
    Wait Until Keyword Succeeds    15s    1s    Harness Answers

Harness Answers
    ${r}=    Run    curl -s --max-time 3 ${WC_HARNESS}/status
    Should Contain    ${r}    connected

Stop WC Harness
    Run Keyword And Ignore Error    Terminate Process    ${WC_HARNESS_PROC}

Fresh WC Deeplink
    [Documentation]    Ask the harness for a new session URI and return the Pera deeplink form.
    ${out}=    Run    curl -s ${WC_HARNESS}/uri
    ${uri}=    Evaluate    __import__('json').loads('''${out}''')['uri']
    Should Start With    ${uri}    wc:
    ${enc}=    Evaluate    __import__('urllib.parse',fromlist=['quote']).quote('''${uri}''', safe='')
    RETURN    perawallet-wc://wc?uri=${enc}

Open WC Approval Sheet
    [Documentation]    Fire a fresh WC session deeplink into Pera and wait for the ConnectionView.
    ...                mobile:deepLink routes through Safari and backgrounds Pera briefly, so settle
    ...                first (mirrors the working multisig deeplink), accept any "Open in app?" prompt,
    ...                bring Pera to the foreground, then wait for the native ConnectionView.
    ...
    ...                BUILD REQUIREMENT: needs a properly-provisioned build. A locally-resigned +
    ...                AppGroup-patched IPA loses mobile:deepLink foregrounding on BrowserStack — even
    ...                the known-good multisig deeplink leaves the app not-foreground on such a build —
    ...                so this validates only against a team CI IPA that also carries the WC testIDs.
    ${deeplink}=    Fresh WC Deeplink
    Execute Script    mobile: deepLink    url=${deeplink}    bundleId=${WC_BUNDLE_ID}
    Sleep    3s
    Run Keyword And Ignore Error    Click Element    xpath=//XCUIElementTypeButton[@name='Open']
    Run Keyword And Ignore Error    Activate Application    ${WC_BUNDLE_ID}
    Wait Until Page Contains Element    ${WC_CONNECT_BUTTON}    timeout=40s
    Capture Page Screenshot

Approve WC Session
    [Documentation]    WC-01: select an account (enables Connect), connect, assert success in-app AND
    ...                that the dApp side (harness) sees the session connect.
    Open WC Approval Sheet
    Wait Until Page Contains Element    ${WC_ACCOUNT_ROW_ANY}    timeout=15s
    Click Element    ${WC_ACCOUNT_ROW_ANY}
    Click Element    ${WC_CONNECT_BUTTON}
    Wait Until Page Contains Element    ${WC_SUCCESS}    timeout=30s
    Wait Until Keyword Succeeds    20s    2s    Harness Should Be Connected
    Capture Page Screenshot

Reject WC Session
    [Documentation]    WC-02: open the approval sheet, tap Cancel/Reject, confirm the dApp never connects.
    Open WC Approval Sheet
    Click Element    ${WC_REJECT_BUTTON}
    Sleep    3s
    ${r}=    Run    curl -s ${WC_HARNESS}/status
    Should Contain    ${r}    "connected":false
    Capture Page Screenshot

Harness Should Be Connected
    ${r}=    Run    curl -s ${WC_HARNESS}/status
    Should Contain    ${r}    "connected":true

Connect Then Open Sign Request
    [Documentation]    Shared setup for WC-03/04 (iOS): approve a session, dismiss the success sheet,
    ...                then have the dApp (harness) send an algo_signTxn so the signing sheet appears.
    Approve WC Session
    Click If Present    ${WC_CLOSE_TEXT}
    Sleep    1s
    # dApp sends ONE algo_signTxn (self, amount-0, on the wallet's active network); settle, then wait
    # for the signing sheet. (Re-sending queues duplicate requests and suppresses the sheet.)
    Run    curl -s -X POST -d 'mainnet' ${WC_HARNESS}/sign
    Sleep    3s
    Wait Until Page Contains Element    ${WC_SIGN_SHEET_ANY}    timeout=45s
    Capture Page Screenshot

Connect Then Send Sign Kind
    [Documentation]    Shared setup for WC-07/09 (iOS): approve a session, dismiss the success sheet,
    ...                then have the dApp (harness) send a SPECIFIC sign request and wait for that
    ...                request's signing sheet. Same WC v1 channel as WC-03/04, so env-limited (~1/7).
    [Arguments]    ${endpoint}    ${sheet_locator}
    Approve WC Session
    Click If Present    ${WC_CLOSE_TEXT}
    Sleep    1s
    Run    curl -s -X POST -d 'mainnet' ${WC_HARNESS}${endpoint}
    Sleep    3s
    Wait Until Page Contains Element    ${sheet_locator}    timeout=45s
    Capture Page Screenshot

Drill Into Group Detail
    [Documentation]    WC-09 drill-in (iOS): tap the group preview row (group_preview_item) and confirm it
    ...                navigates to the group detail screen (group_detail_screen). Tolerant caller: the
    ...                harness's 2 grouped txns may render as one group row or as separate rows depending
    ...                on the signing pipeline, so callers wrap this in Run Keyword And Ignore Error.
    Wait Until Page Contains Element    ${WC_GROUP_ROW}    timeout=8s
    Click Element    ${WC_GROUP_ROW}
    Wait Until Page Contains Element    ${WC_GROUP_DETAIL}    timeout=15s

Reject Sign Request
    [Documentation]    WC-03: dApp requests a signature -> signing sheet -> Reject -> the signing sheet
    ...                dismisses (WC v1 doesn't reliably relay a rejection back, so assert wallet-side).
    ...                No chain write (the txn is a self amount-0 payment, never submitted).
    Connect Then Open Sign Request
    Click Element    ${WC_SIGN_REJECT}
    # Scoped to the sheet ITSELF, not ${WC_SIGN_SHEET_ANY}. That locator is a seven-way OR that
    # also names signing_transaction_review and signing-confirm-slide — inner screens of
    # SigningRoutes, which sets detachInactiveScreens={false} and so keeps them in the page source
    # after they stop being current. An absence oracle over those can fail while the sheet has in
    # fact closed.
    #
    # Shared app code, so this is the same defect as the Android repo's and was found by checking
    # rather than by a failure here. Stated as what it is: REASONED from the navigator, not
    # measured on an iOS device — this repo has no device path to the WC suites. It may also
    # explain the ~1/7 BrowserStack-only flake recorded against WC-03/WC-04, but that is a
    # hypothesis; the change stands without it, because the wide locator is wrong in shape here.
    #
    # Note the cross-repo id check does NOT catch this: both repos name the same ids, so there is
    # no divergence to see. That gate finds "fixed on one platform only", not "wrong on both".
    ${sheet_gone}=    Set Variable
    ...    xpath=//*[@name='sign-request-view' or @label='sign-request-view' or @name='signing_reject_button' or @label='signing_reject_button']
    Wait Until Page Does Not Contain Element    ${sheet_gone}    timeout=25s
    Capture Page Screenshot

Approve Sign Request
    [Documentation]    WC-04: dApp requests a signature -> signing sheet -> slide-to-sign -> the wallet
    ...                signs and returns the signature to the dApp (harness). Signing only, never
    ...                submitted; self amount-0 payment -> no transfer, no on-chain send.
    Connect Then Open Sign Request
    Drag WC Sign Slide
    Wait Until Keyword Succeeds    25s    2s    Harness Sign Done
    Capture Page Screenshot

Drag WC Sign Slide
    [Documentation]    Drag the PWSlideToConfirm thumb left -> right (a tap does nothing).
    ${loc}=    Get Element Location    ${WC_SIGN_SLIDE}
    ${size}=    Get Element Size    ${WC_SIGN_SLIDE}
    ${y}=    Evaluate    int(${loc}[y] + ${size}[height] / 2)
    ${x1}=    Evaluate    int(${loc}[x] + ${size}[width] * 0.10)
    ${x2}=    Evaluate    int(${loc}[x] + ${size}[width] * 0.95)
    Swipe    start_x=${x1}    start_y=${y}    end_x=${x2}    end_y=${y}    duration=1500

Harness Sign Rejected
    ${r}=    Run    curl -s ${WC_HARNESS}/sign-result
    Should Contain    ${r}    "rejected":true

Harness Sign Done
    ${r}=    Run    curl -s ${WC_HARNESS}/sign-result
    Should Contain    ${r}    "done":true
    Should Contain    ${r}    "rejected":false

Reach WC Settings List With Active Session
    [Documentation]    WC-05/06 setup: approve a live WC session, dismiss the success sheet, then
    ...                Menu -> Settings -> WalletConnect. With an active session the screen shows the
    ...                session list (not the empty state), so assert the session row renders.
    Approve WC Session
    Click If Present    ${WC_CLOSE_TEXT}
    Sleep    1s
    Wait Until Page Contains Element    ${WC_MENU_TAB}    timeout=30s
    Click Element    ${WC_MENU_TAB}
    Wait Until Page Contains Element    ${WC_MENU_SETTINGS}    timeout=30s
    Click Element    ${WC_MENU_SETTINGS}
    Wait Until Page Contains Element    ${WC_SETTINGS_ITEM}    timeout=30s
    Click Element    ${WC_SETTINGS_ITEM}
    Wait Until Page Contains Element    ${WC_SESSION_ITEM}    timeout=30s
    Capture Page Screenshot

Open WC Session Details
    [Documentation]    Tap the session row -> the WalletConnect session details screen (anchor on the
    ...                accessible delete button; the details PWScreen container is visible=false).
    Click Element    ${WC_SESSION_ITEM}
    Wait Until Page Contains Element    ${WC_DETAILS_DELETE}    timeout=30s
    Capture Page Screenshot

Cancel WC Session Delete
    [Documentation]    Open the delete confirmation dialog, then Cancel -> stays on the details screen
    ...                with the session intact (delete button still present).
    Click Element    ${WC_DETAILS_DELETE}
    Wait Until Page Contains Element    ${WC_DETAILS_CANCEL}    timeout=20s
    Click Element    ${WC_DETAILS_CANCEL}
    Wait Until Page Contains Element    ${WC_DETAILS_DELETE}    timeout=20s
    Capture Page Screenshot

Disconnect WC Session From Details
    [Documentation]    Delete -> confirm -> the session is removed and the list returns to the empty
    ...                state (connect button shown, no session row). Leaves the wallet session-clean.
    ...                The screen only pops back to the (now empty) list AFTER disconnect() resolves —
    ...                a WC v1 bridge round-trip that is slow when the socket idled during navigation —
    ...                so the empty-state wait is generous (90s), not a UI-render wait.
    Click Element    ${WC_DETAILS_DELETE}
    Wait Until Page Contains Element    ${WC_DETAILS_CONFIRM}    timeout=20s
    Click Element    ${WC_DETAILS_CONFIRM}
    Wait Until Page Contains Element    ${WC_EMPTY_CONNECT}    timeout=90s
    Page Should Not Contain Element    ${WC_SESSION_ITEM}
    Capture Page Screenshot

Clear All WC Sessions
    [Documentation]    From the populated list, Clear All -> confirm the delete-all dialog -> the list
    ...                returns to the empty state. Leaves the wallet session-clean. deleteAllSessions()
    ...                also does a per-session bridge disconnect, so the empty-state wait is generous.
    Click Element    ${WC_CLEAR_ALL}
    Wait Until Page Contains Element    ${WC_DELETE_ALL_CONFIRM}    timeout=20s
    Click Element    ${WC_DELETE_ALL_CONFIRM}
    Wait Until Page Contains Element    ${WC_EMPTY_CONNECT}    timeout=90s
    Page Should Not Contain Element    ${WC_SESSION_ITEM}
    Capture Page Screenshot

Reset WC State
    [Documentation]    Test teardown: WC-01 leaves the success sheet up + an active session, which
    ...                blocks the next test's fresh approval sheet. iOS has no back key, so terminate +
    ...                activate the app for a guaranteed clean home (the created account survives).
    Terminate Application    ${WC_BUNDLE_ID}
    Sleep    2s
    Activate Application    ${WC_BUNDLE_ID}
    Sleep    2s
    Dismiss PIN Prompt If Showing
    Wait Until Page Contains Element    accessibility_id=account_selection_button    timeout=20s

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
