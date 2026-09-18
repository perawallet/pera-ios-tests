#!/bin/bash
# Clean iOS baseline: each suite in its own isolated browserstack-sdk run so a hang/kill/cascade
# in one can't corrupt the others. Stall-guard kills a suite silent for STALL_SECS. Correct secrets
# sourced so mnemonic-length failures don't recur. rc.2 build pinned in browserstack.yml.
cd /Users/anshoo/PeraAlgoWallet/pera-ios-tests
set -a; source /Users/anshoo/PeraAlgoWallet/.test-secrets.env 2>/dev/null; set +a
# Do NOT wipe a previous run's results: an accidental second invocation destroyed a
# complete 15-suite baseline once. Keep each run in its own timestamped directory.
OUT="${OUT:-results_ios_$(date +%Y%m%d_%H%M%S)}"
mkdir -p "$OUT"
ln -sfn "$OUT" results_ios_latest
STALL_SECS=480
HARDCAP_SECS=3600
# foundational/quick first, big suites (Swap, Onboarding, Multisig) later
SUITES="${SUITES:-AccountsTest ContactsTest AssetsTest DiscoverTest OnrampTest SendReceiveTest StakeTest TransactionsTest SettingsTest RekeyTest RekeyPart2Test OnboardingTest MultisigTest MultisigPhase2Test MultisigPhase3Test MultisigPhase4Test SwapFormTest SwapAssetConfigTest SwapProviderHistoryTest}"
for s in $SUITES; do
  log="$OUT/$s.log"
  echo "=== $s START $(date +%H:%M:%S) ==="
  browserstack-sdk robot --processtimeout 21600 --outputdir "$OUT/$s" --exclude ExcludeFromCI "Tests/$s.robot" > "$log" 2>&1 &
  pid=$!
  start=$(date +%s)
  while kill -0 "$pid" 2>/dev/null; do
    sleep 30
    now=$(date +%s)
    mtime=$(stat -f %m "$log" 2>/dev/null || echo "$now")
    if [ $(( now - mtime )) -ge "$STALL_SECS" ] || [ $(( now - start )) -ge "$HARDCAP_SECS" ]; then
      echo "=== $s KILLED (silent=$(( now-mtime ))s elapsed=$(( now-start ))s) $(date +%H:%M:%S) ==="
      kill "$pid" 2>/dev/null; sleep 3; kill -9 "$pid" 2>/dev/null
      break
    fi
  done
  wait "$pid" 2>/dev/null
  echo "=== $s END $(date +%H:%M:%S) ==="
done
echo "ALL IOS SUITES DONE $(date +%H:%M:%S)"
