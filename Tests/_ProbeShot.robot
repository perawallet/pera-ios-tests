*** Settings ***
Library           AppiumLibrary
Resource          ../Resources/keywords/common.resource
Suite Setup       Open Test Application
Suite Teardown    Close Application

*** Test Cases ***
Probe Screenshot Switcher Tap
    [Documentation]    Visual ground truth: screenshot home, tap account_selection_button, screenshot;
    ...                then raw-coordinate tap and screenshot. Look at the PNGs to see if the sheet opens.
    Wait Until Page Contains Element    accessibility_id=account_selection_button    timeout=30s
    Capture Page Screenshot    shot_00_home.png
    Click Element    accessibility_id=account_selection_button
    Sleep    2s
    Capture Page Screenshot    shot_01_after_click.png
    ${loc}=    Get Element Location    accessibility_id=account_selection_button
    ${sz}=    Get Element Size    accessibility_id=account_selection_button
    ${cx}=    Evaluate    int(${loc['x']} + ${sz['width']}/2)
    ${cy}=    Evaluate    int(${loc['y']} + ${sz['height']}/2)
    ${coord}=    Evaluate    (${cx}, ${cy})
    Tap With Positions    ${200}    ${coord}
    Sleep    2s
    Capture Page Screenshot    shot_02_after_coordtap.png
    # also try tapping the left avatar region explicitly (x near left of the row)
    ${lx}=    Evaluate    int(${loc['x']} + 25)
    ${lcoord}=    Evaluate    (${lx}, ${cy})
    Tap With Positions    ${200}    ${lcoord}
    Sleep    2s
    Capture Page Screenshot    shot_03_after_avatar_tap.png
