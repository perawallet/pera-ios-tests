*** Settings ***
Library         AppiumLibrary
Variables       ../variables/config.py
Resource        appium_session.resource


*** Variables ***
# Terms & Conditions acceptance gate (PERA-4468) — bottom sheet shown after tapping Create/Import
# on a fresh install. Defined here (not in onboarding locators) so every suite that reaches a
# wallet via common setup keywords can resolve it. testID -> name/label on iOS.
# accessibility_id, not a wildcard xpath: the sheet renders the whole legal document and an //*[...]
# scan over that tree does not resolve, so the gate silently stayed up and onboarding never advanced.
${TERMS_AGREE_BUTTON}       accessibility_id=terms_agree_button


*** Keywords ***
Handle Terms Gate If Present
    [Documentation]    PERA-4468: tapping Create/Import on a fresh install opens a Terms &
    ...                Conditions bottom sheet that must be accepted before the flow proceeds.
    ...                Tolerant no-op once the current terms version is already accepted.
    ...
    ...                30s, not 8s: the sheet renders the whole legal document and a cold first
    ...                install can take far longer than 8s, after which the flow used to continue
    ...                silently with the gate still up. The settle sleep matters too — the button
    ...                enters the tree while the sheet is still animating, and a tap at its final
    ...                position then lands on the BACKDROP, dismissing the gate without accepting
    ...                it. Retried until the button is genuinely gone.
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${TERMS_AGREE_BUTTON}    timeout=30s
    Return From Keyword If    not ${shown}
    Sleep    3s
    FOR    ${i}    IN RANGE    3
        Run Keyword And Ignore Error    Click Element Center    ${TERMS_AGREE_BUTTON}
        Sleep    2s
        ${still_up}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${TERMS_AGREE_BUTTON}
        Return From Keyword If    not ${still_up}
        Sleep    1s
    END

Click Element Center
    [Documentation]    Taps the centre of an element by coordinates.
    ...                Some RN nodes accept a raw tap but not Click Element, which reports success
    ...                while nothing happens — the T&C agree button is one of them.
    [Arguments]    ${locator}
    Wait Until Page Contains Element    ${locator}    timeout=30s
    ${loc}=    Get Element Location    ${locator}
    ${size}=    Get Element Size    ${locator}
    # $loc / $size (no braces) pass the Python objects into Evaluate. With ${loc}['x'] Robot does its
    # own lookup and the key becomes the literal "'x'" including quotes, which fails.
    ${x}=    Evaluate    int($loc['x']) + int($size['width']) // 2
    ${y}=    Evaluate    int($loc['y']) + int($size['height']) // 2
    @{pos}=    Create List    ${x}    ${y}
    Tap With Positions    ${300}    ${pos}

Close app
    [Documentation]    Closes the current application session.
    Close Application

Open Test Application
    [Documentation]    Opens the app and creates/navigates to an account for non-onboarding tests.
    Launch iOS App Session
    Sleep    5s
    Dismiss App Launch Notification Prompt
    Ensure Account Exists
    Dismiss Random Overlays

Open Test Application For Onboarding
    [Documentation]    Opens the app on a clean welcome screen when running locally.
    Reset Local App To Welcome
    Launch iOS App Session
    Sleep    3s
    Dismiss App Launch Notification Prompt

