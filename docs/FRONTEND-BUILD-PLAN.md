# HealthDekho Frontend Build Plan

## 1. Purpose

This document defines the React frontend implementation plan for the HealthDekho Insurance Management System. It is derived from:

- `docs/UX-SPEC.md`
- `docs/API-CONTRACT.md`
- `docs/SPRINT-PLAN.md`

The frontend is a responsive single-page application built with React functional components and Hooks. It consumes DTO-shaped JSON through Axios and does not implement insurance eligibility, premium, penalty, date, or outstanding-balance calculations.

## 2. Technology and Conventions

- React 18+
- React Router
- Axios
- Bootstrap for layout and responsive components
- React Hook Form or equivalent controlled form approach
- JavaScript/ES modules unless the project already establishes a different React convention
- JWT stored only through the approved frontend session mechanism
- JSON `BigDecimal` values remain strings or exact decimal values and are formatted only for display
- Dates use `YYYY-MM-DD`
- All API failures use the common `ApiErrorResponse` shape

Recommended packages:

- `react`
- `react-dom`
- `react-router-dom`
- `axios`
- `bootstrap`
- `bootstrap-icons`

Frontend code shall not expose or infer JWT payload values for authorization decisions. Protected routes rely on the authentication context and server-enforced access.

## 3. Folder Structure

```text
frontend/
  public/
  src/
    api/
      axiosInstance.js
      authApi.js
      dashboardApi.js
      availablePolicyApi.js
      recommendationApi.js
      registrationApi.js
      paymentApi.js
      searchApi.js
      errorMapper.js
    app/
      App.jsx
      router.jsx
    assets/
      styles/
        bootstrap-overrides.css
        layout.css
        forms.css
        tables.css
        states.css
    auth/
      AuthContext.jsx
      authStorage.js
      authService.js
      useAuth.js
      ProtectedRoute.jsx
      PublicOnlyRoute.jsx
    components/
      layout/
        AppLayout.jsx
        AppHeader.jsx
        PrimaryNavigation.jsx
      common/
        LoadingIndicator.jsx
        InlineFieldError.jsx
        NotificationAlert.jsx
        EmptyState.jsx
        RetryAction.jsx
        StatusBadge.jsx
        PaginationControls.jsx
        ConfirmDialog.jsx
      tables/
        PolicyTable.jsx
        ProductTable.jsx
        RecommendationTable.jsx
        InstallmentTable.jsx
        SearchResultsTable.jsx
      forms/
        CredentialForm.jsx
        RecommendationForm.jsx
        PolicyRegistrationForm.jsx
        PaymentForm.jsx
        SearchForm.jsx
      payment/
        PolicySummaryCard.jsx
      feedback/
        RegistrationSuccess.jsx
        PaymentConfirmation.jsx
    hooks/
      useAsyncResource.js
      useApiError.js
      useNotification.js
      usePagination.js
      useDebouncedValue.js
    pages/
      login/
        LoginPage.jsx
      dashboard/
        DashboardPage.jsx
      available-policies/
        AvailablePoliciesPage.jsx
      recommendations/
        RecommendationsPage.jsx
      registration/
        RegistrationPage.jsx
      payments/
        PaymentsPage.jsx
      search/
        PolicySearchPage.jsx
      errors/
        NotFoundPage.jsx
    utils/
      formatters.js
      validators.js
      searchValidation.js
      dateUtils.js
      constants.js
    AppProviders.jsx
    main.jsx
```

Keep feature-specific components near their page module when they are not reused. Shared layout, feedback, formatting, table, validation, and auth components remain in `src/components/`.

## 4. Routing Design

### 4.1 Routes

| Route | Page | Access |
|---|---|---|
| `/login` | Login | Public |
| `/dashboard` | Dashboard | Authenticated |
| `/policies/available` | Available Policies | Authenticated |
| `/recommendations` | AI Recommendations | Authenticated |
| `/policies/register/:productCode` | Policy Registration | Authenticated |
| `/payments` | Premium Payment | Authenticated |
| `/payments/:policyIdentifier` | Premium Payment for a selected policy | Authenticated |
| `/search` | Policy Search | Authenticated |
| `*` | Not Found | Public |

