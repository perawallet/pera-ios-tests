*** Settings ***
Library    AppiumLibrary

*** Variables ***
# ── Tab bar ─────────────────────────────────────────────────────────────────
# "Fund" is the onramp/Buy tab, always in the bottom tab bar. "Home" returns.
${ONRAMP_FUND_TAB}            xpath=//XCUIElementTypeButton[@name="Fund" or @label="Fund"]
${ONRAMP_HOME_TAB}            xpath=//XCUIElementTypeButton[@name="Home" or @label="Home"]

# ── Gates on first open ─────────────────────────────────────────────────────
${ONRAMP_AGE_CONFIRM}         xpath=//*[@label='I am 18 or older' or @name='I am 18 or older']
${ONRAMP_INTRO_START}         accessibility_id=onramp-intro-start-button

# ── Buy screen (mainnet) ────────────────────────────────────────────────────
# iOS exposes raw testIDs directly as accessibility_id (containers included).
${ONRAMP_SCREEN}              accessibility_id=onramp-screen
${ONRAMP_TAB_FUND}            accessibility_id=onramp-tab-fund
${ONRAMP_TAB_HISTORY}         accessibility_id=onramp-tab-history
${ONRAMP_COUNTRY_CHIP}        accessibility_id=onramp-country-chip
${ONRAMP_BUY_BUTTON}          accessibility_id=onramp-buy-button
${ONRAMP_PAY_INPUT}           accessibility_id=onramp-pay-input

# ── Testnet placeholder (ramp is mainnet-only) ──────────────────────────────
${ONRAMP_TESTNET_TITLE}       xpath=//*[@label='Not available on TestNet' or @name='Not available on TestNet']
