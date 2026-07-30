*** Settings ***
Library    AppiumLibrary
Library    Process
Library    OperatingSystem
Library    String
Library    Collections
Resource   ./common.resource

*** Variables ***
${WC_HARNESS}              http://localhost:8899
${WC_HARNESS_DIR}          ${EXECDIR}${/}wc-harness
${WC_BUNDLE_ID}            com.algorandllc.perarn.staging
# #1072 + PERA-4741 testIDs. On iOS a testID surfaces as the element's name/label, so
# accessibility_id resolves it directly; xpath name/label forms stay tolerant to either.
${WC_CONNECT_BUTTON}       accessibility_id=wc_connect_button
${WC_REJECT_BUTTON}        accessibility_id=wc_reject_button
${WC_SUCCESS}              accessibility_id=wc_connection_success
# Account rows carry a per-address suffix (wc_account_row_<ADDRESS>), so match by prefix.
${WC_ACCOUNT_ROW_ANY}      xpath=//*[starts-with(@name,'wc_account_row_') or starts-with(@label,'wc_account_row_')]
${WC_CLOSE_TEXT}           xpath=//*[@name='Close' or @label='Close']
# Signing-request sheet (PERA-4740 signing_reject_button + pre-existing sign-request-view /
# signing-confirm-slide) — defined for WC-03/04 parity with Android; not exercised by WC-01/02.
${WC_SIGN_REJECT}          accessibility_id=signing_reject_button
${WC_SIGN_SLIDE}           accessibility_id=signing-confirm-slide
${WC_SIGN_SHEET_ANY}       xpath=//*[@name='sign-request-view' or @name='signing_transaction_review' or @name='signing-confirm-slide' or @name='signing_reject_button' or @label='sign-request-view' or @label='signing-confirm-slide' or @label='signing_reject_button']

*** Keywords ***
Start WC Harness
    [Documentation]    Launch the host-side WC v1 dApp harness (localhost:8899) that opens sessions on
    ...                Pera's bridge. Host-side and platform-agnostic — the app reaches the public
    ...                bridge, the test reaches the harness over localhost. Waits until it answers.
    ${proc}=    Start Process    node    harness.cjs    cwd=${WC_HARNESS_DIR}    stdout=/tmp/wc_harness_run_ios.log    stderr=STDOUT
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

Reset WC State
    [Documentation]    Test teardown: WC-01 leaves the success sheet up + an active session, which
    ...                blocks the next test's fresh approval sheet. iOS has no back key, so terminate +
    ...                activate the app for a guaranteed clean home (the created account survives).
    Terminate Application    ${WC_BUNDLE_ID}
    Sleep    2s
    Activate Application    ${WC_BUNDLE_ID}
    Sleep    2s
    Dismiss PIN Prompt If Showing
    Wait Until Element Is Visible    accessibility_id=account_selection_button    timeout=20s
