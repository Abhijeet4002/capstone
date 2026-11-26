# HealthDekho – UX Design Specification

**Project:** HealthDekho – Insurance Management System  
**Sources:** `docs/ASSESSMENT-REQUIREMENTS.md`, `docs/PRD.md`  
**Platform:** Responsive web application  
**Primary Technology:** React.js with functional components and React Hooks  
**Authentication:** Spring Security using JWT for authenticated API access  
**Status:** Implementation specification

---

## 1. UX Goals

- Give customers a secure, clear, and personalized insurance self-service experience.
- Keep customer-owned data isolated from other customer records.
- Make policy, product, recommendation, installment, payment, and search information easy to scan.
- Pre-populate registration data to reduce re-entry.
- Provide clear loading, validation, success, no-data, no-results, and error states.
- Keep AI guidance explainable while preserving deterministic eligibility and financial behavior.
- Keep interactions accessible by keyboard and responsive from mobile to desktop.

---

## 2. Information Architecture

### 2.1 Primary Navigation

The authenticated customer navigation shall contain:

1. Dashboard
2. Available Policies
3. AI Recommendations
4. Premium Payment
5. Policy Search
6. Logout

The policy registration page is a supporting detail workflow reached from:

- Available Policies
- AI Recommendations

### 2.2 Page Hierarchy

| Page | Route Purpose | Access |
|---|---|---|
| Login | Authenticate the customer | Public |
| Customer Dashboard | Review owned policies and enter discovery/recommendation flows | Authenticated customer |
| Available Policies | Review active, non-registered products | Authenticated customer |
| AI Recommendation | Submit preferences and review eligible, explainable recommendations | Authenticated customer |
| Policy Registration | Register the selected product | Authenticated customer |
| Premium Payment | Search/open a policy, review schedule, and submit payment | Authenticated customer |
| Policy Search | Find policies by approved search criteria | Authenticated customer or authorized operations user |

### 2.3 Global Navigation Rules

- Login is the entry page for unauthenticated visitors.
- Successful login routes to Customer Dashboard.
- Unauthenticated access to protected pages routes to Login.
- Session expiration, revoked JWT, or unauthorized access routes to Login or displays an authorization error without showing protected data.
- Logout ends the session and routes to Login.
- The navigation header identifies the current page.
- Customer-owned data is never selected or displayed by another customer's identity.

---

## 3. Page Flow Diagram

```mermaid
flowchart TD
    L[Login Page] -->|Valid JWT login| D[Customer Dashboard]
    L -->|Invalid credentials| LE[Login Error]
    LE --> L

    D --> AP[Available Policies]
    D --> AI[AI Recommendation Page]
    D --> PP[Premium Payment Page]
    D --> PS[Policy Search Page]

    AP -->|Register product| PR[Policy Registration Page]
    AI -->|Generate recommendations| AI
    AI -->|Register recommended product| PR

    PR -->|Success| D
    PR -->|Cancel| AP
    PP -->|Select policy| PP
    PP -->|Successful payment| PP
    PS -->|View matching policy| PS

    D -->|Logout| L
    AP -->|Logout| L
    AI -->|Logout| L
    PR -->|Logout| L
    PP -->|Logout| L
    PS -->|Logout| L
```

---

## 4. Cross-Page Component Patterns

### 4.1 Buttons

- Primary: submit, register, generate, pay, search, or confirm.
- Secondary: cancel or go back.
- Destructive action: logout or dismiss-session action if used.
- Disabled state: loading, missing required input, or an action not currently eligible.
- Every button shall have a clear text label and visible focus state.

### 4.2 Form Fields

- Label remains visible while populated.
- Required fields are marked with an asterisk and explanatory text.
- Inline validation occurs after blur or submit and is repeated by the backend.
- Invalid fields receive a border/error treatment and an associated text message.
- Input values shall not be cleared after a recoverable error.

### 4.3 Tables

- Headers remain clear and use exact assessment field names.
- Desktop: full table layout.
- Mobile: card-style rows or horizontally scrollable tables without hiding required fields.
- Loading: skeleton or table-level loading indicator.
- Empty: short no-data/no-results message.
- Error: retry action and readable error message.

### 4.4 Notifications

- Success: transient notification plus persistent confirmation for registration.
- Validation: inline field messages and a general submission summary if needed.
- Backend error: alert with safe, actionable text.
- Authorization: do not expose protected details.