The registration route requires a `productCode`. The source page is retained in navigation state or the browser history so Cancel returns to Available Policies or Recommendations.

The Premium Payment route optionally accepts `policyIdentifier` so Dashboard and other navigation can open a known policy directly.

### 4.2 Router Behavior

- `PublicOnlyRoute` redirects an authenticated customer to `/dashboard`.
- `ProtectedRoute` verifies authentication state and redirects unauthenticated users to `/login`.
- Protected routes render `AppLayout`, `AppHeader`, and `PrimaryNavigation`.
- Login success replaces the navigation history entry and opens `/dashboard`.
- 401 responses clear the session and redirect to `/login?reason=session-expired`.
- 403 responses show an authorization alert and do not retain protected response data.
- Logout clears auth state and memory, removes the protected page, and redirects to `/login`.
- Unknown routes show a page that does not imply an API or authorization result.

### 4.3 Navigation State

Preserve only non-sensitive, non-authoritative navigation context:

- `registrationOrigin`: `available-policies` or `recommendations`
- `recommendationRequestId`: optional audit reference for navigation context
- `policyIdentifier`: optional payment handoff

Identity and customer authorization are never supplied by route state or query parameters. The backend resolves the customer from JWT principal data.

## 5. Axios Layer

### 5.1 Axios Instance

Create one shared Axios instance:

```text
baseURL: import.meta.env.VITE_API_BASE_URL or "/api"
timeout: 30000
headers:
  Accept: application/json
  Content-Type: application/json
```

Configure:

- Request interceptor to add `Authorization: Bearer <jwt>` for protected requests.
- Request interceptor to add an optional client correlation header if backend CORS configuration supports it.
- Response interceptor to normalize API and network failures into `ApiError` objects.
- 401 handling through a shared session-expired callback instead of page-local interception.
- 502/503 handling as provider or service unavailable states.
- No logging of passwords, JWT values, authorization headers, or payment details.

### 5.2 API Module Interface

Each module exposes only DTO-shaped operations:

| Module | Operations |
|---|---|
| `authApi` | `login(request)` |
| `dashboardApi` | `getPolicies()` |
| `availablePolicyApi` | `listAvailable({ page, size, sort })` |
| `recommendationApi` | `generate(request)` |
| `registrationApi` | `getPrefill(productCode)`, `register(request)` |
| `paymentApi` | `getPolicy(policyIdentifier)`, `submitPayment(request)` |
| `searchApi` | `search(params)` |

The API modules shall:

- Avoid raw Axios calls in page components.
- Return response data or throw a normalized `ApiError`.
- Use ISO-8601 date values supplied by the UI.
- Use exact strings for financial input and display values.
- Attach no customer identity outside server-resolved authentication.

### 5.3 API Endpoint Mapping

| Frontend operation | Method | Endpoint |
|---|---|---|
| Login | POST | `/api/auth/login` |
| Load dashboard | GET | `/api/dashboard/policies` |
| Load available policies | GET | `/api/policies/available` |
| Generate recommendations | POST | `/api/recommendations/generate` |
| Load registration prefill | GET | `/api/policies/register/{productCode}` |
| Submit registration | POST | `/api/policies/register` |
| Load policy/schedule | GET | `/api/premium/policies/{policyIdentifier}` |
| Submit payment | POST | `/api/premium/payments` |
| Search policies | GET | `/api/policies/search` |

Protected endpoint requests omit all identity and ownership fields unless a DTO explicitly requires them. The server derives ownership from JWT principal data.

## 6. Error Handling

Normalize the common API error contract:

```text
timestamp
status
code
message
path
traceId
fieldErrors[]
```

Error rendering rules:

- Field errors map to `fieldErrors[].field`.
- General errors render in `NotificationAlert`.
- `400` and `422` preserve form values and show inline plus summary feedback.
- `401` clear session state and route to Login.
- `403` render authorization feedback and do not display protected details.
- `404` render "not found" or recover to the source page.
- `409` show duplicate, already-paid, or conflict guidance.
- `502`/`503` show provider/service unavailable feedback.
- `500` show a safe database/general failure message and retry where appropriate.
- Network failure shows "The server could not be reached. Try again."

Never display SQL, stack traces, JWT values, provider internals, or JPA entity details.

## 7. Services

The frontend shall retain a thin service layer. It must not duplicate server authority:

### 7.1 `authService`

- Store the access token and authenticated customer summary.
- Expose login state and logout.
- Remove sensitive state on session expiry.
- Expose a customer summary only for UI context.

### 7.2 `dashboardService`

- Call dashboard API.
- Return policy data without altering policy values.
- Transform only presentation data; no policy-status calculation.

### 7.3 `availablePolicyService`

- Call paginated available-policy API.
- Preserve returned eligibility and action state.
- Disable stale Register actions if revalidation fails.

### 7.4 `recommendationService`

- Submit preference data.
- Preserve form values during loading and recoverable errors.
- Keep recommendation data advisory and display reason/suitability.
- Hand off only `productCode` and optional navigation context to registration.

### 7.5 `registrationService`

- Load server-calculated prefill.
- Submit the registration DTO.
- Expose the success identifier and server-calculated values.
- Never calculate maturity, totals, or age in the UI.

### 7.6 `paymentService`

- Load policy schedule and eligibility/selectable flags.
- Submit selected installment IDs, amount, method, and date.
- Refresh schedule after successful payment instead of inventing updated balances.
- Preserve displayed server-calculated penalty and updated totals.

### 7.7 `searchService`

- Build only supported search parameter combinations.
- Keep pagination bounded to backend defaults.
- Preserve previous results separately as stale if explicitly implemented.

## 8. Components

### 8.1 Layout Components

- `AppLayout`: shared protected-page container.
- `AppHeader`: title, authenticated customer name, logout.
- `PrimaryNavigation`: Dashboard, Available Policies, AI Recommendations, Premium Payment, Policy Search, Logout.
- `NotFoundPage`: safe route fallback.

### 8.2 Shared Components

- `LoadingIndicator`
- `InlineFieldError`
- `NotificationAlert`
- `EmptyState`
- `RetryAction`
- `StatusBadge`
- `PaginationControls`
- `ConfirmDialog`

`StatusBadge` requires visible text for `PAID`, `PENDING`, `PARTIALLY_PAID`, `OVERDUE`, policy status, and other server statuses. Color never replaces text.

### 8.3 Page Components

#### Login

Components:

- `CredentialForm`
- `LoginPage`

Behavior:

- Email and password fields.
- Inline validation and loading state.
- Invalid credential alert.
- Session-expired message when redirected.
- Password is never rendered or retained after submission.

#### Dashboard

Components:

- `PolicyTable`
- optional policy count summary
- discovery cards/buttons
- retry and empty states

Behavior:

- Load only the authenticated customer's dashboard.
- Render all ten required policy columns.
- Direct a policy to `/payments/:policyIdentifier`.
- Link to Available Policies, Recommendations, and Search.

#### Available Policies

Components:

- optional product filter
- `ProductTable`
- row Register actions
- loading, empty, and error states

Behavior:

- Load only active, eligible products.
- Render all eight required product fields.
- Navigate to `/policies/register/:productCode`.
- Disable or omit Register actions for stale/ineligible products.

#### Recommendations

Components:

- `RecommendationForm`
- `RecommendationTable`
- loading/generation and no-recommendation states

Behavior:

- Collect DOB, goals, preferred term, and preferred type.
- Submit only the server-supported preference DTO.
- Render reason and suitability for every recommendation.
- Label output as guidance.
- Navigate a row to registration with `productCode`.

#### Registration

Components:

- `PolicyRegistrationForm`
- customer and product read-only sections
- registration success confirmation

