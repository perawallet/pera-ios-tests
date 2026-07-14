import os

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
