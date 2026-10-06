*** Settings ***
Documentation       Contacts section test suite — full lifecycle coverage.
...                 Suite Setup opens the app once, creates a fresh wallet, dismisses the
...                 PIN prompt, and navigates to the Contacts screen (empty state).
...                 Tests run in order and share state: early tests verify the empty state,
...                 a contact is added mid-suite, later tests operate on that contact,
...                 and the final test deletes it and restores the empty state.
...                 Suite Teardown closes the app.

Resource            ../Resources/keywords/common_session.resource
Resource            ../Resources/keywords/contacts.resource

Suite Setup         Contacts Suite Setup
Suite Teardown      Close app


*** Variables ***
${TEST_CONTACT_NAME}            AutoTestContact
${TEST_CONTACT_NAME_EDITED}     AutoTestEdited
${TEST_CONTACT_ADDRESS}         CBLWUBRWCWNKZ2Y2Q5HFKN7XISNBVAN47422MZOKH5OGCZ3H5JYLTDPLOA


*** Test Cases ***
Test User should see empty state when no contacts exist
    [Documentation]    After fresh wallet creation the contacts list is empty.
    ...                Verifies the "Add Contact" button in the empty view is visible.
    [Tags]    Contacts    EmptyState    p2    severity:minor    reliability:stable
    Verify Contacts Empty State

Test User should be able to navigate to Add Contact screen from empty state
    [Documentation]    Taps the Add Contact button in the empty state.
    ...                Verifies the Add Contact screen loads (form and save button visible),
    ...                then navigates back without saving.
    [Tags]    Contacts    AddContact    p2    severity:minor    reliability:stable
    Navigate to Add Contact Screen From Empty State
    Wait Until Page Contains Element    ${CONTACT_NAME_INPUT}    timeout=15s
    Wait Until Page Contains Element    ${CONTACT_ADDRESS_INPUT}    timeout=10s
    Click Element    ${BACK_BUTTON}
    Verify Contacts Empty State

Test User should be able to add a new contact
    [Documentation]    Navigates to Add Contact from empty state, fills name and address,
    ...                and saves. Verifies the contacts list screen appears (no longer empty).
    [Tags]    Contacts    AddContact    p1    severity:major    reliability:stable
    Navigate to Add Contact Screen From Empty State
    Fill Contact Form    ${TEST_CONTACT_NAME}    ${TEST_CONTACT_ADDRESS}
    Save Contact
    Wait Until Page Contains Element    ${CONTACTS_SEARCH_INPUT}    timeout=20s
    Capture Page Screenshot
    Log    New contact saved successfully — contacts list is now visible.

Test User should see the contact in the contacts list
    [Documentation]    Verifies the newly added contact row is visible in the list.
    [Tags]    Contacts    ContactList    p2    severity:minor    reliability:stable
    Ensure On Contacts List
    ${contact_row}=    Set Variable    accessibility_id=contact_row_${TEST_CONTACT_ADDRESS}
    Wait Until Page Contains Element    ${contact_row}    timeout=15s
    Capture Page Screenshot
    Log    Contact row verified in contacts list.

Test User should be able to search for a contact
    [Documentation]    Types the contact name into the search input and verifies the
    ...                matching contact row remains visible.
    [Tags]    Contacts    Search    p1    severity:major    reliability:stable
    Ensure On Contacts List
    Search Contacts    ${TEST_CONTACT_NAME}
    ${contact_row}=    Set Variable    accessibility_id=contact_row_${TEST_CONTACT_ADDRESS}
    Wait Until Page Contains Element    ${contact_row}    timeout=15s
    Capture Page Screenshot
    Log    Contact found via search.

Test User should be able to clear search and see full list
    [Documentation]    Clears the search field and verifies the contact row is still visible.
    [Tags]    Contacts    Search    p2    severity:minor    reliability:stable
    Ensure On Contacts List
    Clear Contact Search
    ${contact_row}=    Set Variable    accessibility_id=contact_row_${TEST_CONTACT_ADDRESS}
    Wait Until Page Contains Element    ${contact_row}    timeout=15s
    Capture Page Screenshot
    Log    Full contacts list restored after clearing search.

Test User should be able to open View Contact screen by tapping a row
    [Documentation]    Taps a contact row and verifies the View Contact screen loads
    ...                with share, edit, and QR action buttons in the header.
    [Tags]    Contacts    ViewContact    p2    severity:blocker    reliability:stable
    Ensure On Contacts List
    Tap Contact Row    ${TEST_CONTACT_ADDRESS}
    Verify View Contact Screen

Test User should be able to open QR sheet from View Contact screen
    [Documentation]    Taps the QR icon on the View Contact screen to open the contact
    ...                QR sheet. Verifies the sheet with copy and share buttons, then closes.
    [Tags]    Contacts    QR    p2    severity:minor    reliability:stable
    Ensure On View Contact Screen
    Wait Until Page Contains Element    ${VIEW_CONTACT_QR_BUTTON}    timeout=10s
    Click Element    ${VIEW_CONTACT_QR_BUTTON}
    Verify Contact QR Sheet
    Close Contact QR Sheet By Swipe
    Wait Until Page Contains Element    ${VIEW_CONTACT_SHARE_BUTTON}    timeout=15s

