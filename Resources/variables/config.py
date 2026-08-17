import os
from urllib.parse import quote

BROWSERSTACK_USERNAME = os.getenv('BROWSERSTACK_USERNAME')
BROWSERSTACK_ACCESS_KEY = os.getenv('BROWSERSTACK_ACCESS_KEY')
BROWSERSTACK_URL = "https://hub-cloud.browserstack.com/wd/hub"

# Set TEST_TARGET=local to run against a connected iPhone through a local
# Appium/XCUITest server. BrowserStack remains the default for existing CI jobs.
TEST_TARGET = os.getenv("TEST_TARGET", "browserstack")
APPIUM_SERVER_URL = os.getenv("APPIUM_SERVER_URL", "http://127.0.0.1:4723")
# Metro URL for Expo development-client builds on a connected device (LAN IP:8081).
EXPO_DEV_SERVER_URL = os.getenv("EXPO_DEV_SERVER_URL", "http://192.168.1.124:8081")
IOS_DEVICE_UDID = os.getenv("IOS_DEVICE_UDID", "")
IOS_BUNDLE_ID = os.getenv("IOS_BUNDLE_ID", "com.algorandllc.perarn.staging")
XCODE_ORG_ID = os.getenv("XCODE_ORG_ID", "")
WDA_BUNDLE_ID = os.getenv(
    "WDA_BUNDLE_ID",
    "com.algorandllc.WebDriverAgentRunner",
)
IOS_APP_PATH = os.getenv("IOS_APP_PATH", "")

# Simulators need none of the real-device signing caps (xcodeOrgId / a re-signed
# WebDriverAgent), and passing them makes XCUITest try to sign for a device.
IOS_IS_SIMULATOR = os.getenv("IOS_IS_SIMULATOR", "0") not in ("0", "false", "False", "")

# Expo development clients boot to their launcher, not the app, unless opened with
# the Metro URL. Set EXPO_DEV_CLIENT_SCHEME (e.g. "exp+pera") to have the session
# open that url via `simctl openurl` before attaching. Empty for release builds.
EXPO_DEV_CLIENT_SCHEME = os.getenv("EXPO_DEV_CLIENT_SCHEME", "")
EXPO_DEV_CLIENT_URL = (
    f"{EXPO_DEV_CLIENT_SCHEME}://expo-development-client/"
    f"?url={quote(EXPO_DEV_SERVER_URL, safe='')}"
    if EXPO_DEV_CLIENT_SCHEME
    else ""
)
EXPO_DEV_CLIENT_BOOT_WAIT = os.getenv("EXPO_DEV_CLIENT_BOOT_WAIT", "35s")
# We open the dev client ourselves, so the session must attach rather than relaunch
# it (which would drop the Metro url and land on the launcher).
EXPO_AUTO_LAUNCH = not (EXPO_DEV_CLIENT_SCHEME and IOS_IS_SIMULATOR)

# XCUITest truncates the accessibility tree at snapshotMaxDepth (default 50) and
# the app's RN tree is deeper than that: on the account screen everything below the
# header — the send/receive/swap/more panel and the asset list — collapsed into one
# empty node, so locators failed on elements that were plainly on screen.
IOS_SNAPSHOT_MAX_DEPTH = int(os.getenv("IOS_SNAPSHOT_MAX_DEPTH", "80"))

# Hosts the app must be able to resolve for any chain-backed assertion to work. A
# resolver that does not answer for these leaves the app looking healthy — it
# launches and every screen renders — and only chain-backed assertions fail, which
# reads as a broken test rather than a broken environment. See
# `Assert Simulator Can Reach Pera Api`.
NETWORK_PREFLIGHT_HOSTS = [
    host.strip()
    for host in os.getenv(
        "NETWORK_PREFLIGHT_HOSTS",
        "mainnet.api.perawallet.app,mainnet-api.algonode.cloud",
    ).split(",")
    if host.strip()
]
# Set NETWORK_PREFLIGHT=0 for suites that never touch the chain, or to run offline.
NETWORK_PREFLIGHT = os.getenv("NETWORK_PREFLIGHT", "1") not in ("0", "false", "False", "")
