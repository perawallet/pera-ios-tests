*** Settings ***
Library    AppiumLibrary
Resource    ../keywords/multisig_keywords.robot
Resource    ../locators/multisig_locators.robot
Variables    ../utils_and_variables/variables.py

Suite Setup     Setup Multisig Test Suite
Suite Teardown  Close Application
Test Teardown   Navigate Back To Home

*** Test Cases ***

F-03 Create Shared Account All Own Accounts
    [Documentation]    All participants are the user's own wallet accounts; creation succeeds
    ...                end-to-end (2-of-2, own account in both slots).
    Create Shared Account All Own Accounts Test
