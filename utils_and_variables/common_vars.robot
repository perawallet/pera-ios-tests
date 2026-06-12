*** Settings ***
Library    OperatingSystem
Variables    ../env_handler.py

*** Variables ***
${MNEMONIC_24_WORD}                    %{MNEMONIC_24_WORD=}
${MNEMONIC_25_WORD}                    %{MNEMONIC_25_WORD=}
${24_WORD_MNEMONIC}                    %{MNEMONIC_24_WORD=}
${25_WORD_MNEMONIC}                    %{MNEMONIC_25_WORD=}
${REKEYED_ACCOUNT_24_WORD_MNEMONIC}    %{MNEMONIC_24_REKEYED_ACCOUNT=}
${RESCAN_ACCOUNT_CHECK_MNEMONIC}       %{RESCAN_ACCOUNT_CHECK_MNEMONIC=}

${SHORTER_DELAY}    30s
${SHORT_DELAY}      60s
${MEDIUM_DELAY}     90s
${LONG_DELAY}       120s
${EXTRA_LONG_DELAY}         180s
${EXTRA_EXTRA_LONG_DELAY}   300s
