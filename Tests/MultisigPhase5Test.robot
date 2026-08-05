*** Settings ***
Library             AppiumLibrary
Resource            ../Resources/keywords/multisig.resource
Resource            ../Resources/locators/multisig.resource
Variables           ../Resources/variables/config.py

Suite Setup         Setup Multisig Test Suite
Suite Teardown      Close Application
Test Teardown       Navigate Back To Home


*** Test Cases ***
F-03 Create Shared Account All Own Accounts
    [Documentation]    All participants are the user's own wallet accounts; creation succeeds
    ...                end-to-end (2-of-2, own account in both slots).
    [Tags]    p1    severity:major    reliability:stable
    Create Shared Account All Own Accounts Test
