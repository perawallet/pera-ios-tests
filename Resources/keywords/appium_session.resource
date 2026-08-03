*** Settings ***
Library         AppiumLibrary
Library         Process
Variables       ../variables/config.py


*** Keywords ***
Assert Simulator Can Reach Pera Api
    [Documentation]    Fails the run up front when the Pera API hosts do not resolve.
    ...
    ...                A resolver that does not answer for these hosts leaves the app looking
    ...                entirely healthy: it launches, every screen renders, and only the calls that
    ...                need the chain fail — surfacing as a network error deep inside a test, or a
    ...                panel that never leaves its loading state. That reads as a broken test rather
    ...                than a broken environment, which is how the equivalent Android fault cost
    ...                days on the multisig suites.
    ...
    ...                Resolved from THIS machine, which is the point: a simulator shares the host's
    ...                network stack, so the host's answer is the simulator's answer. A physical
    ...                iPhone has its own resolver that we cannot query, so the check is limited to
    ...                simulator runs rather than pretending to cover a device.
    IF    not ${NETWORK_PREFLIGHT}    RETURN
    IF    not ${IOS_IS_SIMULATOR}    RETURN
    FOR    ${host}    IN    @{NETWORK_PREFLIGHT_HOSTS}
        ${resolved}=    Run Keyword And Return Status
        ...    Evaluate    socket.getaddrinfo('${host}', 443)    modules=socket
        IF    not ${resolved}
            ${hint}=    Catenate
            ...    ${host} does not resolve on this machine, so the simulator cannot reach it either
            ...    and every chain-backed test will fail with a network error while the app still
            ...    looks fine. Fix DNS on the host and re-run.
            ...    Set NETWORK_PREFLIGHT=0 to skip this check.
            Fail    ${hint}
        END
    END

Launch iOS App Session
    [Documentation]    Starts Appium against a simulator, a connected iPhone, or BrowserStack.
    IF    '${TEST_TARGET}' != 'local'
        Open Application    ${BROWSERSTACK_URL}
        RETURN
    END
    Assert Simulator Can Reach Pera Api
    Hide Dev Menu Fab
    Launch Expo Dev Client At Metro
    IF    ${IOS_IS_SIMULATOR}
        # No signing caps on a simulator: xcodeOrgId / updatedWDABundleId make XCUITest
        # try to re-sign WebDriverAgent for a device and the session never starts.
        # autoLaunch=false so the dev client keeps the Metro url we just opened.
        Open Application    ${APPIUM_SERVER_URL}
        ...    platformName=iOS
        ...    automationName=XCUITest
        ...    udid=${IOS_DEVICE_UDID}
        ...    bundleId=${IOS_BUNDLE_ID}
        ...    autoLaunch=${EXPO_AUTO_LAUNCH}
        ...    snapshotMaxDepth=${IOS_SNAPSHOT_MAX_DEPTH}
        ...    wdaLaunchTimeout=${240000}
        ...    wdaConnectionTimeout=${240000}
        ...    newCommandTimeout=${300}
        ...    noReset=${True}
        ...    autoAcceptAlerts=${True}
    ELSE
        Open Application    ${APPIUM_SERVER_URL}
        ...    platformName=iOS
        ...    automationName=XCUITest
        ...    udid=${IOS_DEVICE_UDID}
        ...    bundleId=${IOS_BUNDLE_ID}
        ...    xcodeOrgId=${XCODE_ORG_ID}
        ...    xcodeSigningId=Apple Development
        ...    updatedWDABundleId=${WDA_BUNDLE_ID}
        ...    usePrebuiltWDA=${False}
        ...    snapshotMaxDepth=${IOS_SNAPSHOT_MAX_DEPTH}
        ...    wdaLaunchTimeout=${240000}
        ...    wdaConnectionTimeout=${240000}
        ...    newCommandTimeout=${300}
        ...    noReset=${True}
        ...    autoAcceptAlerts=${True}
        ...    showXcodeLog=${True}
    END
    Raise iOS Snapshot Depth
    Prepare Expo Dev Client If Present

