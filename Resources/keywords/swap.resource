*** Settings ***
Library     AppiumLibrary
Library     Collections
Resource    ../locators/swap.resource
Resource    ../keywords/common.resource


*** Keywords ***
Swap Suite Setup
    [Documentation]    Opens the app once, ensures a wallet exists, dismisses PIN — ready for Swap.
    Open Test Application
    Ensure Account Exists
    Run Keyword And Ignore Error    Dismiss PIN Prompt If Showing
    Log    Swap suite setup complete.

Dismiss Swap Age Gate If Present
    [Documentation]    Swap is age-gated on fresh devices — tap "I am 18 or older" if shown.
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_AGE_GATE_CONFIRM}    timeout=8s
    Run Keyword If    ${present}    Click Element    ${SWAP_AGE_GATE_CONFIRM}
    Run Keyword If    ${present}    Sleep    1s

Dismiss Swap Introduction If Present
    [Documentation]    First-time Swap shows an introduction sheet — tap "Start Swapping".
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_INTRO_START_BUTTON}    timeout=12s
    Run Keyword If    ${present}    Click Element    ${SWAP_INTRO_START_BUTTON}
    Run Keyword If    ${present}    Sleep    1s

Navigate To Swap
    [Documentation]    Land on the swap form. Idempotent: if the form is already shown (the Swap tab
    ...                stays selected between tests) just return; otherwise tap the Swap tab from home
    ...                and clear the first-time age gate + introduction sheet.
    ${on_form}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${SWAP_PAY_INPUT}
    Return From Keyword If    ${on_form}
    # No tab bar means the app is not on Home — a wallet-creation hiccup or a residual
    # sheet, not a swap defect. A bare wait here reported the whole suite as failures
    # (0/8) for something a single relaunch clears.
    ${tabs}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_TAB}    timeout=30s
    IF    not ${tabs}
        Run Keyword And Ignore Error    Reset Swap App By Relaunch
        Wait Until Page Contains Element    ${SWAP_TAB}    timeout=40s
    END
    # v7.2.0's analytics-consent sheet can cover the Swap tab and eat this tap (Android device-proven;
    # the consent sheet cost 154 failures naming swap-pay-input there). Decline it before tapping.
    Run Keyword And Ignore Error    common.Dismiss Blocking Overlays
    Click Element    ${SWAP_TAB}
    Dismiss Swap Age Gate If Present
    Dismiss Swap Introduction If Present
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=30s
    Capture Page Screenshot

Return To Clean Swap Form
    [Documentation]    Test teardown. Goal: leave a clean swap form for the next test, cheaply. If the
    ...                pay input is already visible we are on the form (no blocking sheet) — just clear
    ...                it. If a sheet/modal is covering it, dismiss via backdrop tap + a gentle pan-down
    ...                from the sheet handle, then re-check. Only relaunch as a last resort (real wedge),
    ...                so a healthy run never pays the relaunch cost.
    ${on_form}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=5s
    IF    ${on_form}
        Run Keyword And Ignore Error    Clear Text    ${SWAP_PAY_INPUT}
        RETURN
    END
    # A sheet is covering the form — try to dismiss it without disturbing the form underneath.
    common.Click If Present    ${SWAP_BOTTOM_SHEET_BACKDROP}
    Run Keyword And Ignore Error    Swipe    start_x=196    start_y=520    end_x=196    end_y=780    duration=500
    Sleep    1s
    ${on_form}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=6s
    IF    ${on_form}
        Run Keyword And Ignore Error    Clear Text    ${SWAP_PAY_INPUT}
        RETURN
    END
    # Last resort — the session is wedged; relaunch to recover so one hiccup can't cascade.
    Run Keyword And Ignore Error    Terminate Application    ${SWAP_STAGING_BUNDLE_ID}
    Sleep    2s
    Run Keyword And Ignore Error    Activate Application    ${SWAP_STAGING_BUNDLE_ID}
    Sleep    3s
    Run Keyword And Ignore Error    Dismiss PIN Prompt If Showing
    # The promo "banners carousel" modal re-appears over Home after a relaunch and occludes the
    # surface; without dismissing it the Swap-tab tap below is swallowed and the form never returns.
    Run Keyword And Ignore Error    Dismiss Banners Carousel Modal If Present
    # Actually RESTORE the clean form. Previously this only confirmed the tab existed and left the app
    # on Home, so every case after the first relaunch started off-form and the whole suite cascaded.
    Run Keyword And Ignore Error    Navigate To Swap

Reset Swap App By Relaunch
    [Documentation]    Test teardown for the config tests that APPLY a preset: those mutate persistent
    ...                swap-form state (slippage / balance mode) that a simple field-clear can't undo, so
    ...                relaunch the app to guarantee the next test starts from a pristine form.
    Run Keyword And Ignore Error    Terminate Application    ${SWAP_STAGING_BUNDLE_ID}
    Sleep    2s
    Run Keyword And Ignore Error    Activate Application    ${SWAP_STAGING_BUNDLE_ID}
    Sleep    3s
    Run Keyword And Ignore Error    Dismiss PIN Prompt If Showing
    # See Return To Clean Swap Form: dismiss the post-relaunch promo modal and re-navigate to the
    # form so the next config test starts on a clean, present swap form (not just a confirmed tab).
    Run Keyword And Ignore Error    Dismiss Banners Carousel Modal If Present
    Run Keyword And Ignore Error    Navigate To Swap

Ensure Quote Or Skip
    [Documentation]    Enter a pay amount and wait generously for a live quote (receive amount) to come
    ...                back from the swap backend. On a mainnet Tier-1 account the backend occasionally
    ...                returns no quote within the window (cold backend / low liquidity for the pair);
    ...                that is a data condition outside Tier-1's control, not an app defect — so Skip
    ...                rather than fail, keeping the suite deterministic. Returns with a live quote shown.
    [Arguments]    ${amount}=1
    Run Keyword And Ignore Error    Clear Text    ${SWAP_PAY_INPUT}
    Input Text    ${SWAP_PAY_INPUT}    ${amount}
    ${has_quote}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_RECEIVE_AMOUNT}    timeout=45s
    Run Keyword If    not ${has_quote}    Skip
    ...    No live swap quote returned for ${amount} on this run (backend / liquidity — not an app defect).

# ─── S-A Entry ───────────────────────────────────────────────────────────────

Swap Screen Loads With Form
    [Documentation]    S-A-01: Swap tab opens the swap form (pay-amount input present).
    Navigate To Swap
    Page Should Contain Element    ${SWAP_PAY_INPUT}
    Capture Page Screenshot

# ─── S-B Form & amount ───────────────────────────────────────────────────────

Enter Pay Amount Produces A Quote
    [Documentation]    S-B-01: entering a pay amount fetches a quote and populates the receive amount.
    ...
    ...                Assert the VALUE, not just the element. "Populates the receive amount" was
    ...                proven by the element existing, so a quote of 0, an empty field or a spinner
    ...                stuck mid-fetch all passed — which is the whole class of bug this case exists
    ...                to catch. Android parity (2026-11-09).
    Navigate To Swap
    Ensure Quote Or Skip    1
    Page Should Contain Element    ${SWAP_RECEIVE_AMOUNT}
    ${raw}=    Get Text    ${SWAP_RECEIVE_AMOUNT}
    ${num}=    Extract First Number    ${raw}
    Run Keyword If    $num is None    Fail
    ...    Receive amount is not a readable number: "${raw}" — the quote did not populate.
    Should Be True
    ...    $num > 0
    ...    Quote returned a receive amount of ${num} for a pay amount of 1 — a populated quote must be greater than zero.
    Capture Page Screenshot

Swap Button Appears With Valid Quote
    [Documentation]    S-B-07: once a quote is present, the Swap CTA renders.
    ...
    ...                "A quote is present" has to mean a quote with a NUMBER in it. Ensure Quote Or
    ...                Skip only waits for the receive-amount ELEMENT, so a spinner, an empty field
    ...                or a quote of 0 satisfied the precondition and this case then proved the CTA
    ...                appears with no valid quote behind it. Android parity (2026-11-09).
    Navigate To Swap
    Ensure Quote Or Skip    1
    ${raw}=    Get Text    ${SWAP_RECEIVE_AMOUNT}
    ${num}=    Extract First Number    ${raw}
    Run Keyword If    $num is None    Fail
    ...    Receive amount is not a readable number: "${raw}" — there is no valid quote for this case to test against.
    Should Be True
    ...    $num > 0
    ...    Receive amount is ${num} — a valid quote must be greater than zero, so the CTA assertion would prove nothing.
    Wait Until Page Contains Element    ${SWAP_BUTTON}    timeout=30s
    Capture Page Screenshot

Max Button Is Interactive
    [Documentation]    S-B-03: the MAX button is present and tappable on the form (on a no-funds
    ...                account it sets 0, so we assert it's interactive and the form stays intact).
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_MAX_BUTTON}    timeout=20s
    Click Element    ${SWAP_MAX_BUTTON}
    Sleep    2s
    Page Should Contain Element    ${SWAP_PAY_INPUT}
    Capture Page Screenshot

