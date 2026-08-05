*** Settings ***
Documentation       Locators for the Rekey feature — iOS. Fund-free slice: reach rekey-to-standard's
...                 confirm and assert the underfunded/blocked state on a zero-balance source, plus the
...                 rescan-rekeyed screen. On iOS a testID surfaces as accessibility_id; PWScreen
...                 containers are visible=false, so anchor on the accessible buttons + the notice text.

Library             AppiumLibrary


*** Variables ***
${REK_OPT_REKEY_TO_STANDARD}    accessibility_id=account_option_rekey-to-standard
${REK_OPT_SCAN_REKEYED}         accessibility_id=account_option_scan-rekeyed
${REK_INTRO_START}              accessibility_id=rekey-to-standard-intro-start
${REK_TARGET_ROW_ANY}           xpath=//*[starts-with(@name,'rekey-target-row') or starts-with(@label,'rekey-target-row')]
${REK_CONFIRM_CTA}              accessibility_id=rekey-to-standard-confirm-cta
${REK_UNDERFUNDED_NOTICE}       accessibility_id=rekey-to-standard-underfunded-notice
${REK_RESCAN_ANY}               xpath=//*[@name='rescan-rekeyed-empty' or @name='rescan-rekeyed-select-screen' or @label='rescan-rekeyed-empty' or @label='rescan-rekeyed-select-screen']
