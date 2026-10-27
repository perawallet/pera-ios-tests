*** Settings ***
Documentation       Rekey — iOS. Mirrors the Android Rekey suite. Fund-free slice of the rekey module
...                 (previously ZERO coverage): the rekey-to-standard flow reaches the confirm screen and
...                 correctly shows the underfunded/blocked state on a zero-balance source (executing a
...                 rekey needs an on-chain fee → funded, out of scope), and the rescan-rekeyed screen
...                 opens. One fresh wallet; REK-01 adds a 2nd account as the rekey target. No app change.
...
...                 SPLIT: a full run exceeded the one-hour pabot process timeout that
...                 browserstack-sdk enforces, so the case in flight was SIGTERMed and every
...                 case after it reported a fatal error whatever its real state.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/accounts.resource
Resource            ../Resources/keywords/rekey.resource

Suite Setup         Open Test Application
Suite Teardown      Close App
Test Teardown       Return To Account Home From Rekey

Force Tags          Rekey


*** Test Cases ***
RK-07 Rescan Can Be Skipped
    [Documentation]    Skip dismisses the rescan flow without adding anything and returns Home.
    [Tags]    Rekey    rescan    regression    mnemonic
    Open Rescan Rekeyed Flow
    Skip Rescan Rekeyed

# ─── Rekey to ledger (hardware) ───────────────────────────────────────────────

RK-08 Rekey To Ledger Intro Opens From Account Options
    [Documentation]    The ledger destination opens its intro screen. Advancing past it needs a
    ...                paired Ledger over BLE, so this stops at the intro and the rest is excluded.
    [Tags]    Rekey    rekey_ledger    ExcludeFromCI    needs-ledger
    Open Rekey Option    ${RK_OPT_TO_LEDGER}
    Verify Rekey Intro Screen    ${RK_LDG_INTRO_SCREEN}    ${RK_LDG_INTRO_START}

# ─── Funded: confirm + success ────────────────────────────────────────────────

RK-09 Rekey To Standard Reaches Confirmation
    [Documentation]    Selecting a target reaches the confirmation screen with its CTA. Needs a
    ...                funded account (the rekey pays a fee) and a second account to rekey to.
    ...                ExcludeFromCI: the CI wallet is a single unfunded account, so the target
    ...                picker is empty and the fee-bearing confirm can't be reached — funded
    ...                execution tier only (cf. REK-01, which asserts the underfunded guard).
    [Tags]    Rekey    rekey_standard    critical    mnemonic    ExcludeFromCI    needs-funded
    Open Rekey Option    ${RK_OPT_TO_STANDARD}
    Start Rekey From Intro    ${RK_STD_INTRO_START}    ${RK_STD_SELECT_TARGET_SCREEN}
    Click Element    ${RK_TARGET_ROW_ANY}
    Wait Until Page Contains Element    ${RK_STD_CONFIRM_SCREEN}    timeout=20s
    Page Should Contain Element    ${RK_STD_CONFIRM_CTA}
    Capture Page Screenshot

RK-10 Undo Rekey Confirmation Opens For A Rekeyed Account
    [Documentation]    A rekeyed account offers undo-rekey from its info card; the confirmation
    ...                screen carries the CTA. Needs an account that is already rekeyed.
    ...                ExcludeFromCI: needs a pre-rekeyed account (import via
    ...                MNEMONIC_24_REKEYED_ACCOUNT) AND still needs its own navigation authored — the
    ...                body only waits for the undo-confirm screen without opening it.
    [Tags]    Rekey    undo_rekey    critical    mnemonic    ExcludeFromCI    wip
    Wait Until Page Contains Element    ${RK_UNDO_CONFIRM_SCREEN}    timeout=20s
    Page Should Contain Element    ${RK_UNDO_CONFIRM_CTA}
    Capture Page Screenshot

# ─── Upstream fund-free slice ─────────────────────────────────────────────────

REK-01 Rekey To Standard Reaches Underfunded Confirm
    [Tags]    regression    rekey    p1    severity:blocker    reliability:stable
    Rekey To Standard Reaches Underfunded Confirm

REK-02 Rescan Rekeyed Screen Opens
    [Tags]    regression    rekey    p1    severity:blocker    reliability:stable
    Rescan Rekeyed Screen Opens
