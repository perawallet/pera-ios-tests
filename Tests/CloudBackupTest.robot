*** Settings ***
Documentation       Cloud Backup - PERA-5849 (iOS).
...
...                 The store-key and wrong-answer cases are ALSO parked here, for an
...                 Android-proven product reason rather than an iOS one: a CORRECT quiz answer
...                 calls registerBackup, which needs a deviceId from POST /api/v3/devices, and
...                 that returns 401 on any build without BACKEND_API_KEY. The flow then never
...                 leaves the verify screen, so everything downstream of registration is
...                 unreachable. Same blocker as shared-account creation.
...
...                 The SECOND of the two features called "backup", and the one that can actually
...                 be automated. Confirmed with product (2026-10-07): the red "You need to backup
...                 the recovery passphrase" banner is a DIFFERENT feature, shown only when an
...                 account holds funds and has never been through passphrase confirmation. Cloud
...                 Backup is independent of funding entirely.
...
...                 Gated on enable_cloud_backup, which defaults off and cannot be set from a test
...                 via Firebase. The suite turns it on through the on-device override screen - see
...                 FeatureFlagsTest, which proves that path separately so a failure here is never
...                 ambiguous about whether the flag was the problem.
...
...                 Fund-free throughout, so unlike the passphrase-reminder suite nothing here is
...                 parked. The encryption passphrase this flow generates belongs to a throwaway
...                 wallet the suite creates, which is why reading it is acceptable where reading a
...                 funded account's recovery phrase is not.
...
...                 Chained: the flow is a wizard and each case continues where the last stopped.

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/cloud_backup.resource
Resource            ../Resources/locators/cloud_backup.resource

Suite Setup         common.Open Test Application
Suite Teardown      common.Close app


*** Test Cases ***
CB-01 Cloud Backup Is Reachable Once The Flag Is Enabled
    [Documentation]    The whole suite rests on this: the Settings row renders only when
    ...                enable_cloud_backup is on, so this case also proves the override actually
    ...                took effect rather than merely being toggled.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable
    Enable Cloud Backup And Open It
    Page Should Contain Element    ${CB_INTRO_STEPS}

CB-02 Intro Continues To The Set-Up Or Restore Choice
    [Documentation]    Both routes must be offered - a build that lost the restore entry would
    ...                strand anyone with an existing backup.
    [Tags]    CloudBackup    p1    severity:major    reliability:stable
    common.Robust Tap    ${CB_INTRO_CONTINUE}    ${CB_SETUP_OPTION}
    Wait Until Page Contains Element    ${CB_SCREEN}    timeout=20s
    Page Should Contain Element    ${CB_SETUP_OPTION}
    Page Should Contain Element    ${CB_RESTORE_OPTION}

CB-03 Set Up Generates An Encryption Passphrase
    [Documentation]    The count is the point. A grid that renders a screen but no words, or a
    ...                truncated key, leaves a backup that can never be restored - and would pass
    ...                any existence-only check.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable
    common.Robust Tap    ${CB_SETUP_OPTION}    ${CB_SETUP_PROCEED}    timeout=30s
    Wait Until Page Contains Element    ${CB_SETUP_SCREEN}    timeout=30s
    ${n}=    Count Passphrase Words
    Should Be True
    ...    ${n} >= 12
    ...    msg=The Cloud Backup encryption passphrase rendered ${n} words. A partial key cannot decrypt a backup, so the backup it protects would be unrecoverable.

CB-04 Every Encryption Passphrase Word Is Readable
    [Documentation]    Guards the exposure trap: the id sits on the grid CELL, whose own text is
    ...                empty, and the word is a child TextView. If an id is ever moved onto the
    ...                word's PWText, getTestProps overwrites it on Android content-desc and every
    ...                cell reads back blank while the screen still looks perfectly correct.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable
    @{words}=    Collect Cloud Backup Passphrase
    Set Suite Variable    @{CB_PASSPHRASE}    @{words}
    FOR    ${w}    IN    @{words}
        Should Not Be Empty    ${w}    msg=A passphrase cell rendered no text.
        Should Match Regexp
        ...    ${w}
        ...    ^[a-zA-Z]+$
        ...    msg=Passphrase word "${w}" is not alphabetic - the cell is exposing an id or a position number instead of the word.
    END

CB-05 Proceed Requires Acknowledging The Passphrase Was Saved
    [Documentation]    The checkbox is the user's statement that they wrote the key down. A build
    ...                that let Proceed through without it would move people past the only copy of
    ...                a key they cannot otherwise recover.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable
    ${enabled}=    Get Element Attribute    ${CB_SETUP_PROCEED}    enabled
    Should Be Equal
    ...    ${enabled}
    ...    false
    ...    msg=Proceed was enabled before the "I saved it" checkbox was ticked, so a user can pass the encryption key screen without ever confirming they kept it.

