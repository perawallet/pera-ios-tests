*** Settings ***
Library    AppiumLibrary

*** Variables ***
# Discover = chrome-less full-screen WebView (remote Pera discover site); account-independent, only
# age-gated. Native surface = tab + age-gate + WebView container. In-page content is remote HTML.
${DISCOVER_TAB}                   xpath=//XCUIElementTypeButton[@name="Discover" or @label="Discover"]
${DISCOVER_WEBVIEW}               xpath=//XCUIElementTypeWebView
${DISCOVER_ACCOUNT_BUTTON}        accessibility_id=account_selection_button
${DISCOVER_HOME_TAB}              xpath=//XCUIElementTypeButton[@name="Home" or @label="Home"]
${DISCOVER_AGE_CONFIRM}           xpath=//*[@label='I am 18 or older' or @name='I am 18 or older']
${DISCOVER_AGE_LOADING}           accessibility_id=age-gate-loading
${DISCOVER_AGE_DECLARATION}       accessibility_id=age-gate-declaration
${DISCOVER_AGE_RETRY}             accessibility_id=age-gate-retry
