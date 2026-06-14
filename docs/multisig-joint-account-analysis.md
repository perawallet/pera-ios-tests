# Multisig / Joint Account / Shared Account — Feature Analysis & QA Test Plan

> Analysed: 2026-06-14  
> Source: pera-react-native app code deep-read  
> Purpose: QA test planning and automation roadmap

---

## 1. Feature Identity — One Feature, Three Names

| Context | Term Used |
|--------|-----------|
| Internal code / types | `multisig`, `MultiSig` |
| User-facing UI | "Shared Account" |
| Backend API / Analytics | `joint_account`, `jointAccount` |

**They are 100% the same feature.** The app uses all three terms depending on context.

---

## 2. What It Is

An Algorand **M-of-N threshold account**. You define a group of up to 16 participant addresses and a threshold (e.g. "2 of 3"). The shared account address is **deterministically derived** from participants + threshold + version number. No single participant can transact alone — the required number of co-signers must collect signatures before the transaction is broadcast.

### Core Data Model

```
MultiSigDetails {
  threshold: number     // M — how many signatures required
  addresses: string[]  // N — all participant addresses
  version: number      // Always 1 today
}

AccountType: 'algo25' | 'hdWallet' | 'hardware' | 'multisig' | 'watch'
```

**Key file:** `packages/accounts/src/models/accounts.ts`

---

## 3. All Screens, Routes & TestIDs

### Creation Flow
| Screen | Route | Key TestIDs |
|--------|-------|-------------|
| Introduction dialog | — | `multisig_introduction_dialog`, `multisig_introduction_continue_button`, `multisig_introduction_bullet_{index}` |
| Before-you-create warnings | — | `before_create_proceed_button`, `before_create_go_back_button`, `before_create_learn_more_button` |
| Add participants | `CreateMultisigScreen` | `create_multisig_continue_button`, `add_participant_button`, `participant_item_{i}_{addr}`, `participant_edit_{i}_{addr}`, `participant_remove_{i}_{addr}` |
| Edit participant | `EditParticipantScreen` | `participant_edit_{i}_{addr}` |
| Set threshold | `SetThresholdScreen` | `threshold_decrement_button`, `threshold_value`, `threshold_increment_button`, `set_threshold_continue_button`, `participant_count_value` |
| Name account | `NameMultisigScreen` | standard name input + finish |

### Import Flow
| Screen | Route | Key TestIDs |
|--------|-------|-------------|
| Import by QR / address | `ImportSharedAccountScreen` | `import-shared-account-screen`, `import-shared-account-address`, `import-shared-account-add-button`, `import-shared-account-ignore-button`, `import-shared-account-retry`, `import-participant-row-{addr}` |
| Inbox invitation | Inbox item | `multisig_invitation_inbox_item` |

### Signing Flow
| Screen / Component | Key TestIDs |
|-------------------|-------------|
| Pending signatures sheet | `pending_signatures_sign_button`, `pending_signatures_cancel_button`, `pending_signatures_close_for_now_button`, `pending_signatures_close_button` |
| Status badges | `pending_signatures_signed_count_badge`, `pending_signatures_time_remaining_badge` |
| Status banners | `pending_signatures_failure_banner`, `pending_signatures_success_banner`, `pending_signatures_submitting_banner`, `pending_signatures_loading_indicator` |
| Per-signer rows | `signer_status_item_{addr}`, `signer_status_action_{addr}`, `signer_status_icon_{status}_{addr}` |
| Cancel confirm | `cancel_transaction_confirm_sheet` |

### Decline / Export
| Component | Key TestIDs |
|-----------|-------------|
| Decline confirm sheet | `multisig_decline_confirm_sheet` |
| Export / share QR | `ExportShareAccountContent` (no single testID — sheet) |

---

## 4. User Journey Map

