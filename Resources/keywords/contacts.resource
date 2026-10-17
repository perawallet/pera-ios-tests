*** Settings ***
Library         AppiumLibrary
Library         OperatingSystem
Library         Process
Resource        ../locators/contacts.resource
Resource        ../locators/settings.resource
Resource        permission.resource
Resource        common_session.resource
Variables       ../variables/config.py
Resource        ../variables/common.resource


*** Keywords ***
Tap Menu Tab
    [Documentation]    Waits for then taps the bottom tab bar Menu button.
    ...                Android: accessibility_id=Menu matches content-desc on the tab View.
    ...                The View has clickable=false in accessibility attrs so XPath @clickable='true'
    ...                would fail — use accessibility_id=Menu directly.
    ...                iOS: accessibility_id=tab_menu_button via accessibilityIdentifier.
    ...                30s wait handles AccountScreen load delay after wallet creation.
    ${platform}=    Get Platform
    Run Keyword If    '${platform}' == 'Android'
    ...    Wait Until Page Contains Element    ${MENU_TAB_ANDROID}    timeout=30s
    Run Keyword If    '${platform}' == 'iOS'
    ...    Wait Until Page Contains Element    ${MENU_TAB_IOS}    timeout=30s
    Run Keyword If    '${platform}' == 'Android'
    ...    Click Element    ${MENU_TAB_ANDROID}
    Run Keyword If    '${platform}' == 'iOS'
    ...    Click Element    ${MENU_TAB_IOS}

Navigate to Contacts Screen
    [Documentation]    Taps Menu tab → waits for contacts button (accessible:true) → taps it.
    ...                menu_screen (PWScreen/PWView, accessible:false) is invisible on Android —
    ...                wait for menu_contacts_button instead.
    # Tap Menu Tab on its own is a blind Click: when a first-run prompt is up the tap does
    # nothing, menu_contacts_button never renders, and the wait below fails naming an element
    # that was never going to appear. Measured 2026-10-17: this took the suite to 0/13.
    ${platform}=    Get Platform
    ${menu}=    Set Variable If    '${platform}' == 'Android'    ${MENU_TAB_ANDROID}    ${MENU_TAB_IOS}
    common_session.Tap Until Screen Changes    ${menu}    ${MENU_CONTACTS_BUTTON}
    Wait Until Page Contains Element    ${MENU_CONTACTS_BUTTON}    timeout=30s
    Click Element    ${MENU_CONTACTS_BUTTON}
    Capture Page Screenshot
    Log    Navigated to Contacts screen.

Verify Contacts Empty State
    [Documentation]    Verifies the empty contacts state (no contacts added yet).
    ...                Checks that the "Add Contact" button inside the empty view is visible.
    Wait Until Page Contains Element    ${CONTACTS_EMPTY_ADD_BUTTON}    timeout=15s
    Capture Page Screenshot
    Log    Contacts empty state verified.

Verify Contacts List Screen
    [Documentation]    Verifies the contacts list screen with search input visible.
    ...                contacts_list_screen (PWScreen/PWView) is accessible:false — wait for
    ...                search input (accessible:true) only.
    Wait Until Page Contains Element    ${CONTACTS_SEARCH_INPUT}    timeout=15s
    Capture Page Screenshot
    Log    Contacts list screen verified.

Navigate to Add Contact Screen
    [Documentation]    Taps the add (+) button in the header to open the Add Contact screen.
    ...                PRE-CONDITION: must have at least one contact so the list screen
    ...                (with the header + button) is shown, not the empty state.
    Wait Until Page Contains Element    ${CONTACTS_ADD_BUTTON}    timeout=15s
    Click Element    ${CONTACTS_ADD_BUTTON}
    Wait Until Page Contains Element    ${ADD_CONTACT_BUTTON}    timeout=15s
    Capture Page Screenshot
    Log    Navigated to Add Contact screen.

Navigate to Add Contact Screen From Empty State
    [Documentation]    Taps the Add Contact button in the empty state view.
    Wait Until Page Contains Element    ${CONTACTS_EMPTY_ADD_BUTTON}    timeout=15s
    Click Element    ${CONTACTS_EMPTY_ADD_BUTTON}
    Wait Until Page Contains Element    ${ADD_CONTACT_BUTTON}    timeout=15s
    Capture Page Screenshot
    Log    Navigated to Add Contact screen from empty state.

Fill Contact Form
    [Documentation]    Fills the contact name and address fields.
    [Arguments]    ${name}    ${address}
    Wait Until Page Contains Element    ${CONTACT_NAME_INPUT}    timeout=15s
    Clear Text    ${CONTACT_NAME_INPUT}
    Input Text    ${CONTACT_NAME_INPUT}    ${name}
    Clear Text    ${CONTACT_ADDRESS_INPUT}
    Input Text    ${CONTACT_ADDRESS_INPUT}    ${address}
    Log    Filled contact form: name=${name}, address=${address}.