Zero Amount Shows No Swap CTA
    [Documentation]    S-B-04: entering 0 yields no quote and the Swap CTA is not shown.
    ...
    ...                An absent CTA is also what an untouched form shows, so the CTA alone never
    ...                separated "0 produced no quote" from "the 0 never reached the field". Android
    ...                parity (2026-11-09).
    Navigate To Swap
    Clear Text    ${SWAP_PAY_INPUT}
    Input Text    ${SWAP_PAY_INPUT}    0
    Sleep    3s
    ${typed}=    Get Text    ${SWAP_PAY_INPUT}
    Should Match Regexp    ${typed}    ^[^1-9]*$
    ...    msg=The pay input reads "${typed}" after typing 0 — it holds an amount this case never entered.
    Page Should Not Contain Element    ${SWAP_BUTTON}
    ...    message=A Swap CTA is offered for a pay amount of 0.
    Assert No Live Quote Value    a pay amount of 0
    Capture Page Screenshot

Clearing Amount Clears Quote
    [Documentation]    S-B-05: after a quote, clearing the pay amount removes the Swap CTA.
    ...
    ...                Both halves need a value. Before: the quote has to be a real number, or
    ...                "cleared" is measured against nothing. After: the receive amount has to be
    ...                gone or zero — a CTA that disappears while a stale quote stays on screen is
    ...                exactly the defect this case exists to catch. Android parity (2026-11-09).
    Navigate To Swap
    Ensure Quote Or Skip    1
    Wait Until Page Contains Element    ${SWAP_BUTTON}    timeout=30s
    ${before_raw}=    Get Text    ${SWAP_RECEIVE_AMOUNT}
    ${before}=    Extract First Number    ${before_raw}
    Run Keyword If
    ...    $before is None or $before <= 0
    ...    Skip
    ...    No readable quote to clear on this run (receive amount read "${before_raw}") — backend / liquidity, not an app defect.
    Clear Text    ${SWAP_PAY_INPUT}
    Sleep    2s
    ${typed}=    Get Text    ${SWAP_PAY_INPUT}
    Should Match Regexp
    ...    ${typed}
    ...    ^[^1-9]*$
    ...    msg=The pay input still reads "${typed}" after Clear Text — the amount was never cleared, so everything below tests nothing.
    Page Should Not Contain Element    ${SWAP_BUTTON}
    ...    message=The Swap CTA is still offered after the pay amount was cleared.
    Assert No Live Quote Value    a cleared pay amount (the quote was ${before_raw})
    Capture Page Screenshot

Invalid Amount Shows No Swap CTA
    [Documentation]    S-B-02: a non-numeric / malformed pay amount produces no quote, so the Swap CTA
    ...                is not shown (the input is numeric-only; garbage is filtered/ignored).
    ...
    ...                The claim is that the field FILTERS the garbage, and that is the half that was
    ...                never checked: an absent CTA is also what an untouched form shows. Android
    ...                parity (2026-11-09).
    Navigate To Swap
    Clear Text    ${SWAP_PAY_INPUT}
    Input Text    ${SWAP_PAY_INPUT}    abc
    Sleep    3s
    ${typed}=    Get Text    ${SWAP_PAY_INPUT}
    Should Not Contain    ${typed}    abc
    ...    The pay input kept the non-numeric text "${typed}" — a numeric-only amount field must filter it.
    Page Should Not Contain Element    ${SWAP_BUTTON}
    ...    message=A Swap CTA is offered for a pay amount of "${typed}".
    Assert No Live Quote Value    a non-numeric pay amount
    Capture Page Screenshot

# ─── S-C Asset selection ─────────────────────────────────────────────────────

Dismiss Asset Picker
    [Documentation]    Close the asset-selection bottom sheet and return to the swap form. Tries the
    ...                backdrop + a pan-down from the sheet area; the teardown is the safety net.
    common.Click If Present    ${SWAP_BOTTOM_SHEET_BACKDROP}
    Run Keyword And Ignore Error    Swipe    start_x=196    start_y=300    end_x=196    end_y=780    duration=500
    Sleep    1s

Open Pay Asset Selector
    [Documentation]    S-C-01: tapping the pay-asset selector opens the asset picker (search + rows).
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_PAY_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_PAY_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=15s
    Wait Until Page Contains Element    ${SWAP_PAY_ASSET_ROW_ANY}    timeout=30s
    Capture Page Screenshot
    Dismiss Asset Picker

Open Receive Asset Selector
    [Documentation]    S-C-02: tapping the receive-asset selector opens the asset picker. The "to" list
    ...                is DEX-fetched (swappable assets from the backend), so it can be slow/empty —
    ...                assert the picker opened (search box), and treat an empty row list as a
    ...                backend-driven skip rather than a failure.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=15s
    ${rows}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_ROW_ANY}    timeout=35s
    Capture Page Screenshot
    Dismiss Asset Picker
    Run Keyword If    not ${rows}    Skip    Receive (DEX) asset list did not populate on this run (backend-driven).

Asset Search Filters The List
    [Documentation]    S-C-03: the picker search box filters the asset list. Deterministic regardless of
    ...                which assets the backend returns — with rows present, typing a string that cannot
    ...                match anything must clear the row list (filter applied). Skip only if the list was
    ...                empty to begin with (nothing to filter — backend-driven).
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=15s
    ${had_rows}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_ROW_ANY}    timeout=35s
    Run Keyword If    not ${had_rows}    Run Keywords
    ...    Dismiss Asset Picker    AND    Skip    Receive asset list empty on this run (backend-driven).
    Input Text    ${SWAP_ASSET_SEARCH}    ZZQXNOMATCH9999
    Wait Until Page Does Not Contain Element    ${SWAP_RECEIVE_ASSET_ROW_ANY}    timeout=15s
    Capture Page Screenshot
    Dismiss Asset Picker

Select Receive Asset Updates Form
    [Documentation]    S-C-04: picking an asset from the receive picker closes it and returns to the
    ...                swap form (selection applied). Skip if the list is empty (no asset to pick).
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=15s
    ${has_row}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_ROW_ANY}    timeout=35s
    Run Keyword If    not ${has_row}    Run Keywords
    ...    Dismiss Asset Picker    AND    Skip    Receive asset list empty on this run (backend-driven).
    Click Element    ${SWAP_RECEIVE_ASSET_ROW_ANY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Page Should Contain Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Capture Page Screenshot

Select Pay Asset Updates Form
    [Documentation]    S-C-05: picking an asset from the pay picker closes it and returns to the form.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_PAY_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_PAY_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=15s
    ${has_row}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PAY_ASSET_ROW_ANY}    timeout=30s
    Run Keyword If    not ${has_row}    Run Keywords
    ...    Dismiss Asset Picker    AND    Skip    Pay asset list empty on this run.
    Click Element    ${SWAP_PAY_ASSET_ROW_ANY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Page Should Contain Element    ${SWAP_PAY_ASSET_SELECTOR}
    Capture Page Screenshot

Flip Direction Swaps Pay And Receive
    [Documentation]    S-C-06: the flip button swaps the pay and receive sides; the form stays intact
    ...                with both selectors and the pay input still present after flipping.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_FLIP_BUTTON}    timeout=20s
    Click Element    ${SWAP_FLIP_BUTTON}
    Sleep    2s
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Page Should Contain Element    ${SWAP_PAY_ASSET_SELECTOR}
    Page Should Contain Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Capture Page Screenshot

# ─── S-D Configuration & slippage ────────────────────────────────────────────

Open Swap Configuration Sheet
    [Documentation]    Open the configuration sheet. The configure-button tap can be non-functional when
    ...                the form is in a stale state inherited from a prior test (the button renders but
    ...                tapping it does nothing). Retry the tap; if it still won't open, relaunch to a
    ...                pristine form — proven to make the configure button work — and try once more.
    Navigate To Swap
    ${opened}=    Tap Configure Until Sheet Opens
    IF    not ${opened}
        Reset Swap App By Relaunch
        Navigate To Swap
        ${opened}=    Tap Configure Until Sheet Opens
    END
    Should Be True    ${opened}    Configuration sheet did not open even after a clean relaunch.
    Capture Page Screenshot

Tap Configure Until Sheet Opens
    [Documentation]    Tap the configure button up to 3 times, returning whether the Apply button (the
    ...                config sheet) became visible.
    Wait Until Page Contains Element    ${SWAP_CONFIGURE_BUTTON}    timeout=20s
    ${opened}=    Set Variable    ${FALSE}
    FOR    ${i}    IN RANGE    3
        common.Click If Present    ${SWAP_CONFIGURE_BUTTON}
        ${opened}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${SWAP_CONFIG_APPLY}    timeout=10s
        IF    ${opened}    BREAK
    END
    RETURN    ${opened}