### 4.5 Loading

- Disable submit controls during requests.
- Show a spinner or progress indicator next to the operation label.
- Preserve previously rendered data where an explicit reload is not required.
- Prevent duplicate submissions.

### 4.6 Accessibility

- All form fields have programmatically associated labels.
- Tables use table headers and, where responsive cards are used, preserve field names.
- Status badges include text, not only color.
- Alerts use appropriate accessible live regions.
- Dialogs and drawers, if added, trap focus and support Escape where permitted.
- Keyboard focus remains visible and logical.
- Color shall not be the sole method for conveying status or validation.

---

## 5. Login Page

### 5.1 Layout

- Centered authentication card on a clean application background.
- Brand/title area above or beside the form.
- Form fields occupy one column.
- Optional "HealthDekho – Insurance Management System" product title is prominently displayed.
- No dashboard or customer data appears before authentication.

### 5.2 Components

- Product name and brand identity.
- Username or email field.
- Password field.
- Login button.
- Invalid-credentials alert.
- Loading indicator.
- Session-expired or unauthorized-access message when redirected.

### 5.3 User Actions

1. Enter email/username.
2. Enter password.
3. Submit credentials.
4. On success, navigate to Customer Dashboard.
5. On failure, remain on Login and retain the email field.
6. Dismiss or correct validation/authorization messages.

### 5.4 Validation Rules

- Email/username is required.
- Password is required.
- Email format is validated when the system uses email credentials.
- No customer credentials or password text are logged or displayed.
- Frontend validation precedes submission but backend Spring Security validation remains authoritative.
- Invalid credentials display an appropriate non-revealing error.

### 5.5 Loading State

- Login button changes to "Signing in..." or equivalent.
- Login button and fields are disabled or protected from duplicate submission.
- Inline spinner or progress indicator is shown.
- Existing error text is cleared while retrying.

### 5.6 Error States

- Required-field inline errors.
- Invalid format error.
- Invalid credentials alert.
- Network/API unavailable error.
- JWT/session creation failure error.
- Session-expired redirect message.

### 5.7 Navigation Flows

- Login → Customer Dashboard on success.
- Login → stays on Login on credentials failure.
- Protected page without valid session → Login.
- Logout from any protected page → Login.

---

## 6. Customer Dashboard

### 6.1 Layout

- Application header with HealthDekho title, authenticated customer name, and logout.
- Primary navigation.
- Page heading: "My Insurance Policies".
- Summary area, if shown, may present count and status but shall not introduce required values outside the source data.
- Registered policies table or no-policy empty state.
- Discovery actions:
  - "View Available Policies"
  - "Generate AI Recommendations"
- Policy rows provide an action to open Payment or Details/Search when the premium workflow is available.

### 6.2 Components

- Customer context/header.
- Navigation.
- Policy count summary, optional.
- Policy table.
- Empty state.
- Available Policies card/button.
- AI Recommendations card/button.
- Policy Search entry point.
- Loading skeleton/spinner.
- Error alert and retry.

### 6.3 Policy Table Columns

1. Policy Identifier
2. Policy Name
3. Policy Type
4. Policy Term
5. Policy Start Date
6. Policy Maturity Date
7. Premium Frequency
8. Premium Amount
9. Sum Insured
10. Policy Status

### 6.4 User Actions

1. Open the dashboard.
2. Review owned policies.
3. Open Premium Payment for a policy.
4. Navigate to Available Policies.
5. Navigate to AI Recommendations.
6. Navigate to Policy Search.
7. Refresh/retry after failure.
8. Logout.

### 6.5 Validation Rules

- Dashboard requests shall include the authenticated customer context.
- The backend shall reject attempts to access another customer's policies.
- Displayed dates and currency values shall use consistent application formatting.
- No recommendation or product entry shall appear as a policy unless persisted in `customer_policy`.

### 6.6 Loading State

- Display policy table skeleton or central loading indicator.
- Disable dashboard action buttons if navigation would be unsafe before ownership context loads.
- Navigation remains available only if it does not expose protected data.

### 6.7 Error States

- Authentication/authorization failure: route to Login or show safe authorization message.
- API/database failure: "We could not load your policies. Try again."
- Retry action is available.
- No policy: informational, non-error state.

### 6.8 Navigation Flows

