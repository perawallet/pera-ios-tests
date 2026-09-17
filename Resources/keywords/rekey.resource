*** Settings ***
Documentation       Keywords for the Rekey feature — iOS. Fund-free: reach the rekey-to-standard confirm
...                 screen and assert the underfunded/blocked state on a zero-balance source (executing
...                 the rekey is an on-chain fee → funded, out of scope), plus open the rescan-rekeyed
...                 screen. Reuses the account-options + add-account keywords.

Library             AppiumLibrary
Resource            ../locators/rekey.resource
Resource            ../keywords/common.resource
Resource            ../keywords/accounts.resource


*** Keywords ***
Open Rekey Option
    [Documentation]    Opens the account-options sheet and taps a rekey entry, scrolling the sheet
    ...                because the rekey rows sit below the fold.
    ...
    ...                Which rekey entries exist depends on the wallet: rekey-to-shared is only
    ...                offered when a shared (multisig) account exists, and rekey-to-ledger needs a
    ...                paired device. Skip rather than fail when the entry the case needs is not
    ...                offered — the absence is correct app behaviour, not a regression.
    [Arguments]    ${option_locator}    ${target_type}=${EMPTY}
    Open Account Options Panel
    # Newer builds (PERA-4971, 2026-08-25) replaced the per-target rows with ONE
    # 'rekey-account' entry that opens a target-type sheet. Prefer it when present and fall back
    # to the legacy row, so these cases work on the build under test AND on anything newer.
    # Without this the suite would not FAIL when the app changed — it would SKIP, blaming wallet
    # composition.
    ${unified}=    Run Keyword And Return Status
    ...    Scroll Options Sheet Until Visible    ${RK_OPT_REKEY_ACCOUNT}
    IF    ${unified} and '${target_type}' != '${EMPTY}'
        Click Element    ${RK_OPT_REKEY_ACCOUNT}
        ${offered}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${target_type}    timeout=15s
        Skip If    not ${offered}
        ...    msg=Rekey target sheet does not offer ${target_type} (quantum is gated on enable_quantum_accounts)
        Click Element    ${target_type}
        RETURN
    END
    ${available}=    Run Keyword And Return Status
    ...    Scroll Options Sheet Until Visible    ${option_locator}
    # Distinguish "this wallet is not offered this target" from "the rekey entry is gone".
    # The first is correct app behaviour; the second is a regression the old blanket skip hid.
    IF    not ${available}
        # Work out WHY it is absent before deciding. On the legacy menu a specific target is
        # legitimately missing when the wallet cannot use it — rekey-to-shared needs a multisig
        # account, rekey-to-ledger a paired device — so a skip is right. What must NOT pass
        # quietly is the whole menu having moved: no unified entry AND no other legacy rekey row.
        ${unified_entry}=    Run Keyword And Return Status
        ...    Scroll Options Sheet Until Visible    ${RK_OPT_REKEY_ACCOUNT}
        ${legacy_menu}=    Run Keyword And Return Status
        ...    Scroll Options Sheet Until Visible    ${RK_OPT_TO_STANDARD}
        ${scan_entry}=    Run Keyword And Return Status
        ...    Scroll Options Sheet Until Visible    ${RK_OPT_SCAN_REKEYED}
        Run Keyword If
        ...    not ${unified_entry} and not ${legacy_menu} and not ${scan_entry}
        ...    Fail
        ...    Account options expose no rekey entry at all — not ${option_locator}, not the unified rekey-account entry, not any other rekey row. The menu changed.
        Skip    Account options do not offer ${option_locator} for this wallet composition
    END
    Click Element    ${option_locator}

Open Rekey Target Sheet
    [Documentation]    Opens the unified rekey entry and its target-type sheet. Skips, naming the
    ...                reason, on a build that still shows the per-target rows — the sheet landed
    ...                2026-08-25, so an older build genuinely has nothing to open.
    Open Account Options Panel
    ${unified}=    Run Keyword And Return Status
    ...    Scroll Options Sheet Until Visible    ${RK_OPT_REKEY_ACCOUNT}
    ${why}=    Catenate
    ...    This build has no unified rekey entry (account_option_rekey-account): the target sheet
    ...    landed in the app on 2026-08-25 and this build predates it.
    Skip If    not ${unified}    msg=${why}
    Click Element    ${RK_OPT_REKEY_ACCOUNT}
    Wait Until Page Contains Element    ${RK_TYPE_STANDARD}    timeout=20s

Open Quantum Rekey Or Skip
    [Documentation]    Opens the quantum rekey flow, or skips saying why it is unreachable.
    ...
    ...                Quantum exists ONLY behind the unified target sheet. Routing it through
    ...                Open Rekey Option with a legacy fallback was wrong: on a build without the
    ...                sheet it fell back to the rekey-to-standard row and ran that flow instead,
    ...                then failed waiting for a quantum screen that was never coming. A case that
    ...                silently exercises the wrong flow is worse than one that skips.
    Open Rekey Target Sheet
    ${offered}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${RK_TYPE_QUANTUM}    timeout=15s
    ${why}=    Catenate
    ...    The rekey target sheet does not offer Quantum: it is gated on the
    ...    enable_quantum_accounts remote-config flag, whose built-in default is false.
    ...    Standard and Ledger are present, so this is the flag, not a stale locator.
    Skip If    not ${offered}    msg=${why}
    Click Element    ${RK_TYPE_QUANTUM}

Verify Rekey Intro Screen
    [Documentation]    The intro screen explains what rekeying does and offers the start CTA.
    [Arguments]    ${screen_locator}    ${start_locator}
    Wait Until Page Contains Element    ${screen_locator}    timeout=20s
    Page Should Contain Element    ${start_locator}
    Capture Page Screenshot