Configuration Slippage Preset Applies
    [Documentation]    S-D-02: a slippage preset chip is selectable and Apply closes the sheet.
    Open Swap Configuration Sheet
    Wait Until Page Contains Element    accessibility_id=swap-config-slippage-chip-1    timeout=10s
    Click Element    accessibility_id=swap-config-slippage-chip-1
    Sleep    1s
    Click Element    ${SWAP_CONFIG_APPLY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Capture Page Screenshot

Configuration Balance Preset Applies
    [Documentation]    S-D-04: the 50% balance preset chip puts 50 in the balance-percentage field,
    ...                and Apply closes the sheet.
    ...
    ...                It used to tap the chip and assert only that the sheet closed, which a chip
    ...                wired to nothing passes. The chip is not a separate control from the field:
    ...                BalancePercentageSection gives each preset
    ...                onPress={() => onTextChange(String(preset))}, so pressing 50% IS a write of
    ...                "50" into swap-config-balance-input — the same field S-D-07 reads back after
    ...                typing into it. Reading it here asserts the press actually carried its
    ...                percentage.
    ...
    ...                The resulting pay amount is balance-dependent (0 on an unfunded account), so
    ...                as in S-D-07 the value asserted is the one the field holds, not the one it
    ...                computes.
    Open Swap Configuration Sheet
    Wait Until Page Contains Element    accessibility_id=swap-config-balance-chip-50    timeout=10s
    Click Element    accessibility_id=swap-config-balance-chip-50
    Sleep    1s
    ${held}=    Get Text    ${SWAP_CONFIG_BALANCE_INPUT}
    ${pct}=    Extract First Number    ${held}
    Should Be True    $pct is not None
    ...    The balance field shows no readable percentage after the 50% chip was pressed: "${held}".
    Should Be True    $pct == 50
    ...    The 50% chip left the balance percentage at ${pct} — the chip did not apply its own value.
    Click Element    ${SWAP_CONFIG_APPLY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Capture Page Screenshot

Configuration Custom Slippage Out Of Range Shows Error
    [Documentation]    S-D-03: a custom slippage value out of range is rejected (Apply disabled).
    Open Swap Configuration Sheet
    Click Element    ${SWAP_CONFIG_SLIPPAGE_CUSTOM}
    Wait Until Page Contains Element    ${SWAP_CONFIG_SLIPPAGE_INPUT}    timeout=10s
    Input Text    ${SWAP_CONFIG_SLIPPAGE_INPUT}    99
    Sleep    1s
    Expect Element    ${SWAP_CONFIG_APPLY}    disabled
    Capture Page Screenshot

Configuration Shows Slippage Presets
    [Documentation]    S-D-01: the configuration sheet opens in a valid default state — the slippage
    ...                preset chips and the custom option are present and Apply is available.
    Open Swap Configuration Sheet
    Wait Until Page Contains Element    accessibility_id=swap-config-slippage-chip-1    timeout=10s
    Page Should Contain Element    ${SWAP_CONFIG_SLIPPAGE_CUSTOM}
    Page Should Contain Element    ${SWAP_CONFIG_APPLY}
    Capture Page Screenshot

Configuration Valid Custom Slippage Is Accepted
    [Documentation]    S-D-05: a custom slippage value within range is accepted — Apply stays enabled and
    ...                closes the sheet back to the form (complements the out-of-range S-D-03).
    Open Swap Configuration Sheet
    Click Element    ${SWAP_CONFIG_SLIPPAGE_CUSTOM}
    Wait Until Page Contains Element    ${SWAP_CONFIG_SLIPPAGE_INPUT}    timeout=10s
    Input Text    ${SWAP_CONFIG_SLIPPAGE_INPUT}    5
    Sleep    1s
    Expect Element    ${SWAP_CONFIG_APPLY}    enabled
    Click Element    ${SWAP_CONFIG_APPLY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Capture Page Screenshot

# ─── S-E Provider selection ──────────────────────────────────────────────────

Provider Row Shown With Quote
    [Documentation]    S-E-01: after a quote, the provider row (auto-selected best) is shown.
    ...
    ...                "Shown" has to mean shown WITH A RATE — see Assert Provider Row Quotes A
    ...                Price for why the element alone proved nothing. Android parity.
    Navigate To Swap
    Ensure Quote Or Skip    1
    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=30s
    Assert Provider Row Quotes A Price    on the auto-selected provider
    Capture Page Screenshot

Open Provider Sheet And Apply Auto
    [Documentation]    S-E-02/E-03: open provider sheet, choose Auto, apply. The per-provider quotes
    ...                are fetched over the network, so wait for the quote to settle (receive amount)
    ...                before tapping the row. The provider-row tap can be intercepted while the form
    ...                is still settling, so retry the tap until the options sheet actually opens.
    Navigate To Swap
    Ensure Quote Or Skip    1
    Sleep    2s
    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=30s
    # Tap the provider row to open the options sheet. The tap is intermittently intercepted on iOS while
    # the form settles; give it two bounded attempts. Hammering it further can wedge the session, so if
    # the sheet still won't open we Skip (the provider row itself is already covered by S-E-01).
    ${opened}=    Set Variable    ${FALSE}
    FOR    ${i}    IN RANGE    2
        common.Click If Present    ${SWAP_PROVIDER_ROW}
        ${opened}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${SWAP_PROVIDER_OPTION_AUTO}    timeout=10s
        IF    ${opened}    BREAK
    END
    Run Keyword If    not ${opened}    Skip
    ...    Provider options sheet did not open on this iOS device run (provider row covered by S-E-01).
    common.Click If Present    ${SWAP_PROVIDER_OPTION_AUTO}
    common.Click If Present    ${SWAP_PROVIDER_APPLY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    # Applying a provider has to leave a usable quote behind. Ending on the pay input existing was
    # true even when the apply wiped the quote off the form.
    Assert Provider Row Quotes A Price    after applying Auto
    Capture Page Screenshot

# ─── S-F Confirmation (Tier-2 funds-gated — skip-guarded) ────────────────────

Swap Button Opens Confirmation Sheet
    [Documentation]    S-F-01: the Swap button opens the confirmation sheet (slide-to-confirm). On a
    ...                no-funds account the CTA is funds-gated and won't open it — skip then (Tier-2).
    Navigate To Swap
    Ensure Quote Or Skip    1
    Wait Until Page Contains Element    ${SWAP_BUTTON}    timeout=30s
    Click Element    ${SWAP_BUTTON}
    ${opened}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_CONFIRM_SLIDE}    timeout=20s
    Run Keyword If    not ${opened}    Skip
    ...    Swap CTA did not open the confirmation — requires a funded account (Tier-2).
    # A confirmation sheet that opens with no deal in it is the failure worth catching; the
    # slide control existing says only that the sheet mounted.
    Assert Swap Confirmation States A Deal
    Capture Page Screenshot

High Price Impact Warning For Large Amount
    [Documentation]    S-F-02: a large pay amount should surface the high price-impact warning on the
    ...                confirmation sheet. Liquidity/limits are pair-dependent and the CTA is funds-gated,
    ...                so skip-guard at each step (quote, confirmation open, warning present) — Tier-2.
    Navigate To Swap
    Ensure Quote Or Skip    1000000
    ${q}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_BUTTON}    timeout=30s
    Run Keyword If    not ${q}    Skip    No Swap CTA for a very large amount (pair liquidity/limits).
    Click Element    ${SWAP_BUTTON}
    ${opened}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_CONFIRM_SLIDE}    timeout=20s
    # A tap on a present Swap CTA must produce something: the confirmation, or a visible quote
    # error when the backend rejects the amount. Neither means the tap silently did nothing,
    # which is a defect - and skipping on it reported that silence as a healthy run.
    ${rejected}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_QUOTE_ERROR}    timeout=8s
    Run Keyword If    not ${opened} and not ${rejected}    Fail
    ...    Swap CTA opened neither the confirmation nor a quote error — the tap did nothing.
    Run Keyword If    not ${opened}    Skip
    ...    Backend rejected the large amount with a quote error (funds-gated — Tier-2).
    ${warn}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_CONFIRM_WARNING}    timeout=8s
    Run Keyword If    not ${warn}    Skip    Price impact below the warning threshold for this pair/amount.
    # Read the warning. The element existing only proved a warning SLOT rendered — a blank one
    # tells the user nothing about their money while this case reported the protection as working.
    ${warn_text}=    Get Text    ${SWAP_CONFIRM_WARNING}
    Should Not Be Empty    ${warn_text}
    ...    The price-impact warning rendered with nothing in it — the user is shown a blank warning.
    Should Match Regexp    ${warn_text}    [A-Za-z]
    ...    msg=The price-impact warning reads "${warn_text}" — a readable warning has words in it.
    Capture Page Screenshot

# ─── S-H History & pairs ─────────────────────────────────────────────────────

Recent Pairs Widget Renders
    [Documentation]    S-H-01: recent-pairs widget renders; skip on a fresh (no-history) account.
    Navigate To Swap
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PAIR_HISTORY_WIDGET}    timeout=15s
    Run Keyword If    not ${present}    Skip    Recent-pairs widget absent (no swap history on a fresh account).
    Capture Page Screenshot

Swap History Opens From See All
    [Documentation]    S-H-02: "See All" opens the swap history list. Needs prior history (See-All only
    ...                renders with recent pairs) — skip on a fresh account.
    Navigate To Swap
    ${seeall}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PAIR_HISTORY_SEE_ALL}    timeout=15s
    Run Keyword If    not ${seeall}    Skip    "See All" absent (no swap history on a fresh account).
    Click Element    ${SWAP_PAIR_HISTORY_SEE_ALL}
    Wait Until Page Contains Element    ${SWAP_HISTORY_LIST}    timeout=15s
    Capture Page Screenshot

