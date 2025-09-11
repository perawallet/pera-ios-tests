import os

BROWSERSTACK_USERNAME = os.getenv('BROWSERSTACK_USERNAME')
BROWSERSTACK_ACCESS_KEY = os.getenv('BROWSERSTACK_ACCESS_KEY')
BROWSERSTACK_URL = "https://hub-cloud.browserstack.com/wd/hub"
BROWSERSTACK_UPLOAD_URL = "https://api-cloud.browserstack.com/app-automate/upload"

# Only keep secrets, utility functions, or other global variables as needed.


# import os

# BROWSERSTACK_USERNAME = os.getenv('BROWSERSTACK_USERNAME')
# BROWSERSTACK_ACCESS_KEY = os.getenv('BROWSERSTACK_ACCESS_KEY')
# BROWSERSTACK_URL = "https://hub-cloud.browserstack.com/wd/hub"
# BROWSERSTACK_UPLOAD_URL = "https://api-cloud.browserstack.com/app-automate/upload"

# BROWSERSTACK_APP_ID_IOS = "bs://<app-id-ios>"  # Replace with your actual app ID after uploading the app
# PROJECT_NAME = "Pera Algo Wallet iOS"
# BUILD_NAME = f"Automation Test CI Build #{os.getenv('GITHUB_RUN_NUMBER', 'Local')}"
# TEST_SESSION_NAME_PREFIX = "Automated Pera Wallet iOS Test"

# IOS_CAPABILITIES = {
#     "platformName": "iOS",
#     "deviceName": "iPhone 14 Pro",
#     "platformVersion": "16",
#     "app": BROWSERSTACK_APP_ID_IOS,
#     "automationName": "XCUITest",
#     "autoGrantPermissions": True
# }

# # This function must be at the global level for Robot Framework to see it
# def get_platform_capabilities(platform_name='ios'):
#     if platform_name.lower() != 'ios':
#         raise ValueError("This project is iOS-only. Remove Android usage.")
#     return IOS_CAPABILITIES