| # | Journey | Entry Point |
|---|---------|-------------|
| 1 | Create a brand-new shared account | Add Account → "Create Shared Account" |
| 2 | Import an existing shared account via QR | Add Account → "Import Shared Account" → scan |
| 3 | Accept inbox invitation to join a shared account | Messages tab → inbox item → Add |
| 4 | Sign a pending co-sign transaction request | Push notification or inbox → sign |
| 5 | Decline / cancel a pending transaction | Pending signatures sheet → Cancel |
| 6 | "Close for now" a sign request | Pending signatures sheet → Close for now |
| 7 | Rekey a regular account to be controlled by shared account | Advanced — Rekey flow |

---

## 5. Hard Constraints & Limitations

### Participant Rules
- Minimum 2 participants required to create
- Maximum 16 participants
- **Cannot add a multisig/shared account as participant** (`ParticipantIsMultisigError`)
- **Cannot add a watch account as participant** (`ParticipantIsWatchError`)
- Threshold must be ≥ 1 and ≤ participant count (`ThresholdExceedsParticipantsError`)

### Signing Rules
- If user has no local participant keys → account is **"unsignable"** ("No Auth" badge)
- Unsignable accounts cannot sign requests — blocked at the UI level
- Hardware (Ledger) participants require per-row hardware sign action
- Cannot sign arbitrary data (ARC-60 not supported for multisig)

### Structural Rules
- Account address is fixed at creation — no editing threshold or participants after creation
- Version byte is always 1 (no upgrades today)
- Direct Send from a shared account is not available — must be proposed via a participant

---

## 6. Complete QA Test Case List

### GROUP A — Creation Flow

| ID | Test Case | Steps | Expected Result | Automatable |
|----|-----------|-------|-----------------|-------------|
| A-01 | Happy path — create 2-of-2 | Add 2 valid addresses → threshold=2 → name → finish | Account on home with Shared badge | ✅ |
| A-02 | Happy path — create 2-of-3 | Add 3 valid addresses → threshold=2 → name → finish | Account created, correct address derived | ✅ |
| A-03 | Introduction dialog shown first time | Navigate to Create Shared Account | `multisig_introduction_dialog` visible | ✅ |
| A-04 | Dismiss introduction dialog | Tap `multisig_introduction_continue_button` | Dialog dismissed, creation screen visible | ✅ |
| A-05 | Before-you-create: Go Back | Tap `before_create_go_back_button` | Returns to previous screen | ✅ |
| A-06 | Before-you-create: Proceed | Tap `before_create_proceed_button` | Proceeds to add participants | ✅ |
| A-07 | Add participant — invalid address | Enter non-Algorand string | Error shown, not added | ✅ |
| A-08 | Cannot add watch account as participant | Enter watch-only account address | Error: "Cannot add a watch account as a participant" | ✅ |
| A-09 | Cannot add shared account as participant | Enter another shared account address | Error: "Cannot add a shared account as a participant" | ✅ |
| A-10 | Remove a participant | Add 3 → click `participant_remove_2_{addr}` | List shows 2 participants | ✅ |
| A-11 | Edit participant name | Click `participant_edit_0_{addr}` → change name | Name updated in list | ✅ |
| A-12 | Continue disabled with only 1 participant | Add 1 participant only | `create_multisig_continue_button` disabled | ✅ |
| A-13 | Max 16 participants enforced | Add 16 participants | `add_participant_button` disabled | ✅ |
| A-14 | Default threshold = total participants | Add 3 → go to threshold screen | `threshold_value` shows 3 | ✅ |
| A-15 | Threshold cannot exceed participant count | Add 2 → try increment threshold above 2 | Increment button disabled at N | ✅ |
| A-16 | Threshold minimum is 1 | Threshold at 1 → try decrement | Decrement button disabled | ✅ |
| A-17 | Custom name persists on home screen | Name account "Family Vault" | Account card shows "Family Vault" | ✅ |
| A-18 | Default name is "Shared Account" | Skip naming / use default | Account shows "Shared Account" | ✅ |

### GROUP B — Import Flow