Save Contact
    [Documentation]    Taps the Save/Add Contact button to save the contact.
    Click Element    ${ADD_CONTACT_BUTTON}
    Log    Tapped save contact button.

Tap Contact Row
    [Documentation]    Taps a contact row identified by its full Algorand address.
    ...                view_contact_screen (PWScreen/PWView) is accessible:false — wait for
    ...                share button (accessible:true) to confirm View Contact screen loaded.
    [Arguments]    ${address}
    ${locator}=    Set Variable    accessibility_id=contact_row_${address}
    Wait Until Page Contains Element    ${locator}    timeout=15s
    Click Element    ${locator}
    Wait Until Page Contains Element    ${VIEW_CONTACT_SHARE_BUTTON}    timeout=15s
    Capture Page Screenshot
    Log    Tapped contact row for address=${address}.

Tap Contact QR Button In Row
    [Documentation]    Taps the QR icon button on a contact row and waits for the QR sheet.
    ...                Verifies via contact_qr_copy_button (uses getTestProps — reliable on both
    ...                platforms) rather than the sheet container (getContainerTestProps).
    [Arguments]    ${address}
    ${locator}=    Set Variable    accessibility_id=contact_row_qr_button_${address}
    Wait Until Page Contains Element    ${locator}    timeout=15s
    Click Element    ${locator}
    Wait Until Page Contains Element    ${CONTACT_QR_COPY_BUTTON}    timeout=15s
    Capture Page Screenshot
    Log    Opened QR sheet for address=${address}.

Verify View Contact Screen
    [Documentation]    Verifies the view contact screen with share, edit, and QR buttons.
    ...                view_contact_screen (PWScreen/PWView) is accessible:false — wait for
    ...                share button (accessible:true) only.
    Wait Until Page Contains Element    ${VIEW_CONTACT_SHARE_BUTTON}    timeout=15s
    Wait Until Page Contains Element    ${VIEW_CONTACT_EDIT_BUTTON}    timeout=10s
    Wait Until Page Contains Element    ${VIEW_CONTACT_QR_BUTTON}    timeout=10s
    Capture Page Screenshot
    Log    View contact screen verified.

Navigate to Edit Contact Screen
    [Documentation]    Taps the edit button in the View Contact screen header.
    Wait Until Page Contains Element    ${VIEW_CONTACT_EDIT_BUTTON}    timeout=15s
    Click Element    ${VIEW_CONTACT_EDIT_BUTTON}
    Wait Until Page Contains Element    ${EDIT_CONTACT_DONE_BUTTON}    timeout=15s
    Capture Page Screenshot
    Log    Navigated to Edit Contact screen.

Save Edited Contact
    [Documentation]    Taps the Done button in the Edit Contact header to save changes.
    ...                Brief sleep allows react-hook-form validation to settle before tapping —
    ...                the Done button is disabled when isValid=false.
    ...                view_contact_screen (PWScreen/PWView) is accessible:false — wait for
    ...                share button (accessible:true) to confirm we're back on View Contact.
    Wait Until Page Contains Element    ${EDIT_CONTACT_DONE_BUTTON}    timeout=15s
    Sleep    0.5s
    Click Element    ${EDIT_CONTACT_DONE_BUTTON}
    Wait Until Page Contains Element    ${VIEW_CONTACT_SHARE_BUTTON}    timeout=15s
    Capture Page Screenshot
    Log    Saved edited contact.

Open Delete Contact Confirmation
    [Documentation]    Taps the Delete button in Edit Contact screen to open the confirmation sheet.
    Wait Until Page Contains Element    ${EDIT_CONTACT_DELETE_BUTTON}    timeout=15s
    Click Element    ${EDIT_CONTACT_DELETE_BUTTON}
    Wait Until Page Contains Element    ${CONTACT_DELETE_CONFIRM_BUTTON}    timeout=15s
    Capture Page Screenshot
    Log    Delete contact confirmation sheet opened.

Cancel Delete Contact
    [Documentation]    Cancels the delete contact confirmation.
    Wait Until Page Contains Element    ${CONTACT_DELETE_CANCEL_BUTTON}    timeout=10s
    Click Element    ${CONTACT_DELETE_CANCEL_BUTTON}
    Wait Until Page Contains Element    ${EDIT_CONTACT_DELETE_BUTTON}    timeout=15s
    Capture Page Screenshot
    Log    Cancelled delete contact.

Confirm Delete Contact
    [Documentation]    Confirms deletion of the contact.
    Wait Until Page Contains Element    ${CONTACT_DELETE_CONFIRM_BUTTON}    timeout=10s
    Click Element    ${CONTACT_DELETE_CONFIRM_BUTTON}
    Log    Contact deletion confirmed.

Verify Contact QR Sheet
    [Documentation]    Verifies the contact QR sheet is open by checking its action buttons.
    ...                Both buttons use getTestProps so accessibility_id works on both platforms.
    Wait Until Page Contains Element    ${CONTACT_QR_COPY_BUTTON}    timeout=15s
    Wait Until Page Contains Element    ${CONTACT_QR_SHARE_BUTTON}    timeout=10s
    Capture Page Screenshot
    Log    Contact QR sheet verified.

