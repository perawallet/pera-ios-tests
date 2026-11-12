*** Settings ***
Library     AppiumLibrary
Library     String
Resource    ../locators/send_receive.resource
Resource    ../locators/onboarding.resource
Resource    ../keywords/common.resource
Resource    ../keywords/onboarding.resource


*** Variables ***
# Bare-minimum testnet send. Recipient = the test account's OWN address (self-send): it is
# already funded so there is no recipient-below-MBR block, and only the ~0.001 ALGO fee is spent.
${SR_SEND_AMOUNT}       0.001
${SR_SELF_ADDRESS}      46BWXLZFDED36XGUVVYMIOREQ7XINWTKRZNGUT3MDDB2BEWKCPFJCKPHB4


*** Keywords ***
# ─── Entry (import the funded account, land on overview ButtonPanel) ──────────
Reach Account Overview For Receive
    [Documentation]    Receive does not require funds (receive_button is present on the no-funds
    ...                panel too), so create a fresh wallet and land on the account overview. This
    ...                avoids the iOS funded-account import blocker (Appium Input Text truncates the
    ...                25-word mnemonic to ~3 words; see Reach Funded Account Overview docs) while
    ...                still exercising the full, real Receive journey (QR / copy / share).
    Open Test Application
    Wait Until Page Contains Element    ${SR_RECEIVE_BUTTON}    timeout=60s

Reach Funded Account Overview
    [Documentation]    BLOCKED (needs app + infra work): imports the funded 25-word account via the
    ...                staging debug inject affordance. iOS Appium Input Text truncates the long
    ...                mnemonic to ~3 words regardless of keyboard type (verified with a
    ...                visible-password build), and mobile:setValue won't fire RN onChangeText, so
    ...                the phrase never reaches updateWord. Kept for the day the app exposes a
    ...                single-event inject Appium can trigger. Send flows depend on this, so they
    ...                are parked until then.
    Open Test Application For Onboarding
    Wait Until Page Contains Element    ${IMPORT_AN_ACCOUNT}    timeout=60s
    Click Element    ${IMPORT_AN_ACCOUNT}
    Handle Terms Gate If Present
    # Navigate to the ImportAccount word-entry screen: recover wallet -> algo25 -> recover.
    Wait Until Page Contains Element    ${IMPORT_OPTION_RECOVER_WALLET}    timeout=40s
    Click Element    ${IMPORT_OPTION_RECOVER_WALLET}
    Wait Until Page Contains Element    ${ALGO25_WALLET}    timeout=40s
    Click Element    ${ALGO25_WALLET}
    Wait Until Page Contains Element    ${RECOVER_ALGO25_BUTTON}    timeout=40s
    Click Element    ${RECOVER_ALGO25_BUTTON}
    # DOES NOT EXIST. `debug_import_mnemonic_input` and `debug_import_mnemonic_submit` are not in
    # the app — verified against app source 2026-11-12, and the drift gate cannot see it because
    # it reports them as unresolved only, which nobody was reading. They were written in hope of
    # an injection affordance that was never built, so these two waits can only ever time out.
    #
    # Harmless today ONLY because every caller of this keyword is commented out. Do not uncomment
    # anything here expecting the mnemonic to go in: iOS word-entry on BrowserStack is the open
    # blocker (clipboard blocked, typing mangles the 25 words, QR-only), and it needs an app-side
    # affordance first. Leaving the lines in place, named, rather than deleting them, so the ask
    # stays visible.
    # Inject the full mnemonic in one event via the debug affordance.
    Wait Until Page Contains Element    accessibility_id=debug_import_mnemonic_input    timeout=30s
    Input Text    accessibility_id=debug_import_mnemonic_input    ${MNEMONIC_25_WORD}
    Sleep    1s
    # Diagnostic (no secret printed): report ONLY length + word-count of the field's value so we
    # can tell whether Input Text delivered the full space-separated phrase to onChangeText.
    ${val}=    Run Keyword And Ignore Error
    ...    Get Element Attribute
    ...    accessibility_id=debug_import_mnemonic_input
    ...    value
    ${vinfo}=    Evaluate
    ...    (lambda v: f"len={len(v)} words={len(v.split())}" if isinstance(v,str) else "n/a")($val[1] if isinstance($val,(list,tuple)) else None)
    Log To Console    DEBUG_FIELD_${vinfo}
    # The keyboard can cover the Inject button; hide it (and let React commit the value) first.
    Run Keyword And Ignore Error    Hide Keyboard
    Sleep    1s
    Click Element    accessibility_id=debug_import_mnemonic_submit
    Sleep    1s
    ${still_on_import}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    accessibility_id=import_account_word_input_0    timeout=3s
    Log To Console    STILL_ON_IMPORT_AFTER_INJECT=${still_on_import}
    # Tap the import CTA and complete the post-import flow tolerantly.
    Wait Until Page Contains Element    ${RECOVER_BUTTON}    timeout=30s
    Click Element    ${RECOVER_BUTTON}
    Complete Post Import To Overview

