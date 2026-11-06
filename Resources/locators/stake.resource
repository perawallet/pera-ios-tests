*** Settings ***
Library     AppiumLibrary


*** Variables ***
# Navigation entry points
# Menu tab — platform-specific:
#    Android: content-desc="Menu" on android.view.View — accessible via React Navigation.
#    The View has clickable=false in accessibility attrs so @clickable='true' XPath fails.
#    Use accessibility_id=Menu directly (content-desc match).
#    iOS: tabBarButtonTestID="tab_menu_button" sets accessibilityIdentifier → accessibility_id=tab_menu_button
#    Use Tap Menu Tab keyword (in stake_keywords.robot) which selects the right locator via Get Platform.
${MENU_TAB_ANDROID}                         accessibility_id=Menu
${MENU_TAB_IOS}                             accessibility_id=tab_menu_button
${MENU_STAKING_BUTTON}                      accessibility_id=menu_staking_button

# Staking Screen
${STAKING_SCREEN}                           accessibility_id=staking-screen
${STAKING_SUBTITLE}                         accessibility_id=staking-subtitle
${STAKING_HELP_BUTTON}                      accessibility_id=staking-help-button
${STAKING_PROJECTS_LIST}                    accessibility_id=staking-projects-list
${STAKING_SKELETON}                         accessibility_id=staking-skeleton
${STAKING_ERROR_CONTAINER}                  accessibility_id=staking-error-container
${STAKING_ERROR_TITLE}                      accessibility_id=staking-error-title
${STAKING_ERROR_DESCRIPTION}                accessibility_id=staking-error-description
${STAKING_RETRY_BUTTON}                     accessibility_id=staking-retry-button
${STAKING_EMPTY_VIEW}                       accessibility_id=staking-empty-view

# Project Cards — testIDs are dynamic: staking-project-card-{projectId}
# Prefix variables are used when the caller knows the project ID at test time
${STAKING_PROJECT_CARD_PREFIX}              accessibility_id=staking-project-card-
${STAKING_PROJECT_TITLE_PREFIX}             accessibility_id=staking-project-title-
${STAKING_PROJECT_DESCRIPTION_PREFIX}       accessibility_id=staking-project-description-
# Cross-platform XPath to match ANY project card without knowing the project ID
# Android uses @content-desc, iOS uses @name — the OR covers both platforms
${STAKING_FIRST_PROJECT_CARD}               xpath=//*[starts-with(@content-desc, 'staking-project-card-') or starts-with(@name, 'staking-project-card-')]

# Help Sheet
# The help button opens a bottom sheet. There is no close button testID — dismiss by swiping down.
# Both the PWSheetLayout container and the SheetHeader share testID=staking-help-sheet
${STAKING_HELP_SHEET}                       accessibility_id=staking-help-sheet

# Disclaimer Sheet
# Appears the first time a user taps a project card (before stakingDisclaimerAccepted is saved).
# Accept button is DISABLED until the user scrolls to within 20px of the bottom of the content.
# There is no close button testID — dismiss without accepting by swiping down.
${STAKING_DISCLAIMER_CONTENT}               accessibility_id=staking-disclaimer-content
${STAKING_DISCLAIMER_HEADER}                accessibility_id=staking-disclaimer
${STAKING_DISCLAIMER_ACCEPT_BUTTON}         accessibility_id=staking-disclaimer-accept-button

# Age Gate Dialog — appears on fresh devices before staking content is shown
# Container testID is set; confirm/cancel buttons have no testID so matched by text
${AGE_GATE_DIALOG}                          accessibility_id=age-gate-declaration
${AGE_GATE_CONFIRM_BUTTON}                  xpath=//*[@text='I am 18 or older' or @label='I am 18 or older']

# Back navigation (used after webview opens following disclaimer acceptance)
# BACK_BUTTON is defined in contacts/settings/stake (navigation_back_button) AND in
# multisig/onboarding ('icon back'). Robot resolves a colliding variable from the FIRST
# imported resource file, so which back button a suite got depended on its import order -
# six suites (CloudBackup, the four Duress ones, FeatureFlags) import both. All five
# definitions now match EITHER id, which is the union of what the two forms matched, so the
# order no longer decides and each screen still finds its own back button.
${BACK_BUTTON}                              xpath=//*[@name='navigation_back_button' or @name='icon back']
