*** Settings ***
Library           AppiumLibrary
Resource          ../Resources/keywords/common.resource
Suite Setup       Open Test Application
Suite Teardown    Close Application

*** Test Cases ***
Probe Touch Button Vs Touchable
    [Documentation]    Decide whether onPress fires on RN Touchables on this build. Tap a native
    ...                bottom-nav button (Discover) vs a Touchable (account_screen_dropdown) and see
    ...                which navigates.
    Wait Until Page Contains Element    accessibility_id=account_selection_button    timeout=30s
    # 1) Native bottom-nav BUTTON: Discover
    ${disc}=    Run Keyword And Return Status    Wait Until Page Contains Element    xpath=//XCUIElementTypeButton[@name="Discover"]    timeout=10s
    Log    ===PROBE=== Discover button present = ${disc}
    Run Keyword And Ignore Error    Click Element    xpath=//XCUIElementTypeButton[@name="Discover"]
    Sleep    3s
    ${on_disc}=    Run Keyword And Return Status    Page Should Contain Element    accessibility_id=discover_screen
    ${off_home}=    Run Keyword And Return Status    Page Should Not Contain Element    accessibility_id=home_banners_strip
    Log    ===PROBE=== after Discover tap: discover_screen=${on_disc} left_home=${off_home}
    # go back home via Home tab
    Run Keyword And Ignore Error    Click Element    xpath=//XCUIElementTypeButton[@name="Home"]
    Sleep    2s
    # 2) Touchable: account_screen_dropdown (the ellipsis menu)
    ${dd}=    Run Keyword And Return Status    Page Should Contain Element    accessibility_id=account_screen_dropdown
    Log    ===PROBE=== account_screen_dropdown present = ${dd}
    Run Keyword And Ignore Error    Click Element    accessibility_id=account_screen_dropdown
    Sleep    3s
    Log    ===PROBE=== AFTER dropdown tap SOURCE FOLLOWS
    Log Source
    # 3) Also try tab_menu_button (bottom nav Menu — a Touchable in the tab bar)
    Run Keyword And Ignore Error    Click Element    accessibility_id=tab_menu_button
    Sleep    3s
    ${menu}=    Run Keyword And Return Status    Page Should Contain Element    accessibility_id=menu_settings_button
    Log    ===PROBE=== after tab_menu_button tap: menu_settings_button=${menu}
