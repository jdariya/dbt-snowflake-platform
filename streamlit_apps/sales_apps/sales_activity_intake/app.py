"""
Sales Activity Intake Streamlit Application - FINAL VERSION
Allows sales team to log activities and interactions with physicians/clinics.
Data is written to Snowflake LANDING layer for downstream processing by dbt.

Uses environment-specific reference tables for dropdown data.

ARCHITECTURE NOTES:
- Reference tables are environment-specific: DEV.PRESENTATION, QA.PRESENTATION, PROD.PRESENTATION
- Write target is environment-specific: LANDING_DEV, LANDING_QA, or LANDING
- Environment detection via injected environment variable (most reliable method)
- User/Role detection via Streamlit experimental_user and SQL queries
- CREATED_BY_ROLE: Always stores environment-specific reader role (not user's current role)
- PROVIDER SEARCH: 3.4M providers require search-based selection (2+ character minimum) - OUTSIDE FORM
- CLINICIAN PRELOAD: 4,760 clinicians can be preloaded safely - INSIDE FORM
- ROLE HANDLING: App works with any role that has appropriate database grants
- FILE-BASED LOGO: Uses org_logo.png with intelligent fallbacks
- SUPPORT: Integrated support ticket submission with pre-filled category values
"""

import streamlit as st
from snowflake.snowpark.context import get_active_session
import pandas as pd
import datetime
import os

# =============================================================================
# APP CONFIGURATION
# =============================================================================
st.set_page_config(
    page_title="Sales Activity Intake",
    page_icon="📋",
    layout="centered",
    initial_sidebar_state="collapsed"
)

# =============================================================================
# SNOWFLAKE CONNECTION & ENVIRONMENT DETECTION
# =============================================================================
try:
    session = get_active_session()
    
    # =============================================================================
    # GET CURRENT USER - Try Streamlit's experimental_user first (most reliable in SiS)
    # =============================================================================
    current_user = 'UNKNOWN_USER'
    
    # Method 1: Try Streamlit's experimental_user (available in Snowflake Streamlit)
    try:
        if hasattr(st, 'experimental_user'):
            user_info = st.experimental_user
            if hasattr(user_info, 'email') and user_info.email:
                current_user = str(user_info.email).upper()
            elif hasattr(user_info, 'user_name') and user_info.user_name:
                current_user = str(user_info.user_name).upper()
    except Exception as e:
        pass
    
    # Method 2: Try st.user if experimental_user didn't work
    if current_user == 'UNKNOWN_USER':
        try:
            if hasattr(st, 'user'):
                user_info = st.user
                if hasattr(user_info, 'email') and user_info.email:
                    current_user = str(user_info.email).upper()
                elif hasattr(user_info, 'user_name') and user_info.user_name:
                    current_user = str(user_info.user_name).upper()
        except Exception as e:
            pass
    
    # Method 3: Try session context variables
    if current_user == 'UNKNOWN_USER':
        try:
            ctx_result = session.sql("SELECT CURRENT_USER() as user_name").collect()
            if ctx_result and len(ctx_result) > 0:
                user_val = ctx_result[0]['USER_NAME']
                if user_val and user_val != 'None' and str(user_val).upper() != 'NONE':
                    current_user = str(user_val).replace('"', '').upper()
        except Exception as e:
            pass
    
    # =============================================================================
    # GET CURRENT ROLE (for display purposes only - not stored in database)
    # =============================================================================
    current_role = 'UNKNOWN_ROLE'
    try:
        role_result = session.sql("SELECT CURRENT_ROLE() as role_name").collect()
        if role_result and len(role_result) > 0:
            role_val = role_result[0]['ROLE_NAME']
            if role_val and role_val != 'None' and str(role_val).upper() != 'NONE':
                current_role = str(role_val).replace('"', '').upper()
    except Exception as e:
        current_role = 'UNKNOWN_ROLE'
    
    # =============================================================================
    # ENVIRONMENT DETECTION (injection-based, most reliable)
    # =============================================================================
    # Get environment from deployment configuration (injected by pipeline)
    APP_ENV = os.getenv('APP_ENVIRONMENT', '').upper()
    
    # Fallback: Try database detection if env var not set
    if not APP_ENV:
        current_db = session.get_current_database()
        if current_db:
            current_db = current_db.replace('"', '').upper()
            if current_db == 'LANDING':
                APP_ENV = 'PROD'
            elif current_db == 'LANDING_QA':
                APP_ENV = 'QA'
            else:
                APP_ENV = 'DEV'
        else:
            APP_ENV = 'DEV'  # Ultimate fallback
    
    # Set environment-specific variables
    if APP_ENV == 'PROD':
        TARGET_DB = 'LANDING'
        REFERENCE_DB = 'PROD'
        REQUIRED_ROLE = 'SNOWFLAKESTREAMLITSALESACTIVITYREADERPROD'
        env_label = "🟢 PRODUCTION"
        env_color = "green"
    elif APP_ENV == 'QA':
        TARGET_DB = 'LANDING_QA'
        REFERENCE_DB = 'QA'
        REQUIRED_ROLE = 'SNOWFLAKESTREAMLITSALESACTIVITYREADERQA'
        env_label = "🟡 QA"
        env_color = "orange"
    else:  # DEV
        TARGET_DB = 'LANDING_DEV'
        REFERENCE_DB = 'DEV'
        REQUIRED_ROLE = 'SNOWFLAKESTREAMLITSALESACTIVITYREADERDEV'
        env_label = "🔵 DEVELOPMENT"
        env_color = "blue"
    
    # Define table names (both are environment-specific)
    WRITE_TABLE = f"{TARGET_DB}.STREAMLIT.SALES_ACTIVITY_INTAKE"
    REFERENCE_TABLE = f"{REFERENCE_DB}.PRESENTATION.STREAMLIT_SALES_REFERENCE"
    
    # =============================================================================
    # DISPLAY CURRENT ROLE AND USER (FOR DEBUGGING)
    # =============================================================================
    # Show the user which role they're using for this session
    # The app works with any role that has appropriate database access
    if "role_displayed" not in st.session_state:
        st.session_state.role_displayed = True
        st.info(f"ℹ️ Using role: **{current_role}** | User: **{current_user}**")