CB-06 Acknowledging Enables Proceed And Reaches The Verify Quiz
    [Tags]    CloudBackup    p1    severity:major    reliability:stable
    # The checkbox sits near the bottom of a scrollable screen and is not in the tree until
    # scrolled in on a shorter viewport - CB-06 failed on device with "not present at all" while
    # the same element was plainly there on a taller emulator screen.
    common.Scroll Until Element Present    ${CB_SETUP_CHECKBOX}
    common.Robust Tap    ${CB_SETUP_CHECKBOX}    ${CB_SETUP_PROCEED}
    ${enabled}=    Get Element Attribute    ${CB_SETUP_PROCEED}    enabled
    Should Be Equal    ${enabled}    true
    ...    msg=Proceed stayed disabled after the acknowledgement checkbox was ticked.
    common.Robust Tap    ${CB_SETUP_PROCEED}    ${CB_VERIFY_SCREEN}    timeout=20s
    Wait Until Page Contains Element    ${CB_VERIFY_SCREEN}    timeout=20s

CB-07 Verify Quiz Offers Word Challenges
    [Tags]    CloudBackup    p2    severity:major    reliability:stable
    @{items}=    Get WebElements    ${CB_VERIFY_ITEM_ANY}
    ${n}=    Get Length    ${items}
    Should Be True
    ...    ${n} > 0
    ...    msg=The verify screen rendered no items, so the encryption key is accepted without the user ever confirming they have it.

CB-08 Answering Every Word Correctly Is Accepted
    [Documentation]    Answers from the passphrase the app itself displayed, so this asserts the
    ...                quiz accepts the REAL key rather than merely that taps land.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable
    # Assert the BEFORE state too. Without it, "enabled after answering" passes on a build whose
    # gating was removed entirely - the button would simply always be enabled and the quiz would
    # wave everyone through. The app gates it today (isDisabled={!isFilled || isRegistering}); this
    # is what notices if that stops being true.
    ${before}=    Get Element Attribute    ${CB_VERIFY_PROCEED}    enabled
    Should Be Equal
    ...    ${before}
    ...    false
    ...    msg=The verify Proceed button was enabled before any quiz item was answered, so the encryption-key check can be skipped entirely.
    Answer Cloud Backup Verify Quiz    @{CB_PASSPHRASE}
    ${enabled}=    Get Element Attribute    ${CB_VERIFY_PROCEED}    enabled
    Should Be Equal
    ...    ${enabled}
    ...    true
    ...    msg=The verify step stayed blocked after every word was answered from the passphrase the app displayed itself.

CB-09 A Wrong Word Is Rejected On Submit
    [Documentation]    The half CB-08 cannot prove. CB-08 shows the quiz ACCEPTS the real key;
    ...                only this shows it REJECTS anything else. Without it the quiz could accept
    ...                any tap and both the positive case and the feature would still look
    ...                correct, while the user never confirms they hold the key that decrypts
    ...                their backup.
    ...
    ...                Asserted on SUBMIT, not on button state. isFilled means "every item has an
    ...                answer", not "every answer is right", so Proceed is legitimately enabled
    ...                with a wrong word selected - an earlier version of this case asserted the
    ...                button and failed against correct app behaviour. Correctness is checked when
    ...                Proceed is pressed: the app shows "Incorrect selection. Please try again."
    ...                and stays on the verify screen.
    ...
    ...                Fills the whole quiz fresh with ONE wrong word rather than replacing an
    ...                already-correct selection: selection state is a STYLE only, so a replacement
    ...                that silently failed would be indistinguishable from the app accepting a
    ...                wrong answer. That ambiguity is exactly what bit the Android run on alpha.2.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable
    ${wrong}=    Answer Cloud Backup Verify Quiz With One Wrong Word    0    @{CB_PASSPHRASE}
    common.Robust Tap    ${CB_VERIFY_PROCEED}    ${CB_VERIFY_SCREEN}    timeout=10s
    Sleep    2s
    # Two assertions, and the toast is the positive one. "Still on the verify screen" alone also
    # describes a submit that never fired at all, which is how this case passed on a build where
    # registration could not succeed and the flow was physically incapable of leaving verify.
    ${rejected}=    common.Element Is Present    ${CB_VERIFY_WRONG_TOAST}    probe_timeout=5
    Should Be True
    ...    ${rejected}
    ...    msg=Submitting a WRONG word ("${wrong}") produced no "Incorrect selection" feedback, so the quiz did not refuse it.
    Page Should Contain Element
    ...    ${CB_VERIFY_SCREEN}
    ...    message=Submitting a WRONG word ("${wrong}") left the verify screen, so the quiz accepted an answer it should have refused - anyone can pass the encryption-key check without holding the key.
    Page Should Not Contain Element    ${CB_STORE_KEY_SCREEN}
    ...    message=A wrong quiz answer advanced the flow to the store-encryption-key screen.

