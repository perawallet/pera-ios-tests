from robot.api.deco import keyword
from AppiumLibrary import AppiumLibrary

@keyword
def implicit_wait(seconds):
    """Sets the implicit wait duration for finding elements."""
    appium_lib = AppiumLibrary()
    appium_lib.set_appium_implicit_wait(f'{seconds}s')