*** Settings ***
Library           AppiumLibrary
Library           Collections
Resource          ../Resources/keywords/common.resource
Suite Setup       Open Test Application
Suite Teardown    Close Application

*** Test Cases ***
Probe Tap Strategies On Switcher
    [Documentation]    Try the remaining tap strategies against account_selection_button and screenshot
    ...                after each. A screenshot showing the AccountMenu sheet = that strategy works.
    Wait Until Page Contains Element    accessibility_id=account_selection_button    timeout=30s
    ${loc}=    Get Element Location    accessibility_id=account_selection_button
    ${sz}=    Get Element Size    accessibility_id=account_selection_button
    ${cx}=    Evaluate    int(${loc['x']} + ${sz['width']}/2)
    ${cy}=    Evaluate    int(${loc['y']} + ${sz['height']}/2)

    # Strategy A: native mobile: tap at coordinates
    Run Keyword And Ignore Error    Execute Script    mobile: tap    ${{ {'x': $cx, 'y': $cy} }}
    Sleep    2s
    ${a}=    Run Keyword And Return Status    Page Should Contain Element    accessibility_id=account_menu_add_account_button
    Log    ===PROBE=== A mobile:tap opened sheet = ${a}
    Capture Page Screenshot    strat_A_mobiletap.png

    # Strategy B: mobile: tap with element id
    ${el}=    Get WebElement    accessibility_id=account_selection_button
    Run Keyword And Ignore Error    Execute Script    mobile: tap    ${{ {'elementId': $el.id} }}
    Sleep    2s
    ${b}=    Run Keyword And Return Status    Page Should Contain Element    accessibility_id=account_menu_add_account_button
    Log    ===PROBE=== B mobile:tap(element) opened sheet = ${b}
    Capture Page Screenshot    strat_B_mobiletap_el.png

    # Strategy C: double tap
    Run Keyword And Ignore Error    Tap With Number Of Taps    accessibility_id=account_selection_button    2    1
    Sleep    2s
    ${c}=    Run Keyword And Return Status    Page Should Contain Element    accessibility_id=account_menu_add_account_button
    Log    ===PROBE=== C double-tap opened sheet = ${c}
    Capture Page Screenshot    strat_C_doubletap.png

    # Strategy D: long-press via W3C positions (longer duration)
    ${coord}=    Evaluate    (${cx}, ${cy})
    Run Keyword And Ignore Error    Tap With Positions    ${800}    ${coord}
    Sleep    2s
    ${d}=    Run Keyword And Return Status    Page Should Contain Element    accessibility_id=account_menu_add_account_button
    Log    ===PROBE=== D long-press opened sheet = ${d}
    Capture Page Screenshot    strat_D_longpress.png

    # Control: does mobile: tap open the account_screen_dropdown menu (a different home touchable)?
    ${dloc}=    Run Keyword And Return Status    Page Should Contain Element    accessibility_id=account_screen_dropdown
    Log    ===PROBE=== dropdown present = ${dloc}
