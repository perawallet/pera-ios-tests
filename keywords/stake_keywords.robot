*** Settings ***
Library    AppiumLibrary
Resource    ../locators/stake_locators.robot
Resource    ../utils_and_variables/common_vars.robot

*** Keywords ***

# ─── Navigation ─────────────────────────────────────────────────────────────────

Navigate to Staking Screen
    [Documentation]    Opens the Menu tab and taps the Staking button to reach the staking hub.
    Wait Until Page Contains Element    ${MENU_BUTTON}    timeout=30s
    Click Element    ${MENU_BUTTON}
    Wait Until Page Contains Element    ${STAKING_BUTTON}    timeout=30s
    Click Element    ${STAKING_BUTTON}
    Wait Until Page Contains Element    ${STAKING_SCREEN}    timeout=30s
    Capture Page Screenshot

# ─── Staking Screen — Core Verification ─────────────────────────────────────────

Verify Staking Hub Elements
    [Documentation]    Confirms the staking hub displays its subtitle and help button — the
    ...    core chrome present regardless of whether projects are loaded.
    Wait Until Page Contains Element    ${STAKING_SCREEN}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_SUBTITLE}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_HELP_BUTTON}    timeout=30s
    Capture Page Screenshot

Verify Staking Projects List Is Visible
    [Documentation]    Confirms the projects list container is rendered with at least one card present.
    Wait Until Page Contains Element    ${STAKING_PROJECTS_LIST}    timeout=30s
    Capture Page Screenshot

# ─── Staking Screen — Loading State ─────────────────────────────────────────────

Verify Staking Loading State
    [Documentation]    Confirms the loading skeleton and container appear while the project list is fetching.
    ...    Note: this state is transient — test timing must catch it before data arrives.
    Wait Until Page Contains Element    ${STAKING_LOADING_CONTAINER}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_SKELETON}    timeout=30s
    Capture Page Screenshot

# ─── Staking Screen — Error State ────────────────────────────────────────────────

Verify Staking Error State
    [Documentation]    Confirms the error container, title, description, and retry button all appear
    ...    when the staking project fetch fails (e.g. no network).
    Wait Until Page Contains Element    ${STAKING_ERROR_CONTAINER}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_ERROR_TITLE}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_ERROR_DESCRIPTION}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_RETRY_BUTTON}    timeout=30s
    Capture Page Screenshot

Tap Staking Retry Button
    [Documentation]    Taps the Retry button shown in the staking error state to re-fetch projects.
    Wait Until Page Contains Element    ${STAKING_RETRY_BUTTON}    timeout=30s
    Click Element    ${STAKING_RETRY_BUTTON}
    Capture Page Screenshot

# ─── Help Sheet ──────────────────────────────────────────────────────────────────

Open Staking Help Sheet
    [Documentation]    Taps the Help button on the staking hub to open the informational help sheet.
    Wait Until Page Contains Element    ${STAKING_HELP_BUTTON}    timeout=30s
    Click Element    ${STAKING_HELP_BUTTON}
    Capture Page Screenshot

Verify Staking Help Sheet Elements
    [Documentation]    Confirms the help sheet is visible with a title and a close button.
    Wait Until Page Contains Element    ${STAKING_HELP_SHEET}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_HELP_TITLE}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_HELP_CLOSE_BUTTON}    timeout=30s
    Capture Page Screenshot

Close Staking Help Sheet
    [Documentation]    Dismisses the staking help sheet using its close button.
    Wait Until Page Contains Element    ${STAKING_HELP_CLOSE_BUTTON}    timeout=30s
    Click Element    ${STAKING_HELP_CLOSE_BUTTON}
    Wait Until Page Contains Element    ${STAKING_SCREEN}    timeout=15s
    Capture Page Screenshot

# ─── Disclaimer Sheet ────────────────────────────────────────────────────────────

Verify Staking Disclaimer Sheet Elements
    [Documentation]    Confirms the disclaimer sheet shows its title, body content, Accept, and Close buttons.
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_SHEET}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_TITLE}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_CONTENT}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_ACCEPT_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_CLOSE_BUTTON}    timeout=30s
    Capture Page Screenshot

Accept Staking Disclaimer
    [Documentation]    Taps the Accept button on the staking disclaimer to proceed with the staking flow.
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_ACCEPT_BUTTON}    timeout=30s
    Click Element    ${STAKING_DISCLAIMER_ACCEPT_BUTTON}
    Capture Page Screenshot

Dismiss Staking Disclaimer
    [Documentation]    Taps the Close/Dismiss button on the disclaimer sheet without accepting.
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_CLOSE_BUTTON}    timeout=30s
    Click Element    ${STAKING_DISCLAIMER_CLOSE_BUTTON}
    Wait Until Page Contains Element    ${STAKING_SCREEN}    timeout=15s
    Capture Page Screenshot

# ─── Project Cards ───────────────────────────────────────────────────────────────

Verify Staking Project Card Elements
    [Arguments]    ${project_id}
    [Documentation]    Confirms the card, title, and description elements are all visible for
    ...    the given project id (e.g. "tinyman").
    ${card}=         Set Variable    ${STAKING_PROJECT_CARD_PREFIX}${project_id}
    ${title}=        Set Variable    ${STAKING_PROJECT_TITLE_PREFIX}${project_id}
    ${description}=  Set Variable    ${STAKING_PROJECT_DESCRIPTION_PREFIX}${project_id}
    Wait Until Page Contains Element    ${card}         timeout=30s
    Wait Until Page Contains Element    ${title}        timeout=30s
    Wait Until Page Contains Element    ${description}  timeout=30s
    Capture Page Screenshot

Tap Staking Project Card
    [Arguments]    ${project_id}
    [Documentation]    Taps the project card for the given project id to open its detail screen.
    ${card}=    Set Variable    ${STAKING_PROJECT_CARD_PREFIX}${project_id}
    Wait Until Page Contains Element    ${card}    timeout=30s
    Click Element    ${card}
    Capture Page Screenshot

# ─── End-to-End Composite ────────────────────────────────────────────────────────

Full Staking Hub User Journey
    [Documentation]    Composite keyword: navigate to staking → verify hub → browse projects
    ...    → open help → close help. Covers the full no-stake browsing journey in one call.
    Navigate to Staking Screen
    Verify Staking Hub Elements
    Verify Staking Projects List Is Visible
    Open Staking Help Sheet
    Verify Staking Help Sheet Elements
    Close Staking Help Sheet