CB-10 Storing The Encryption Key Requires Acknowledgement
    [Documentation]    Re-answers the quiz correctly (CB-09 deliberately left one item wrong) and
    ...                asserts the credentials screen's own guard.
    ...
    ...                That screen is the last point at which a user can lose access to their
    ...                backup forever - the app's own copy says these credentials are
    ...                unrecoverable - so Enable must stay disabled until acknowledged. Asserted in
    ...                BOTH directions so a build that removed the gate fails.
    ...
    ...
    ...                Does not tap Enable - CB-11 does. Reading useActivateCloudBackupMutation
    ...                settled that Enable performs NO upload: it persists the key material to the
    ...                keystore and resets navigation to the overview. The older note here claimed
    ...                it writes to Drive/iCloud and used that to stop the suite at this screen,
    ...                which is what kept eight reachable cases unwritten.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable
    Answer Cloud Backup Verify Quiz    @{CB_PASSPHRASE}
    common.Robust Tap    ${CB_VERIFY_PROCEED}    ${CB_STORE_KEY_SCREEN}    timeout=25s
    Wait Until Page Contains Element    ${CB_STORE_KEY_SCREEN}    timeout=25s
    ${before}=    Get Element Attribute    ${CB_STORE_KEY_ENABLE}    enabled
    Should Be Equal
    ...    ${before}
    ...    false
    ...    msg=The Enable button was active before the user acknowledged the encryption key, so someone can pass the only screen warning these credentials are unrecoverable.
    common.Scroll Until Element Present    ${CB_STORE_KEY_CHECKBOX}
    common.Robust Tap    ${CB_STORE_KEY_CHECKBOX}    ${CB_STORE_KEY_ENABLE}
    ${after}=    Get Element Attribute    ${CB_STORE_KEY_ENABLE}    enabled
    Should Be Equal    ${after}    true
    ...    msg=Enable stayed disabled after the acknowledgement was ticked, so the flow cannot be completed at all.

CB-11 Enabling The Backup Completes And Reaches The Overview
    [Documentation]    The activation step itself. Everything before this only proves the user was
    ...                ASKED for the key; this proves the app accepted it and the backup is on.
    ...
    ...                Tapping Enable is safe on a device with no iCloud session.
    ...                useActivateCloudBackupMutation persists the key material to the keystore,
    ...                marks the store configured and resets navigation to CloudBackupOverview - no
    ...                upload happens here.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable
    common.Robust Tap    ${CB_STORE_KEY_ENABLE}    ${CB_OVERVIEW_SCREEN}    timeout=30s
    Wait Until Page Contains Element    ${CB_OVERVIEW_SCREEN}    timeout=30s

CB-12 The Overview Lists Every Category Of Protected Data
    [Documentation]    Accounts, contacts and passkeys are the three things the backup protects. A
    ...                build that dropped one row would leave that data silently unprotected while
    ...                the feature still reported itself as on.
    [Tags]    CloudBackup    p1    severity:major    reliability:stable
    Page Should Contain Element
    ...    ${CB_OVERVIEW_ACCOUNTS}
    ...    message=The overview offers no Accounts row, so there is no way to see or change which accounts are in the backup.
    Page Should Contain Element    ${CB_OVERVIEW_CONTACTS}
    ...    message=The overview offers no Contacts row.
    Page Should Contain Element    ${CB_OVERVIEW_PASSKEYS}
    ...    message=The overview offers no Passkeys row.

CB-13 The Overview Names The Credential The Backup Is Keyed To
    [Documentation]    The backup is bound to one credential address. Without it on screen a user
    ...                restoring on another device has no way to tell which identity to use.
    [Tags]    CloudBackup    p2    severity:major    reliability:stable
    Page Should Contain Element    ${CB_OVERVIEW_CREDENTIAL_ADDRESS}
    ...    message=The overview does not show the credential address the backup is keyed to.

CB-14 The Overview Offers Both Lifecycle Controls
    [Documentation]    Sync-to-another-device and turn-off are the two exits from the feature. A
    ...                backup that cannot be turned off is a data-retention problem, not a missing
    ...                button.
    [Tags]    CloudBackup    p2    severity:major    reliability:stable
    common.Scroll Until Element Present    ${CB_OVERVIEW_SYNC_DEVICES}
    Page Should Contain Element    ${CB_OVERVIEW_SYNC_DEVICES}
    ...    message=The overview offers no way to sync the backup to another device.
    common.Scroll Until Element Present    ${CB_OVERVIEW_TURN_OFF}
    Page Should Contain Element
    ...    ${CB_OVERVIEW_TURN_OFF}
    ...    message=The overview offers no way to turn the backup off, so a user cannot withdraw data they have already backed up.

