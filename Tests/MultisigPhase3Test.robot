*** Settings ***
Resource            ../Resources/keywords/multisig.resource

Suite Setup         Setup Multisig Phase3 Test Suite
Suite Teardown      Close Application
Test Teardown       Navigate Back To Home


*** Test Cases ***
# ═══════════════════════════════════════════════════════════════════════════════
# GROUP D — Constraint Tests (Phase 3)
# ═══════════════════════════════════════════════════════════════════════════════

[RN_Automation] D-04 Shared account exposes only Rekey-to-Shared not standard rekey
    [Documentation]    For a shared account where the wallet holds a signer (canSign=true),
    ...                standard rekey options (Ledger/Standard) are absent from account
    ...                options — only 'Rekey to Shared Account' is available.
    [Tags]    multisig    constraints    p1    severity:blocker    reliability:stable
    No Standard Rekey Options For Shared Account Test

# ═══════════════════════════════════════════════════════════════════════════════
# GROUP F — Creation Edge Case Tests (Phase 3)
# ═══════════════════════════════════════════════════════════════════════════════

[RN_Automation] F-01 Same participant address added twice is accepted
    [Documentation]    Adding the same Algorand address twice to a shared account creation
    ...                is intentionally allowed — Algorand multisig treats slots as ordered,
    ...                so [A, A, B] is a valid composition. Both rows appear in the
    ...                participant list and the Continue button is enabled.
    [Tags]    multisig    creation    p1    severity:major    reliability:stable
    Duplicate Participant Accepted Test

[RN_Automation] F-02 Create shared account with threshold 1 of 8 participants
    [Documentation]    A shared account with 8 participant slots and threshold 1 (1-of-8)
    ...                can be created successfully end-to-end through the full creation
    ...                flow — no validation blocks low thresholds with many participants.
    [Tags]    multisig    creation    p1    severity:major    reliability:stable
    Create Shared Account 1 Of 8 Test