Start Rekey From Intro
    [Documentation]    Taps the intro CTA and waits for the target-selection screen.
    [Arguments]    ${start_locator}    ${target_screen_locator}
    Click Element    ${start_locator}
    Wait Until Page Contains Element    ${target_screen_locator}    timeout=20s
    Capture Page Screenshot

Verify Rekey Select Target Screen
    [Documentation]    The target picker lists the accounts this account may be rekeyed to.
    [Arguments]    ${screen_locator}
    Wait Until Page Contains Element    ${screen_locator}    timeout=20s
    Capture Page Screenshot

Leave Rekey Flow
    [Documentation]    Returns to the account home from anywhere in a rekey flow. Rekey screens are
    ...                pushed, so pop with the iOS left-edge back swipe until Home is back.
    FOR    ${i}    IN RANGE    4
        ${home}=    Run Keyword And Return Status    Page Should Contain Element    ${ACC_MORE_BUTTON}
        Return From Keyword If    ${home}
        Run Keyword And Ignore Error    Swipe    start_x=5    start_y=350    end_x=325    end_y=350    duration=500
        Sleep    1s
    END
    Run Keyword And Ignore Error    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=10s

Open Rescan Rekeyed Flow
    [Documentation]    Opens "Scan for rekeyed accounts" from the account options sheet. The result
    ...                is data-dependent: a select list, an empty state, or an error — accept any,
    ...                because a fresh wallet legitimately has nothing to discover.
    Open Rekey Option    ${RK_OPT_SCAN_REKEYED}
    ${found}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${RK_SCAN_SELECT_SCREEN}    timeout=25s
    IF    not ${found}
        ${empty}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${RK_SCAN_EMPTY}
        ${error}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${RK_SCAN_ERROR}
        Should Be True    ${empty} or ${error}
        ...    msg=Rescan produced neither a select list, an empty state, nor an error state
    END
    Capture Page Screenshot

Verify Rescan Select Controls
    [Documentation]    The select list offers select-all plus the add/skip actions.
    ...                Requires discovery to have found something; on a wallet with nothing rekeyed
    ...                to it the empty state is correct, so skip instead of failing.
    ${found}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${RK_SCAN_SELECT_SCREEN}
    Skip If    not ${found}    msg=No rekeyed accounts discovered for this wallet
    Wait Until Page Contains Element    ${RK_SCAN_SELECT_SCREEN}    timeout=20s
    Page Should Contain Element    ${RK_SCAN_SELECT_ALL}
    Page Should Contain Element    ${RK_SCAN_ADD}
    Page Should Contain Element    ${RK_SCAN_SKIP}
    Capture Page Screenshot

Skip Rescan Rekeyed
    [Documentation]    Dismisses the rescan flow via Skip and confirms Home is back.
    ...                Only reachable when discovery returned a select list — see above.
    ${found}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${RK_SCAN_SKIP}
    Skip If    not ${found}    msg=No rekeyed accounts discovered for this wallet
    Wait Until Page Contains Element    ${RK_SCAN_SKIP}    timeout=20s
    Click Element    ${RK_SCAN_SKIP}
    Leave Rekey Flow

# ── Upstream fund-free slice (REK-*) — no name overlap with the keywords above ──

Return To Account Home From Rekey
    [Documentation]    Test teardown (iOS) — the rekey/rescan screens are pushed; iOS has no back key,
    ...                so relaunch to a guaranteed clean Home (the wallet persists), dismissing the PIN
    ...                prompt if it re-appears.
    Run Keyword And Ignore Error    Terminate Application    com.algorandllc.perarn.staging
    Sleep    2s
    Run Keyword And Ignore Error    Activate Application    com.algorandllc.perarn.staging
    Sleep    3s
    Run Keyword And Ignore Error    Click Element    accessibility_id=pin_security_prompt_dont_ask_button
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=40s

Rekey To Standard Reaches Underfunded Confirm
    [Documentation]    REK-01: add a 2nd account (an eligible rekey target), open the active account's
    ...                options → account_option_rekey-to-standard → intro → start → select the target →
    ...                confirm. On a zero-balance source the fee preflight blocks it: assert the
    ...                underfunded notice + the confirm CTA is present and DISABLED. Never executes.
    Add Account To Wallet
    Open Account Options Panel
    Scroll Options Sheet Until Visible    ${REK_OPT_REKEY_TO_STANDARD}
    Click Element    ${REK_OPT_REKEY_TO_STANDARD}
    Wait Until Page Contains Element    ${REK_INTRO_START}    timeout=20s
    Click Element    ${REK_INTRO_START}
    Wait Until Page Contains Element    ${REK_TARGET_ROW_ANY}    timeout=20s
    Click Element    ${REK_TARGET_ROW_ANY}
    Wait Until Page Contains Element    ${REK_CONFIRM_CTA}    timeout=20s
    Wait Until Page Contains Element    ${REK_UNDERFUNDED_NOTICE}    timeout=15s
    ${enabled}=    Get Element Attribute    ${REK_CONFIRM_CTA}    enabled
    Should Be Equal    ${enabled}    false    Confirm CTA should be disabled on a zero-balance (underfunded) source
    Capture Page Screenshot

Rescan Rekeyed Screen Opens
    [Documentation]    REK-02: open the active account's options → account_option_scan-rekeyed → the
    ...                RescanRekeyed screen. On a fresh wallet (no rekeyed accounts) this renders the
    ...                empty state (rescan-rekeyed-empty). Fund-free, read-only.
    Open Account Options Panel
    Scroll Options Sheet Until Visible    ${REK_OPT_SCAN_REKEYED}
    Click Element    ${REK_OPT_SCAN_REKEYED}
    Wait Until Page Contains Element    ${REK_RESCAN_ANY}    timeout=20s
    Capture Page Screenshot