CB-15 The Accounts Row Opens The Account List And Offers This Device's Wallet
    [Documentation]    The assertion that matters is the ROW, not the screen. A screen that opens
    ...                empty looks healthy and means the wallet this suite just created is not
    ...                being offered for backup at all - the exact failure a user would only
    ...                discover when a restore came back without their account.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable
    common.Tap Until Screen Changes    ${CB_OVERVIEW_ACCOUNTS}    ${CB_ACCOUNTS_SCREEN}
    Page Should Contain Element
    ...    ${CB_ACCOUNT_ROW_ANY}
    ...    message=The cloud-backup account list rendered no account rows, so the wallet on this device is not offered for backup.
    # The row must declare a DEFINITE state, one way or the other. "Neither" is the dangerous
    # outcome: a user reading that screen would have no way to tell whether their account is
    # protected.
    #
    # The state ICONS cannot be read on iOS. PWIcon sets accessibilityElementsHidden when it has
    # no accessibilityLabel and no onPress, and that removes the element from the iOS
    # accessibility tree entirely, testID and all. Android still exposes the id as a resource-id,
    # which is why the same assertion passes there. That is an app-side accessibility gap rather
    # than a locator fault, and worth raising on its own account: a status icon that carries
    # meaning is invisible to a screen reader too.
    #
    # So assert the state through what IS observable here. The Back Up action is rendered only
    # while the account is not backed up (DeviceAccountRow: isBackedUp ? undefined : <PWButton/>),
    # so its presence or absence says the same thing the icon would.
    #
    # The Back Up button sits at the END of the row, below the fold on a short screen, and iOS
    # leaves anything outside the viewport out of the snapshot entirely - so look for it the way
    # a user would, by scrolling, before concluding it is not offered.
    Run Keyword And Ignore Error    common.Scroll Until Element Present    ${CB_ACCOUNT_BACK_UP}
    ${not_backed_up}=    common.Element Is Present    ${CB_ACCOUNT_BACK_UP}
    ${backed_up}=    common.Element Is Present    ${CB_ACCOUNT_BACKED_UP}
    # Name what the screen DID offer when neither is found. Without it this case reports only
    # that two ids were absent, which is the one thing a screenshot already tells you.
    ${src}=    Get Source
    ${offered}=    Evaluate
    ...    sorted(set(re.findall(r"cloud_backup_account[a-z0-9_]*|backup_account_row[a-z0-9_]*", $src)))
    ...    modules=re
    Should Be True
    ...    ${not_backed_up} or ${backed_up}
    ...    msg=The account row offers no Back Up action and shows no backed-up indicator, so the screen says nothing about whether this account is protected - and if it is not, there is no way to add it. The row ids actually on screen were: ${offered}

CB-16 The Contacts Row Opens The Contact List
    [Tags]    CloudBackup    p2    severity:major    reliability:stable
    common.Swipe Back From Pushed Screen
    Wait Until Page Contains Element    ${CB_OVERVIEW_SCREEN}    timeout=20s
    common.Tap Until Screen Changes    ${CB_OVERVIEW_CONTACTS}    ${CB_CONTACTS_SCREEN}

CB-17 The Passkeys Row Opens The Passkey List
    [Tags]    CloudBackup    p2    severity:major    reliability:stable
    common.Swipe Back From Pushed Screen
    Wait Until Page Contains Element    ${CB_OVERVIEW_SCREEN}    timeout=20s
    common.Tap Until Screen Changes    ${CB_OVERVIEW_PASSKEYS}    ${CB_PASSKEYS_SCREEN}

CB-18 The Overview Survives Leaving And Re-Entering The Feature
    [Documentation]    Activation is persisted state, not screen state. Re-entering Cloud Backup
    ...                from Settings must land on the OVERVIEW, not back at the intro - landing on
    ...                the intro would mean the activation never persisted and the user would be
    ...                walked through generating a second encryption key, orphaning the first
    ...                backup.
    ...
    ...                Runs last: it leaves the feature and comes back, so nothing after it can
    ...                depend on where the previous case stopped.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable
    common.Swipe Back From Pushed Screen
    Wait Until Page Contains Element    ${CB_OVERVIEW_SCREEN}    timeout=20s
    Reach Home From Cloud Backup
    Re-Enter Cloud Backup From Settings
    Wait Until Page Contains Element
    ...    ${CB_OVERVIEW_SCREEN}
    ...    timeout=30s
    ...    error=Re-entering Cloud Backup landed somewhere other than the overview, so the activation this suite completed did not persist (the intro screen here would mean a user is walked through generating a SECOND encryption key, orphaning the first backup).
