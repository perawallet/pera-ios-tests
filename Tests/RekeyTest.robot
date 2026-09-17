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
RK-01 Rekey To Standard Intro Opens From Account Options
    [Documentation]    The rekey-to-standard entry in the account options sheet opens the intro
    ...                screen explaining the operation, with a start CTA.
    [Tags]    Rekey    rekey_standard    smoke
    Open Rekey Option    ${RK_OPT_TO_STANDARD}
    Verify Rekey Intro Screen    ${RK_STD_INTRO_SCREEN}    ${RK_STD_INTRO_START}

RK-02 Rekey To Standard Intro Reaches Target Selection
    [Documentation]    Starting from the intro advances to the account picker that lists the
    ...                accounts this one may be rekeyed to.
    [Tags]    Rekey    rekey_standard    regression
    Open Rekey Option    ${RK_OPT_TO_STANDARD}
    Verify Rekey Intro Screen    ${RK_STD_INTRO_SCREEN}    ${RK_STD_INTRO_START}
    Start Rekey From Intro    ${RK_STD_INTRO_START}    ${RK_STD_SELECT_TARGET_SCREEN}
    Verify Rekey Select Target Screen    ${RK_STD_SELECT_TARGET_SCREEN}

# ─── Rekey to shared (multisig) ───────────────────────────────────────────────

RK-03 Rekey To Shared Intro Opens From Account Options
    [Documentation]    The rekey-to-shared entry opens its own intro screen. Only offered when the
    ...                wallet has at least one shared (multisig) account.
    [Tags]    Rekey    rekey_shared    regression
    Open Rekey Option    ${RK_OPT_TO_SHARED}
    Verify Rekey Intro Screen    ${RK_SHR_INTRO_SCREEN}    ${RK_SHR_INTRO_START}

RK-04 Rekey To Shared Intro Reaches Target Selection
    [Documentation]    Starting the shared rekey advances to the shared-account picker.
    [Tags]    Rekey    rekey_shared    regression
    Open Rekey Option    ${RK_OPT_TO_SHARED}
    Verify Rekey Intro Screen    ${RK_SHR_INTRO_SCREEN}    ${RK_SHR_INTRO_START}
    Start Rekey From Intro    ${RK_SHR_INTRO_START}    ${RK_SHR_SELECT_TARGET_SCREEN}
    Verify Rekey Select Target Screen    ${RK_SHR_SELECT_TARGET_SCREEN}

# ─── Rescan rekeyed accounts ──────────────────────────────────────────────────

RK-05 Rescan Rekeyed Opens From Account Options
    [Documentation]    "Scan for rekeyed accounts" queries the chain for accounts rekeyed to this
    ...                one. On a fresh wallet the empty state is the correct outcome, so the
    ...                keyword accepts select-list / empty / error rather than asserting one.
    [Tags]    Rekey    rescan    smoke
    Open Rescan Rekeyed Flow

RK-06 Rescan Select List Offers Select All Add And Skip
    [Documentation]    When discovery returns accounts, the select list must offer select-all plus
    ...                the add and skip actions. Needs an account that something is rekeyed to.
    [Tags]    Rekey    rescan    regression    mnemonic
    Open Rescan Rekeyed Flow
    Verify Rescan Select Controls

RK-11 Rekey Target Sheet Offers The Available Targets
    [Documentation]    The unified rekey entry (PERA-4971, app 2026-08-25) opens a target-type
    ...                sheet. Standard and Ledger are always offered; Quantum only when
    ...                enable_quantum_accounts is on. Skips on a build that still shows the old
    ...                per-target rows, naming that as the reason.
    [Tags]    rekey    regression    p1    severity:major    reliability:stable
    Open Rekey Target Sheet
    Page Should Contain Element    ${RK_TYPE_STANDARD}
    Page Should Contain Element    ${RK_TYPE_LEDGER}
    Leave Rekey Flow

RK-12 Rekey To Quantum Intro Opens From The Target Sheet
    [Documentation]    Choosing Quantum on the target sheet opens its intro. Quantum rekey landed
    ...                2026-09-01 and is gated on enable_quantum_accounts, so this skips —
    ...                explicitly — on an older build or with the flag off.
    [Tags]    rekey    quantum    regression    p1    severity:major    reliability:stable
    Open Rekey Option    ${RK_OPT_TO_STANDARD}    ${RK_TYPE_QUANTUM}
    Wait Until Page Contains Element    ${RK_QTM_INTRO_START}    timeout=20s
    Leave Rekey Flow

RK-13 Rekey To Quantum Reaches Target Selection
    [Documentation]    Starting from the quantum intro reaches its target-selection screen.
    [Tags]    rekey    quantum    regression    p1    severity:major    reliability:stable
    Open Rekey Option    ${RK_OPT_TO_STANDARD}    ${RK_TYPE_QUANTUM}
    Wait Until Page Contains Element    ${RK_QTM_INTRO_START}    timeout=20s
    Click Element    ${RK_QTM_INTRO_START}
    Wait Until Page Contains Element    ${RK_QTM_SELECT_TARGET_SCREEN}    timeout=20s
    Leave Rekey Flow

RK-14 Rekey To Quantum Is Blocked On An Underfunded Source
    [Documentation]    The source pays the rekey fee, so a zero-balance source must be stopped at
    ...                the confirm screen — the same guard as rekey-to-standard, asserted on the
    ...                quantum flow because it is the newest and least exercised path.
    [Tags]    rekey    quantum    regression    p1    severity:blocker    reliability:stable
    Open Rekey Option    ${RK_OPT_TO_STANDARD}    ${RK_TYPE_QUANTUM}
    Wait Until Page Contains Element    ${RK_QTM_INTRO_START}    timeout=20s
    Click Element    ${RK_QTM_INTRO_START}
    Wait Until Page Contains Element    ${RK_TARGET_ROW_ANY}    timeout=20s
    Click Element    ${RK_TARGET_ROW_ANY}
    Wait Until Page Contains Element    ${RK_QTM_CONFIRM_CTA}    timeout=20s
    Wait Until Page Contains Element    ${RK_QTM_UNDERFUNDED_NOTICE}    timeout=15s
    ${enabled}=    Get Element Attribute    ${RK_QTM_CONFIRM_CTA}    enabled
    Should Be Equal    ${enabled}    false
    ...    msg=Quantum confirm CTA must be disabled on a zero-balance source — the source pays the fee.
    Leave Rekey Flow