Close Contact QR Sheet By Swipe
    [Documentation]    Dismisses the contact QR bottom sheet.
    ...                Android: swipe down from y=40% (drag handle area at sheet top).
    ...                iOS: the QR sheet uses BottomSheetModal with modal size (96% height).
    ...                The drag handle indicator is hidden for modal-size sheets.
    ...                BottomSheetScrollView intercepts swipes on iOS even at scrollY=0.
    ...                Tap the BottomSheetBackdrop scrim area (y=8%) to dismiss instead.
    ${platform}=    Get Platform
    Run Keyword If    '${platform}' == 'Android'    Swipe By Percent    50    40    50    90
    Run Keyword If    '${platform}' == 'iOS'    Tap Sheet Backdrop On iOS
    Sleep    1s
    Log    Dismissed QR sheet.

Search Contacts
    [Documentation]    Types a search term into the contacts search field.
    [Arguments]    ${search_term}
    Wait Until Page Contains Element    ${CONTACTS_SEARCH_INPUT}    timeout=15s
    Click Element    ${CONTACTS_SEARCH_INPUT}
    Input Text    ${CONTACTS_SEARCH_INPUT}    ${search_term}
    Sleep    0.5s
    Capture Page Screenshot
    Log    Searched contacts for: ${search_term}.

Clear Contact Search
    [Documentation]    Clears the contacts search field.
    Clear Text    ${CONTACTS_SEARCH_INPUT}
    Sleep    0.5s
    Log    Cleared contacts search.

Go Back to Contacts List
    [Documentation]    Taps the back button to return to the Contacts list screen.
    ...                contacts_list_screen (PWScreen/PWView) is accessible:false — wait for
    ...                search input (accessible:true) to confirm we're on the list screen.
    Click Element    ${BACK_BUTTON}
    Wait Until Page Contains Element    ${CONTACTS_SEARCH_INPUT}    timeout=15s
    Capture Page Screenshot
    Log    Returned to Contacts list screen.

Ensure On Contacts List
    [Documentation]    Cheap precondition guard for this suite's narrative chain. In the normal
    ...                case it is a single source read that returns immediately and changes
    ...                nothing; it only re-navigates when a previous case left the app elsewhere.
    ...
    ...                This is NOT a Test Teardown and must not become one. On the Android twin of
    ...                this suite a teardown was measured at ~20s per case and took it from 13/13
    ...                to 8/13, because the cases deliberately hand screens to each other.
    ...
    ...                Why it exists: on 2026-10-06 the Android run of this same suite lost a
    ...                BrowserStack session for 466 seconds between case 6 and case 7 (median
    ...                inter-test gap that run: 8s; the three preceding green runs: 3-4s). The app
    ...                was no longer on the contacts list when it resumed, and because every later
    ...                case assumed that state, ONE environmental stall became SEVEN red cases.
    ...                iOS shares the structure, so it shares the exposure.
    ${ok}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${CONTACTS_SEARCH_INPUT}
    IF    ${ok}    RETURN
    Log    Contacts list anchor missing - recovering before the test body runs.    level=WARN
    Recover To Contacts List

Recover To Contacts List
    [Documentation]    Backs out of whatever screen or sheet we were left on until the Menu tab is
    ...                reachable, then re-enters Contacts. Bounded, so a genuinely broken app fails
    ...                the case with a real error instead of looping.
    FOR    ${i}    IN RANGE    4
        ${home}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${MENU_TAB_IOS}
        IF    ${home}    BREAK
        ${back}=    Run Keyword And Return Status    Click Element    ${BACK_BUTTON}
        IF    not ${back}    Swipe By Percent    50    50    95    50
        Sleep    0.5s
    END
    Wait Until Page Contains Element    ${MENU_TAB_IOS}    timeout=20s
    Navigate to Contacts Screen
    Wait Until Page Contains Element    ${CONTACTS_SEARCH_INPUT}    timeout=20s

Ensure On View Contact Screen
    [Documentation]    One level deeper in the chain - see `Ensure On Contacts List`. Recovery is
    ...                keyed on the contact ADDRESS, which is stable for the whole suite: the NAME
    ...                changes at "edit a contact name and save", so a name-keyed recovery would
    ...                silently stop working after that case.
    ${ok}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${VIEW_CONTACT_SHARE_BUTTON}
    IF    ${ok}    RETURN
    Log    View Contact anchor missing - recovering before the test body runs.    level=WARN
    Ensure On Contacts List
    Tap Contact Row    ${TEST_CONTACT_ADDRESS}

Ensure On Edit Contact Screen
    [Documentation]    Deepest link of the chain - see `Ensure On Contacts List` for the rationale.
    ${ok}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${EDIT_CONTACT_DELETE_BUTTON}
    IF    ${ok}    RETURN
    Log    Edit Contact anchor missing - recovering before the test body runs.    level=WARN
    Ensure On View Contact Screen
    Navigate to Edit Contact Screen