Complete Post Import To Overview
    [Documentation]    Tolerant post-import handler: name/finish, PIN, notification permission, and
    ...                any select-accounts step, then waits for the account overview. Order-agnostic,
    ...                presence-based; each step is optional so a single missing screen won't fail.
    FOR    ${i}    IN RANGE    6
        ${done}=    Run Keyword And Return Status    Page Should Contain Element    ${SR_RECEIVE_BUTTON}
        Run Keyword If    ${done}    Exit For Loop
        Run Keyword And Ignore Error    Tap If Present    accessibility_id=import_select_addresses_select_all_checkbox
        Run Keyword And Ignore Error    Tap If Present    accessibility_id=import_select_addresses_continue_button
        Run Keyword And Ignore Error    Tap If Present    accessibility_id=name_account_finish_button
        Run Keyword And Ignore Error    Tap If Present    accessibility_id=pin_security_prompt_dont_ask_button
        Run Keyword And Ignore Error    Tap If Present    xpath=//XCUIElementTypeButton[@name="Allow"]
        Sleep    2s
    END
    Wait Until Page Contains Element    ${SR_RECEIVE_BUTTON}    timeout=60s

Tap If Present
    [Arguments]    ${locator}
    ${present}=    Run Keyword And Return Status    Page Should Contain Element    ${locator}
    IF    ${present}
        Click Element    ${locator}
        Sleep    1s
    END

# ─── RECEIVE ─────────────────────────────────────────────────────────────────

Open Receive Flow
    [Documentation]    Taps Receive on the account overview -> Receive QR view.
    ...                v7.0.1: Receive is a bottom sheet with a nested stack. From the account
    ...                ButtonPanel it lands directly on QRViewScreen (canSelectAccount=false), but if
    ...                an account picker appears first, tap a row. Anchor on the reliable copy button —
    ...                receive_qr_code rides a 3rd-party QR SVG that does not surface an a11y id on iOS.
    Wait Until Page Contains Element    ${SR_RECEIVE_BUTTON}    timeout=30s
    Click Element    ${SR_RECEIVE_BUTTON}
    Pass Chain Selection If Present    ${SR_RECEIVE_CHAIN_ALGORAND}    Receive
    ${picker}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SR_RECEIVE_ACCOUNT_ROW_ANY}    timeout=6s
    IF    ${picker}    Click Element    ${SR_RECEIVE_ACCOUNT_ROW_ANY}
    Wait Until Page Contains Element    ${SR_RECEIVE_COPY_ADDRESS}    timeout=20s

Verify Receive QR Displayed
    Wait Until Page Contains Element    ${SR_RECEIVE_COPY_ADDRESS}    timeout=15s
    Page Should Contain Element    ${SR_RECEIVE_SHARE_ADDRESS}
    # QR node is best-effort only: react-native-qrcode-svg may not expose an a11y id on iOS.
    Run Keyword And Ignore Error    Page Should Contain Element    ${SR_RECEIVE_QR_CODE}
    Capture Page Screenshot

Copy Receive Address
    Wait Until Page Contains Element    ${SR_RECEIVE_COPY_ADDRESS}    timeout=15s
    Click Element    ${SR_RECEIVE_COPY_ADDRESS}
    Sleep    1s
    Capture Page Screenshot

Share Receive Address
    Wait Until Page Contains Element    ${SR_RECEIVE_SHARE_ADDRESS}    timeout=15s
    Click Element    ${SR_RECEIVE_SHARE_ADDRESS}
    Sleep    2s
    Capture Page Screenshot
    # Dismiss the iOS share sheet if it opened, so teardown returns cleanly.
    Run Keyword And Ignore Error    Click Element    xpath=//XCUIElementTypeButton[@name='Close' or @name='Cancel']

# ─── SEND ────────────────────────────────────────────────────────────────────

Open Send Flow
    [Documentation]    Taps Send on the account overview. Generic send starts at asset selection.
    Wait Until Page Contains Element    ${SR_SEND_BUTTON}    timeout=30s
    Click Element    ${SR_SEND_BUTTON}
    Pass Chain Selection If Present    ${SR_SEND_CHAIN_ALGORAND}    Send
    Wait Until Page Contains Element    ${SR_ASSET_ROW_ANY}    timeout=20s

Select First Send Asset
    [Documentation]    Selects the first asset (ALGO) from the send asset list -> amount screen.
    ...                Uses positional Tap (not Click Element): on the bottom-sheet list a plain
    ...                element click can register on the backdrop and dismiss the sheet.
    FOR    ${attempt}    IN RANGE    3
        ${on_sheet}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${SR_ASSET_ROW_ANY}    timeout=10s
        IF    not ${on_sheet}    Open Send Flow
        Sleep    1s
        Tap    ${SR_ASSET_ROW_ANY}
        ${reached}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${SR_INPUT_NEXT_BUTTON}    timeout=12s
        IF    ${reached}    BREAK
    END
    Wait Until Page Contains Element    ${SR_INPUT_NEXT_BUTTON}    timeout=15s