Raise iOS Snapshot Depth
    [Documentation]    Lifts XCUITest's accessibility-tree depth cap for this session.
    ...
    ...                snapshotMaxDepth defaults to 50 and the app's RN tree is deeper, so on the
    ...                account screen everything below the header — the send/receive/swap/more panel
    ...                and the asset list — collapsed into a single empty node and locators failed
    ...                on elements that were plainly visible on screen.
    ...
    ...                It has to go through the settings endpoint: passing it as a capability is
    ...                accepted and then ignored, and `mobile: setSettings` is not implemented by
    ...                this driver, so POST it directly.
    ${sid}=    Get Appium SessionId
    ${body}=    Set Variable    {"settings":{"snapshotMaxDepth":${IOS_SNAPSHOT_MAX_DEPTH}}}
    ${res}=    Run Process    curl    -s    -X    POST
    ...    -H    Content-Type: application/json    -d    ${body}
    ...    ${APPIUM_SERVER_URL}/session/${sid}/appium/settings    stderr=STDOUT
    Log    snapshotMaxDepth -> ${IOS_SNAPSHOT_MAX_DEPTH}: ${res.stdout}

Launch Expo Dev Client At Metro
    [Documentation]    Opens the dev client on the Metro url before the session attaches, so it
    ...                lands in the JS app rather than the launcher's project list. Simulator only
    ...                (simctl); a physical device still uses the typed-URL path below.
    ...                No-op unless EXPO_DEV_CLIENT_SCHEME is set.
    IF    '${EXPO_DEV_CLIENT_SCHEME}' == '' or not ${IOS_IS_SIMULATOR}    RETURN
    Run Process    xcrun    simctl    terminate    ${IOS_DEVICE_UDID}    ${IOS_BUNDLE_ID}
    ...    stderr=STDOUT
    Sleep    1s
    Run Process    xcrun    simctl    openurl    ${IOS_DEVICE_UDID}    ${EXPO_DEV_CLIENT_URL}
    ...    stderr=STDOUT
    Sleep    ${EXPO_DEV_CLIENT_BOOT_WAIT}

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
    [Documentation]    Wipes app state before fresh-state tests. A simulator can be reset in place
    ...                with `simctl uninstall`; a real device needs the signed build reinstalled,
    ...                so it also needs IOS_APP_PATH. BrowserStack is controlled by its session
    ...                capabilities and is left alone.
    Return From Keyword If    '${TEST_TARGET}' != 'local'
    IF    ${IOS_IS_SIMULATOR}
        Run Process    xcrun    simctl    uninstall    ${IOS_DEVICE_UDID}    ${IOS_BUNDLE_ID}
        ...    timeout=60s    stderr=STDOUT
        Run Process    xcrun    simctl    install    ${IOS_DEVICE_UDID}    ${IOS_APP_PATH}
        ...    timeout=120s    stderr=STDOUT
        # The reinstall drops the dev-menu preferences, so re-apply them before the next launch.
        Hide Dev Menu Fab
        RETURN
    END
    Return From Keyword If    '${IOS_APP_PATH}' == ''
    Run Process    xcrun    devicectl    device    uninstall    app
    ...    --device    ${IOS_DEVICE_UDID}    ${IOS_BUNDLE_ID}
    ...    timeout=60s    stderr=STDOUT
    Run Process    xcrun    devicectl    device    install    app
    ...    --device    ${IOS_DEVICE_UDID}    ${IOS_APP_PATH}
    ...    timeout=120s    stderr=STDOUT

Hide Dev Menu Fab
    [Documentation]    Turns off expo-dev-menu's floating action button.
    ...                It is an overlay window above the app; leaving it on both steals taps near
    ...                the top-right header controls and adds a full-screen window to the
    ...                accessibility tree. Simulator only — a real device has no defaults access.
    Return From Keyword If    not ${IOS_IS_SIMULATOR}
    Run Keyword And Ignore Error    Run Process    xcrun    simctl    spawn    ${IOS_DEVICE_UDID}
    ...    defaults    write    ${IOS_BUNDLE_ID}    EXDevMenuShowFloatingActionButton    -bool
    ...    false    stderr=STDOUT