except Exception as e:
    st.error(f"❌ Failed to connect to Snowflake. Please contact support.")
    st.error(f"Error details: {e}")
    st.stop()

# =============================================================================
# SESSION STATE INITIALIZATION
# =============================================================================
# Initialize session state for cross-filtering and provider search
if "region" not in st.session_state:
    st.session_state.region = ""
if "clinic" not in st.session_state:
    st.session_state.clinic = ""
if "previous_region" not in st.session_state:
    st.session_state.previous_region = ""
if "provider_results" not in st.session_state:
    st.session_state.provider_results = []
if "last_provider_search" not in st.session_state:
    st.session_state.last_provider_search = ""

# =============================================================================
# HELPER FUNCTIONS
# =============================================================================

@st.cache_data(ttl=3600)  # Cache for 1 hour
def load_regions_and_clinics(_session, reference_table):
    """Load regions and clinics only (small dataset, safe to preload)."""
    try:
        query = f"""
            SELECT VALUE_1 AS REGION, VALUE_2 AS CLINIC
            FROM {reference_table}
            WHERE REFERENCE_TYPE = 'REGION_CLINIC'
              AND IS_ACTIVE = TRUE
        """
        df = _session.sql(query).to_pandas()
        if df.empty:
            st.warning("⚠️ No region/clinic data found.")
        return df
    except Exception as e:
        st.error(f"❌ Could not load regions/clinics. Error: {e}")
        return pd.DataFrame(columns=['REGION', 'CLINIC'])

@st.cache_data(ttl=3600)  # Cache for 1 hour
def load_activity_types(_session, reference_table):
    """Load activity types (small static list, safe to preload)."""
    try:
        query = f"""
            SELECT DISPLAY_NAME
            FROM {reference_table}
            WHERE REFERENCE_TYPE = 'ACTIVITY_TYPE'
              AND IS_ACTIVE = TRUE
            ORDER BY DISPLAY_NAME
        """
        df = _session.sql(query).to_pandas()
        return df["DISPLAY_NAME"].tolist()
    except Exception as e:
        st.error(f"❌ Could not load activity types. Error: {e}")
        return []

