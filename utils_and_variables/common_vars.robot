*** Settings ***
Library    OperatingSystem
Variables    ../env_handler.py
Resource    ../locators/send_receive_locators.robot
Resource    ../locators/stake_locators.robot

*** Variables ***

${24_WORD_MNEMONIC}                    %{MNEMONIC_24_WORD}
${25_WORD_MNEMONIC}                    %{MNEMONIC_25_WORD}
${REKEYED_ACCOUNT_24_WORD_MNEMONIC}    %{MNEMONIC_24_REKEYED_ACCOUNT}
${RESCAN_ACCOUNT_CHECK_MNEMONIC}       %{RESCAN_ACCOUNT_CHECK_MNEMONIC=}


${SHORTER_DELAY}    30s
${SHORT DELAY}    60s
${MEDIUM DELAY}    90s
${LONG DELAY}    120s
${EXTRA LONG DELAY}    180s
${EXTRA EXTRA LONG DELAY}    300s
${EXTRA EXTRA EXTRA LONG DELAY}    500s