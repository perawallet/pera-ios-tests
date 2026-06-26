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
    ELSE
        Open Application    ${BROWSERSTACK_URL}
    END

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
