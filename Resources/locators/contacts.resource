*** Settings ***
Library     AppiumLibrary


*** Variables ***
# ─── Menu Tab Navigation ───────────────────────────────────────────────────────
# Android: content-desc="Menu" on android.view.View — accessible via React Navigation.
#    The View has clickable=false in accessibility attrs so @clickable='true' XPath fails.
#    Use accessibility_id=Menu directly (content-desc match).
# iOS: tabBarButtonTestID="tab_menu_button" sets accessibilityIdentifier
#    Appium iOS (XCUITest) resolves accessibility_id by accessibilityIdentifier → works.
# Platform-specific selection is handled in contacts_keywords.robot via Get Platform.
${MENU_TAB_ANDROID}                 accessibility_id=Menu
${MENU_TAB_IOS}                     accessibility_id=tab_menu_button

# ─── Menu Screen ───────────────────────────────────────────────────────────────
${MENU_SCREEN}                      accessibility_id=menu_screen
${MENU_CONTACTS_BUTTON}             accessibility_id=menu_contacts_button

# ─── Contact List Screen ───────────────────────────────────────────────────────
${CONTACTS_LIST_SCREEN}             accessibility_id=contacts_list_screen
${CONTACTS_SEARCH_INPUT}            accessibility_id=contacts_search_input
${CONTACTS_ADD_BUTTON}              accessibility_id=contacts_add_button
${CONTACTS_EMPTY_ADD_BUTTON}        accessibility_id=contacts_empty_add_button

# ─── Add Contact Screen ────────────────────────────────────────────────────────
${ADD_CONTACT_BUTTON}               accessibility_id=add_contact_button
${CONTACT_NAME_INPUT}               accessibility_id=contact_name_input
${CONTACT_ADDRESS_INPUT}            accessibility_id=contact_address_input

# ─── Contact Row (dynamic — substitute ${address} at runtime) ──────────────────
# Use:    accessibility_id=contact_row_<full_address>
# Use:    accessibility_id=contact_row_qr_button_<full_address>

# ─── View Contact Screen ───────────────────────────────────────────────────────
${VIEW_CONTACT_SCREEN}              accessibility_id=view_contact_screen
${VIEW_CONTACT_SHARE_BUTTON}        accessibility_id=view_contact_share_button
${VIEW_CONTACT_EDIT_BUTTON}         accessibility_id=view_contact_edit_button
# DRIFT, device-caught 2026-11-12 (mirrors Android b8c8bbe): `view_contact_qr_button` is NOT in the
# app. The multichain rewrite made the QR row per chain family, so the id composes as
# `view_contact_qr_${family}` with CHAIN_FAMILIES = ['algorand', 'evm'] (ViewContactScreen.tsx).
# Pinned to algorand rather than whichever row renders first: this screen can list an EVM address too,
# and a QR for the wrong chain is something a user acts on.
# The testid-drift gate cannot catch this — dead `view_contact_qr_` reads as a prefix of the live
# composed id; scripts/audit_composed_ids.py turns that silence into a reviewable list.
${VIEW_CONTACT_QR_BUTTON}           accessibility_id=view_contact_qr_algorand

# ─── Edit Contact Screen ───────────────────────────────────────────────────────
${EDIT_CONTACT_DONE_BUTTON}         accessibility_id=edit_contact_done_button
${EDIT_CONTACT_DELETE_BUTTON}       accessibility_id=edit_contact_delete_button
${CONTACT_DELETE_CONFIRM_BUTTON}    accessibility_id=contact_delete_confirm_button
${CONTACT_DELETE_CANCEL_BUTTON}     accessibility_id=contact_delete_cancel_button

# ─── Contact QR Sheet ──────────────────────────────────────────────────────────
${CONTACT_QR_SHEET}                 accessibility_id=contact_qr_sheet
${CONTACT_QR_COPY_BUTTON}           accessibility_id=contact_qr_copy_button
${CONTACT_QR_SHARE_BUTTON}          accessibility_id=contact_qr_share_button

# ─── Navigation ────────────────────────────────────────────────────────────────
# BACK_BUTTON is defined in contacts/settings/stake (navigation_back_button) AND in
# multisig/onboarding ('icon back'). Robot resolves a colliding variable from the FIRST
# imported resource file, so which back button a suite got depended on its import order -
# six suites (CloudBackup, the four Duress ones, FeatureFlags) import both. All five
# definitions now match EITHER id, which is the union of what the two forms matched, so the
# order no longer decides and each screen still finds its own back button.
${BACK_BUTTON}                      xpath=//*[@name='navigation_back_button' or @name='icon back']