Swap History Pair Strip Is Absent Without Swap History
    [Documentation]    S-H-03: the pair strip above the swap form shows the pairs THIS account has
    ...                already swapped on the selected chain, and renders nothing when there are
    ...                none. A fund-free wallet has swapped nothing, so the assertion is that the
    ...                strip is absent and the form is still usable without it.
    ...
    ...                This used to assert a global "Top 5 Swaps" section and skip when it was
    ...                missing. PERA-5921 replaced that with per-account history, so the old case
    ...                skipped on every run - green, and testing nothing.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_PAY_ASSET_SELECTOR}    timeout=20s
    Page Should Not Contain Element    ${SWAP_PAIR_HISTORY_WIDGET}
    ...    message=The pair strip rendered on an account with no swap history.
    Page Should Contain Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Capture Page Screenshot

# ─── Swap-V2 gaps: provider manual-select + Top-5 tap (existing testIDs) ──────

Select Provider Manually
    [Documentation]    Provider-Settings: open Change Provider, pick a NON-auto provider, Apply.
    ...                Needs a live quote — skip if the backend returns none.
    Navigate To Swap
    Ensure Quote Or Skip    1
    Sleep    2s
    ${row}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=30s
    Run Keyword If    not ${row}    Skip    No provider row (no quote) — provider selection needs a live quote.
    # Hold the row's text so the selection can be proven to have CHANGED something. Two providers
    # quoting a byte-identical row would read as a failure here; that is rare enough to be worth
    # knowing about, and the message says so.
    ${before}=    Get Text    ${SWAP_PROVIDER_ROW}
    Click Element    ${SWAP_PROVIDER_ROW}
    ${opened}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${SWAP_PROVIDER_APPLY}
    ...    timeout=15s
    # Fail, not Skip: the precondition (a live quote) was established above, so the sheet is
    # required to open. Skipping here reported a broken flow as a healthy run.
    Run Keyword If
    ...    not ${opened}
    ...    Fail
    ...    Provider sheet did not open after the tap, with the live quote its precondition needs already confirmed above — that is a product defect, not a missing precondition.
    ${alt}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${SWAP_PROVIDER_OPTION_NONAUTO}
    ...    timeout=8s
    Run Keyword If    ${alt}    Click Element    ${SWAP_PROVIDER_OPTION_NONAUTO}
    Click Element    ${SWAP_PROVIDER_APPLY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=15s
    Assert Provider Row Quotes A Price    after applying a manually chosen provider
    IF    ${alt}
        ${after}=    Get Text    ${SWAP_PROVIDER_ROW}
        Should Not Be Equal
        ...    ${before}
        ...    ${after}
        ...    msg=The provider row still reads "${after}" after a NON-auto provider was applied — either the selection did not take, or both providers quote an identical row.
    END
    Capture Page Screenshot

Tap Swap History Pair Populates Form
    [Documentation]    S-T-01: tapping a pair the account has swapped before refills both legs of
    ...                the form. Needs an account with at least one settled swap on the selected
    ...                chain - the strip is that account's own history, so a fund-free wallet never
    ...                renders it. Parked on needs-swap-history until a funded run provides one.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_PAIR_CHIP_FIRST}    timeout=20s
    Click Element    ${SWAP_PAIR_CHIP_FIRST}
    Wait Until Page Contains Element    ${SWAP_PAY_ASSET_SELECTOR}    timeout=15s
    Page Should Contain Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Capture Page Screenshot

# ─── Swap-V2 Batch-2: info→support / local-currency / quote-error (need app testIDs) ───

Open Swap Info Support
    [Documentation]    Main-Swap-UI #3: the info icon opens the Pera swap support article as a WebView
    ...                OVERLAY (pushWebView) on top of the form — assert the support WebView appears.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_INFO_BUTTON}    timeout=20s
    Click Element    ${SWAP_INFO_BUTTON}
    Wait Until Page Contains Element    xpath=//XCUIElementTypeWebView    timeout=30s
    Capture Page Screenshot

Toggle Use Local Currency
    [Documentation]    Swap-Settings: open configuration, toggle USE LOCAL CURRENCY, assert it flips.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_CONFIGURE_BUTTON}    timeout=20s
    Click Element    ${SWAP_CONFIGURE_BUTTON}
    Wait Until Page Contains Element    ${SWAP_LOCAL_CURRENCY_TOGGLE}    timeout=15s
    Click Element    ${SWAP_LOCAL_CURRENCY_TOGGLE}
    Sleep    1s
    Capture Page Screenshot

Invalid Amount Shows Quote Error
    [Documentation]    Entering-Amounts #4: an invalid/over-balance amount surfaces a readable quote error.
    Navigate To Swap
    Run Keyword And Ignore Error    Clear Text    ${SWAP_PAY_INPUT}
    Input Text    ${SWAP_PAY_INPUT}    999999999
    ${err}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${SWAP_QUOTE_ERROR}    timeout=30s
    Run Keyword If    not ${err}    Skip    No quote-error surfaced for the large amount on this run.
    # Read the message. The element existing only proved an error SLOT rendered: an empty node, or
    # one holding a spinner glyph, shipped the user a blank error and still passed this case.
    ${err_text}=    Get Text    ${SWAP_QUOTE_ERROR}
    Should Not Be Empty    ${err_text}
    ...    The quote-error element rendered with nothing in it — the user is shown a blank error.
    Should Match Regexp    ${err_text}    [A-Za-z]
    ...    msg=The quote error reads "${err_text}" — a readable message has words in it.
    Capture Page Screenshot

Open Swap Account Dropdown
    [Documentation]    Main-Swap-UI: tapping the account selector opens the account list/sheet.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_ACCOUNT_SELECTION_BUTTON}    timeout=20s
    Click Element    ${SWAP_ACCOUNT_SELECTION_BUTTON}
    Wait Until Page Contains Element    ${SWAP_ACCOUNT_SELECT_TITLE}    timeout=15s
    Capture Page Screenshot

Verify Swap Balance Displayed
    [Documentation]    S-A-04 (Main-Swap-UI): the selected asset balance is shown on the swap form.
    ...
    ...                ${SWAP_BALANCE_LABEL} matches any element whose name or label contains
    ...                "Balance", so the existence check was satisfied by the LABEL alone — the row
    ...                could read "Balance" with no figure beside it and still pass. Android's
    ...                S-A-04 was fixed the same way and reads the figure; this is that assertion
    ...                on the iOS reader, which has to walk value/label/descendant because Get Text
    ...                returns the identifier here.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_BALANCE_LABEL}    timeout=20s
    ${raw}=    Get Displayed Amount    ${SWAP_BALANCE_LABEL}
    ${num}=    Extract First Number    ${raw}
    Run Keyword If
    ...    $num is None
    ...    Skip
    ...    The balance row exposes no figure to iOS accessibility — it reads "${raw}". Needs the balance value carrying its own testID without replacing the label.
    Should Be True    $num >= 0
    ...    Swap balance parsed as ${num}; a displayed balance can never be negative.
    Capture Page Screenshot

Verify Choose An Asset Empty State
    [Documentation]    Main-Swap-UI #12: with no receive asset selected, the selector shows
    ...                "Choose an asset". Skip if this account already has a default pair seeded.
    Navigate To Swap
    ${empty}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${SWAP_CHOOSE_ASSET}
    ...    timeout=15s
    Run Keyword If    not ${empty}    Skip    Receive asset pre-selected on this account (no empty state).
    Page Should Contain Element    ${SWAP_CHOOSE_ASSET}
    Capture Page Screenshot
# ─── Swap-V2 gap coverage (PERA-2795) ────────────────────────────────────────

Dismiss Open Bottom Sheet
    [Documentation]    Close any open @gorhom sheet (asset picker, provider, config) and return to
    ...                the form: tap the backdrop, then pan down; the teardown is the safety net.
    common.Click If Present    ${SWAP_BOTTOM_SHEET_BACKDROP}
    Run Keyword And Ignore Error    Swipe    start_x=196    start_y=300    end_x=196    end_y=780    duration=500
    Sleep    1s

Assert Provider Row Quotes A Price
    [Documentation]    Assert the provider row carries a readable, positive rate.
    ...
    ...                The S-E cases all used to end on the row ELEMENT existing. A row that
    ...                rendered blank, mid-fetch, or quoting zero passed every one of them, which
    ...                is the whole thing a provider row is for. Extract Price rather than Extract
    ...                First Number: a row reads "Vestige V4 0.092281 USDC" and a plain first-number
    ...                scan returns the 4 of "V4". Android parity.
    [Arguments]    ${context}
    ${raw}=    Get Text    ${SWAP_PROVIDER_ROW}
    ${price}=    Extract Price    ${raw}
    Run Keyword If    $price is None    Fail
    ...    The provider row shows no readable rate ${context}: "${raw}".
    Should Be True    $price > 0
    ...    The provider row quotes a rate of ${price} ${context} — a usable provider must quote more than zero.

Assert No Live Quote Value
    [Documentation]    Assert the form is showing no spendable receive amount.
    ...
    ...                The negative amount cases (S-B-02 / S-B-04 / S-B-05) all used to assert only
    ...                that the Swap CTA was absent. That misses the half that costs money: the CTA
    ...                gone while a stale quote stays on screen. The receive element may be absent OR
    ...                hold a zero/unreadable value — what it may not hold is a positive number the
    ...                user could act on. Android parity (2026-11-09).
    [Arguments]    ${context}
    ${absent}=    common.Element Is Absent    ${SWAP_RECEIVE_AMOUNT}
    IF    not ${absent}
        ${raw}=    Get Text    ${SWAP_RECEIVE_AMOUNT}
        ${num}=    Extract First Number    ${raw}
        Should Be True    $num is None or $num == 0
        ...    The form still shows a live receive amount of "${raw}" for ${context}.
    END