def search_providers(_session, reference_table, search_term):
    """Search providers dynamically based on user input.
    
    With 3.4M providers, we cannot preload. Users must search.
    Returns top 100 matches to keep response fast.
    """
    if not search_term or len(search_term) < 2:
        return []
    
    try:
        # Escape single quotes in search term to prevent SQL injection
        safe_search = search_term.replace("'", "''")
        
        # Search in last name, first name, NPI, and display name
        query = f"""
            SELECT DISPLAY_NAME
            FROM {reference_table}
            WHERE REFERENCE_TYPE = 'PROVIDER'
              AND IS_ACTIVE = TRUE
              AND (
                  UPPER(VALUE_1) LIKE UPPER('%{safe_search}%')  -- NPI
                  OR UPPER(VALUE_2) LIKE UPPER('%{safe_search}%')  -- Last Name
                  OR UPPER(VALUE_3) LIKE UPPER('%{safe_search}%')  -- First Name
                  OR UPPER(DISPLAY_NAME) LIKE UPPER('%{safe_search}%')  -- Full Display Name
              )
            ORDER BY VALUE_2, VALUE_3  -- Sort by Last Name, First Name
            LIMIT 100
        """
        df = _session.sql(query).to_pandas()
        return df["DISPLAY_NAME"].tolist()
    except Exception as e:
        st.error(f"❌ Provider search error: {e}")
        return []

@st.cache_data(ttl=3600)  # Cache for 1 hour
def load_clinicians(_session, reference_table):
    """Preload all clinicians (only 4,760 records, safe to load all).
    
    Streamlit's selectbox will handle client-side filtering as user types.
    """
    try:
        query = f"""
            SELECT DISPLAY_NAME
            FROM {reference_table}
            WHERE REFERENCE_TYPE = 'CLINICIAN'
              AND IS_ACTIVE = TRUE
            ORDER BY VALUE_2, VALUE_3  -- Sort by Last Name, First Name
        """
        df = _session.sql(query).to_pandas()
        return df["DISPLAY_NAME"].tolist()
    except Exception as e:
        st.error(f"❌ Could not load clinicians. Error: {e}")
        return []

def validate_form_data(data: dict) -> tuple[bool, str]:
    """Validate form data before submission per business rules."""
    # All fields are required per story requirements
    if not data['REGION']:
        return False, "Region is required."
    if not data['CLINIC']:
        return False, "Clinic is required."
    if not data['PHYSICIAN_NAME']:
        return False, "Provider Name is required."
    if not data['ACTIVITY_TYPE']:
        return False, "Activity Type is required."
    if not data['CLINICIAN_NAME']:
        return False, "Clinician Name is required."
    if not data['NOTES']:
        return False, "Notes are required."
    
    # Event Name validation (two rules to keep data clean):
    # 1. Event Name is REQUIRED if Activity Type contains "Community Event"
    if "Community Event" in data['ACTIVITY_TYPE'] and not data.get('EVENT_NAME'):
        return False, "Event Name is required for Community Event activities."
    
    # 2. Event Name must be EMPTY if Activity Type does NOT contain "Community Event"
    if "Community Event" not in data['ACTIVITY_TYPE'] and data.get('EVENT_NAME'):
        return False, "Event Name should only be provided for Community Event activities."
    
    # Validate date range (last 30 days through today)
    min_date = datetime.date.today() - datetime.timedelta(days=30)
    if data['DATE_OF_ACTIVITY'] < min_date:
        return False, f"Date must be within the last 30 days (on or after {min_date.strftime('%B %d, %Y')})."
    if data['DATE_OF_ACTIVITY'] > datetime.date.today():
        return False, "Date cannot be in the future."
    
    return True, ""

# =============================================================================
# UI HEADER WITH LOGO (FILE-BASED WITH FALLBACK CHAIN)
# =============================================================================
# Fallback chain: File-based image → SVG → Emoji
# This ensures the app always works regardless of environment limitations

# SVG fallback (used if file-based image fails)
ORG_LOGO_SVG = """
<svg width="120" height="60" xmlns="http://www.w3.org/2000/svg">
  <rect width="120" height="60" fill="#003366"/>
  <text x="60" y="35" font-family="Arial" font-size="24" fill="white" text-anchor="middle" font-weight="bold">ORG</text>
</svg>
"""

