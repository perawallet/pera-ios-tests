# Pera Algo Wallet Test Automation

This repository contains the automation framework and test scripts for the Pera Algo Wallet iOS application. The framework is built using Robot Framework, BrowserStack and Appium, leveraging Python for extended functionality.

## Overview

This automation suite aims to provide comprehensive testing for the Pera Algo Wallet mobile application on iOS platforms. It includes tests for various functionalities, ensuring the stability and reliability of the wallet.

## Project Structure
root/
├── browserstack.yml
├── keywords
│   ├── common_keyword.robot
│   └── ... (other keywords)
├── locators
│   ├── onboarding_locators_ios.robot
│   └── ... (other locators)
├── README.md
├── requirements-ci.txt
├── requirements.txt
├── results
│   ├── log.html
│   ├── output.xml
│   └── report.html
├── Tests
│   ├── onboarding_ios.robot
│   └── ... (other tests)
├── utils_and_variables
│   ├── common_vars.robot
│   └── ... (other vars & utils)
└── test_data

* **`Tests/`**: Contains Robot Framework test files specifically for the iOS version of the Pera Algo Wallet app.
* **`keywords/`**: Holds Robot Framework resource files containing reusable keywords that are used for iOS tests.
* **`locators/`**: A Robot file that likely defines element locators (e.g., using dictionaries) for the application UI elements.
* **`browserstack.yml`**: Configuration file for running tests on BrowserStack's cloud platform.
* **`requirements.txt`**: Lists the Python dependencies required to run the automation framework.
* **`README.md`**: This file, providing an overview of the project.

## Setup

### Prerequisites

* **Python:** Ensure you have Python 3.7 or higher installed.
* **pip:** Python package installer.
* **Appium:** Make sure Appium server is installed and configured for mobile automation.
* **Appium Client Libraries:** The necessary Python Appium client libraries are listed in `requirements.txt`.
* **Robot Framework:** The base automation framework.
* **Robot Framework Libraries:** `robotframework-appiumlibrary`, `robotframework-seleniumlibrary`, `robotframework-requests`, etc.
* **BrowserStack Account:** you need an active account and your credentials.
* **Xcode and iOS Simulators/Devices:** For local iOS testing.

### Installation

1.  **Clone the repository:**
    ```bash
    git clone [https://github.com/perawallet/pera-ios-tests.git](https://github.com/perawallet/pera-ios-tests.git)
    cd pera-ios-tests
    ```

2.  **Create and activate a virtual environment (recommended):**
    ```bash
    python3 -m venv .venv
    source .venv/bin/activate  # On macOS/Linux
    # .venv\Scripts\activate  # On Windows
    ```

3.  **Install the required Python dependencies:**
    ```bash
    pip3 install -r requirements.txt
    ```

### Configuration

* **BrowserStack:** Configure your BrowserStack credentials, app details, and desired devices in the `browserstack.yml` file.

## Running Tests

### Running Locally

To run tests locally on an emulator or simulator (assuming Appium server is running):

```bash
robot Tests/OnboardingTestiOS.robot
You can also run specific test cases or use other Robot Framework command-line options. Refer to the Robot Framework documentation for more details.

Running on BrowserStack
To run tests on BrowserStack's cloud platform:

Ensure BrowserStack Local is running if your app accesses local resources (check browserstackLocal in browserstack.yml).

Navigate to the project root:

Bash

cd pera-ios-tests
Run the tests using the BrowserStack SDK:

Bash

browserstack-sdk robot Tests/OnboardingTestiOS.robot
You can run specific test cases by appending them to the command.

View Results: Test execution results and debugging information can be found on the BrowserStack App Automate dashboard.

```

#### Testing

This project is tested with BrowserStack (open source license).