| ID | Test Case | Steps | Expected Result | Automatable |
|----|-----------|-------|-----------------|-------------|
| B-01 | Import via valid shared account address | Enter/scan valid testnet shared address | Participant list shown, Add/Ignore visible | ✅ |
| B-02 | Import — tap Add | After valid scan → `import-shared-account-add-button` | Proceeds to naming screen | ✅ |
| B-03 | Import — tap Ignore | After valid scan → `import-shared-account-ignore-button` | Returns to home, account NOT added | ✅ |
| B-04 | Import — invalid/unknown address | Enter invalid address | Error state, retry option shown | ✅ |
| B-05 | Import via deeplink | Open `perawallet://app/shared-account-import/?address=X` | ImportSharedAccountScreen pre-filled | ✅ |
| B-06 | Accept inbox invitation | Tap `multisig_invitation_inbox_item` → Add | Account added via invite | ✅ |
| B-07 | Decline inbox invitation | Tap `multisig_invitation_inbox_item` → Ignore | Item dismissed, account not added | ✅ |
| B-08 | Participants listed correctly on import screen | Valid import → review screen | `import-participant-row-{addr}` shows all co-signers | ✅ |

### GROUP C — Signing Flow

| ID | Test Case | Steps | Expected Result | Automatable |
|----|-----------|-------|-----------------|-------------|
| C-01 | Sign pending transaction (local key) | Open sign request → Sign | Signed, status updates | ⚡ Needs pre-loaded request |
| C-02 | Signer status icons correct per row | Open sign request | Each `signer_status_icon_{status}_{addr}` correct | ✅ (with fixture) |
| C-03 | Cancel / decline a transaction | `pending_signatures_cancel_button` → confirm | Marked declined, removed from inbox | ✅ |
| C-04 | Close for now | `pending_signatures_close_for_now_button` | Sheet closed, request still pending | ✅ |
| C-05 | Submitting banner visible during broadcast | Tap sign | `pending_signatures_submitting_banner` visible | ⚡ Timing-sensitive |
| C-06 | Success banner after confirmed on-chain | Transaction confirmed | `pending_signatures_success_banner` visible | ⚡ Real tx needed |
| C-07 | Failure banner after rejection | Transaction rejected | `pending_signatures_failure_banner` visible | ⚡ |
| C-08 | Unsignable account — sign request blocked | No local key in multisig, receives request | Blocked UI, "No Auth" indicator | ✅ |
| C-09 | Hardware participant — per-row Sign button | Ledger participant in shared account | Per-row `signer_status_action_{addr}` visible | ❌ Hardware only |
| C-10 | Time remaining badge updates | Open near-expiry sign request | `pending_signatures_time_remaining_badge` shows countdown | ⚡ |

### GROUP D — Constraints & Error States

| ID | Test Case | Steps | Expected Result | Automatable |
|----|-----------|-------|-----------------|-------------|
| D-01 | Unsignable multisig shows "No Auth" badge | Import shared account, not a participant | "No Auth" badge on account card | ✅ |
| D-02 | Cannot send directly from shared account | Tap send on shared account | Send disabled or shows guidance to use participant | ✅ |
| D-03 | Rekeyed-to-shared account shows correct badge | Account rekeyed to shared | Shows "Rekeyed (Shared)" indicator | ✅ |
| D-04 | Cannot rekey a shared account itself | Open shared account options | Rekey option absent/disabled | ✅ |
| D-05 | Network mismatch on sign request | Sign request for wrong network | Error or mismatch warning shown | ⚡ |

### GROUP E — Account Management

| ID | Test Case | Steps | Expected Result | Automatable |
|----|-----------|-------|-----------------|-------------|
| E-01 | Shared account visible on home screen | After creation | Account card with "Shared" badge | ✅ |
| E-02 | Info card shows correct M-of-N | Tap shared account | threshold: M of N displayed | ✅ |
| E-03 | Info card lists all participants | Tap shared account | All participant addresses shown | ✅ |
| E-04 | Export / share QR for shared account | Open account → Export | QR code displayed | ✅ |
| E-05 | Remove shared account from wallet | Delete account | Account removed from home | ✅ |

### GROUP F — Real-World Edge Cases

