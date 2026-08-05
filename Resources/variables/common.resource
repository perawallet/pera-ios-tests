*** Settings ***
Library         OperatingSystem
Variables       ../../env_handler.py


*** Variables ***
# ── Mnemonics (env-backed; both naming conventions kept so all suites resolve) ──
${MNEMONIC_24_WORD}                     %{MNEMONIC_24_WORD=}
${MNEMONIC_25_WORD}                     %{MNEMONIC_25_WORD=}
${24_WORD_MNEMONIC}                     %{MNEMONIC_24_WORD=}
${25_WORD_MNEMONIC}                     %{MNEMONIC_25_WORD=}
${REKEYED_ACCOUNT_24_WORD_MNEMONIC}     %{MNEMONIC_24_REKEYED_ACCOUNT=}
${24_REKEYED_ACCOUNT_MNEMONIC}          %{MNEMONIC_24_REKEYED_ACCOUNT=}
${RESCAN_ACCOUNT_CHECK_MNEMONIC}        %{RESCAN_ACCOUNT_CHECK_MNEMONIC=}

# ── Send/receive test configuration ──
# On-chain sends are self-sends to SR_SELF_ADDRESS (46BWX) with SR_SEND_AMOUNT only — never to a third
# address. Former TEST_RECIPIENT_ADDRESS/TEST_AMOUNT vars here were dead (unreferenced) and named a
# non-KQB4/46BWX recipient; removed to keep the two-account send rule enforceable by inspection.

# ── Delays — underscore convention (multisig / onboarding) ──
${SHORTER_DELAY}                        30s
${SHORT_DELAY}                          60s
${MEDIUM_DELAY}                         90s
${LONG_DELAY}                           120s
${EXTRA_LONG_DELAY}                     180s
${EXTRA_EXTRA_LONG_DELAY}               300s

# ── Delays — space convention (contacts / settings / stake) ──
${SHORT DELAY}                          60s
${MEDIUM DELAY}                         90s
${LONG DELAY}                           120s
${EXTRA LONG DELAY}                     180s
${EXTRA EXTRA LONG DELAY}               300s
${EXTRA EXTRA EXTRA LONG DELAY}         500s