- Dashboard → Available Policies.
- Dashboard → AI Recommendations.
- Dashboard → Premium Payment.
- Dashboard → Policy Search.
- Dashboard → Login on logout/session expiration.

---

## 7. Available Policies Page

### 7.1 Layout

- Application header and primary navigation.
- Page heading: "Available Policies".
- Optional product search/filter controls.
- Results table.
- Empty or no-eligible-product state.
- Every row ends with a Register button.

### 7.2 Components

- Page title.
- Optional search/filter for product fields.
- Active-product table.
- Register button per row.
- Loading skeleton.
- Empty state.
- Backend/API error alert.
- Retry action.

### 7.3 Table Columns

1. Product Code
2. Policy Name
3. Policy Type
4. Policy Term
5. Sum Insured
6. Premium Frequency
7. Premium Amount
8. Action

### 7.4 User Actions

1. View available products.
2. Filter or search visible products if implemented.
3. Compare product values.
4. Select Register.
5. Navigate to Policy Registration.
6. Return to Dashboard.

### 7.5 Validation Rules

- Only active products are shown.
- Products already registered by the authenticated customer are excluded according to duplicate-registration rules.
- Product values remain positive and sourced from the product master.
- Register action is disabled or omitted for stale/inactive/duplicate products.
- A stale selected product is revalidated by the backend before registration.

### 7.6 Loading State

- Display table skeleton or spinner.
- Disable Register actions until the complete row and eligibility state are loaded.
- Preserve heading and navigation during loading.

### 7.7 Error States

- Product retrieval failure: alert and Retry.
- No active eligible products: "No available policies to register."
- Product becomes inactive or duplicate between view and submit: return clear business-rule error and refresh availability.
- Authorization failure: route to Login or safe authorization message.

### 7.8 Navigation Flows

- Available Policies → Policy Registration on Register.
- Available Policies → Dashboard on Back/Return.
- Available Policies → Login on logout/session expiration.

---

## 8. AI Recommendation Page

### 8.1 Layout

- Application header and primary navigation.
- Page heading: "AI Insurance Recommendations".
- Recommendation input form in a top or left panel.
- Recommendation table in the main content area.
- Product Register action in every recommendation row.
- Optional request history is not a required page element.

### 8.2 Components

- Date of Birth field.
- Insurance goals/preferences text area or field.
- Preferred policy term field.
- Preferred insurance type field.
- Generate Recommendations button.
- Recommendation table.
- Loading/generation indicator.
- Empty state.
- Validation and API/model error alerts.
- Register action per recommended product.

### 8.3 Recommendation Table Columns

1. Product Code
2. Policy Name
3. Policy Type
4. Policy Term
5. Sum Insured
6. Premium Frequency
7. Premium Amount
8. Recommendation Reason
9. Suitability
10. Action

### 8.4 User Actions

1. Enter or confirm Date of Birth.
2. Enter insurance goals/preferences.
3. Select preferred term.
4. Select preferred policy type when applicable.
5. Generate recommendations.
6. Review rank, reason, and suitability.
7. Select Register.
8. Navigate to pre-populated Policy Registration.
9. Return to Dashboard.

### 8.5 Validation Rules

- DOB shall not be future-dated.
- DOB shall remain on or before the current date.
- DOB and customer profile values are revalidated by the backend.
- Preferred term and type, if provided, shall use supported application values.
- Insurance goals text shall respect configured length limits.
- Generated recommendations shall contain only active PostgreSQL products.
- Existing customer policies shall be excluded.
- AI output shall not replace entry-age or duplicate-registration validation.
- Recommendation persistence occurs only for valid database product items.

### 8.6 Loading State

- Show "Generating recommendations..." on the submit button.
- Disable Generate while processing.
- Prevent duplicate recommendation requests.
- Show table/list progress indicator if generation takes time.
- Keep input values visible.

### 8.7 Error States

- Missing or future DOB.
- Invalid term/type preference.
- AI/model unavailable.
- Recommendation request/database failure.
- No eligible recommendation found.
- AI output contains an invalid or inactive product: reject/filter and show a safe error or no-valid-results state.
- Duplicate/ineligible recommendation: do not present Register.
- Authorization/session failure: route to Login or show authorization error.

### 8.8 Navigation Flows

- Dashboard → AI Recommendation.
- Generate → AI Recommendation recommendations state.
- Recommendation Register → Policy Registration with product data.
- AI Recommendation → Dashboard on Back/Return.
- AI Recommendation → Login on logout/session expiration.

