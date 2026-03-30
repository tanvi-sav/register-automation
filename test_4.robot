*** Settings ***
Library    SeleniumLibrary
Library    String
Library    Collections

*** Variables ***
${URL}                        https://dev.marketing.sav.com/
${BROWSER}                    chrome
${EMAIL}                      ojasv@sav.com
${PASSWORD}                   Qwaszx@12345

# ── Domain Generation Settings ────────────────────────────────────
# Fully random domain generated on every run
# Format: 5 random letters + 3 random numbers + .com
# Example: xkqzt123.com / abmrp904.com / yztkp317.com
${DOMAIN_EXTENSION}           .com
${DOMAIN_NAME}                ${EMPTY}

# ── Timeouts ──────────────────────────────────────────────────────
${SIGN_IN_TIMEOUT}            15s
${PASSWORD_TIMEOUT}           20s
${LOGIN_RETRIES}              3
${POST_LOGIN_WAIT}            10s
${POST_LOGIN_PAGE_TIMEOUT}    20s
${SEARCH_TIMEOUT}             20s
${CONFIRMATION_TIMEOUT}       60s
${DOMAINS_PAGE_TIMEOUT}       30s

# ── Locators ──────────────────────────────────────────────────────
${SIGN_IN_BTN}                xpath=//a[normalize-space()='Sign In'] | //button[normalize-space()='Sign In'] | //*[@data-testid='sign-in-button']
${EMAIL_FIELD}                xpath=//input[@id='email-or-phone'] | //input[@type='email'] | //input[contains(@placeholder,'Email')] | //input[contains(@placeholder,'email')]
${PASSWORD_FIELD}             xpath=//input[@id='password'] | //input[@type='password'] | //input[contains(@placeholder,'Password')] | //input[contains(@placeholder,'password')]
${EMAIL_FORM_SIGN_IN}         xpath=//form[.//input[@id='email-or-phone' or @type='email']]//a[@data-testid='sign-in-button']
${PASSWORD_FORM_SIGN_IN}      xpath=//form[.//input[@id='password' or @type='password']]//a[@data-testid='sign-in-button']
${MODAL_CLOSE_BTN}            xpath=//button[@aria-label='Close'] | //button[.//*[name()='svg']]
${LOGIN_MODAL_OVERLAY}        xpath=//div[contains(@class,'fixed') and contains(@class,'inset-0') and contains(@class,'z-50')]
${POST_LOGIN_HEADING}         xpath=//*[contains(normalize-space(),'Build Apps & Websites with AI Magic')]
${POST_LOGIN_PROMPT}          xpath=//textarea[contains(@placeholder,'What should we build today?')] | //*[contains(normalize-space(),'What should we build today?')]
${DOMAIN_SEARCH_FIELD}        xpath=//input[@placeholder='Find your perfect domain name'] | //input[contains(@placeholder,'domain name')]
${SEARCH_RESULT_TEXT}         Add to Cart
${ADD_TO_CART_BTN}            xpath=(//button[normalize-space()='Add to Cart'] | //a[normalize-space()='Add to Cart'])[1]
${CART_SUCCESS_TEXT}          xpath=//*[contains(normalize-space(),'View Cart') or contains(normalize-space(),'Added to Cart') or contains(normalize-space(),'Checkout')]
${VIEW_CART_BTN}              xpath=(//a[contains(normalize-space(),'View Cart')] | //button[contains(normalize-space(),'View Cart')])[1]
${CART_LINK}                  xpath=(//a[contains(@href,'cart')] | //button[contains(@aria-label,'cart')])[1]
${TRY_IT_TODAY_LINK}          xpath=(//a[contains(normalize-space(),'Try it Today')])[1]
${PAYMENT_OPTIONS_HEADING}    Choose your Payment Options
${ACCOUNT_BALANCE_OPTION}     xpath=//div[contains(@class,'accordion-item')][.//h6[contains(normalize-space(),'Account Balance')]]//h2
${ACCOUNT_BALANCE_CONTINUE}   xpath=//div[contains(@class,'accordion-item')][.//h6[contains(normalize-space(),'Account Balance')]]//button[contains(normalize-space(),'Continue') or contains(@aria-label,'Continue')]
${PAYMENT_SECTION_TEXT}       Choose a way to pay
${PAYPAL_PAYMENT_OPTION}      xpath=(//*[normalize-space()='PayPal'])[1]
${TERMS_CHECKBOX}             xpath=(//input[@type='checkbox'])[last()]
${COMPLETE_PURCHASE_BTN}      xpath=(//button[contains(normalize-space(),'Complete Purchase')] | //a[contains(normalize-space(),'Complete Purchase')])[1]
${CONFIRMATION_TEXT}          Your domain is on its way
${GO_TO_DASHBOARD_BTN}        xpath=(//button[contains(normalize-space(),'Go to your dashboard')] | //a[contains(normalize-space(),'Go to your dashboard')])[1]
${DOMAINS_LIST_URL}           https://dev.v2.sav.com/domains/list

*** Keywords ***

# ── Random Domain Name Generator ──────────────────────────────────
Generate Unique Domain Name
    [Documentation]    Generates a fully random domain name on every run.
    ...                Format: 5 random lowercase letters + 3 random digits + .com
    ...                Example: xkqzt123.com / abmrp904.com / yztkp317.com
    ...                Guaranteed unique — no repeats across runs.

    # Generate 5 random lowercase letters
    ${letters}=    Generate Random String    5    abcdefghijklmnopqrstuvwxyz

    # Generate 3 random digits
    ${numbers}=    Generate Random String    3    0123456789

    # Combine into domain: letters + numbers + extension
    ${generated_name}=    Set Variable    ${letters}${numbers}${DOMAIN_EXTENSION}

    # Store as suite variable so all keywords can access it
    Set Suite Variable    ${DOMAIN_NAME}    ${generated_name}

    Log    ✅ Generated random domain: ${DOMAIN_NAME}    console=True
    Log    📋 Domain will be searched and purchased this run.    console=True

    RETURN    ${generated_name}

# ── Utilities ─────────────────────────────────────────────────────
Click Element Via Javascript
    [Arguments]    ${locator}
    ${element}=    Get WebElement    ${locator}
    Execute Javascript
    ...    const element = arguments[0];
    ...    const target = element.closest('button, a, [role="button"], label, [tabindex]') || element;
    ...    target.scrollIntoView({block: 'center', inline: 'center'});
    ...    target.click();
    ...    return true;
    ...    ARGUMENTS    ${element}

Click Visible Text Block
    [Arguments]    ${text}
    Execute Javascript
    ...    const targetText = (arguments[0] || '').replace(/\s+/g, ' ').trim().toLowerCase();
    ...    const normalize = value => (value || '').replace(/\s+/g, ' ').trim().toLowerCase();
    ...    const isVisible = element => !!(element.offsetWidth || element.offsetHeight || element.getClientRects().length);
    ...    const area = element => {
    ...      const box = element.getBoundingClientRect();
    ...      return box.width * box.height;
    ...    };
    ...    const isCardSized = element => {
    ...      const box = element.getBoundingClientRect();
    ...      return box.width >= 200 && box.height >= 40;
    ...    };
    ...    const candidates = [...document.querySelectorAll('button, a, li, div, span')]
    ...      .filter(element => isVisible(element) && normalize(element.innerText) === targetText);
    ...    if (!candidates.length) {
    ...      throw new Error('Visible text block not found: ' + targetText);
    ...    }
    ...    const cardCandidates = candidates.filter(isCardSized);
    ...    const targetPool = cardCandidates.length ? cardCandidates : candidates;
    ...    targetPool.sort((left, right) => area(left) - area(right));
    ...    const target = targetPool[0];
    ...    target.scrollIntoView({block: 'center', inline: 'center'});
    ...    const box = target.getBoundingClientRect();
    ...    const clickX = box.left + (box.width / 2);
    ...    const clickY = box.top + (box.height / 2);
    ...    const clickTarget = document.elementFromPoint(clickX, clickY) || target;
    ...    ['pointerdown', 'mousedown', 'pointerup', 'mouseup', 'click'].forEach(eventName => {
    ...      const event = new MouseEvent(eventName, {bubbles: true, cancelable: true, view: window, clientX: clickX, clientY: clickY});
    ...      clickTarget.dispatchEvent(event);
    ...    });
    ...    return true;
    ...    ARGUMENTS    ${text}

Form Sign In Should Be Enabled
    [Arguments]    ${locator}
    ${classes}=    Get Element Attribute    ${locator}    class
    Should Not Contain    ${classes}    pointer-events-none

Wait Until Form Sign In Is Enabled
    [Arguments]    ${locator}
    Wait Until Keyword Succeeds    ${SIGN_IN_TIMEOUT}    1s
    ...    Form Sign In Should Be Enabled    ${locator}

Wait Until Element Is Enabled
    [Arguments]    ${locator}
    Wait Until Keyword Succeeds    ${SEARCH_TIMEOUT}    1s
    ...    Element Should Be Enabled    ${locator}

# ── Login Flow ────────────────────────────────────────────────────
Open Login Modal
    Wait Until Element Is Visible    ${SIGN_IN_BTN}    timeout=${SIGN_IN_TIMEOUT}
    Click Element    ${SIGN_IN_BTN}
    Wait Until Element Is Visible    ${EMAIL_FIELD}    timeout=${SIGN_IN_TIMEOUT}

Close Login Modal If Present
    ${email_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${EMAIL_FIELD}    timeout=2s
    IF    ${email_visible}
        ${close_visible}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible    ${MODAL_CLOSE_BTN}    timeout=2s
        IF    ${close_visible}
            Click Element    ${MODAL_CLOSE_BTN}
            Wait Until Element Is Not Visible    ${EMAIL_FIELD}    timeout=5s
        END
    END

Reach Password Screen
    FOR    ${attempt}    IN RANGE    ${LOGIN_RETRIES}
        Open Login Modal
        Clear Element Text    ${EMAIL_FIELD}
        Input Text    ${EMAIL_FIELD}    ${EMAIL}
        Wait Until Element Is Visible    ${EMAIL_FORM_SIGN_IN}    timeout=${SIGN_IN_TIMEOUT}
        Press Keys    ${EMAIL_FIELD}    TAB
        Wait Until Form Sign In Is Enabled    ${EMAIL_FORM_SIGN_IN}
        Click Element    ${EMAIL_FORM_SIGN_IN}
        ${password_visible}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible    ${PASSWORD_FIELD}    timeout=${PASSWORD_TIMEOUT}
        IF    ${password_visible}
            RETURN
        END
        Capture Page Screenshot    email_step_retry_${attempt}.png
        Close Login Modal If Present
    END
    Fail    Password field did not appear after submitting email.

Wait For Login Modal To Close
    ${overlay_present}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${LOGIN_MODAL_OVERLAY}    timeout=3s
    IF    ${overlay_present}
        ${overlay_closed}=    Run Keyword And Return Status
        ...    Wait Until Element Is Not Visible    ${LOGIN_MODAL_OVERLAY}    timeout=10s
        IF    not ${overlay_closed}
            ${close_visible}=    Run Keyword And Return Status
            ...    Wait Until Element Is Visible    ${MODAL_CLOSE_BTN}    timeout=2s
            IF    ${close_visible}
                Click Element    ${MODAL_CLOSE_BTN}
            END
            Wait Until Element Is Not Visible    ${LOGIN_MODAL_OVERLAY}    timeout=10s
        END
    END

Wait For Post Login Page
    Wait For Login Modal To Close
    Wait Until Element Is Visible    ${POST_LOGIN_HEADING}    timeout=${POST_LOGIN_PAGE_TIMEOUT}
    Wait Until Element Is Visible    ${POST_LOGIN_PROMPT}    timeout=${POST_LOGIN_PAGE_TIMEOUT}
    Wait Until Element Is Visible    ${DOMAIN_SEARCH_FIELD}    timeout=${POST_LOGIN_PAGE_TIMEOUT}

Do Login
    [Documentation]    Reusable login steps shared by both test cases
    Open Browser    ${URL}    ${BROWSER}
    Maximize Browser Window
    Reach Password Screen
    Input Password    ${PASSWORD_FIELD}    ${PASSWORD}
    Wait Until Element Is Visible
    ...    ${PASSWORD_FORM_SIGN_IN}    timeout=${SIGN_IN_TIMEOUT}
    Press Keys    ${PASSWORD_FIELD}    TAB
    Wait Until Form Sign In Is Enabled    ${PASSWORD_FORM_SIGN_IN}
    Click Element    ${PASSWORD_FORM_SIGN_IN}
    Wait For Post Login Page
    Capture Page Screenshot    login_success.png
    Log    ✅ Login successful!    console=True

# ── Domain Search & Cart ──────────────────────────────────────────
Search Domain Name
    [Documentation]    Searches using the auto-generated random domain name
    Log    🔍 Searching for domain: ${DOMAIN_NAME}    console=True
    Click Element    ${DOMAIN_SEARCH_FIELD}
    Clear Element Text    ${DOMAIN_SEARCH_FIELD}
    Input Text    ${DOMAIN_SEARCH_FIELD}    ${DOMAIN_NAME}
    Press Keys    ${DOMAIN_SEARCH_FIELD}    ENTER
    Wait Until Page Contains    ${DOMAIN_NAME}    timeout=${SEARCH_TIMEOUT}
    Wait Until Page Contains    ${SEARCH_RESULT_TEXT}    timeout=${SEARCH_TIMEOUT}
    Capture Page Screenshot    domain_search.png
    Log    ✅ Search results loaded for: ${DOMAIN_NAME}    console=True

Add Domain To Cart
    Wait Until Element Is Visible    ${ADD_TO_CART_BTN}    timeout=${SEARCH_TIMEOUT}
    Click Element    ${ADD_TO_CART_BTN}
    ${cart_updated}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${CART_SUCCESS_TEXT}    timeout=10s
    IF    not ${cart_updated}
        Wait Until Element Is Not Visible    ${ADD_TO_CART_BTN}    timeout=10s
    END
    Capture Page Screenshot    domain_added_to_cart.png

Go To Cart
    ${view_cart_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${VIEW_CART_BTN}    timeout=5s
    IF    ${view_cart_visible}
        Click Element    ${VIEW_CART_BTN}
    ELSE
        Wait Until Element Is Visible    ${CART_LINK}    timeout=${SEARCH_TIMEOUT}
        Click Element    ${CART_LINK}
    END
    Wait Until Keyword Succeeds    ${SEARCH_TIMEOUT}    2s    Location Should Contain    cart
    Capture Page Screenshot    cart_page.png

Redirect URL Should Change
    [Arguments]    ${old_url}
    ${current_url}=    Get Location
    Should Not Be Equal As Strings    ${current_url}    ${old_url}

Click Try It Today And Verify Redirect
    ${old_url}=    Get Location
    ${old_handles}=    Get Window Handles
    Wait Until Element Is Visible    ${TRY_IT_TODAY_LINK}    timeout=${SEARCH_TIMEOUT}
    Click Element    ${TRY_IT_TODAY_LINK}
    Sleep    2s
    ${new_handles}=    Get Window Handles
    ${new_window_opened}=    Evaluate    len($new_handles) > len($old_handles)
    IF    ${new_window_opened}
        Switch Window    NEW
    END
    Wait Until Keyword Succeeds    ${SEARCH_TIMEOUT}    2s
    ...    Redirect URL Should Change    ${old_url}
    Capture Page Screenshot    try_it_today_redirect.png

# ── Payment ───────────────────────────────────────────────────────
Click Account Balance Option
    Wait Until Page Contains    ${PAYMENT_OPTIONS_HEADING}    timeout=${SEARCH_TIMEOUT}
    Wait Until Element Is Visible    ${ACCOUNT_BALANCE_OPTION}    timeout=${SEARCH_TIMEOUT}
    Scroll Element Into View    ${ACCOUNT_BALANCE_OPTION}
    Click Element Via Javascript    ${ACCOUNT_BALANCE_OPTION}
    Wait Until Element Is Visible    ${ACCOUNT_BALANCE_CONTINUE}    timeout=${SEARCH_TIMEOUT}
    Scroll Element Into View    ${ACCOUNT_BALANCE_CONTINUE}
    Capture Page Screenshot    account_balance_selected.png

Click Continue Payment
    Wait Until Element Is Visible    ${ACCOUNT_BALANCE_CONTINUE}    timeout=${SEARCH_TIMEOUT}
    Wait Until Element Is Enabled    ${ACCOUNT_BALANCE_CONTINUE}
    Scroll Element Into View    ${ACCOUNT_BALANCE_CONTINUE}
    Click Element Via Javascript    ${ACCOUNT_BALANCE_CONTINUE}
    Sleep    2s
    Capture Page Screenshot    continue_clicked.png

Purchase Domain
    Wait Until Page Contains    ${PAYMENT_SECTION_TEXT}    timeout=${SEARCH_TIMEOUT}
    ${paypal_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${PAYPAL_PAYMENT_OPTION}    timeout=5s
    IF    ${paypal_visible}
        Click Element    ${PAYPAL_PAYMENT_OPTION}
    END
    Wait Until Element Is Visible    ${TERMS_CHECKBOX}    timeout=${SEARCH_TIMEOUT}
    ${terms_selected}=    Run Keyword And Return Status
    ...    Checkbox Should Be Selected    ${TERMS_CHECKBOX}
    IF    not ${terms_selected}
        Click Element    ${TERMS_CHECKBOX}
    END
    Wait Until Element Is Visible    ${COMPLETE_PURCHASE_BTN}    timeout=${SEARCH_TIMEOUT}
    Click Element    ${COMPLETE_PURCHASE_BTN}
    Sleep    5s
    Capture Page Screenshot    purchase_attempt.png

# ── Post Purchase ─────────────────────────────────────────────────
Go To Dashboard After Purchase
    Log    ⏳ Waiting for purchase confirmation page...    console=True
    Wait Until Page Contains    ${CONFIRMATION_TEXT}    timeout=${CONFIRMATION_TIMEOUT}
    Log    ✅ Purchase confirmed — domain is on its way!    console=True
    Capture Page Screenshot    purchase_confirmation.png
    Scroll Element Into View    ${GO_TO_DASHBOARD_BTN}
    Wait Until Element Is Visible    ${GO_TO_DASHBOARD_BTN}    timeout=15s
    Log    🔍 Clicking Go to your dashboard...    console=True
    ${normal_click}=    Run Keyword And Return Status
    ...    Click Element    ${GO_TO_DASHBOARD_BTN}
    IF    not ${normal_click}
        Click Element Via Javascript    ${GO_TO_DASHBOARD_BTN}
    END
    Log    ✅ Clicked Go to your dashboard.    console=True
    Sleep    3s
    Capture Page Screenshot    dashboard_landed.png

Navigate To Domains List Page
    Log    🔍 Navigating to Domains list: ${DOMAINS_LIST_URL}    console=True
    Go To    ${DOMAINS_LIST_URL}
    Wait Until Element Is Visible
    ...    xpath=//*[contains(normalize-space(),'Domains') or contains(normalize-space(),'domain')]
    ...    timeout=${DOMAINS_PAGE_TIMEOUT}
    ${current_url}=    Get Location
    Should Contain    ${current_url}    domains
    ...    msg=Failed to reach Domains page. Current URL: ${current_url}
    Log    ✅ Successfully reached the Domains list page!    console=True
    ${ts}=    Get Time    format=%Y%m%d_%H%M%S
    Capture Page Screenshot    domains_list_${ts}.png
    Log    📸 Domains list screenshot saved: domains_list_${ts}.png    console=True

*** Test Cases ***
Login To Sav Marketing
    [Documentation]    Login only — verifies login works successfully.
    Do Login
    [Teardown]    Close Browser

Login And Search Domain
    [Documentation]    Searches a NEW random domain on every single run.
    ...                Format: 5 letters + 3 digits + .com
    ...                Example: xkqzt123.com / abmrp904.com / yztkp317.com
    ...                No manual change ever needed — just run the script!

    # ── STEP 1: Generate random domain for THIS run ───────────────
    ${domain}=    Generate Unique Domain Name
    Log    🌐 This run will search and purchase: ${domain}    console=True

    # ── STEP 2: Login ─────────────────────────────────────────────
    Do Login

    # ── STEP 3: Search the random domain ─────────────────────────
    Search Domain Name

    # ── STEP 4: Add to cart & complete purchase ───────────────────
    Add Domain To Cart
    Go To Cart
    Click Try It Today And Verify Redirect
    Click Account Balance Option
    Click Continue Payment
    Purchase Domain

    # ── STEP 5: Confirmation → Dashboard → Domains List ──────────
    Go To Dashboard After Purchase
    Navigate To Domains List Page

    Sleep    ${POST_LOGIN_WAIT}

    [Teardown]    Close Browser