Extract Price
    [Documentation]    Pull a DECIMAL amount out of a display string. Prices always carry a
    ...                fractional part, so requiring one skips digits embedded in names — a
    ...                provider row reads "Vestige V4 0.092281 USDC", where a plain
    ...                first-number scan returns the 4 of "V4" rather than the price.
    [Arguments]    ${raw}
    ${num}=    Evaluate
    ...    (lambda m: float(m.group(0).replace(',', '')) if m else None)(__import__('re').search(r'[0-9][0-9,]*[.][0-9]+', r'''${raw}'''))
    RETURN    ${num}

Should Be Sorted Descending
    [Documentation]    Assert a numeric list is non-increasing.
    [Arguments]    ${values}
    ${sorted}=    Evaluate    ${values} == sorted(${values}, reverse=True)
    Should Be True    ${sorted}    Account balances are not in descending order: ${values}

Collect Account Balances
    [Documentation]    Read the numeric balance from each account row, in list order. Rows that
    ...                expose no parseable number are dropped rather than defaulting to 0, which
    ...                would fabricate an ordering that the screen never showed.
    ${texts}=    Create List
    ${status}    ${els}=    Run Keyword And Ignore Error    Get Webelements    ${SWAP_ACCOUNT_ROW_ANY}
    Run Keyword If    '${status}' != 'PASS'    Return From Keyword    ${texts}
    FOR    ${el}    IN    @{els}
        ${ok}    ${raw}=    Run Keyword And Ignore Error    Get Text    ${el}
        IF    '${ok}' != 'PASS'    CONTINUE
        ${num}=    Extract First Number    ${raw}
        Run Keyword If    $num is not None    Append To List    ${texts}    ${num}
    END
    RETURN    ${texts}

Verify Account List Sorted By Balance
    [Documentation]    S-A-06: the account list in the swap account picker is ordered by balance,
    ...                highest first. Ordering is only observable with two or more accounts, so a
    ...                single-account wallet skips rather than asserting a vacuous truth.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_ACCOUNT_SELECTION_BUTTON}    timeout=20s
    Click Element    ${SWAP_ACCOUNT_SELECTION_BUTTON}
    Wait Until Page Contains Element    ${SWAP_ACCOUNT_SELECT_TITLE}    timeout=15s
    # Get Webelements raises when nothing matches rather than returning an empty
    # list, so an unguarded call turns "one account, nothing to order" into a hard
    # failure. Absent rows means the ordering is unobservable, not wrong.
    ${found}    ${rows}=    Run Keyword And Ignore Error    Get Webelements    ${SWAP_ACCOUNT_ROW_ANY}
    ${row_count}=    Run Keyword If    '${found}' == 'PASS'    Get Length    ${rows}
    ...    ELSE    Set Variable    ${0}
    Run Keyword If    ${row_count} < 2    Skip
    ...    Wallet has ${row_count} account row(s) in the picker — ordering needs at least two.
    ${balances}=    Collect Account Balances
    ${count}=    Get Length    ${balances}
    Run Keyword If    ${count} < ${row_count}    Fail
    ...    Read ${count} balance(s) from ${row_count} account rows — the row locator or balance text changed.
    Should Be Sorted Descending    ${balances}
    Capture Page Screenshot

Verify Swap Empty State For Unfunded Asset
    [Documentation]    S-A-07: an account holding none of the pay asset shows the swap empty state
    ...                ("Nothing to swap" / "Balance too low") instead of a quote. On a funded
    ...                account neither renders, so that case skips.
    Navigate To Swap
    ${empty}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_EMPTY_STATE_ANY}    timeout=20s
    Run Keyword If    not ${empty}    Skip
    ...    Pay asset has a balance on this account — no empty state to assert.
    Page Should Contain Element    ${SWAP_EMPTY_STATE_ANY}
    Capture Page Screenshot

Pay Picker Excludes Unheld Asset
    [Documentation]    S-C-07: the PAY picker lists only assets the account holds, while the RECEIVE
    ...                picker lists the whole tradable set. Asserted differentially against USDC:
    ...                a hit in receive plus a miss in pay is what proves the pay list is filtered.
    ...                A miss in BOTH means the search itself failed, so that skips instead of
    ...                passing on a false negative.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=15s
    Input Text    ${SWAP_ASSET_SEARCH}    USDC
    ${in_receive}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_ROW_ANY}    timeout=30s
    Dismiss Asset Picker
    Run Keyword If    not ${in_receive}    Skip
    ...    USDC not returned by the receive picker on this run — no baseline to compare the pay list against.
    Wait Until Page Contains Element    ${SWAP_PAY_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_PAY_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=15s
    Input Text    ${SWAP_ASSET_SEARCH}    USDC
    Sleep    3s
    ${in_pay}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${SWAP_PAY_ASSET_ROW_ANY}
    Capture Page Screenshot
    Dismiss Asset Picker
    Run Keyword If
    ...    ${in_pay}
    ...    Skip
    ...    This account holds USDC, so its presence in the pay list is correct — pick an unheld asset to assert the filter.
    Log    Pay picker correctly omits USDC, which the receive picker offers.

Asset Search Shows No Matching Assets Empty State
    [Documentation]    S-C-08: a search term that matches nothing shows the "No Matching Assets"
    ...                empty state, not merely an empty list. S-C-03 already covers the rows
    ...                disappearing; this asserts the user-visible copy that replaces them.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=15s
    Input Text    ${SWAP_ASSET_SEARCH}    ZZQXNOMATCH9999
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_NO_MATCHING_ASSETS}    timeout=20s
    Capture Page Screenshot
    Dismiss Asset Picker
    Should Be True    ${shown}    Search with no matches did not show the "No Matching Assets" empty state.

Configuration Custom Balance Percentage Applies
    [Documentation]    S-D-07: the balance-percentage field accepts an in-range custom value, keeps
    ...                it, raises no range error, and Apply closes the sheet back to the form.
    ...
    ...                There is no custom CHIP to press first. BALANCE_PRESETS is [25,50,75,100] and
    ...                anything else is typed straight into the input; only slippage has a custom
    ...                chip. This case used to probe swap-config-balance-chip-custom for 10s and
    ...                carry on when it was not there - a testID that has never existed on main, so
    ...                the probe was dead weight on every run and the case only looked thorough.
    ...
    ...                The pay amount it produces is balance-dependent (0 on an unfunded account),
    ...                so the value asserted is the one the field holds, not the one it computes.
    Open Swap Configuration Sheet
    Wait Until Page Contains Element    ${SWAP_CONFIG_BALANCE_INPUT}    timeout=10s
    Clear Text    ${SWAP_CONFIG_BALANCE_INPUT}
    Input Text    ${SWAP_CONFIG_BALANCE_INPUT}    40
    Sleep    1s
    ${held}=    Get Text    ${SWAP_CONFIG_BALANCE_INPUT}
    Should Contain    ${held}    40
    ...    The balance field did not keep the custom percentage that was typed: ${held}
    Page Should Not Contain Element    ${SWAP_CONFIG_BALANCE_ERROR}
    Expect Element    ${SWAP_CONFIG_APPLY}    enabled
    Click Element    ${SWAP_CONFIG_APPLY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Capture Page Screenshot

Dismissing Provider Sheet Discards Selection
    [Documentation]    S-E-04 (PERA-2795 6.8): leaving the provider sheet without Apply must not
    ...                change the provider on the form. The sheet has no close control carrying a
    ...                testID, so it is dismissed by backdrop/pan-down — the user-visible outcome
    ...                is the same and it is the assertion that matters.
    Navigate To Swap
    Ensure Quote Or Skip    1
    ${row}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=20s
    Run Keyword If    not ${row}    Skip    No provider row (no quote) — nothing to dismiss.
    ${before}=    Get Text    ${SWAP_PROVIDER_ROW}
    Click Element    ${SWAP_PROVIDER_ROW}
    ${opened}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PROVIDER_APPLY}    timeout=15s
    # Fail, not Skip: the precondition (a live quote) was established above, so the sheet is
    # required to open. Skipping here reported a broken flow as a healthy run.
    Run Keyword If
    ...    not ${opened}
    ...    Fail
    ...    Provider sheet did not open after the tap, with the live quote its precondition needs already confirmed above — that is a product defect, not a missing precondition.
    ${alt}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PROVIDER_OPTION_NONAUTO}    timeout=8s
    Run Keyword If    ${alt}    Click Element    ${SWAP_PROVIDER_OPTION_NONAUTO}
    Dismiss Open Bottom Sheet
    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=20s
    ${after}=    Get Text    ${SWAP_PROVIDER_ROW}
    Should Be Equal    ${before}    ${after}
    ...    Provider changed to "${after}" after dismissing the sheet without Apply (was "${before}").
    Capture Page Screenshot

