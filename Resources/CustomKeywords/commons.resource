*** Settings ***
Library    SeleniumLibrary
Library    ../Resources/CustomKeywords/utils.py
Library    ../env_loader.py
Library    String
Library    Collections

*** Variables ***
#${sheet}    Sheet2
${country}
${test_id}    1
${dep_date}
${return_date}
${departure_dateday_text}
${return_dateday_text}
${first_middle_name}    Ganesh Bhaskar
${last_name}    Telore
#${gender}    Female
${dob}    24-02-2004
${count}    0
${start}    1
${end}    13
${mydob}
${departure_date_locator_tpl}    xpath://div[@class="DayPicker-Body"]//child::div[@aria-disabled="false" and @aria-label="DATE_HERE"]
${return_date_locator_tpl}       xpath://div[@class="DayPicker-Body"]//child::div[@aria-disabled="false" and @aria-label="DATE_HERE"]

*** Keywords ***
Launch The Browser
    ${url}=    Get Env Var    URL
    ${browser}=    Get Env Var    BROWSER
    Open Browser    ${url}    ${browser}
    Maximize Browser Window

Set Testing Speed
    [Arguments]    ${speed}
    Set Selenium Speed    ${speed}

Close All The Browsers
    Close All Browsers

Get Test Data
    [Arguments]    ${id}
    ${filepath}=    Get Env Var    COUNTRY_TESTDATA_FILE
    ${country_data}=    Fetch TestData By Id    ${filepath}    ${id}
    Log To Console    Raw Data: ${country_data}
    RETURN    ${country_data}

Close Login Pop Up Menu
    Run Keyword And Ignore Error    Wait Until Element Is Visible    ${login_popup_close}    timeout=5s
    Run Keyword And Ignore Error    Click Element    ${login_popup_close}
    Run Keyword And Ignore Error    Wait Until Element Is Not Visible    ${login_popup_close}    timeout=5s


Click Visa Menu
    [Arguments]
    Wait Until Element Is Not Visible    ${login_popup_close}    timeout=10s
    Wait Until Element Is Visible    ${visa_nav_locator}    timeout=10s
    Click Element    ${visa_nav_locator}
    ${redirected_url}=    Get Env Var    REDIRECTED_URL
    Location Should Contain    ${redirected_url}

Click Search Button
    Wait Until Element Is Visible    ${search_button_locator}
    Click Button    ${search_button_locator}


Inputting Country Details
    [Arguments]    ${TC_ID}    ${file_path}    ${sheet}
    #Set Testing Speed    0.5
    ${country_td}=    Fetch Testdata By Id II    ${file_path}    ${sheet}    ${TC_ID}
    ${my_dict}=    Create Dict With Dot Access    ${country_td}
    ${country}=    Set Variable    ${my_dict.Country}
    Log    Executing Test ID: ${TC_ID}
    Wait Until Element Is Visible    ${popup_locator}
    #Wait Until Element Is Clickable    ${popup_locator}
    Click Element    ${popup_locator}
    Wait Until Element Is Visible    ${country_label_locator}
    Click Element    ${country_label_locator}
    Wait Until Element Is Visible    ${country_option_container}
    Input Text    ${country_input_locator}    ${my_dict.Country}
    ${status}    Country Name Checker And Status Return    ${my_dict.Country}    ${country}
    IF    ${status}
        Log To Console    Match Found for Inputted Country.
        ${country_option_selector_locator}=    Replace String    ${country_option_selector_locator}    COUNTRY    ${my_dict.Country}
        Wait Until Element Is Visible    ${country_option_selector_locator}
        Click Element    ${country_option_selector_locator}
    ELSE
        Log To Console    No Match Found for Inputted Country.
    END

    #Click Search Button

