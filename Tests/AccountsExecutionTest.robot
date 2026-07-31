*** Settings ***
Documentation     Accounts Tier-2 — funded TESTNET account-overview assertions (iOS). Mirrors the
...               Android AccountsExecutionTest, but reaches the funded account via a WATCH account of
...               KQB4 (full mnemonic import is walled on iOS). Read-only: verifies the funded account
...               overview renders a NON-ZERO portfolio value. No sends. Tagged testnet-exec +
...               ExcludeFromCI (needs the funded account's data + a build carrying account_portfolio /
...               portfolio_primary_value). Run with `--include testnet-exec`.
...
...               STATUS: code-complete + dry-run green; the funded/watch testIDs are verified present
...               in the Hermes bundle. BLOCKED on the build, not the test: a locally-resigned +
...               AppGroup-patched IPA built from CURRENT main CRASHES ON LAUNCH on BrowserStack
...               ("application ... is not running, possibly crashed" after Open/Activate) — current
...               main has diverged past the last resign-able build (07-28). Needs a properly-signed
...               team CI iOS build from current main. Tagged wip + ExcludeFromCI.
Library           AppiumLibrary
Resource          ../Resources/keywords/common.resource
Resource          ../Resources/keywords/funded_watch.resource
Suite Setup       Reach Funded Watch Account
Suite Teardown    Close App
Force Tags        Accounts    testnet-exec

*** Test Cases ***
PORT-01 Funded Account Shows Portfolio Value
    [Tags]    regression    testnet-exec    ExcludeFromCI    wip
    [Documentation]    On the funded (watch KQB4) account overview the portfolio headline
    ...                (account_portfolio) renders and its primary value (portfolio_primary_value) is
    ...                NON-ZERO (KQB4 holds ~1058 testnet ALGO). Read-only.
    Wait Until Element Is Visible    ${IOS_ACC_PORTFOLIO}    timeout=40s
    Wait Until Element Is Visible    ${IOS_ACC_PORTFOLIO_VALUE}    timeout=15s
    ${val}=    Get Text    ${IOS_ACC_PORTFOLIO_VALUE}
    Log    PORTFOLIO-VALUE: ${val}
    Should Match Regexp    ${val}    [1-9]    Portfolio value should be non-zero for the funded watch account (got '${val}')
    Capture Page Screenshot