Selected Provider Persists Across Reopen
    [Documentation]    S-E-05 (PERA-2795 6.6): a provider chosen and applied is still the one shown
    ...                on the form after the sheet is reopened and dismissed. Skips when the backend
    ...                offers only Auto, since there is then no alternative to select.
    Navigate To Swap
    Ensure Quote Or Skip    1
    ${row}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=20s
    Run Keyword If    not ${row}    Skip    No provider row (no quote).
    Click Element    ${SWAP_PROVIDER_ROW}
    ${opened}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PROVIDER_APPLY}    timeout=15s
    # Fail, not Skip: the precondition (a live quote) was established above, so the sheet is
    # required to open. Skipping here reported a broken flow as a healthy run.
    Run Keyword If
    ...    not ${opened}
    ...    Fail
    ...    Provider sheet did not open after the tap, with the live quote its precondition needs already confirmed above — that is a product defect, not a missing precondition.
    ${alt}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PROVIDER_OPTION_NONAUTO}    timeout=8s
    Run Keyword If    not ${alt}    Run Keywords
    ...    Dismiss Open Bottom Sheet
    ...    AND    Skip    Only the Auto provider was offered — no alternative to persist.
    Click Element    ${SWAP_PROVIDER_OPTION_NONAUTO}
    Click Element    ${SWAP_PROVIDER_APPLY}
    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=20s
    ${applied}=    Get Text    ${SWAP_PROVIDER_ROW}
    Click Element    ${SWAP_PROVIDER_ROW}
    Wait Until Page Contains Element    ${SWAP_PROVIDER_APPLY}    timeout=15s
    Dismiss Open Bottom Sheet
    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=20s
    ${reopened}=    Get Text    ${SWAP_PROVIDER_ROW}
    Should Be Equal    ${applied}    ${reopened}
    ...    Applied provider "${applied}" was not retained across a sheet reopen (now "${reopened}").
    Capture Page Screenshot

Swap History Back Returns To Form
    [Documentation]    S-H-04 (PERA-2795 2.5): the swap-history screen's back control returns to the
    ...                swap form. Also asserts the history screen itself rendered — either the list
    ...                or its "No swaps yet" empty state, both of which are valid destinations.
    Navigate To Swap
    ${seeall}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PAIR_HISTORY_SEE_ALL}    timeout=15s
    Run Keyword If    not ${seeall}    Skip    "See All" absent (no swap history on this account).
    Click Element    ${SWAP_PAIR_HISTORY_SEE_ALL}
    ${landed}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_HISTORY_LIST}    timeout=15s
    ${empty}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${SWAP_HISTORY_EMPTY_TITLE}
    Should Be True    ${landed} or ${empty}    Swap history screen showed neither the list nor its empty state.
    Swipe Back From Pushed Screen
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Capture Page Screenshot

Get Swap History Chip Text
    [Documentation]    Concatenate the visible text of the first pair chip. The row's own name is
    ...                the testID, so the label has to be read from its descendant
    ...                static-text nodes.
    # An accessible:true chip collapses its children on iOS, so the descendant static texts are
    # not queryable and the row's own label carries the combined text. Read that first.
    ${lab}=    Run Keyword And Ignore Error
    ...    Get Element Attribute
    ...    xpath=(//*[starts-with(@name,'swap-pair-chip-')])[1]
    ...    label
    ${status}    ${text}=    Set Variable    ${lab}[0]    ${lab}[1]
    Run Keyword If    '${status}' == 'PASS' and $text and '${text}' != '${EMPTY}'
    ...    Return From Keyword    ${text}
    ${parts}=    Create List
    # Get Webelements raises on no match rather than returning an empty list, so an
    # absent chip crashed the case instead of reporting nothing to read.
    ${ok}    ${els}=    Run Keyword And Ignore Error    Get Webelements
    ...    xpath=(//*[starts-with(@name,'swap-pair-chip-')])[1]//XCUIElementTypeStaticText
    Run Keyword If    '${ok}' != 'PASS'    Return From Keyword    ${EMPTY}
    FOR    ${el}    IN    @{els}
        ${ok}    ${t}=    Run Keyword And Ignore Error    Get Text    ${el}
        Run Keyword If    '${ok}' == 'PASS'    Append To List    ${parts}    ${t}
    END
    ${joined}=    Evaluate    ' '.join(${parts})
    RETURN    ${joined}

Swap History Pair Chip Shows Its Pair Label
    [Documentation]    S-T-02: a pair chip carries the "<in> to <out>" label built from the two unit
    ...                names. Needs an account with swap history, as above.
    ...
    ...                This case used to assert a rank and a 24h volume figure as well. Neither
    ...                exists any more: SwapPairChip renders a pair icon and that label and nothing
    ...                else, so those assertions could not pass on any build and are gone rather
    ...                than carried forward.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_PAIR_CHIP_FIRST}    timeout=25s
    Page Should Contain Element    ${SWAP_PAIR_HISTORY_TITLE}
    ${chips}=    Get Webelements    ${SWAP_PAIR_CHIP_ANY}
    ${n}=    Get Length    ${chips}
    Should Be True    ${n} > 0    The pair strip rendered no chips.
    ${text}=    Get Swap History Chip Text
    Should Contain    ${text}    to    The pair chip shows no "<in> to <out>" label: ${text}
    Capture Page Screenshot

Open Confirmation Or Skip
    [Documentation]    Drive the form to an open confirmation sheet. Opening it is funds-gated, so a
    ...                no-funds account skips — that is the Tier-2 boundary, not a defect.
    [Arguments]    ${amount}=1
    Navigate To Swap
    Run Keyword And Ignore Error    Clear Text    ${SWAP_PAY_INPUT}
    Input Text    ${SWAP_PAY_INPUT}    ${amount}
    ${q}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_BUTTON}    timeout=30s
    Run Keyword If    not ${q}    Skip    No quote for ${amount} on this run (backend / liquidity).
    Click Element    ${SWAP_BUTTON}
    ${opened}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_CONFIRM_SLIDE}    timeout=20s
    Run Keyword If    not ${opened}    Skip
    ...    Confirmation did not open — it requires a funded account (Tier-2).

Confirmation Value Should Be Present
    [Documentation]    Assert one confirmation detail value is rendered AND carries visible text.
    ...                Presence alone is not enough: an empty value node is exactly the defect
    ...                these cases exist to catch.
    ...
    ...                This read `Get Text`, which on iOS returns the element's `name` — and the
    ...                name IS the testID. So "is rendered but empty" could never fire: the text
    ...                compared was the literal string "swap-confirm-rate", which is never empty,
    ...                and every caller passed on the identifier rather than the value. The same
    ...                mistake is documented on Get Displayed Amount, which already walks
    ...                value/label/descendant to find the figure; it is used here now, and a value
    ...                that still comes back as nothing but its own id Skips loudly instead of
    ...                passing silently.
    [Arguments]    ${locator}    ${name}
    Wait Until Page Contains Element    ${locator}    timeout=15s
    ${text}=    Get Displayed Amount    ${locator}
    ${test_id}=    Evaluate    '''${locator}'''.split('=', 1)[-1]
    ${masked}=    Amount Is Masked By Its Test Id    ${text}    ${test_id}
    Run Keyword If
    ...    ${masked}
    ...    Skip
    ...    iOS exposes only the testID for ${name} (getTestProps overrides the label), so its value is unreachable — needs the id applied without replacing the label.
    Should Not Be Empty    ${text}    ${name} is rendered but empty on the confirmation sheet.
    Log    ${name} = ${text}
    RETURN    ${text}

Assert Swap Confirmation States A Deal
    [Documentation]    Assert the confirm sheet quotes a rate and a minimum received worth
    ...                signing — the smallest set of values that must hold before any swap.
    ...                Mirrors the Android keyword of the same name.
    ...
    ...                Minimum received is the floor on what comes back; at 0 the swap authorises
    ...                losing the whole input, which is the one outcome no case should pass.
    ${rate}=    Confirmation Value Should Be Present    ${SWAP_CONFIRM_RATE_VALUE}    Rate
    ${min_raw}=    Confirmation Value Should Be Present    ${SWAP_CONFIRM_MIN_RECEIVED_VALUE}    Minimum received
    ${min}=    Extract First Number    ${min_raw}
    Should Be True    $min is not None
    ...    Minimum received is not a readable number: "${min_raw}".
    Should Be True
    ...    $min > 0
    ...    The confirmation sheet quotes a minimum received of ${min} — signing it would authorise losing the entire pay amount.

Confirmation Shows Rate Provider And Slippage
    [Documentation]    S-F-03 (PERA-2795 7.4/7.5/7.6): the confirmation sheet states the rate, the
    ...                executing provider and the slippage tolerance, each with a value.
    Open Confirmation Or Skip    1
    Confirmation Value Should Be Present    ${SWAP_CONFIRM_RATE_VALUE}    Rate
    Confirmation Value Should Be Present    ${SWAP_CONFIRM_PROVIDER_VALUE}    Provider
    Confirmation Value Should Be Present    ${SWAP_CONFIRM_SLIPPAGE_VALUE}    Slippage tolerance
    Capture Page Screenshot

Confirmation Shows Price Impact And Minimum Received
    [Documentation]    S-F-04 (PERA-2795 7.7/7.8): price impact and minimum received are both shown
    ...                with values, and minimum received is a real number — it is the figure the
    ...                user is protected by, so an unparseable one is a failure.
    Open Confirmation Or Skip    1
    Confirmation Value Should Be Present    ${SWAP_CONFIRM_PRICE_IMPACT_VALUE}    Price impact
    ${min}=    Confirmation Value Should Be Present    ${SWAP_CONFIRM_MIN_RECEIVED_VALUE}    Minimum received
    ${num}=    Extract First Number    ${min}
    Should Not Be Equal    ${num}    ${None}    Minimum received is not a readable number: ${min}
    Capture Page Screenshot

