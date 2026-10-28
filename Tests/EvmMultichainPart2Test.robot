*** Settings ***
Documentation       EVM / multichain Part 2 — iOS. Account-state cases that need a non-HD account:
...                 a watch (view-only) account's network behaviour, and an Algo25 account's
...                 "other networks unavailable" note + Learn More → account-type info. Fund-free,
...                 no mnemonic (Algo25 is created on-device — an iOS-only AddAccount option). The
...                 chain kill-switch is remote-config-gated and deferred.
...
...                 Each case starts from a fresh Welcome (Test Setup) and builds its own account
...                 state. PARKED (ExcludeFromCI + wip + reliability:unverified): dry-run clean but
...                 NOT device-verified — un-park after a green run on a clean multichain build.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/accounts.resource
Resource            ../Resources/keywords/onboarding.resource
Resource            ../Resources/keywords/evm.resource
Resource            ../Resources/locators/evm.resource

Test Setup          Open Test Application For Onboarding
Test Teardown       Close app

Force Tags          Evm    Multichain    ExcludeFromCI    wip


*** Test Cases ***
EVM-07 Watch Account Offers No Ethereum And No Key Actions
    [Documentation]    A watch (view-only) account lists only Algorand with copy, offers no Ethereum
    ...                to add, and shows no passphrase or rekey actions — it holds no key.
    [Tags]    regression    evm    watch    p1    severity:major    reliability:unverified
    Create a watch an wallet to recover the account
    accounts.Open Account Options Panel
    Page Should Contain Element    ${EVM_NET_ALGO_COPY}
    Page Should Not Contain Element    ${EVM_NET_ETH_ROW}
    Page Should Not Contain Element    ${ACC_OPT_VIEW_PASSPHRASE}
    Page Should Not Contain Element    ${EVM_OPT_REKEY}

EVM-08 Algo25 Account Shows Networks Unreachable Note And Info
    [Documentation]    An Algo25 account's Networks section says other networks are unavailable and
    ...                offers Learn More, which opens the account-type info sheet; no Ethereum row.
    [Tags]    regression    evm    algo25    p1    severity:major    reliability:unverified
    Create Algo25 Account For Existing User
    accounts.Open Account Options Panel
    Wait Until Page Contains Element    ${EVM_UNREACHABLE_NOTE}    timeout=30s
    Page Should Not Contain Element    ${EVM_NET_ETH_ROW}
    Click Element    ${EVM_UNREACHABLE_LEARN_MORE}
    Wait Until Page Contains Element    ${EVM_TYPE_INFO_LEARN_MORE}    timeout=15s
