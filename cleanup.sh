#!/bin/bash
# Cleanup script for iOS test project

echo "Cleaning up iOS test project..."

# Remove Python cache files
echo "Removing Python cache files..."
find . -name "__pycache__" -type d -exec rm -rf {} + 2>/dev/null
find . -name "*.pyc" -delete 2>/dev/null

# Remove log and temp files
echo "Removing log and temp files..."
find . -name "*.log" -delete 2>/dev/null
find . -name "*.tmp" -delete 2>/dev/null
find . -name "*.bak" -delete 2>/dev/null
find . -name "*~" -delete 2>/dev/null

# Remove test files that are not part of main structure
echo "Removing test development files..."
rm -f Tests/SIMPLE_TEST.robot
rm -f Tests/WORKING_ONBOARDING_TEST.robot
rm -f Tests/KEYWORD_TEST.robot
rm -f Tests/PERMISSION_TEST.robot

# Remove entire Disabled folder (confirm it's not needed)
if [ -d "Tests/Disabled" ]; then
    echo "Removing Disabled folder..."
    rm -rf Tests/Disabled
fi

if [ -d "keywords/Disabled" ]; then
    echo "Removing Disabled keywords..."
    rm -rf keywords/Disabled
fi

if [ -d "locators/Disabled" ]; then
    echo "Removing Disabled locators..."
    rm -rf locators/Disabled
fi

echo "iOS test project cleanup complete!"