Behavior:

- Load server prefill for the selected product.
- Permit edits only to fields allowed by the contract and UX: primarily `policyStartDate`.
- Render maturity and totals supplied by the server.
- Prevent duplicate submission.
- Show the server-generated identifier only after HTTP success.
- Provide Dashboard and Premium Payment navigation.

#### Payments

Components:

- `PolicySummaryCard`
- `InstallmentTable`
- `PaymentForm`
- `PaymentConfirmation`

Behavior:

- Retrieve an owned/authorized policy by identifier.
- Display policy totals and the complete installment schedule.
- Select only installments with `selectable: true`.
- Submit amount, method, date, policy identifier, and installment IDs.
- Refresh the schedule after success.
- Render server-calculated penalty and updated totals.

#### Policy Search

Components:

- `SearchForm`
- `SearchResultsTable`
- `PaginationControls`

Behavior:

- Support policy ID, customer name, or policy ID plus DOB.
- Reject unsupported combinations.
- Render all eleven response fields.
- Show an informative no-results state.
- Bound page size and preserve pagination metadata.

## 9. Hooks

| Hook | Responsibility |
|---|---|
| `useAuth` | Read/update authentication state and logout |
| `useAsyncResource` | Load, refresh, loading, error, and data state |
| `useApiError` | Map a normalized API error to page feedback |
| `useNotification` | Success/error/validation notification state |
| `usePagination` | Page, size, and total-page state |
| `useDebouncedValue` | Optional visible product filtering only |

Hooks shall:

- Cancel stale state updates after route changes where practical.
- Prevent duplicate async submissions.
- Preserve prior form values on recoverable errors.
- Not keep protected response data after logout or route transition.

## 10. Bootstrap Layout

### 10.1 Global Layout

- Import Bootstrap and project overrides once.
- Use Bootstrap container/grid utilities for layout.
- Use `.navbar` or a custom responsive navigation with an accessible collapse control.
- Use cards for Login, policy summary, and discovery actions.
- Use tables with horizontal scrolling on tablet and desktop.
- Mobile tables use labeled card rows or retain visible horizontal scroll.

### 10.2 Breakpoints

| Viewport | Layout |
|---|---|
| Mobile | One-column forms and cards; collapsed navigation; touch-sized controls |
| Tablet | Collapsed or compact navigation; two-column summary where practical |
| Desktop | Full navigation and multi-column tables/forms |

### 10.3 Shared Appearance

- Visible programmatic field labels.
- Visible required markers and helper text.
- Visible keyboard focus.
- Validation border, icon/text, and `aria-describedby`.
- Text status labels accompanying every status color.
- Accessible live regions for notifications and loading updates.
- Buttons preserve a clear label and disabled/loading state.

## 11. Validation Design

### 11.1 Validation Sources

Use two validation layers:

1. Frontend validation for prompt feedback and request-shaping.
2. Backend Bean Validation and service validation as the authority.

The frontend never calculates or replaces server insurance rules.

### 11.2 Login

| Field | Rules |
|---|---|
| Email | Required, valid email format |
| Password | Required |

Map `INVALID_CREDENTIALS` to a safe invalid-login alert.

### 11.3 Recommendations

| Field | Rules |
|---|---|
| Date of Birth | Optional if permitted, but if supplied not future-dated |
| Insurance Goals | Maximum 2000 characters |
| Preferred Term | Maximum 100 characters and supported value |
| Preferred Policy Type | Maximum 50 characters and supported value |

No recommendation is selected or persisted by frontend state. Persistence is server-controlled.

### 11.4 Registration

| Field | Rules |
|---|---|
| Product Code | Required and sourced from route/prefill |
| Date of Birth | Required, not future-dated |
| Policy Start Date | Required |
| Product Term | Positive |
| Premium Frequency | Required |
| Premium Amount | Positive, server-authoritative |
| Sum Insured | Positive, server-authoritative |

