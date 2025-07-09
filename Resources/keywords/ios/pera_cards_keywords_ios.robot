*** Settings ***
Library    AppiumLibrary
Library    CSVLibrary
Library    OperatingSystem
Library    String
Resource    ../../locators/ios/onboarding_locators_ios.robot
Resource    ../../locators/ios/pera_cards_locators_ios.robot
Resource    onboarding_keywords_ios.robot


*** Keywords ***
Pera Cards - Validate Pera Cards screen
    [Arguments]    ${PERA_CARDS_MNEMONIC}
    
    Import An Account    ${PERA_CARDS_MNEMONIC}

    Change Node to Testnet from Mainnet once user at home screen or importing a wallet
    
    Wait Until Element Is Visible    ${Menu_Button_IOS}    ${SHORTER_DELAY}
    Click Element    ${Menu_Button_IOS}

    ${ADD_CARD}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${CREATE_PERA_CARD_BUTTON_IOS}    timeout=90s
    ${ALREADY_ACTIVATED_ADDED_CARD_}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${GO_TO_PERA_CARD_BUTTON_IOS}    timeout=90s
    IF    ${ADD_CARD}
        Click Element    ${CREATE_PERA_CARD_BUTTON_IOS}
        Wait Until Page Contains Element    ${NEXT_BUTTON_PERA_CARD__IOS}    timeout=90s
        Click Element    ${NEXT_BUTTON_PERA_CARD__IOS}
        Wait Until Page Contains Element    ${NEXT_BUTTON_PERA_CARD__IOS}    timeout=90s
        Click Element    ${NEXT_BUTTON_PERA_CARD__IOS}
        Wait Until Page Contains Element    ${GET_STARTED_PERA_CARD_IOS}    timeout=90s
        Click Element    ${GET_STARTED_PERA_CARD_IOS}
        
        Swipe    ${186}    ${645}    ${162}    ${324}
        Sleep    time_=2s
        Swipe    ${162}    ${446}    ${158}    ${298}
        Sleep    time_=2s
        Swipe    ${158}    ${671}    ${160}    ${289}
        Sleep    time_=2s
        Swipe    ${177}    ${596}    ${165}    ${373}


        # Scroll Down    ${POINT_9_ON_PRIVACY_POLICY_DISCLAIMER_PERA_CARD_IOS}
        Wait Until Page Contains Element    ${I_AGREE_BUTTON_ON__PRIVACY_POLICY_DISCLAIMER_PERA_CARD_IOS}    timeout=90s
        Click Element    ${I_AGREE_BUTTON_ON__PRIVACY_POLICY_DISCLAIMER_PERA_CARD_IOS}
        # We are using the TESTNET network for testing purposes, so there will be preselected country New Zealand by default.
        Wait Until Page Contains Element    ${NEXT_BUTTON_PERA_CARD__IOS}    timeout=90s
        Click Element    ${NEXT_BUTTON_PERA_CARD__IOS}
        Wait Until Page Contains Element    ${SELECT_WALLET_TO_CONNECT_PERA_CARD_IOS}    timeout=90s
        Click Element    ${SELECT_WALLET_TO_CONNECT_PERA_CARD_IOS}
        Wait Until Element Is Visible    ${CONNECT_ACCOUNT_BUTTON_IOS}    timeout=90s
        Click Element    ${CONNECT_ACCOUNT_BUTTON_IOS}

        ${NOT_ENOUGH_ALGO_TO_CREATE_PERACARD}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${START_OVER_WHEN_NOT_ENOUGH_ALGO_TO_CREATE_PERA_CARD_IOS}    timeout=180s
        ${PROCEED_TO_CARD}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${PROCEED_BUTTON_PERA_IOS}    timeout=90s
        IF    ${NOT_ENOUGH_ALGO_TO_CREATE_PERACARD}
            Log To Console    Not enough ALGO to create Pera Card.
            Click Element    ${START_OVER_WHEN_NOT_ENOUGH_ALGO_TO_CREATE_PERA_CARD_IOS}
            Wait Until Page Contains Element    ${CROSS_BUTTON_IOS}    timeout=90s
            Click Element    ${CROSS_BUTTON_IOS}
            Wait Until Page Contains Element    ${Home_IOS}    timeout=90s
            Click Element    ${Home_IOS}
            Wait Until Page Contains Element    ${ALGO_IOS}    timeout=90s
            ${ALGO_IN_WALLET}    Get Text    ${ALGO_IOS}
            Log    Not enough ALGO to create Pera Card. ALGO:${ALGO_IN_WALLET}

        ELSE IF    ${PROCEED_TO_CARD}
            Click Element    ${PROCEED_BUTTON_PERA_IOS}
            Wait Until Page Contains Element    ${CONFIRM_BUTTON_PERACARD_REQUEST_ARBITRARY_DATA_IOS}    timeout=90s
            Click Element    ${CONFIRM_BUTTON_PERACARD_REQUEST_ARBITRARY_DATA_IOS}
            Wait Until Page Contains Element    ${PROCEED_BUTTON_PERA_IOS}    timeout=90s
            Click Element    ${PROCEED_BUTTON_PERA_IOS}
            Wait Until Page Contains Element    ${CLOSE_BUTTON_TRANSACTION_REQUEST_FAQ_IOS}    timeout=90s
            Click Element    ${CLOSE_BUTTON_TRANSACTION_REQUEST_FAQ_IOS}
            Wait Until Page Contains Element    ${CONFIRM_ALL_TRANSACTION_REQUEST_PERACARD_IOS}    timeout=90s
            Click Element    ${CONFIRM_ALL_TRANSACTION_REQUEST_PERACARD_IOS}
            Wait Until Page Contains Element    ${CREATE_PERA_CARD_BUTTON_AFTER_CONFIRMING_1ST_TRANSACTION_REQUEST_IOS}    timeout=90s
            Click Element    ${CREATE_PERA_CARD_BUTTON_AFTER_CONFIRMING_1ST_TRANSACTION_REQUEST_IOS}
            Wait Until Element Is Visible    ${CONFIRM_ALL_TRANSACTION_REQUEST_PERACARD_IOS}    timeout=90s
            Click Element    ${CONFIRM_ALL_TRANSACTION_REQUEST_PERACARD_IOS}
            Wait Until Page Contains Element    ${LOADER_ON_CREATING_YOUR_PERA_CARD_IOS}    timeout=90s
            Wait Until Page Contains Element    ${ACTIVATE_ACCOUNT_PROCEED_KYC_IOS}    timeout=90s
            Click Element    ${ACTIVATE_ACCOUNT_PROCEED_KYC_IOS}
            Wait Until Page Contains Element    ${NEXT_BUTTON_IMMERSIVE_WEB_VIEW}    timeout=90s
            Click Element    ${NEXT_BUTTON_IMMERSIVE_WEB_VIEW}
            Wait Until Page Contains Element    ${I_AGREE_BUTTON_ON_PRIVACY_IMMERSIVE_WEB_VIEW}    timeout=90s
            Click Element    ${I_AGREE_BUTTON_ON_PRIVACY_IMMERSIVE_WEB_VIEW}
            Wait Until Page Contains Element    ${INPUT_EMAIL_FIELD_IMMERSIVE_WEB_VIEW}    timeout=90s
            ${Email}    Email Address
            ${Mobile Number}    NZ Mobile Number
            Input Text    ${INPUT_EMAIL_FIELD_IMMERSIVE_WEB_VIEW}    ${Email}
            Input Text    ${INPUT_MOBILE_NUMBER_FIELD_IMMERSIVE_WEB_VIEW}    ${Mobile Number}
            Wait Until Element Is Visible    ${NEXT_BUTTON_AFTER_EMAIL_AND_MOBILE_IMMERSIVE_WEB_VIEW}    timeout=90s
            Click Element    ${NEXT_BUTTON_AFTER_EMAIL_AND_MOBILE_IMMERSIVE_WEB_VIEW}
            Wait Until Page Contains Element    ${SELECT_ESTIMATED_MONTHLY_SPENDING_IMMERSIVE_WEB_VIEW}    timeout=90s
            Click Element    ${SELECT_ESTIMATED_MONTHLY_SPENDING_IMMERSIVE_WEB_VIEW}
            Wait Until Page Contains Element    ${RESIDENTIAL_ADDRESS_INPUT_IMMERSIVE_WEB_VIEW}    timeout=90s
            Input Text    ${RESIDENTIAL_ADDRESS_INPUT_IMMERSIVE_WEB_VIEW}    ${RESIDENTIAL_ADDRESS_IMMERSIVE_WEB_VIEW}
            Wait Until Page Contains Element    ${SELECT_ADDRESS_IMMERSIVE_WEB_VIEW}    timeout=90s
            Click Element    ${SELECT_ADDRESS_IMMERSIVE_WEB_VIEW}
            Wait Until Page Contains Element    ${NEXT_BUTTON_IMMERSIVE_WEB_VIEW}    timeout=90s
            Click Element    ${NEXT_BUTTON_IMMERSIVE_WEB_VIEW}
            Wait Until Page Contains Element    ${CONTINUE_BUTTON_ACCEPT_TERM_AND_CONDITION_IMMERSIVE_WEB_VIEW}    timeout=90s
            Click Element    ${CONTINUE_BUTTON_ACCEPT_TERM_AND_CONDITION_IMMERSIVE_WEB_VIEW}
            Scroll Down    ${I_AGREE_BUTTON_ON_PRIVACY_IMMERSIVE_WEB_VIEW}    
            Wait Until Page Contains Element    ${CHECK_BOX_ON_PRIVACY_IMMERSIVE_WEB_VIEW}    timeout=90s
            Click Element    ${CHECK_BOX_ON_PRIVACY_IMMERSIVE_WEB_VIEW}
            Wait Until Page Contains Element    ${I_AGREE_BUTTON_ON_PRIVACY_IMMERSIVE_WEB_VIEW}    timeout=90s
            Click Element    ${I_AGREE_BUTTON_ON_PRIVACY_IMMERSIVE_WEB_VIEW}
            Wait Until Page Contains Element    ${CHECK_BOX_1_ON_CONSENT_IMMERSIVE_WEB_VIEW}    timeout=90s
            Scroll Down    ${CONTINUE_ON_IMMERSIVE_WEB_VIEW}
            Click Element    ${CHECK_BOX_1_ON_CONSENT_IMMERSIVE_WEB_VIEW}
            Click Element    ${CHECK_BOX_2_ON_CONSENT_IMMERSIVE_WEB_VIEW}
            Click Element    ${CONTINUE_ON_IMMERSIVE_WEB_VIEW}
            Wait Until Element Is Visible    ${PASSPORT_UPLOAD_IMMERSIVE_WEB_VIEW_XPATH}    timeout=90s
            Click Element    ${PASSPORT_UPLOAD_IMMERSIVE_WEB_VIEW_XPATH}
            Wait Until Element Is Visible    ${CONTINUE_ON_IMMERSIVE_WEB_VIEW}    timeout=90s
            Click Element    ${CONTINUE_ON_IMMERSIVE_WEB_VIEW}
            Wait Until Page Contains Element    ${OK_BUTTON_TO_ACCESS_CAMERA_IMMERSIVE_WEB_VIEW_XPATH}    timeout=90s
            Click Element    ${OK_BUTTON_TO_ACCESS_CAMERA_IMMERSIVE_WEB_VIEW_XPATH}
            Wait Until Element Is Visible    ${ALLOW_BUTTON_TO_ACCESS_CAMERA_IMMERSIVE_WEB_VIEW_XPATH}    timeout=90s
            Click Element    ${ALLOW_BUTTON_TO_ACCESS_CAMERA_IMMERSIVE_WEB_VIEW_XPATH}
            Wait Until Element Is Visible    ${CAMERA_CAPTURE_BUTTON_IMMERSIVE_WEB_VIEW}    timeout=90s
            Click Element    ${CAMERA_CAPTURE_BUTTON_IMMERSIVE_WEB_VIEW}
            Wait Until Element Is Visible    ${CONTINUE_ON_IMMERSIVE_WEB_VIEW}    timeout=90s
            Click Element    ${CONTINUE_ON_IMMERSIVE_WEB_VIEW}
            Page Should Contain Element    ${INSPECTING_LOADER_IMMERSIVE_WEB_VIEW}    timeout=90s
            Wait Until Element Is Visible    ${CONTINUE_ON_IMMERSIVE_WEB_VIEW}    timeout=90s
            Click Element    ${CONTINUE_ON_IMMERSIVE_WEB_VIEW}
            Wait Until Page Contains Element    ${CONTINUE_BUTTON_IMMERSIVE_WEB_VIEW}    timeout=90s
            Click Element    ${CONTINUE_BUTTON_IMMERSIVE_WEB_VIEW}
            Wait Until Element Is Visible    ${CAMERA_CAPTURE_BUTTON_IMMERSIVE_WEB_VIEW}    timeout=90s
            Click Element    ${CAMERA_CAPTURE_BUTTON_IMMERSIVE_WEB_VIEW}
            Wait Until Element Is Visible    ${CONTINUE_BUTTON_IMMERSIVE_WEB_VIEW}    timeout=90s
            Click Element    ${CONTINUE_BUTTON_IMMERSIVE_WEB_VIEW}
            Wait Until Page Contains Element    ${RETRIEVING_IDV_RESULT_LOADER_IMMERSIVE_WEB_VIEW}    timeout=90s
            Click Element    ${RETRIEVING_IDV_RESULT_LOADER_IMMERSIVE_WEB_VIEW}
            Capture Page Screenshot
            Log    Pera Card created & activated successfully

        ELSE
            Fail    Pera Card creation operation failed.
        END




    ELSE IF    ${ALREADY_ACTIVATED_ADDED_CARD_}
        Click Element    ${GO_TO_PERA_CARD_BUTTON_IOS}

        Wait Until Page Contains Element    ${SIGN_IN_BUTTON_PERA_CARD_IOS}    timeout=90s
        Click Element    ${SIGN_IN_BUTTON_PERA_CARD_IOS}
        Wait Until Page Contains Element    ${CONFIRM_BUTTON_PERACARD_REQUEST_ARBITRARY_DATA_IOS}    timeout=120
        Click Element    ${CONFIRM_BUTTON_PERACARD_REQUEST_ARBITRARY_DATA_IOS}


        





    ELSE
        Fail    Pera Card operation failed.
    END



NZ Mobile Number
    [Documentation]    Generates 9-digit NZ mobile number
    ${prefixes}=    Create List    21    22    27    28    29
    ${prefix}=    Evaluate    random.choice(${prefixes})
    ${suffix}=    Generate Random String    7    [NUMBERS]
    ${mobile}=    Set Variable    ${prefix}${suffix}
    RETURN    ${mobile}

Email Address
    [Documentation]    Generates random email address with common NZ email domains
    ${first_part}=    Generate Random String    8    [LOWER]
    ${domains}=    Create List    gmail.com    xtra.co.nz    vodafone.co.nz    hotmail.com    iinet.net.nz    spark.co.nz
    ${domain}=    Evaluate    random.choice(${domains})
    ${email}=    Set Variable    ${first_part}@${domain}
    RETURN    ${email}