Departure And Return Date Selection
    [Arguments]    ${TC_ID}    ${file_path}    ${sheet}    ${start}    ${end}
    ${date_td}=    Fetch Testdata By Id II    ${file_path}    ${sheet}    ${TC_ID}
    ${my_dict}=    Create Dict With Dot Access    ${date_td}
    Wait Until Element Is Visible    ${departure_selector_locator}
    Click Element    ${departure_selector_locator}
    Wait Until Element Is Visible    ${landing_search_calender_locator}
    ${date}=    Display Date Formatter    ${my_dict.Departure_Date}    ${my_dict.Return_Date}
    Log To Console    ${date}
    ${departure_date_locator}=    Replace String    ${departure_date_locator_tpl}    DATE_HERE    ${date}[start_display]
    ${return_date_locator}=       Replace String    ${return_date_locator_tpl}       DATE_HERE    ${date}[end_display]
    Log to Console    Departure Locator=>${departure_date_locator}
    Log to Console    Return Locator=>${return_date_locator}
    ${flag}=    Set variable    0
    ${is_departure_set}    Set Variable    ${False}
    ${is_return_set}    Set variable    ${False}
    FOR    ${i}    IN RANGE    1    13
        ${date}=    Display Date Formatter    ${my_dict.Departure_Date}    ${my_dict.Return_Date}    ${flag}
        Log To Console    Before Next => ${date}
         IF    ${date}[start_datefound] and not ${is_departure_set}
            Wait Until Element Is Visible    ${landing_search_calender_locator}
            Wait Until Element Is Visible    ${departure_date_locator}
            Click Element    ${departure_date_locator}
            ${is_departure_set}    Set Variable    ${True}
        END
        IF    ${date}[end_datefound] and not ${is_return_set}
            Wait Until Element Is Visible    ${return_date_locator}
            Click Element    ${return_date_locator}
            ${is_return_set}=    Set Variable    ${True}
            Click Element    xpath://div[@class="desc"]//child::h1
            Exit For Loop
        ELSE
            Log To Console    Test Case Failed => Date not found.
            Click Element    ${next_button_locator}
            ${flag}=    Evaluate    ${flag} + 1
        END
    END

Verify Updated Data
    [Arguments]   ${TC_ID}    ${file_path}    ${sheet}
    ${test_data}=    Fetch Testdata By Id II    ${file_path}    ${sheet}    ${TC_ID}
    ${data}=    Create Dict With Dot Access    ${test_data}
    #@{data}=    Current Day Fetcher    ${dep_date}    ${return_date}
    #${country_data}=    Get Test Data    ${test_id}
    ${date}=    Display Date Formatter    ${data.Departure_Date}    ${data.Return_Date}
    ${country_verifier_locator}=    Replace String    ${country_verifier_locator}    COUNTRY_HERE    ${data.Country}
    Wait Until Element is Visible    ${country_verifier_locator}    timeout=5s
    ${country_verifier_data}=    Get Element Attribute    ${country_verifier_locator}    value
    ${country_verifier_data}=    Strip String    ${country_verifier_data}
    ${expected}=    Strip String    ${data.Country}
    Log To Console    UI='${country_verifier_data}'
    Log To Console    EXP='${expected}'
    Evaluate The Data Similarity With Existing    ${country_verifier_data}    ${expected}

    ${departure_verifier_locator}    Replace String    ${departure_verifier_locator}    DATE_HERE    ${date}[dept_date_verified]
    Log To Console   Verifier Data=> ${departure_verifier_locator}
    ${return_verifier_locator}    Replace String    ${return_verifier_locator}    DATE_HERE    ${date}[return_date_verified]
    Log To Console   Verifier Data=> ${departure_verifier_locator}
    ${departure_dateday_data}=    Get Element Attribute    ${departure_verifier_locator}    value
    ${return_dateday_data}=    Get Element Attribute    ${return_verifier_locator}    value

    Log To Console    ${departure_dateday_data}
    Log To Console    ${return_dateday_data}
    Evaluate The Data Similarity With Existing    ${departure_dateday_data}    ${date}[dept_date_verified]
    Evaluate The Data Similarity With Existing    ${return_dateday_data}    ${date}[return_date_verified]