---

## 9. Policy Registration Page

### 9.1 Layout

- Application header and primary navigation.
- Page heading: "Register Insurance Policy".
- Two read-only or disabled sections:
  - Customer Information
  - Selected Insurance Product
- Registration confirmation panel beneath submission.
- Action area: Cancel/Back and Register Policy.

### 9.2 Components

- Customer Name field, read-only/pre-populated.
- Date of Birth field, read-only/pre-populated.
- Contact Information field, read-only/pre-populated.
- Policy Type field, read-only.
- Policy Name field, read-only.
- Policy Term field, read-only.
- Policy Start Date field, defaulted to current date.
- Policy Maturity Date, calculated/read-only.
- Premium Payment Frequency, read-only.
- Premium Amount, read-only.
- Sum Insured, read-only.
- Total Premium Payable, calculated/read-only.
- Submit Register Policy button.
- Cancel/Back button.
- Success confirmation.
- Validation and error alerts.

### 9.3 User Actions

1. Review automatically populated customer and product details.
2. Confirm or adjust only the fields the requirements permit.
3. Submit registration.
4. Review generated policy identifier and success confirmation.
5. Navigate to Dashboard or premium workflow.
6. Cancel and return to the originating available/recommendation page.

### 9.4 Validation Rules

- All mandatory fields are present.
- Customer DOB is not future-dated.
- Customer age is within selected product's minimum and maximum entry ages.
- Policy Start Date is not after Maturity Date.
- Maturity Date is calculated consistently from Policy Start Date and product term.
- Premium Amount is positive.
- Sum Insured is positive.
- Policy Term is positive.
- Selected product is active.
- Customer has not already registered the product.
- Total Premium Payable is calculated using premium amount, payment frequency, and policy term.
- Financial values use currency-safe formatting and exact backend values.
- Registration is rejected if any backend validation fails.

### 9.5 Loading State

- Disable Register Policy during submission.
- Show "Registering policy..." indicator.
- Prevent duplicate submissions.
- Hide or suppress duplicate success actions while transaction is pending.

### 9.6 Error States

- Missing mandatory field.
- Invalid or future DOB.
- Customer outside product entry-age range.
- Policy start/maturity inconsistency.
- Non-positive term, premium, or sum insured.
- Duplicate customer/product registration.
- Product unavailable/inactive.
- Database failure.
- Transaction failure.
- No success confirmation and no policy identifier after failure.

### 9.7 Success State

- Display clear success notification.
- Display generated Policy Identifier.
- Provide navigation to Dashboard or premium payment.
- Do not show success until policy and schedule persist successfully.

### 9.8 Navigation Flows

- Available Policies or AI Recommendations → Policy Registration.
- Registration success → Customer Dashboard or Premium Payment.
- Cancel → originating discovery page.
- Session expiration/logout → Login.

---

## 10. Premium Payment Page

### 10.1 Layout

- Application header and primary navigation.
- Page heading: "Premium Payment".
- Policy search control at the top.
- Selected policy summary card.
- Premium payment schedule table.
- Payment amount/method controls.
- Payment history summary or section, if included.

### 10.2 Components

- Policy Identifier search field.
- Retrieve Policy button.
- Policy summary card.
- Installment table.
- Installment checkbox per eligible pending installment.
- Premium Amount Paid field.
- Payment Method field.
- Submit Payment button.
- Transaction confirmation.
- Loading indicators.
- Validation and error alerts.

### 10.3 Policy Summary Fields

- Policy Identifier
- Customer Name
- Policy Name
- Policy Term
- Policy Start Date
- Policy Maturity Date
- Total Premium Payable
- Total Premium Paid
- Total Remaining Premium Amount

### 10.4 Installment Table Columns

- Installment Number
- Premium Amount
- Due Date
- Grace Period End Date
- Payment Status
- Payment Selection

### 10.5 Payment Status Presentation

- `PAID`: success/completed treatment.
- `PENDING`: neutral/pending treatment.
- `PARTIALLY_PAID`: warning/in-progress treatment.
- `OVERDUE`: error/urgent treatment.
- Text labels shall accompany status colors.

### 10.6 User Actions