# Try to display logo with complete fallback chain
try:
    col1, col2 = st.columns([1, 4])
    
    with col1:
        # OPTION 1 (BEST): Try file-based image first
        # Upload 'org_logo.png' to the same directory as this .py file in Snowflake
        try:
            st.image("org_logo.png", width=120)
        except:
            # OPTION 2: Fall back to SVG if file not found
            try:
                st.markdown(
                    f'<div style="padding: 10px;">{ORG_LOGO_SVG}</div>',
                    unsafe_allow_html=True
                )
            except:
                # OPTION 3: Fall back to emoji if SVG fails
                st.markdown("## 🏥")
    
    with col2:
        st.title("Sales Activity Intake")
        st.markdown(f"**Environment:** :{env_color}[{env_label}]")

except Exception as e:
    # Final fallback: Simple text-based title
    st.title("🏥 Demo Org - Sales Activity Intake")
    st.markdown(f"**Environment:** :{env_color}[{env_label}]")

st.markdown("---")

# =============================================================================
# LOAD REFERENCE DATA
# =============================================================================
with st.spinner("Loading reference data..."):
    # Load reference data upfront (all cached for 1 hour)
    region_clinic_df = load_regions_and_clinics(session, REFERENCE_TABLE)
    activity_types = load_activity_types(session, REFERENCE_TABLE)
    clinicians = load_clinicians(session, REFERENCE_TABLE)
    
    # Get unique regions
    regions = sorted(region_clinic_df['REGION'].unique().tolist()) if not region_clinic_df.empty else []

# Check if we have the minimum required data
if len(regions) == 0 or len(activity_types) == 0 or len(clinicians) == 0:
    st.error("❌ Cannot load the form. Required reference data is missing. Please contact your administrator.")
    st.stop()

# =============================================================================
# REGION & CLINIC & PROVIDER SEARCH (OUTSIDE FORM FOR DYNAMIC INTERACTION)
# =============================================================================
# These fields MUST be outside the form to enable dynamic cross-filtering and searching
# Per Streamlit behavior: widgets inside forms don't react until submit
st.subheader("Log a New Sales Activity")
st.caption("All fields are required")

# =========================================================================
# AUTO-POPULATE REGION LOGIC (MUST RUN BEFORE WIDGETS ARE CREATED)
# =========================================================================
# Check if clinic is selected but region is not, and auto-populate region
if st.session_state.get("clinic") and not st.session_state.get("region"):
    try:
        auto_region = region_clinic_df[
            region_clinic_df['CLINIC'] == st.session_state.clinic
        ]['REGION'].iloc[0]
        st.session_state.region = auto_region
        st.session_state.previous_region = auto_region
    except (IndexError, KeyError):
        pass  # Clinic not found in mapping, no auto-populate

# =========================================================================
# 1. REGION FIELD (with cross-filtering)
# =========================================================================
selected_region = st.selectbox(
    "Region *",
    options=[""] + regions,
    help="Select the Org Region. Type to search.",
    key="region"
)

# Update session state and handle cross-filtering logic
if selected_region != st.session_state.get("previous_region", ""):
    st.session_state.previous_region = selected_region
    # If region changed, clear clinic selection if it's no longer valid
    if st.session_state.clinic and selected_region:
        valid_clinics = region_clinic_df[region_clinic_df['REGION'] == selected_region]['CLINIC'].unique().tolist()
        if st.session_state.clinic not in valid_clinics:
            st.session_state.clinic = ""

# =========================================================================
# 2. CLINIC FIELD (with cross-filtering based on Region)
# =========================================================================
if selected_region:
    # Filter clinics by selected region
    filtered_clinics = sorted(region_clinic_df[region_clinic_df['REGION'] == selected_region]['CLINIC'].unique().tolist())
    clinic_options = [""] + filtered_clinics
    
    selected_clinic = st.selectbox(
        "Clinic *",
        options=clinic_options,
        help="Select the Org Clinic (filtered by selected region). Type to search.",
        key="clinic"
    )
else:
    # If no region selected, show all clinics
    all_clinics = sorted(region_clinic_df['CLINIC'].unique().tolist())
    clinic_options = [""] + all_clinics
    
    selected_clinic = st.selectbox(
        "Clinic *",
        options=clinic_options,
        help="Select the Org Clinic. Type to search. (Select a Region first for filtered list)",
        key="clinic"
    )