Confirmation Shows Pera Fee
    [Documentation]    S-F-05 (PERA-2795 7.10): the Pera fee is shown with a numeric value.
    ...                PERA-2795 calls this row "Exchange fee"; the app renders "Pera Fee" and has
    ...                no separate exchange-fee row, which is raised on the ticket.
    Open Confirmation Or Skip    1
    ${fee}=    Confirmation Value Should Be Present    ${SWAP_CONFIRM_PERA_FEE_VALUE}    Pera fee
    ${num}=    Extract First Number    ${fee}
    Should Not Be Equal    ${num}    ${None}    Pera fee is not a readable number: ${fee}
    Capture Page Screenshot

Confirmation Minimum Received Respects Slippage
    [Documentation]    S-F-06 (PERA-2795 7.3/7.8): minimum received must not exceed the quoted
    ...                receive amount — it is that amount less slippage. Catches a sign or
    ...                percentage error that a presence-only check would pass straight through.
    Navigate To Swap
    Run Keyword And Ignore Error    Clear Text    ${SWAP_PAY_INPUT}
    Input Text    ${SWAP_PAY_INPUT}    1
    ${q}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_RECEIVE_AMOUNT}    timeout=45s
    Run Keyword If    not ${q}    Skip    No quote on this run (backend / liquidity).
    ${quoted_raw}=    Get Text    ${SWAP_RECEIVE_AMOUNT_VALUE}
    ${quoted}=    Extract First Number    ${quoted_raw}
    Run Keyword If    $quoted is None    Skip    Quoted receive amount is not readable: ${quoted_raw}
    Click Element    ${SWAP_BUTTON}
    ${opened}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_CONFIRM_SLIDE}    timeout=20s
    # Fail, not Skip: the precondition (a live quote) was established above, so the sheet is
    # required to open. Skipping here reported a broken flow as a healthy run.
    Run Keyword If
    ...    not ${opened}
    ...    Fail
    ...    Confirmation did not open after the tap, with the live quote its precondition needs already confirmed above — that is a product defect, not a missing precondition.
    ${min_raw}=    Confirmation Value Should Be Present    ${SWAP_CONFIRM_MIN_RECEIVED_VALUE}    Minimum received
    ${min}=    Extract First Number    ${min_raw}
    Run Keyword If    $min is None    Fail    Minimum received is not a readable number: ${min_raw}
    Should Be True    ${min} <= ${quoted}
    ...    Minimum received (${min}) exceeds the quoted receive amount (${quoted}) — slippage applied the wrong way.
    Capture Page Screenshot

Open Swap History Row Summary
    [Documentation]    S-H-05 (PERA-2795 2.3): tapping a swap-history row opens its summary. Rows
    ...                are swap-history-item-<id> with a server-side id, so they are matched by
    ...                prefix. Needs prior history — skips on a never-swapped account.
    Navigate To Swap
    ${seeall}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PAIR_HISTORY_SEE_ALL}    timeout=15s
    Run Keyword If    not ${seeall}    Skip    "See All" absent (no swap history on this account).
    Click Element    ${SWAP_PAIR_HISTORY_SEE_ALL}
    ${has_row}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_HISTORY_ROW_ANY}    timeout=20s
    Run Keyword If    not ${has_row}    Skip    Swap history is empty on this account — no row to open.
    Click Element    ${SWAP_HISTORY_ROW_ANY}
    # PERA-2795 asks for "a working link to Pera Explorer for each of these swaps": the row press
    # pushes a WebView at <explorerUrl>/tx-group/<id>/, so the WebView appearing IS that link
    # working. Asserting only that the row list went away would pass on any navigation at all.
    ${web}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    xpath=//XCUIElementTypeWebView    timeout=30s
    Run Keyword If    not ${web}
    ...    Wait Until Page Does Not Contain Element    ${SWAP_HISTORY_ROW_ANY}    timeout=15s
    Should Be True    ${web}
    ...    Tapping a swap-history row did not open the Pera Explorer WebView.
    Capture Page Screenshot
    Swipe Back From Pushed Screen
# ─── PERA-2795 remaining checklist coverage ─────────────────────────────────

Receive Amount Renders Decimal Precision
    [Documentation]    S-B-09 (PERA-2795, Entering Amounts): assets are quoted to several decimal
    ...                places, so the receive amount must render a fractional part rather than a
    ...                rounded integer. A small pay amount guarantees a fractional result on any
    ...                pair worth quoting.
    Navigate To Swap
    Ensure Quote Or Skip    0.1
    ${raw}=    Get Displayed Amount    ${SWAP_RECEIVE_AMOUNT}
    ${masked}=    Amount Is Masked By Its Test Id    ${raw}    swap-receive-amount
    Run Keyword If
    ...    ${masked}
    ...    Skip
    ...    iOS exposes only the testID for this value (getTestProps overrides the label), so the rendered amount is unreachable — needs the id applied without replacing the label.
    ${num}=    Extract First Number    ${raw}
    Run Keyword If    $num is None    Fail    Receive amount is not a readable number: ${raw}
    Should Contain    ${raw}    .
    ...    Receive amount "${raw}" shows no fractional part — decimals are being dropped.
    Capture Page Screenshot

Receive Picker Lists A Verified Pool Asset
    [Documentation]    S-C-09 (PERA-2795, Main Swap UI): the RECEIVE picker lists trusted assets that
    ...                are in a pool with the pay asset. Asserted against USDC, which is verified and
    ...                pooled against ALGO on mainnet, so a miss is a real regression in the list
    ...                rather than a thin-liquidity accident.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=15s
    Input Text    ${SWAP_ASSET_SEARCH}    USDC
    ${populated}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_ROW_ANY}    timeout=30s
    ${found}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_USDC_RECEIVE_ROW}    timeout=20s
    Capture Page Screenshot
    Dismiss Open Bottom Sheet
    # An empty list is the DEX backend, not the listing rule: only a populated list that
    # omits a verified pooled asset is evidence of a regression.
    Run Keyword If    not ${populated}    Skip
    ...    Receive (DEX) asset list did not populate on this run — nothing to assert the listing rule against.
    Should Be True    ${found}
    ...    Receive picker returned rows but not USDC, which is verified and pooled against ALGO.

Local Currency Toggle Reverts
    [Documentation]    S-D-08 (PERA-2795, Swap Settings): the user can switch to local currency and
    ...                back again. Asserts the displayed value actually changes and then returns —
    ...                toggling twice and finding the original display is what proves the revert,
    ...                where a state-free tap-twice check would pass even if the toggle did nothing.
    Navigate To Swap
    Ensure Quote Or Skip    1
    ${before}=    Get Displayed Amount    ${SWAP_RECEIVE_AMOUNT}
    Open Local Currency Toggle And Tap
    ${toggled}=    Get Displayed Amount    ${SWAP_RECEIVE_AMOUNT}
    Run Keyword If    '${before}' == '${toggled}'    Skip
    ...    Display did not change on the first toggle (no fiat rate on this run) — a revert cannot be asserted.
    Open Local Currency Toggle And Tap
    ${after}=    Get Displayed Amount    ${SWAP_RECEIVE_AMOUNT}
    Should Be Equal    ${before}    ${after}
    ...    Display did not revert: started "${before}", now "${after}".
    Capture Page Screenshot

