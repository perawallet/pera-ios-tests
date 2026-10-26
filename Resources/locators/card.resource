*** Settings ***
Library     AppiumLibrary


*** Variables ***
# Pera Card locators — iOS. A React Native testID becomes the iOS accessibilityIdentifier, which
# accessibility_id matches directly, so iOS keeps the plain accessibility_id strategy (unlike the
# Android repo, where the same testIDs land on resource-id with empty content-desc).
#
# TIER 1 ONLY (backend-free): activation entry, intro, sign-in/forgot entry + validation, and the
# onboarding email entry. Dashboard, money and deeper onboarding locators need a Baanx sandbox
# session and are not here yet — see the Pera Card plan in the Android repo docs.

# Activation entry — inside the account switcher (shown only when enable_pera_card is on)
${CARD_ACTIVATE_BUTTON}         accessibility_id=pera_card_activate_button
${CARD_CONNECTED_ROW}           accessibility_id=pera_card_connected_row

# Intro (no screen-root testID ships yet — the create button is the reliable sentinel)
${CARD_INTRO_CREATE_BUTTON}     accessibility_id=pera_card_intro_create_button
${CARD_INTRO_LOGIN_BUTTON}      accessibility_id=pera_card_intro_login_button
${CARD_INTRO_LEARN_MORE}        accessibility_id=pera_card_intro_learn_more

# Sign-in
${CARD_SIGN_IN_SCREEN}          accessibility_id=card-sign-in
${CARD_SIGN_IN_EMAIL}           accessibility_id=card-sign-in-email-input
${CARD_SIGN_IN_PASSWORD}        accessibility_id=card-sign-in-password-input
${CARD_SIGN_IN_FORGOT}          accessibility_id=card-sign-in-forgot-password
${CARD_SIGN_IN_SUBMIT}          accessibility_id=card-sign-in-submit

# Forgot password
${CARD_FORGOT_SCREEN}           accessibility_id=card-forgot-password
${CARD_FORGOT_EMAIL}            accessibility_id=card-forgot-password-email-input
${CARD_FORGOT_SUBMIT}           accessibility_id=card-forgot-password-submit

# Onboarding — email entry (first onboarding screen; deeper screens need backend)
${CARD_ONB_EMAIL_INPUT}         accessibility_id=card-onboarding-email-input
${CARD_ONB_COUNTRY_FIELD}       accessibility_id=card-onboarding-country-field
${CARD_ONB_EMAIL_CONFIRM}       accessibility_id=card-onboarding-email-confirm

# Test data
${CARD_TEST_EMAIL}              qa.peracard@example.com