# =========================================================================
# 3. PROVIDER NAME FIELD (SEARCH-BASED - 3.4M providers - OUTSIDE FORM)
# =========================================================================
st.markdown("**Provider Name** *")
st.caption("🔍 Type at least 2 characters to search (last name, first name, or NPI)")

provider_search_input = st.text_input(
    "Provider search",
    placeholder="Example: Smith or John or 1093090268",
    label_visibility="collapsed",
    key="provider_search"
)

# Perform search when user types 2+ characters (and search term changed)
if provider_search_input and len(provider_search_input) >= 2:
    if provider_search_input != st.session_state.last_provider_search:
        with st.spinner("Searching providers..."):
            st.session_state.provider_results = search_providers(session, REFERENCE_TABLE, provider_search_input)
            st.session_state.last_provider_search = provider_search_input
        
        if st.session_state.provider_results:
            st.success(f"✅ Found {len(st.session_state.provider_results)} provider(s)")
        else:
            st.warning(f"⚠️ No providers found matching '{provider_search_input}'. Try a different search term.")
elif provider_search_input and len(provider_search_input) < 2:
    st.info("ℹ️ Enter at least 2 characters to search")
    st.session_state.provider_results = []
else:
    # Clear results if search box is empty
    st.session_state.provider_results = []

# Show dropdown with results
selected_provider = st.selectbox(
    "Select provider from search results",
    options=[""] + st.session_state.provider_results,
    label_visibility="collapsed",
    disabled=len(st.session_state.provider_results) == 0,
    help="Search for a provider first, then select from results",
    key="selected_provider"
)

st.markdown("---")

# =============================================================================
# FORM (Remaining Fields)
# =============================================================================
with st.form("sales_activity_form", clear_on_submit=True):
    
    # =========================================================================
    # 4. ACTIVITY TYPE FIELD
    # =========================================================================
    selected_activity_type = st.selectbox(
        "Activity Type *",
        options=[""] + activity_types,
        help="Select the type of sales activity"
    )
    
    # =========================================================================
    # 5. EVENT NAME FIELD (always visible, validated conditionally)
    # =========================================================================
    event_name = st.text_input(
        "Event Name (required for Community Events)",
        max_chars=100,
        placeholder="Enter the name of the community event (if applicable)",
        help="Required for Community Event activities. Max 100 characters."
    )
    
    # =========================================================================
    # 6. DATE OF ACTIVITY FIELD
    # =========================================================================
    # Date range: last 30 days through today
    min_date = datetime.date.today() - datetime.timedelta(days=30)
    max_date = datetime.date.today()
    
    activity_date = st.date_input(
        "Date of Activity *",
        value=datetime.date.today(),
        min_value=min_date,
        max_value=max_date,
        help=f"Select a date between {min_date.strftime('%B %d, %Y')} and today"
    )
    
    # =========================================================================
    # 7. CLINICIAN NAME FIELD (PRELOADED - only 4,760 records)
    # =========================================================================
    selected_clinician = st.selectbox(
        "Clinician Name *",
        options=[""] + clinicians,
        help="Select your Org clinician. Type to filter."
    )
    
    # =========================================================================
    # 8. NOTES FIELD
    # =========================================================================
    notes = st.text_area(
        "Notes *",
        max_chars=500,
        height=100,
        placeholder="Enter any relevant notes about this activity...",
        help="Required. Max 500 characters."
    )
    
    # =========================================================================
    # SUBMIT BUTTON
    # =========================================================================
    submitted = st.form_submit_button("Submit Activity", type="primary", use_container_width=True)

