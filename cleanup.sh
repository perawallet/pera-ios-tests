#!/bin/bash
# Removes local build artifacts and caches. Safe to run anytime.

set -e

echo "Cleaning up test project..."

# Python caches
find . -name "__pycache__" -type d -exec rm -rf {} + 2>/dev/null || true
find . -name "*.pyc" -delete 2>/dev/null || true

# Temp / editor files
find . -name "*.log" -not -path './.git/*' -delete 2>/dev/null || true
find . -name "*.tmp" -delete 2>/dev/null || true
find . -name "*.bak" -delete 2>/dev/null || true
find . -name "*~" -delete 2>/dev/null || true
find . -name ".DS_Store" -delete 2>/dev/null || true

# Robot Framework / pabot artifacts
rm -rf results/ ios-test-results/ pabot_results/ Allure_Report/ allure-results/
rm -f output.xml log.html report.html .pabotsuitenames
rm -f interactive_console_output.xml

echo "Done."
