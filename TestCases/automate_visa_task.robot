*** Settings ***
Library    SeleniumLibrary
Library    DataDriver    file=${file_path}    sheet_name=${sheet}
Library    ../Resources/env_loader.py

Resource    ../Resources/CustomKeywords/commons.resource

Variables    ../PageObjects/VisaMenuObjects/visa_locators.py

Test Template    The Runner
#Test Template    The Runner 2
Test Setup    Launch The Browser
Test Teardown    Close All Browsers

*** Variables ***
${file_path}    ${CURDIR}${/}..${/}TestData${/}countries_test_data.xlsx
${sheet}    Sheet1

*** Test Cases ***
Execute Visa Test Via DataDriver

*** Keywords ***
The Runner
    [Arguments]    ${TC_ID}
    Close Login Pop Up Menu
    Click Visa Menu
    Inputting Country Details    ${TC_ID}    ${file_path}    ${sheet}
    #Set Selenium Speed    0.5s
    Departure And Return Date Selection    ${TC_ID}    ${file_path}    ${sheet}    ${start}    ${end}
    Click Search Button
    Verify Updated Data    ${TC_ID}    ${file_path}    ${sheet}
    Click The Button    ${get_started_locator}
    Add Traveller Data    ${TC_ID}    ${file_path}    ${sheet}
    Verify Traveller Data    ${TC_ID}    ${file_path}    ${sheet}