Open Local Currency Toggle And Tap
    [Documentation]    Open the configuration sheet, scroll the USE LOCAL CURRENCY toggle into view,
    ...                tap it and apply. The toggle sits below the presets, so the reveal scroll is
    ...                what keeps the wait from timing out.
    Open Swap Configuration Sheet
    FOR    ${i}    IN RANGE    6
        ${seen}=    Run Keyword And Return Status    Page Should Contain Element    ${SWAP_LOCAL_CURRENCY_TOGGLE}
        IF    ${seen}    BREAK
        Run Keyword And Ignore Error    Swipe    start_x=196    start_y=600    end_x=196    end_y=350    duration=500
        Sleep    0.5s
    END
    Wait Until Page Contains Element    ${SWAP_LOCAL_CURRENCY_TOGGLE}    timeout=15s
    Click Element    ${SWAP_LOCAL_CURRENCY_TOGGLE}
    Sleep    1s
    common.Click If Present    ${SWAP_CONFIG_APPLY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Sleep    2s

Get Provider Row Text
    [Documentation]    Concatenate the visible text of the first non-auto provider row; the row's own
    ...                name is its testID, so the amount lives in a descendant static-text node.
    # An accessible:true chip collapses its children on iOS, so the descendant static texts are
    # not queryable and the row's own label carries the combined text. Read that first.
    ${lab}=    Run Keyword And Ignore Error
    ...    Get Element Attribute
    ...    xpath=(//*[starts-with(@name,'swap-provider-option-') and @name!='swap-provider-option-auto'])[1]
    ...    label
    ${status}    ${text}=    Set Variable    ${lab}[0]    ${lab}[1]
    Run Keyword If    '${status}' == 'PASS' and $text and '${text}' != '${EMPTY}'
    ...    Return From Keyword    ${text}
    ${parts}=    Create List
    # Get Webelements raises on no match rather than returning an empty list, so an
    # absent chip crashed the case instead of reporting nothing to read.
    ${ok}    ${els}=    Run Keyword And Ignore Error
    ...    Get Webelements
    ...    xpath=(//*[starts-with(@name,'swap-provider-option-') and @name!='swap-provider-option-auto'])[1]//XCUIElementTypeStaticText
    Run Keyword If    '${ok}' != 'PASS'    Return From Keyword    ${EMPTY}
    FOR    ${el}    IN    @{els}
        ${ok}    ${t}=    Run Keyword And Ignore Error    Get Text    ${el}
        Run Keyword If    '${ok}' == 'PASS'    Append To List    ${parts}    ${t}
    END
    ${joined}=    Evaluate    ' '.join(${parts})
    RETURN    ${joined}

Provider Sheet Lists A Price Per Provider
    [Documentation]    S-E-06 (PERA-2795, Provider Settings): every provider row states the amount it
    ...                would return, which is what the user compares. Asserts a readable number on
    ...                the row itself, not merely that the row exists.
    Navigate To Swap
    Ensure Quote Or Skip    1
    ${row}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=20s
    Run Keyword If    not ${row}    Skip    No provider row (no quote) — provider prices need a live quote.
    Click Element    ${SWAP_PROVIDER_ROW}
    ${opened}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PROVIDER_APPLY}    timeout=15s
    # Fail, not Skip: the precondition (a live quote) was established above, so the sheet is
    # required to open. Skipping here reported a broken flow as a healthy run.
    Run Keyword If
    ...    not ${opened}
    ...    Fail
    ...    Provider sheet did not open after the tap, with the live quote its precondition needs already confirmed above — that is a product defect, not a missing precondition.
    ${alt}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PROVIDER_OPTION_NONAUTO}    timeout=8s
    Run Keyword If    not ${alt}    Run Keywords
    ...    Dismiss Open Bottom Sheet
    ...    AND    Skip    Only the Auto row was offered — no priced provider row to read.
    ${text}=    Get Provider Row Text
    Dismiss Open Bottom Sheet
    Run Keyword If
    ...    '${text}' == '${EMPTY}'
    ...    Skip
    ...    iOS exposes only testIDs for the provider row's text (getTestProps overrides the label), so the price is unreachable — needs the id applied without replacing the label.
    ${num}=    Extract Price    ${text}
    Should Not Be Equal    ${num}    ${None}
    ...    Provider row states no price: ${text}
    Capture Page Screenshot

# ─── Multichain swap (PERA-5921..5924) ───────────────────────────────────────
# The chain filter only exists with two or more chains to choose between
# (toChainFilterOptions returns [] below that), and the confirmation detail rows only exist once a
# quote has been priced. On a single-network, fund-free run the honest assertion is that the filter
# is absent; everything else here is parked on the build or the funds it needs, rather than written
# as a probe that Skips and reports green.

Pay Asset Picker Offers No Chain Filter On A Single Network
    [Documentation]    SW-CF-01: with one network enabled there is nothing to filter
    ...                between, so the pay picker shows its list with no chain accessory.
    ...                toChainFilterOptions returns [] below two chains, so the accessory is absent by
    ...                design here and this fails if it ever renders unprompted.
    ...
    ...                The picker is opened inline rather than through Open Pay Asset Selector,
    ...                because that keyword ends by dismissing the sheet - the assertion has to run
    ...                while it is still open.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_PAY_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_PAY_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=20s
    Page Should Not Contain Element    ${SWAP_FROM_CHAIN_FILTER}
    ...    message=The pay picker rendered a chain filter on a single-network build.
    Capture Page Screenshot
    Dismiss Asset Picker

Receive Asset Picker Offers No Chain Filter On A Single Network
    [Documentation]    SW-CF-02: with one network enabled there is nothing to filter
    ...                between, so the receive picker shows its list with no chain accessory.
    ...                toChainFilterOptions returns [] below two chains, so the accessory is absent by
    ...                design here and this fails if it ever renders unprompted.
    ...
    ...                The picker is opened inline rather than through Open Receive Asset Selector,
    ...                because that keyword ends by dismissing the sheet - the assertion has to run
    ...                while it is still open.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=20s
    Page Should Not Contain Element    ${SWAP_TO_CHAIN_FILTER}
    ...    message=The receive picker rendered a chain filter on a single-network build.
    Capture Page Screenshot
    Dismiss Asset Picker

Pay Asset Picker Chain Filter Lists All And Each Network
    [Documentation]    SW-CF-03: with more than one network the pay picker carries the filter, an
    ...                All chip and one chip per network. Needs a multichain build (PERA-6321).
    Open Pay Asset Selector
    Wait Until Page Contains Element    ${SWAP_FROM_CHAIN_FILTER}    timeout=20s
    Page Should Contain Element    ${SWAP_FROM_CHAIN_CHIP_ALL}
    ${chips}=    Get Webelements    ${SWAP_FROM_CHAIN_CHIP_ANY}
    ${n}=    Get Length    ${chips}
    Should Be True    ${n} > 2
    ...    The chain filter rendered ${n} chip(s); All plus two networks is the minimum that makes it appear.
    Capture Page Screenshot

Receive Asset Picker Chain Filter Lists All And Each Network
    [Documentation]    SW-CF-04: the same for the receive picker. Needs a multichain build.
    Open Receive Asset Selector
    Wait Until Page Contains Element    ${SWAP_TO_CHAIN_FILTER}    timeout=20s
    Page Should Contain Element    ${SWAP_TO_CHAIN_CHIP_ALL}
    ${chips}=    Get Webelements    ${SWAP_TO_CHAIN_CHIP_ANY}
    ${n}=    Get Length    ${chips}
    Should Be True    ${n} > 2    The receive chain filter rendered only ${n} chip(s).
    Capture Page Screenshot

Confirmation Shows Route And Both Fee Lines
    [Documentation]    SW-CF-05: a priced quote's confirmation names the route it will take and
    ...                breaks the cost into a network fee and a provider fee, each carrying a
    ...                number rather than a placeholder. Needs a funded account to get a quote.
    Open Swap Confirmation For Quote
    Wait Until Page Contains Element    ${SWAP_CONFIRM_ROUTE}    timeout=30s
    Page Should Contain Element    ${SWAP_CONFIRM_NETWORK_FEE}
    Page Should Contain Element    ${SWAP_CONFIRM_PROVIDER_FEE}
    ${net}=    Get Text    ${SWAP_CONFIRM_NETWORK_FEE}
    ${num}=    Extract First Number    ${net}
    Should Not Be Equal    ${num}    ${None}    The network fee row carries no figure: ${net}
    Capture Page Screenshot

Cross Chain Confirmation Names The Receiving Account
    [Documentation]    SW-CF-06: a cross-chain quote settles into the user's own account on the
    ...                other chain, so the confirmation names that account and carries the
    ...                cross-chain note. Needs a funded account on both chains.
    Open Swap Confirmation For Cross Chain Quote
    Wait Until Page Contains Element    ${SWAP_CONFIRM_RECEIVE_ACCOUNT}    timeout=30s
    Page Should Contain Element    ${SWAP_CONFIRM_CROSS_CHAIN_NOTE}
    ${acct}=    Get Text    ${SWAP_CONFIRM_RECEIVE_ACCOUNT}
    Should Not Be Empty    ${acct}    The cross-chain confirmation names no receiving account.
    Capture Page Screenshot

Ethereum Swap Confirmation Warns About The Spend Approval
    [Documentation]    SW-CF-07: swapping an ERC-20 needs an allowance first, and the confirmation
    ...                says so before signing. Needs a funded Ethereum account on a multichain build.
    Open Swap Confirmation For Ethereum Quote
    Wait Until Page Contains Element    ${SWAP_CONFIRM_SPEND_APPROVAL_NOTE}    timeout=30s
    ${note}=    Get Text    ${SWAP_CONFIRM_SPEND_APPROVAL_NOTE}
    Should Not Be Empty    ${note}    The spend-approval note rendered with no text.
    Capture Page Screenshot

Open Swap Confirmation For Quote
    [Documentation]    Precondition for SW-CF-05. A confirmation sheet only exists once a provider
    ...                has priced a quote, which needs a funded account on a chain with a live swap
    ...                market. Android already has that flow in swap_execution.resource (Reach
    ...                Funded Mainnet Account For Swap -> Ensure USDC Receive Asset -> Enter Swap
    ...                Pay Amount And Get Quote -> Open Swap Confirmation); wire this to it when the
    ...                case is un-parked. It fails here rather than probing and skipping, so running
    ...                it deliberately says what is missing instead of reporting a false green.
    Fail    SW-CF-05 needs a funded account and a priced quote; wire this to the funded swap flow before un-parking.

Open Swap Confirmation For Cross Chain Quote
    [Documentation]    Precondition for SW-CF-06. Needs funded accounts on BOTH chains of the pair
    ...                and a multichain build, so the router can quote a cross-chain route.
    Fail    SW-CF-06 needs a multichain build and funds on both chains of the pair.

Open Swap Confirmation For Ethereum Quote
    [Documentation]    Precondition for SW-CF-07. Needs a funded Ethereum account on a multichain
    ...                build, holding an ERC-20 whose allowance is not yet granted.
    Fail    SW-CF-07 needs a multichain build and a funded Ethereum account holding an un-approved ERC-20.
