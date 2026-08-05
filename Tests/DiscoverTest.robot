*** Settings ***
Documentation       Discover — iOS. Mirrors the Android Discover suite. Discover is a chrome-less
...                 full-screen WebView loading the remote Pera discover site; account-independent
...                 (only age-gated). Covers the natively-assertable surface: tab opens the WebView,
...                 age-gate flow, reload-on-return. In-page content is remote HTML (out of scope).

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/discover.resource

Suite Setup         Open Test Application
Suite Teardown      Close app


*** Test Cases ***
D-01 Discover Tab Loads Web Content
    [Tags]    Discover    smoke    p0    severity:critical    reliability:stable    rc
    Verify Discover WebView Loaded

D-02 Age Gate Declaration Accept
    [Tags]    Discover    regression    p1    severity:major    reliability:stable
    Verify Discover Age Declaration Flow

D-03 Discover Reloads After Tab Switch
    [Tags]    Discover    regression    p1    severity:major    reliability:stable
    Verify Discover Reloads After Tab Switch
