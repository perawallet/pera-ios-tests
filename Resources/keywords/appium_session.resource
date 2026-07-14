*** Settings ***
Library    AppiumLibrary
Library    Process
Variables    ../variables/config.py

*** Keywords ***
Launch iOS App Session
    [Documentation]    Starts Appium against either a connected iPhone or BrowserStack.
    IF    '${TEST_TARGET}' == 'local'
        Open Application    ${APPIUM_SERVER_URL}
        ...    platformName=iOS
        ...    automationName=XCUITest
        ...    udid=${IOS_DEVICE_UDID}
        ...    bundleId=${IOS_BUNDLE_ID}
        ...    xcodeOrgId=${XCODE_ORG_ID}
        ...    xcodeSigningId=Apple Development
        ...    updatedWDABundleId=${WDA_BUNDLE_ID}
        ...    usePrebuiltWDA=${False}
        ...    wdaLaunchTimeout=${240000}
        ...    wdaConnectionTimeout=${240000}
        ...    newCommandTimeout=${300}
        ...    noReset=${True}
        ...    autoAcceptAlerts=${True}
        ...    showXcodeLog=${True}
        Prepare Expo Dev Client If Present
    ELSE
        Open Application    ${BROWSERSTACK_URL}
    END

Prepare Expo Dev Client If Present
    [Documentation]    Local installs are often Expo development clients. Connect to Metro,
    ...                dismiss the first-run developer-menu intro, then return to the app UI.
    IF    '${TEST_TARGET}' != 'local'    RETURN
    ${on_launcher}=    Run Keyword And Return Status
    ...    Wait Until Page Contains    Development Build    timeout=10s
    Return From Keyword If    not ${on_launcher}
    Click Element    xpath=//XCUIElementTypeTextField
    Clear Text    xpath=//XCUIElementTypeTextField
    Input Text    xpath=//XCUIElementTypeTextField    ${EXPO_DEV_SERVER_URL}
    Click Element    xpath=//XCUIElementTypeButton[@name='Connect']
    Wait Until Page Contains    developer menu    timeout=120s
    ${continue}=    Run Keyword And Return Status
    ...    Wait Until Page Contains    Continue    timeout=15s
    Run Keyword If    ${continue}    Click Element    xpath=//XCUIElementTypeButton[@name='Continue']
    Run Keyword If    ${continue}    Sleep    2s
    Dismiss Expo Dev Menu Overlay If Present
    Sleep    3s

Dismiss Expo Dev Menu Overlay If Present
    [Documentation]    Closes the Expo developer menu overlay after the intro Continue tap.
    ${w}=    Get Window Width
    ${h}=    Get Window Height
    ${x}=    Evaluate    int(${w} * 0.5)
    ${y}=    Evaluate    int(${h} * 0.08)
    Execute Script    mobile: tap    x=${x}    y=${y}

Reset Local App To Welcome
    [Documentation]    Reinstalls the signed app before fresh-state tests on a real device.
    ...                BrowserStack remains controlled by its session capabilities.
    IF    '${TEST_TARGET}' != 'local' or '${IOS_APP_PATH}' == ''
        RETURN
    END
    Run Process    xcrun    devicectl    device    uninstall    app
    ...    --device    ${IOS_DEVICE_UDID}    ${IOS_BUNDLE_ID}
    ...    timeout=60s    stderr=STDOUT
    Run Process    xcrun    devicectl    device    install    app
    ...    --device    ${IOS_DEVICE_UDID}    ${IOS_APP_PATH}
    ...    timeout=120s    stderr=STDOUT