1. Enter the unique Policy Identifier.
2. Retrieve policy and installments.
3. Review balance and schedule.
4. Select one or multiple eligible pending installments.
5. Enter payment amount.
6. Enter payment method.
7. Submit payment.
8. Review updated statuses, balances, and confirmation.

### 10.7 Validation Rules

- Policy Identifier is required.
- Policy lookup rejects invalid or unsupported identifier input.
- The customer must own or be authorized to view the policy.
- Only eligible pending installments may be selected.
- Payment amount is greater than zero.
- Payment amount cannot exceed the outstanding amount.
- Paid amount may be partial.
- Duplicate or repeated payment against no remaining obligation is rejected.
- A 10% penalty is applied after the one-month grace period.
- Total paid and remaining premium are recalculated server-side.
- The policy becomes fully paid only when all applicable installments are paid.
- Payment transaction and transaction reference are unique and immutable.

### 10.8 Loading State

- Policy lookup: "Searching policy..." with button disabled.
- Payment submit: "Processing payment..." with inputs and submit disabled.
- Prevent duplicate submissions.
- Show installment and policy summary skeleton while loading.

### 10.9 Error States

- Missing or invalid policy identifier.
- Policy not found.
- Unauthorized policy access.
- No eligible installments selected.
- Payment amount missing, negative, zero, or excessive.
- Duplicate payment attempt.
- Installment already paid.
- Late-payment calculation failure.
- Database/transaction failure.
- No partial status or balance update after rollback.

### 10.10 Success State

- Display unique transaction reference and payment confirmation.
- Display updated installment statuses.
- Display recalculated total paid and remaining premium.
- Display penalty amount when applicable.
- Provide option to select another policy or return to Dashboard.

### 10.11 Navigation Flows

- Dashboard or navigation → Premium Payment.
- Retrieve policy → populated policy summary and schedule.
- Successful payment → refresh same page.
- Customer Dashboard action → optional direct policy payment view.
- Logout/session expiration → Login.

---

## 11. Policy Search Page

### 11.1 Layout

- Application header and primary navigation.
- Page heading: "Policy Search".
- Search form with three fields.
- Search button.
- Results table.
- No-results state.
- Optional pagination controls.

### 11.2 Components

- Customer Name field.
- Policy Identifier field.
- Date of Birth field.
- Search button.
- Clear/Reset button.
- Results table.
- Loading state.
- No-results state.
- Validation/API error alerts.
- Pagination controls or bounded result indicator.

### 11.3 Search Table Columns

- Policy Identifier
- Customer Name
- Date of Birth
- Policy Name
- Policy Type
- Policy Start Date
- Policy Maturity Date
- Total Premium Payable
- Premium Payment Status
- Total Premium Paid
- Remaining Premium

### 11.4 User Actions

1. Enter Policy Identifier.
2. Enter Customer Name.
3. Enter Date of Birth.
4. Search using Policy Identifier.
5. Search using Customer Name.
6. Search using Policy Identifier plus Date of Birth.
7. Clear/reset search.
8. Navigate across pages if results are paginated.

### 11.5 Validation Rules

- Search criteria are validated before submission.
- At least one valid supported combination is submitted.
- Policy Identifier is non-empty and correctly formatted.
- Customer Name is not blank if used alone.
- DOB is not future-dated.
- Policy Identifier plus DOB requires both valid fields.
- Unsupported combinations are rejected or shown as validation guidance.
- Frontend and backend validation both apply.

### 11.6 Loading State

- Search button changes to "Searching...".
- Table or central loading skeleton appears.
- Clear and search controls are prevented from duplicate execution where appropriate.
- Previous results remain visible only if explicitly identified as stale.

### 11.7 Error States

- Missing search criterion.
- Invalid identifier format.
- Future DOB.
- Unsupported search combination.
- Database/API failure.
- Authorization failure.
- No matching records: non-error informational state.

### 11.8 Navigation Flows

- Primary navigation → Policy Search.
- Results → policy details or premium page if an action is provided.
- Clear → empty search form.
- Logout/session expiration → Login.

---

## 12. State Catalog

| State | Required UX Behavior |
|---|---|
| Initial/Idle | Empty form or neutral table state before user action |
| Loading | Disable duplicate actions and show spinner/skeleton |
| Validation Error | Inline field error plus general submit feedback |
| No Policy | Informational message on Dashboard |
| No Eligible Product | Informational message on Available Policies |
| No Recommendation | Informational message after valid generation with no eligible result |
| No Search Results | Informational no-matching-records message |
| Business Rule Error | Explain the rule and preserve entered values |
| Success | Success notification and any required identifier/transaction reference |
| API/Database Error | Safe error message and Retry |
| Authorization Error | Do not expose protected data; route or require authentication |
| Session Expired | Return to Login with clear session-expired message |