Enter Amount On Numpad
    [Documentation]    Types ${amount} on the NumberPad. Keys live in the send bottom sheet, so use
    ...                positional Tap (gesture-handler touchable). Verifies the amount registered by
    ...                waiting for the Next button to enable.
    [Arguments]    ${amount}
    @{chars}=    Split String To Characters    ${amount}
    FOR    ${c}    IN    @{chars}
        ${loc}=    Set Variable If
        ...    '${c}' == '.'
        ...    accessibility_id=numpad_key_decimal
        ...    accessibility_id=numpad_key_${c}
        Wait Until Page Contains Element    ${loc}    timeout=10s
        Tap    ${loc}
        Sleep    0.3s
    END
    Expect Element    ${SR_INPUT_NEXT_BUTTON}    enabled    timeout=5s    retry_interval=1s

Tap Max Amount
    Wait Until Page Contains Element    ${SR_INPUT_MAX_BUTTON}    timeout=10s
    Tap    ${SR_INPUT_MAX_BUTTON}
    Expect Element    ${SR_INPUT_NEXT_BUTTON}    enabled    timeout=5s    retry_interval=1s

Proceed To Destination
    Wait Until Page Contains Element    ${SR_INPUT_NEXT_BUTTON}    timeout=10s
    Wait Until Keyword Succeeds    3x    1s    Tap    ${SR_INPUT_NEXT_BUTTON}
    Wait Until Page Contains Element    ${SR_ADDRESS_SEARCH_INPUT}    timeout=20s

Enter Recipient Address
    [Arguments]    ${address}
    Wait Until Page Contains Element    ${SR_ADDRESS_SEARCH_INPUT}    timeout=15s
    Input Text    ${SR_ADDRESS_SEARCH_INPUT}    ${address}
    Sleep    2s
    Capture Page Screenshot

Select Own Account As Recipient
    [Documentation]    Enters the account's own address (self-send) and taps its result row.
    ...
    ...                DO NOT REVIVE AS-IS. This premise is wrong and was proved wrong on Android
    ...                (device-measured, 2026-11-11): SelectDestinationScreen passes
    ...                excludeAddress={senderAddress} and useAddressSearchView filters that address
    ...                out, so the sender is never offered as a destination and this keyword waits
    ...                for a row the app deliberately removed. The shared app code means iOS behaves
    ...                the same; it simply has no live caller here to expose it.
    ...
    ...                The fix on Android was to send to the wallet's OTHER account and locate its
    ...                row by the composed testID account_result_row_<full address> — the only case
    ...                AddressSearchRow gives an id to. On iOS the funded account is 46BWX, so the
    ...                recipient is the 24-word one; the send rule allows those two and no other.
    ...                Never match the row by address text: ReceiveFundsRoutes/SendFundsRoutes set
    ...                detachInactiveScreens={false}, so screens behind the visible one stay in the
    ...                page source and a text match taps a background screen silently.
    ...                Positional Tap for the bottom-sheet result row (see Select First Send Asset).
    Enter Recipient Address    ${SR_SELF_ADDRESS}
    Wait Until Page Contains Element    ${SR_ACCOUNT_RESULT_ROW_ANY}    timeout=15s
    Tap    ${SR_ACCOUNT_RESULT_ROW_ANY}

Reach Send Confirmation
    Wait Until Page Contains Element    ${SR_SEND_CONFIRM_SLIDE}    timeout=25s
    Capture Page Screenshot

Pass Chain Selection If Present
    [Documentation]    Both money flows gained a chain-picker first step: the navigator takes
    ...                ChainSelection as its INITIAL route when needsChainSelection holds, which is
    ...                `options.length > 1 || options.some(o => !o.isEnabled)` — true for a
    ...                Universal wallet that merely LISTS an EVM chain, enabled or not. So Send
    ...                stopped opening on asset selection and Receive stopped opening on the QR
    ...                view, and every case in this suite would have timed out on its first step.
    ...
    ...                Algorand is pinned by chain id, never "the first row": this is a money flow,
    ...                and picking whatever row happens to be on top could put the user - and the
    ...                assertion - on an EVM chain. Tolerant, so builds without the step are
    ...                unaffected; nothing is asserted here and the caller still has to reach its
    ...                own next screen, so a tap that does not land fails there.
    [Arguments]    ${algorand_row}    ${flow}
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${algorand_row}    timeout=10s
    Return From Keyword If    not ${present}
    Click Element    ${algorand_row}
    Log    ${flow} flow: picked the Algorand chain on the chain-selection step.