Test User should be able to open QR sheet from the contacts list row
    [Documentation]    Returns to the contacts list, then taps the QR icon button on the
    ...                contact row directly. Verifies the QR sheet and closes it.
    [Tags]    Contacts    QR    p2    severity:minor    reliability:stable
    Ensure On View Contact Screen
    Click Element    ${BACK_BUTTON}
    Verify Contacts List Screen
    Tap Contact QR Button In Row    ${TEST_CONTACT_ADDRESS}
    Verify Contact QR Sheet
    Close Contact QR Sheet By Swipe
    Verify Contacts List Screen

Test User should be able to navigate to Edit Contact screen
    [Documentation]    Taps a contact row, then taps the edit button in the header.
    ...                Verifies the Edit Contact screen with Done and Delete buttons.
    [Tags]    Contacts    EditContact    p2    severity:minor    reliability:stable
    Ensure On Contacts List
    Tap Contact Row    ${TEST_CONTACT_ADDRESS}
    Navigate to Edit Contact Screen
    Wait Until Page Contains Element    ${EDIT_CONTACT_DELETE_BUTTON}    timeout=10s
    Capture Page Screenshot
    Log    Edit Contact screen verified.

Test User should be able to edit a contact name and save
    [Documentation]    Clears the name field, types a new name, and taps Done.
    ...                Verifies the View Contact screen is shown after saving.
    [Tags]    Contacts    EditContact    p1    severity:major    reliability:stable
    Ensure On Edit Contact Screen
    Wait Until Page Contains Element    ${CONTACT_NAME_INPUT}    timeout=10s
    Clear Text    ${CONTACT_NAME_INPUT}
    Input Text    ${CONTACT_NAME_INPUT}    ${TEST_CONTACT_NAME_EDITED}
    Save Edited Contact
    Capture Page Screenshot
    Log    Contact name edited to ${TEST_CONTACT_NAME_EDITED}.

Test User should be able to cancel contact deletion
    [Documentation]    Navigates to Edit Contact, taps Delete, verifies the confirmation
    ...                sheet appears with confirm and cancel buttons, then cancels.
    [Tags]    Contacts    DeleteContact    p1    severity:major    reliability:stable
    Ensure On View Contact Screen
    Navigate to Edit Contact Screen
    Open Delete Contact Confirmation
    Cancel Delete Contact
    Log    Delete cancelled — contact still exists.

Test User should be able to delete a contact
    [Documentation]    Navigates to Edit Contact, taps Delete, and confirms.
    ...                Verifies the contacts screen returns to empty state after deletion.
    [Tags]    Contacts    DeleteContact    p1    severity:major    reliability:stable
    Ensure On Edit Contact Screen
    Open Delete Contact Confirmation
    Confirm Delete Contact
    Verify Contacts Empty State
    Capture Page Screenshot
    Log    Contact deleted — contacts empty state restored.


*** Keywords ***
Contacts Suite Setup
    [Documentation]    Open app once, create a fresh wallet, dismiss the PIN prompt,
    ...                and navigate to the Contacts screen (lands on empty state).
    ...                Runs once before all tests in this suite.
    Open Test Application
    Create New Wallet For Contacts Suite
    Navigate to Contacts Screen
    Log    Suite setup complete — on Contacts screen (empty state), ready for tests.

Create New Wallet For Contacts Suite
    [Documentation]    Create a new wallet from onboarding, dismiss the PIN security
    ...                prompt, and confirm we are on the account screen ready to navigate.
    Wait Until Page Contains Element    accessibility_id=onboarding_create_wallet_button    timeout=30s
    Click Element    accessibility_id=onboarding_create_wallet_button
    Handle Terms Gate If Present
    Wait Until Page Contains Element    accessibility_id=name_account_name_input    timeout=30s
    Input Text    accessibility_id=name_account_name_input    TestAccount
    Click Element    accessibility_id=name_account_finish_button
    Log    New wallet created.
    Dismiss PIN Security Prompt If Present
    Dismiss Banners Carousel Modal If Present For Contacts Suite

Dismiss Banners Carousel Modal If Present For Contacts Suite
    [Documentation]    v7.0.x shows a promo "banners carousel" modal over Home after the first
    ...                wallet creation; it occludes the whole surface (including the bottom tab bar)
    ...                so the very next Menu-tab tap is swallowed and menu_contacts_button never
    ...                appears (this suite's own setup path, unlike Create Quick Test Wallet, never
    ...                dismissed it). Close it if present; no-op on later launches / when absent.
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    accessibility_id=banners_carousel_modal_close    timeout=8s
    IF    ${shown}
        Click Element    accessibility_id=banners_carousel_modal_close
        Sleep    1s
    END

Dismiss PIN Security Prompt If Present
    [Documentation]    Dismisses the PIN security prompt (appears 3s after AccountScreen via
    ...                LONG_PROMPT_DISPLAY_DELAY). Must wait for the BUTTON not the container —
    ...                pin_security_prompt is PWView with accessible=false, invisible to Android
    ...                accessibility tree. 20s covers AccountScreen load + 3s prompt delay.
    ${prompt_visible}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${PIN_SECURITY_PROMPT_DONT_ASK_BUTTON}    timeout=20s
    Run Keyword If    ${prompt_visible}
    ...    Click Element    ${PIN_SECURITY_PROMPT_DONT_ASK_BUTTON}
    Run Keyword If    ${prompt_visible}
    ...    Log    PIN security prompt dismissed.
    Run Keyword If    not ${prompt_visible}
    ...    Log    PIN security prompt not shown — skipping.
