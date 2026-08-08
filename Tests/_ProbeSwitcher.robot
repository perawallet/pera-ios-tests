*** Settings ***
Library           AppiumLibrary
Resource          ../Resources/keywords/common.resource
Suite Setup       Open Test Application
Suite Teardown    Close Application

*** Test Cases ***
Probe Account Switcher Open
    [Documentation]    Create wallet, dismiss banner, tap account_selection_button, dump source to
    ...                diagnose why the AccountMenu sheet does not open on iOS.
    # Open Test Application already created a wallet via Ensure Account Exists; we are on Home.
    Wait Until Page Contains Element    accessibility_id=account_selection_button    timeout=30s
    Log    ===PROBE=== BEFORE TAP SOURCE FOLLOWS
    Log Source
    ${count}=    Get Matching Xpath Count    //*[@name="account_selection_button"]
    Log    ===PROBE=== account_selection_button node count BEFORE tap = ${count}
    Click Element    accessibility_id=account_selection_button
    Sleep    3s
    ${add1}=    Run Keyword And Return Status    Page Should Contain Element    accessibility_id=account_menu_add_account_button
    Log    ===PROBE=== add present after PLAIN Click = ${add1}
    # Fallback A: AppiumLibrary Tap (pointer-action tap on the element center).
    IF    not ${add1}
        Run Keyword And Ignore Error    Tap    accessibility_id=account_selection_button
        Sleep    3s
        ${add2}=    Run Keyword And Return Status    Page Should Contain Element    accessibility_id=account_menu_add_account_button
        Log    ===PROBE=== add present after Tap = ${add2}
    ELSE
        ${add2}=    Set Variable    ${True}
    END
    # Fallback B: raw coordinate tap at the element's rect center.
    IF    not ${add2}
        ${loc}=    Get Element Location    accessibility_id=account_selection_button
        ${sz}=    Get Element Size    accessibility_id=account_selection_button
        ${cx}=    Evaluate    int(${loc['x']} + ${sz['width']}/2)
        ${cy}=    Evaluate    int(${loc['y']} + ${sz['height']}/2)
        ${coord}=    Evaluate    (${cx}, ${cy})
        Log    ===PROBE=== coord-tapping center = ${cx},${cy}
        Run Keyword And Ignore Error    Tap With Positions    ${100}    ${coord}
        Sleep    3s
        ${add3}=    Run Keyword And Return Status    Page Should Contain Element    accessibility_id=account_menu_add_account_button
        Log    ===PROBE=== add present after Tap With Positions = ${add3}
    END
    Log    ===PROBE=== AFTER TAP SOURCE FOLLOWS
    Log Source
