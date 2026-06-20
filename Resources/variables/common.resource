*** Settings ***
Library    OperatingSystem
Variables    ../../env_handler.py

*** Variables ***
# ── Mnemonics (env-backed; both naming conventions kept so all suites resolve) ──
${MNEMONIC_24_WORD}                    %{MNEMONIC_24_WORD=}
${MNEMONIC_25_WORD}                    %{MNEMONIC_25_WORD=}
${24_WORD_MNEMONIC}                    %{MNEMONIC_24_WORD=}
${25_WORD_MNEMONIC}                    %{MNEMONIC_25_WORD=}
${REKEYED_ACCOUNT_24_WORD_MNEMONIC}    %{MNEMONIC_24_REKEYED_ACCOUNT=}
${24_REKEYED_ACCOUNT_MNEMONIC}         %{MNEMONIC_24_REKEYED_ACCOUNT=}
${RESCAN_ACCOUNT_CHECK_MNEMONIC}       %{RESCAN_ACCOUNT_CHECK_MNEMONIC=}

# ── Send/receive test configuration ──
${TEST_RECIPIENT_ADDRESS}    %{TEST_RECIPIENT_ADDRESS=UUZB34HTTJ6GM2XB44YSL333AWASFH7K3HSAK7R2AOJ4POGUXQSZIUM5XM}
${TEST_AMOUNT}               %{TEST_AMOUNT=0.001}

# ── Delays — underscore convention (multisig / onboarding) ──
${SHORTER_DELAY}             30s
${SHORT_DELAY}               60s
${MEDIUM_DELAY}              90s
${LONG_DELAY}                120s
${EXTRA_LONG_DELAY}          180s
${EXTRA_EXTRA_LONG_DELAY}    300s

# ── Delays — space convention (contacts / settings / stake) ──
${SHORT DELAY}                     60s
${MEDIUM DELAY}                    90s
${LONG DELAY}                      120s
${EXTRA LONG DELAY}                180s
${EXTRA EXTRA LONG DELAY}          300s
${EXTRA EXTRA EXTRA LONG DELAY}    500s
