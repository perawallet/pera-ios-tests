# *** Settings ***
# Resource    ../keywords/common_keywords.robot
# Resource    ../keywords/stake_keywords.robot
# Test Setup      Open Test Application
# Test Teardown   Close app

# *** Test Cases ***

# # ─── Staking — Navigation & Hub Entry ───────────────────────────────────────────

# Test User can navigate to the Staking hub from the Menu
#     [Tags]    smoke    staking    navigation
#     [Documentation]    Opening the Menu and tapping Staking must load the staking hub screen
#     ...    with the subtitle and Help button visible — confirming the entry point works.
#     Navigate to Staking Screen
#     Verify Staking Hub Elements

# Test Staking hub displays the list of available staking projects
#     [Tags]    smoke    staking
#     [Documentation]    After the staking screen loads, the projects list must be rendered
#     ...    with at least one project card present — confirming the data fetch succeeded.
#     Navigate to Staking Screen
#     Verify Staking Projects List Is Visible

# # ─── Staking — Screen States ─────────────────────────────────────────────────────

# Test Staking shows a loading skeleton while projects are being fetched
#     [Tags]    regression    staking    state    loading
#     [Documentation]    The staking hub must display a loading skeleton container while
#     ...    the project list is being fetched from the network. This verifies the loading
#     ...    state UI is wired up correctly before data arrives.
#     ...    Note: timing-sensitive — test must observe this state before data loads.
#     Navigate to Staking Screen
#     Verify Staking Loading State

# Test Staking shows an error state with a Retry button on fetch failure
#     [Tags]    regression    staking    state    error
#     [Documentation]    When the staking project fetch fails (e.g. no network or server error)
#     ...    the screen must display an error container with title, description, and a Retry
#     ...    button so the user can recover without restarting the app.
#     Navigate to Staking Screen
#     Verify Staking Error State

# Test Tapping Retry in the error state re-initiates the project fetch
#     [Tags]    regression    staking    state    error
#     [Documentation]    The Retry button in the staking error state must be tappable.
#     ...    Tapping it must attempt to reload the staking projects list.
#     Navigate to Staking Screen
#     Verify Staking Error State
#     Tap Staking Retry Button

# # ─── Staking — Help Sheet ────────────────────────────────────────────────────────

# Test User can open the Staking help sheet to read about staking
#     [Tags]    regression    staking    help
#     [Documentation]    Tapping the Help button on the staking hub must open an informational
#     ...    sheet with a title and a close button — giving users context on how staking works.
#     Navigate to Staking Screen
#     Open Staking Help Sheet
#     Verify Staking Help Sheet Elements

# Test User can dismiss the Staking help sheet and return to the hub
#     [Tags]    regression    staking    help
#     [Documentation]    The help sheet must be dismissible via its close button. After dismissal
#     ...    the user must land back on the staking hub, not exit the section entirely.
#     Navigate to Staking Screen
#     Open Staking Help Sheet
#     Close Staking Help Sheet

# # ─── Staking — Disclaimer Sheet ──────────────────────────────────────────────────

# Test Staking disclaimer sheet displays all required information
#     [Tags]    regression    staking    disclaimer
#     [Documentation]    The staking disclaimer must render its title, body content explaining
#     ...    the risks, an Accept button, and a Close button — all four elements must be present
#     ...    before the user can commit to staking.
#     Navigate to Staking Screen
#     Verify Staking Disclaimer Sheet Elements

# Test User can dismiss the disclaimer without accepting to proceed
#     [Tags]    regression    staking    disclaimer
#     [Documentation]    The disclaimer must be dismissible without accepting — the user must
#     ...    be able to exit the flow and return to the staking hub without being forced to
#     ...    accept the terms to continue browsing.
#     Navigate to Staking Screen
#     Verify Staking Disclaimer Sheet Elements
#     Dismiss Staking Disclaimer

# Test User can accept the disclaimer to proceed with staking
#     [Tags]    regression    staking    disclaimer    critical
#     [Documentation]    Tapping Accept on the disclaimer must allow the user to proceed past
#     ...    the disclaimer gate into the actual staking flow. This is the critical path
#     ...    for any user intending to stake their assets.
#     Navigate to Staking Screen
#     Verify Staking Disclaimer Sheet Elements
#     Accept Staking Disclaimer

# # ─── Staking — Project Cards ─────────────────────────────────────────────────────

# Test Staking project card shows title and description for each project
#     [Tags]    regression    staking    projects
#     [Documentation]    Each staking project card must display its project title and description
#     ...    so the user can understand the project before tapping into its detail screen.
#     Navigate to Staking Screen
#     Verify Staking Projects List Is Visible
#     Verify Staking Project Card Elements    tinyman

# Test User can tap a staking project card to view its details
#     [Tags]    regression    staking    projects    critical
#     [Documentation]    Tapping a project card must navigate to the project's detail screen
#     ...    where the user can see APY, terms, and initiate a stake. This is the gateway
#     ...    to the core staking transaction flow.
#     Navigate to Staking Screen
#     Verify Staking Projects List Is Visible
#     Tap Staking Project Card    tinyman

# # ─── Staking — End-to-End Journey ───────────────────────────────────────────────

# Test Complete staking hub browsing journey — navigate, explore, read help
#     [Tags]    critical    staking    e2e
#     [Documentation]    Full end-to-end user journey through the staking hub:
#     ...    1. Navigate to the staking hub via Menu
#     ...    2. Verify the hub and project list are rendered
#     ...    3. Open the Help sheet and read it
#     ...    4. Close the Help sheet and return to the hub
#     ...    This covers the complete no-stake browsing experience in one test.
#     Full Staking Hub User Journey