Frontend validation may reject malformed input, but eligibility, entry-age, duplicate, maturity, and total payable are always server decisions.

### 11.5 Payment

| Field | Rules |
|---|---|
| Policy Identifier | Required, valid format |
| Installment IDs | At least one, from the server returned schedule |
| Amount Paid | Positive exact decimal |
| Payment Method | Required |
| Payment Date | Required and ISO-8601 |

Frontend may block an empty or negative amount but never estimates penalty or outstanding totals.

### 11.6 Policy Search

Supported combinations only:

1. `policyIdentifier`
2. `customerName`
3. `policyIdentifier` plus `dateOfBirth`

Additional rules:

- Customer name maximum 255 characters.
- DOB not future-dated.
- Page zero-based and size positive/bounded.
- Default page size 20.
- Maximum page size 100.
- The UI does not send an unbounded request.

## 12. State Catalog Implementation

| State | Implementation |
|---|---|
| Idle | Empty form or neutral table |
| Loading | Spinner/skeleton and duplicate-action prevention |
| Field Validation | Inline field errors plus submit summary |
| Business Rule | Preserve values and show the server rule message |
| No Policy | Informational dashboard empty state |
| No Eligible Product | Informational available-products state |
| No Recommendation | Informational recommendation state |
| No Search Results | Informational no-matching-records state |
| API/Database Error | Safe alert and retry |
| Authorization Error | 403-safe feedback without protected data |
| Session Expired | Clear session and redirect to Login |
| Success | Identifier/transaction confirmation and navigation choice |

## 13. Formatting Utilities

Create shared display utilities rather than business-logic helpers:

- `formatDate`: display ISO dates consistently.
- `formatCurrency`: apply the selected application currency format to server-provided decimal values.
- `formatPremiumAmount`: preserve scale 2 and display exact values.
- `formatStatus`: map server status codes to accessible text.
- `truncateWithFullText`: wrap or expose long values accessibly.

Utilities shall not:

- Calculate premium totals.
- Calculate maturity dates.
- Calculate age.
- Calculate penalties.
- Calculate outstanding balances.
- Modify policy or payment status.

## 14. Accessibility and UX Acceptance

Required behaviors:

- Associated labels and accessible field descriptions.
- Visible focus styles and logical tab order.
- Keyboard-operable navigation, buttons, pagination, and tables.
- Mobile target sizes of at least 44px where practical.
- Alerts use polite/assertive live regions based on severity.
- Table headers remain accessible on card layouts.
- Status uses text plus optional color.
- Long names/reasons/references wrap or expose full text.
- AI content says "guidance" or "recommendation", not guaranteed/approved.
- Loading, success, no-data, error, and validation states do not overflow the viewport.

## 15. Implementation Sequence

1. Create project structure and Bootstrap/theme foundation.
2. Configure Axios, API modules, auth context, storage, and route guards.
3. Build Login and the shared authenticated layout/navigation.
4. Implement Dashboard and Available Policies.
5. Implement AI Recommendations and registration prefill.
6. Implement Policy Registration with success and rollback-safe error states.
7. Implement Premium Payment lookup, schedule, and payment confirmation.
8. Implement Policy Search and pagination.
9. Standardize responsive tables/cards, feedback, accessibility, and formatting.
10. Verify protected routes, API error handling, loading states, and each end-to-end journey.

## 16. Verification Checklist

- All seven requested pages are routed and reachable.
- Protected pages reject unauthenticated access.
- Login does not show customer data before authentication.
- Dashboard only renders the server-owned policy set.
- Available Policies excludes registered/inactive products in server data.
- Recommendations show reason and suitability and never imply guaranteed approval.
- Registration loads server prefill and success appears only after commit.
- Payment updates only after successful server transaction.
- Search sends only supported combinations and bounded pagination.
- Loading, empty, validation, business-rule, API, auth, and session-expiry states are implemented.
- Desktop, tablet, and mobile layouts remain usable.
- Sensitive values are not logged or exposed in errors.
- Every page uses the approved DTO field names and API contract.
