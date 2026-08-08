*** Settings ***
Library           AppiumLibrary
Resource          ../Resources/keywords/common.resource
Suite Setup       Open Test Application
Suite Teardown    Close Application

*** Test Cases ***
Probe Add Asset Search Overlay
    [Documentation]    On the add-asset screen the search input is a hidden overlay until the visible
    ...                (a11y-hidden) trigger bar is tapped. Capture geometry + confirm a coordinate tap
    ...                reveals searchable-list-search-input.
    Wait Until Page Contains Element    accessibility_id=account_selection_button    timeout=30s
    Wait Until Page Contains Element    accessibility_id=add_asset_button    timeout=20s
    Click Element    accessibility_id=add_asset_button
    Sleep    3s
    ${w}=    Get Window Width
    ${h}=    Get Window Height
    Log    ===PROBE=== window = ${w} x ${h}
    Log    ===PROBE=== ADD-ASSET SCREEN SOURCE FOLLOWS
    Log Source
    ${present_before}=    Run Keyword And Return Status    Page Should Contain Element    accessibility_id=searchable-list-search-input
    Log    ===PROBE=== searchable-list-search-input present BEFORE tap = ${present_before}
    # Coordinate tap on the search-bar region (just under the header). iPhone 15 Pro logical ~393x852.
    ${tx}=    Evaluate    int(${w} * 0.5)
    ${ty}=    Evaluate    int(${h} * 0.14)
    ${c1}=    Evaluate    (${tx}, ${ty})
    Log    ===PROBE=== tapping at ${tx},${ty}
    Run Keyword And Ignore Error    Tap With Positions    ${100}    ${c1}
    Sleep    2s
    ${present_after}=    Run Keyword And Return Status    Page Should Contain Element    accessibility_id=searchable-list-search-input
    Log    ===PROBE=== searchable-list-search-input present AFTER 0.14h tap = ${present_after}
    IF    not ${present_after}
        ${ty2}=    Evaluate    int(${h} * 0.18)
        ${c2}=    Evaluate    (${tx}, ${ty2})
        Log    ===PROBE=== retry tapping at ${tx},${ty2}
        Run Keyword And Ignore Error    Tap With Positions    ${100}    ${c2}
        Sleep    2s
        ${present_after2}=    Run Keyword And Return Status    Page Should Contain Element    accessibility_id=searchable-list-search-input
        Log    ===PROBE=== searchable-list-search-input present AFTER 0.18h tap = ${present_after2}
    END
    Log    ===PROBE=== POST-TAP SOURCE FOLLOWS
    Log Source