---

## 13. Component Catalog

| Component | Usage | Required Behavior |
|---|---|---|
| AuthenticatedAppHeader | All protected pages | Brand, customer context, logout, navigation |
| PrimaryNavigation | All protected pages | Current-page state, route access |
| CredentialForm | Login | Required-field validation and submit loading |
| PolicyTable | Dashboard | Ten dashboard fields and no-policy state |
| ProductTable | Available Policies | Eight product fields and row Register action |
| RecommendationForm | AI Recommendation | DOB, goals, preferred term/type inputs |
| RecommendationTable | AI Recommendation | Ten recommendation fields and row Register action |
| PolicyRegistrationForm | Policy Registration | Read-only customer/product fields and calculated values |
| PolicySummaryCard | Premium Payment | Policy totals and dates |
| InstallmentTable | Premium Payment | Schedule fields, status, and selection |
| PaymentForm | Premium Payment | Amount, method, selected installments, transaction confirmation |
| StatusBadge | Dashboard, schedules, search | Text plus not-color-only status |
| SearchForm | Policy Search | Name, ID, and DOB criteria |
| SearchResultsTable | Policy Search | Eleven required result fields |
| LoadingIndicator | Long-running operations | Spinner or skeleton with disabled submit |
| InlineFieldError | Forms | Associated field and accessible text |
| NotificationAlert | Global/page feedback | Success, validation, error, or authorization |
| EmptyState | Tables/lists | Clear no-policy/no-result/no-product message |
| RetryAction | Recoverable failures | Re-execute retrieval or submission safely |
| PaginationControls | Search/results | Navigate bounded result sets |

---

## 14. Responsive Design Notes

### 14.1 Desktop

- Minimum multi-column layout for navigation and content.
- Tables present all required fields in columns.
- Dashboard and policy content may use summary cards above tables.
- Registration form may use two columns for customer and product sections.
- Recommendation input and result content may use form-top plus table-main layout.

### 14.2 Tablet

- Navigation remains visible or collapses to an accessible menu.
- Registration form collapses to a single or controlled two-column layout.
- Tables may add horizontal scrolling while retaining headers.
- Payment summary remains before installment table.

### 14.3 Mobile

- Use one-column layouts.
- Navigation collapses to an accessible menu.
- Login remains a single-column card.
- Tables transform to labeled card rows or retain horizontal scroll.
- Required field names remain visible in card rows.
- Primary actions stay reachable near page content, with no overlap.
- Checkboxes and buttons have touch-friendly target sizes.
- Error, loading, and success content does not overflow the viewport.

### 14.4 Content and Financial Formatting

- Dates use a consistent application format.
- Currency and NUMERIC values use consistent precision and labels.
- Status text remains visible, not color-only.
- Long policy names, recommendation reasons, customer names, and transaction references wrap or truncate with accessible full text.

---

## 15. Voice and Tone

- Use direct, operational language.
- Do not imply an insurance recommendation is guaranteed or a claim is approved.
- State errors clearly and neutrally.
- Describe AI output as guidance/recommendation rather than a decision.
- For financial values, report precise balances and penalties.
- Use "Policy", "Policy Identifier", "Premium", "Installment", "Outstanding", and "Fully Paid" consistently.
- No-match states shall be informative and not imply system failure.

---

## 16. UX Implementation Acceptance

The UX is complete when:

1. All seven pages are present and connected.
2. Login and protected routes enforce JWT/session behavior.
3. Dashboard, available-product, recommendation, registration, payment, and search fields match the assessment.
4. Loading, success, no-data, no-results, validation, API, database, and authorization states are implemented.
5. Registration is pre-populated from products and recommendations.
6. Payment status and outstanding values update only after successful backend transactions.
7. AI recommendations visibly provide reason and suitability.
8. AI, validation, and financial behavior remain explainable and deterministic.
9. Tables are usable on desktop and mobile.
10. Keyboard, label, focus, status-text, and contrast requirements are satisfied.

---

**End of HealthDekho UX Design Specification**