# =============================================================================
# FORM SUBMISSION LOGIC
# =============================================================================
if submitted:
    # Early validation: Check required selections
    if not selected_provider or not selected_clinician:
        if not selected_provider:
            st.error("❌ Please search for and select a provider.")
        if not selected_clinician:
            st.error("❌ Please select a clinician.")
    else:
        # ===========================================================================
        # CRITICAL FIX: Event Name Business Rule Enforcement
        # ===========================================================================
        # Step 1: Clean the raw input (strip whitespace, convert empty to None)
        event_name_cleaned = event_name.strip() if event_name else None
        
        # Step 2: ENFORCE BUSINESS RULE - Event Name must be None if NOT a Community Event
        # This prevents users from entering Event Names for non-Community activities
        if "Community Event" not in selected_activity_type:
            event_name_value = None  # Force to None regardless of user input
            
            # User feedback: Warn if they tried to enter Event Name for non-Community activity
            if event_name_cleaned:
                st.warning("⚠️ Event Name is only for Community Event activities. Your Event Name entry was ignored.")
        else:
            # For Community Events, use the cleaned value
            event_name_value = event_name_cleaned
        
        # Prepare form data with the enforced Event Name value
        form_data = {
            "REGION": selected_region,
            "CLINIC": selected_clinic,
            "PHYSICIAN_NAME": selected_provider,
            "EVENT_NAME": event_name_value,  # <-- Cleaned AND business-rule-enforced value
            "ACTIVITY_TYPE": selected_activity_type,
            "DATE_OF_ACTIVITY": activity_date,
            "CLINICIAN_NAME": selected_clinician,
            "NOTES": notes,
            "CREATED_BY_ROLE": REQUIRED_ROLE,  # <-- FIXED: Use environment-specific role
            "CREATED_BY_USER": current_user,
            "LAST_UPDATED_AT": datetime.datetime.utcnow()
        }
        
        # Validate (this will now check the cleaned/enforced values)
        is_valid, error_message = validate_form_data(form_data)
        
        if not is_valid:
            st.error(f"❌ Validation Error: {error_message}")
        else:
            try:
                with st.spinner("Submitting activity..."):
                    # Use explicit INSERT statement to skip INTAKE_ID (autoincrement) and SUBMITTED_AT (default)
                    insert_query = f"""
                        INSERT INTO {WRITE_TABLE} (
                            REGION,
                            CLINIC,
                            PHYSICIAN_NAME,
                            EVENT_NAME,
                            ACTIVITY_TYPE,
                            DATE_OF_ACTIVITY,
                            CLINICIAN_NAME,
                            NOTES,
                            CREATED_BY_ROLE,
                            CREATED_BY_USER,
                            LAST_UPDATED_AT
                        )
                        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                    """
                    
                    session.sql(insert_query, params=[
                        selected_region,
                        selected_clinic,
                        selected_provider,
                        event_name_value,  # <-- Cleaned and enforced value
                        selected_activity_type,
                        activity_date,
                        selected_clinician,
                        notes,
                        REQUIRED_ROLE,  # <-- FIXED: Use environment-specific role
                        current_user,
                        datetime.datetime.utcnow()
                    ]).collect()
                    
                    st.success("✅ Activity successfully submitted!")
                    st.balloons()
                    
                    with st.expander("📄 View Submitted Data"):
                        st.json(form_data)
                    
                    # Note: Region and clinic selections persist intentionally
                    # (users often log multiple activities for same region/clinic)
                    # Form fields are already cleared via clear_on_submit=True

            except Exception as e:
                st.error("❌ Failed to submit activity.")
                st.error(f"Error details: {e}")

# =============================================================================
# FOOTER
# =============================================================================
st.markdown("---")
st.caption(f"Connected to: {WRITE_TABLE} | Role: {current_role}")
st.caption(f"Reference Data: {REFERENCE_TABLE} (environment-specific)")

# =============================================================================
# SUPPORT SECTION
# =============================================================================
st.markdown("---")
st.subheader("💬 Need Help?")

st.markdown("""
Having issues with the Sales Activity Intake app? Submit a support ticket to the Cloud Data Team.

[📋 **Submit Support Ticket**](https://supporthub.demo-org.com/support/tickets/new)
""")

# Compact guide in expander
with st.expander("ℹ️ How to submit your ticket correctly"):
    st.markdown("""
    **Use these exact values when creating your ticket:**
    
    - **Org Department:** `Cloud Data Team`
    - **Category:** `Snowflake Streamlit Support`
    - **Sub-Category:** `Sales Activity Intake Application`
    - **Subject:** Brief description (e.g., "Provider search not working")
    - **Description:** Explain what happened, what you expected, and include any error messages
    """)