Add Traveller Data
    [Arguments]    ${TC_ID}    ${file_path}    ${sheet}
    Set Selenium Speed    0.5s
    ${traveller_data}=    Fetch Testdata By Id II    ${file_path}    ${sheet}    ${TC_ID}
    ${data}=    Create Dict With Dot Access    ${traveller_data}
#    Click The Button    ${get_started_locator}
    Wait Until Element Is Visible    ${traveller_list_section}
    Click Element    ${traveller_list_section}
    Wait Until Element Is Visible    ${rightside_container_locator}
    Input Text    ${firstmiddle_name_locator}    ${data.FMName}
    Input Text    ${last_name_locator}    ${data.LName}
    Click Element    ${gender_locator}
    ${gender_data_locator}    Replace String    ${gender_data_locator}    GENDER_HERE    ${data.Gender}
    Click Element    ${gender_data_locator}
    ${gender_fetched}    Get Text    ${gender_dynamic_locator}
    Evaluate The Data Similarity With Existing    ${gender_fetched}    ${data.Gender}
    Wait Until Element is Visible    ${dob_selector_locator}
    ${mydob}=    Random DOB Generator
    Log To Console    DOB=>${mydob}
    Input Text    ${dob_selector_locator}    ${mydob}
    #Execute Javascript    document.querySelector("input.floatingInput[type='date']").value='${dob}'
    Click The Button    ${continue_button_locator}
    ${count}=    Evaluate    int(${count}) + 1
    Set Test Variable    ${count}
    Log To Console    ${count}

Verify Traveller Data
    [Arguments]    ${TC_ID}    ${file_path}    ${sheet}
    ${traveller_data}=    Fetch Testdata By Id II    ${file_path}    ${sheet}    ${TC_ID}
    ${data}=    Create Dict With Dot Access    ${traveller_data}
    Should Be True    ${count} > 0    Traveller count must be greater than zero
    Log To Console    Traveller count => '${count}'
    ${data}=    Traveller Details Checker    ${data.FMName}    ${data.LName}    ${data.Gender}
    ${traveller_name_locator}=    Replace String    ${traveller_name_locator}    NAME_HERE    ${data}[fullname]
    Wait Until Element Is Visible    ${traveller_name_locator}
    ${traveller_gender_locator}=    Replace String    ${traveller_gender_locator}    GENDER_HERE    ${data}[gender]
    Wait Until Element Is Visible    ${traveller_gender_locator}

    ${total_charges}=    Charges Calculator    ${count}    7100
    Log To Console    Expected charges => '${total_charges}'
    ${locator_charges}=    Get Text    ${traveller_charges_locator}
    Log To Console    Raw UI charges => '${locator_charges}'
    ${locator_charges}=    Replace String    ${locator_charges}    ₹    ${EMPTY}
    ${locator_charges}=    Replace String    ${locator_charges}    ,    ${EMPTY}
    ${locator_charges}=    Strip String    ${locator_charges}

    Should Not Be Empty    ${locator_charges}    Charges text is empty on UI
    ${locator_charges}=    Convert To Integer    ${locator_charges}

    Should Be Equal As Integers    ${total_charges}    ${locator_charges}




#Assertions
Evaluate The Data Similarity With Existing
    [Arguments]    ${para1}    ${para2}
    Should Be Equal    ${para1}    ${para2}

Click The Button
    [Arguments]    ${button_path}
    Wait Until Element Is Visible    ${button_path}
    Click Button    ${button_path}

Country Name Checker And Status Return
    [Arguments]    ${para1}    ${para2}
    ${status}=    Run Keyword And Return Status    Should Be Equal    ${para1}    ${para2}
    RETURN    ${status}
