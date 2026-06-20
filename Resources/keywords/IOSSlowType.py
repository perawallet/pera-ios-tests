from robot.libraries.BuiltIn import BuiltIn


class IOSSlowType:
    """Character-by-character input for iOS on BrowserStack real devices.

    Input Text sends the full word in one WDA request. WDA types all
    characters on-device in microseconds — faster than React Native can
    re-render. wordsRef.current stays stale, so delta jumps to >1 for a
    partial non-BIP39 token, triggering handleWordChange's clipboard read.

    Typing one char per Appium call adds ~50ms network round-trip between
    characters, enough for React to process onChangeText and commit state
    before the next character arrives, keeping delta=1 throughout.
    """

    def slow_type(self, locator, text):
        """Type text one character per Appium call.
        Call Clear Text on the locator before this to reset React state.
        """
        appium = BuiltIn().get_library_instance('AppiumLibrary')
        el = appium._element_find(locator, True, True)
        for char in str(text):
            el.send_keys(char)