Dismiss App Launch Notification Prompt
    [Documentation]    Dismisses the system notification permission dialog if shown at launch.
    ${allow_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible
    ...    xpath=//XCUIElementTypeButton[@name="Allow"]
    ...    timeout=8s
    IF    ${allow_visible}
        Click Element    xpath=//XCUIElementTypeButton[@name="Allow"]
        Sleep    2s
    END

Ensure Account Exists
    [Documentation]    Returns to home or welcome before ensuring an account exists.
    Navigate To Known State
    ${welcome_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible
    ...    accessibility_id=onboarding_create_wallet_button
    ...    timeout=10s
    IF    ${welcome_visible}    Create Quick Test Wallet

Navigate To Known State
    [Documentation]    Bounded recovery from screens or sheets left by an earlier local test.
    FOR    ${i}    IN RANGE    8
        Dismiss Random Overlays
        ${home}=    Run Keyword And Return Status
        ...    Element Should Be Visible
        ...    accessibility_id=account_selection_button
        ${welcome}=    Run Keyword And Return Status
        ...    Element Should Be Visible
        ...    accessibility_id=onboarding_create_wallet_button
        IF    ${home} or ${welcome}    RETURN
        ${backed}=    Run Keyword And Return Status    Click Element    accessibility_id=navigation_back_button
        IF    not ${backed}
            ${home_tab}=    Run Keyword And Return Status    Click Element    accessibility_id=Home
            IF    not ${home_tab}
                ${width}=    Get Window Width
                ${center_x}=    Evaluate    int(${width}) // 2
                Run Keyword And Ignore Error
                ...    Swipe    start_x=${center_x}    start_y=180    end_x=${center_x}    end_y=700    duration=400
            END
        END
        Sleep    0.6s
    END

Create Quick Test Wallet
    [Documentation]    Creates a wallet with the default auto-generated name for test setup purposes.
    # Retried as a unit: the T&C gate is animated, and a tap that lands on its backdrop dismisses it
    # WITHOUT accepting, leaving us back on welcome with nothing to wait for. Re-tapping Create
    # re-raises the gate, so the next pass recovers instead of failing the whole suite.
    FOR    ${attempt}    IN RANGE    3
        Click Element    accessibility_id=onboarding_create_wallet_button
        Handle Terms Gate If Present
        ${reached}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible    accessibility_id=name_account_finish_button
        ...    timeout=25s
        IF    ${reached}    BREAK
        Log    Create-wallet attempt ${attempt} did not reach the name screen; retrying    WARN
    END
    Wait Until Element Is Visible    accessibility_id=name_account_finish_button    timeout=30s
    Click Element    accessibility_id=name_account_finish_button
    Dismiss PIN Prompt If Showing
    Dismiss Banners Carousel Modal If Present
    Wait Until Page Contains Element    accessibility_id=account_selection_button    timeout=30s

Dismiss PIN Prompt If Showing
    [Documentation]    Dismisses the PIN security prompt that appears after first wallet creation in new app builds.
    ${pin_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible
    ...    accessibility_id=pin_security_prompt_not_now_button
    ...    timeout=8s
    IF    ${pin_visible}
        Click Element    accessibility_id=pin_security_prompt_not_now_button
        Sleep    2s
    END

Dismiss Random Overlays
    [Documentation]    Clears known first-run overlays without waiting when absent.
    Dismiss Overlay If Present    accessibility_id=age-gate-declaration-confirm
    Dismiss Overlay If Present    accessibility_id=I am 18 or older
    Dismiss Overlay If Present    accessibility_id=pin_security_prompt_not_now_button
    Dismiss Overlay If Present    xpath=//XCUIElementTypeButton[@name="Allow"]

Dismiss Overlay If Present
    [Arguments]    ${locator}
    ${present}=    Run Keyword And Return Status    Element Should Be Visible    ${locator}
    IF    ${present}
        Run Keyword And Ignore Error    Click Element    ${locator}
        Sleep    0.3s
    END

Dismiss Banners Carousel Modal If Present
    [Documentation]    v7.0.1 shows a promo "banners carousel" modal over Home after the first wallet
    ...                creation; it occludes account_selection_button so a Wait-Until-Visible on Home
    ...                fails. Close it if present. No-op on later launches / when absent.
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible
    ...    accessibility_id=banners_carousel_modal_close
    ...    timeout=8s
    IF    ${shown}
        Click Element    accessibility_id=banners_carousel_modal_close
        Sleep    1s
    END