| ID | Test Case | Why It Matters | Automatable |
|----|-----------|----------------|-------------|
| F-01 | Same address added twice as participant | Accidental duplicate — should error | ✅ |
| F-02 | Threshold=1 with many participants (1-of-8) | Very permissive — valid but edge case UX | ✅ |
| F-03 | All participants are the same user's accounts | Self-multisig for extra security | ✅ |
| F-04 | Import shared account you already own | Duplicate — should not add twice | ✅ |
| F-05 | Import shared account where user is NOT a participant | Watch-only scenario — should still import | ✅ |
| F-06 | Create shared account then immediately try to send | Send not available — correct guidance shown | ✅ |
| F-07 | Co-signer declines — proposer sees state change | Collaborative decline path | ⚡ Needs 2 devices |
| F-08 | Sign request received while app backgrounded | Push notification → tap → correct screen | ⚡ Push notification |
| F-09 | Session expires mid-signing flow | Token refresh / error handling | ⚡ |
| F-10 | Backend error during shared account creation | Network failure during API call | ⚡ |

---

## 7. Automation Priority

| Priority | Groups | Count | Reason |
|----------|--------|-------|--------|
| 🔴 P1 — Start here | A (Creation), B (Import), D (Constraints), E (Management) | ~30 tests | Full testID coverage, deterministic, no external state needed |
| 🟡 P2 — Next sprint | F (Edge cases — F-01 to F-06) | ~6 tests | Need specific wallet state or test addresses |
| 🟠 P3 — With fixture support | C (Signing — C-01 to C-08) | ~6 tests | Need pre-loaded sign request from API |
| 🔵 P4 — Manual only | C-09 (Hardware), F-07 to F-10 | ~5 tests | Hardware device, 2-device, push notification |

---

## 8. What Is Needed to Start Automation

### For P1 (Creation + Import + Constraints) — BLOCKED ON:

1. **Two or more valid Algorand testnet addresses** to use as participants when creating a shared account in tests. These do not need mnemonics — just valid base32 Algorand addresses. Ideally 3-4 addresses so we can test various M-of-N combinations.

2. **A pre-existing shared account address on testnet** (already created, backend knows about it) for import flow tests (B-01 to B-05). The backend `/v1/joint-accounts/{address}` must return valid data for this address.

3. **Confirmation of which network** the BrowserStack IPA targets — Testnet or Mainnet — so test data matches.

### For P2 (Edge Cases) — BLOCKED ON:

4. A watch-only account address to test "cannot add watch account as participant" (A-08).
5. Confirmation of the existing multisig participant address if available in `test_data/` already.

### For P3 (Signing) — BLOCKED ON:

6. **A wallet mnemonic where the recovered account IS a participant** in a known shared account.
7. **A way to create a pending sign request** — either a test API endpoint, a second test wallet that can propose, or a pre-seeded fixture.

### Already Available (No Input Needed):
- BrowserStack IPA (`bs://2777f088beabb5bbe23dfe69d401b93057edc5fd`)
- BrowserStack credentials (in memory)
- Existing test framework + keywords + IOSSlowType.py
- All testIDs confirmed from app source code

---

## 9. Existing Integration Tests in App Code (Reference)

These are Jest-level tests, not E2E — useful for understanding expected behaviour:

| File | What it covers |
|------|----------------|
| `__integration__/multisig-import-flow.test.tsx` | Import by QR code flow |
| `__integration__/sign-multisig.test.tsx` | Signing through review UI |
| `__integration__/sign-review-multisig-unsignable.test.tsx` | Unsignable account error handling |
| `__integration__/rekey-to-shared.test.tsx` | Rekey to multisig flow |
| `modules/multisig/__tests__/multisig-creation-flow.integration.spec.ts` | Full creation flow |

---

## 10. Navigation Entry Points

| How to reach | Path |
|-------------|------|
| Create new | Home → Account menu → Add Account → Create Shared Account |
| Import via QR | Home → Account menu → Add Account → Import Shared Account |
| Import via deeplink | `perawallet://app/shared-account-import/?address=X` |
| Import via inbox | Messages tab → multisig_invitation_inbox_item → Add |
| Sign request | Push notification or Messages inbox → pending sign request |
