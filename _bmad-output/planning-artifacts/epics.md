---
status: final
stepsCompleted:
  - step-01-validate-prerequisites
  - step-02-design-epics
  - step-03-create-stories
  - step-04-final-validation
inputDocuments:
  - docs/PRD.md
  - docs/SPEC.md
  - docs/ARCHITECTURE-SPINE.md
  - docs/API-CONTRACT.md
  - docs/UX-SPEC.md
---

# HealthDekho - Epic Breakdown

## Overview

This document records the requirements extracted from HealthDekho's PRD, SPEC, architecture spine, API contract, and UX specification before epic/story design.

## Requirements Inventory

### Functional Requirements

- FR1: Authenticate customers with Spring Security and JWT; validate credentials, issue a token, redirect successful customers to their dashboard, and return a non-revealing invalid-credentials error.
- FR2: Enforce authenticated-customer ownership for dashboard, policy, recommendation, registration, and premium operations; do not trust customer identity supplied in request payloads.
- FR3: Show the authenticated customer's policies with policy identifier, name, type, term, start/maturity dates, premium frequency/amount, sum insured, and status; show an informational empty state when none exist.
- FR4: List active PostgreSQL insurance products excluding products already registered by the customer; display product code, name, type, term, sum insured, frequency, premium, and Register action.
- FR5: Navigate from an available product to policy registration and pre-populate selected product data.
- FR6: Accept one or more AI recommendation inputs: DOB, goals/preferences, preferred term, and insurance type where applicable; reject future DOB.
- FR7: Calculate current age using Java Time API; retrieve active products and existing customer policies; exclude already-availed products before calling Spring AI.
- FR8: Generate personalized AI recommendations from customer preferences and eligible database products; post-validate results so only eligible active database products are returned and no duplicate is recommended.
- FR9: Display recommendation product code, name, type, term, coverage, frequency, premium, explanation, suitability, and Register action; register navigation pre-populates policy registration.
- FR10: Persist AI recommendation requests with customer, goals, preferred term/type, calculated age, model name/version, prompt version, and requested timestamp.
- FR11: Persist recommendation items with request/product references, rank, reason, suitability, and selected-for-registration status; enforce unique request/product and active-product-at-generation rules.
- FR12: Pre-populate policy registration customer name, DOB, contact details, and product type/name/term/frequency/premium/coverage; default start date to current date and calculate maturity date and total premium payable.
- FR13: Validate mandatory registration fields, non-future DOB, customer min/max entry age, logical commencement/maturity dates, and positive premium, sum insured, and term.
- FR14: Prevent duplicate registration by customer/product; generate a unique policy identifier only on successful registration.
- FR15: Calculate total premium payable deterministically from premium, frequency, and duration using BigDecimal; generate sequential premium installments and persist policy plus schedule transactionally.
- FR16: On success, return/display policy identifier and registration confirmation; on validation, business-rule, or database failure, return appropriate errors and do not leave partial records.
- FR17: Retrieve a policy for premium management by policy identifier; display customer/policy details and total payable, paid, and remaining amounts.
- FR18: Display every installment's sequential number, scheduled amount, due date, grace-period end, payment status (PAID/PENDING/PARTIALLY_PAID/OVERDUE), and eligible payment selection control.
- FR19: Allow one or multiple eligible pending/partial installments to be paid; capture amount, date, method, and unique transaction details.
- FR20: Apply a 10% penalty to outstanding premium after the one-month grace period; recalculate outstanding balance deterministically.
- FR21: Support partial payment; reject duplicate or above-outstanding payments; update installment and policy paid state; mark a policy fully paid only when every applicable installment is paid.
- FR22: Preserve immutable payment history and transaction references; process payment history, installment updates, and policy totals transactionally with rollback on failure.
- FR23: Support policy search by policy identifier, customer name, or policy identifier plus DOB; validate inputs and reject future DOB.
- FR24: Return all matching policies with identifier, customer name/DOB, product name/type, dates, total payable, payment status, total paid, and remaining amount; provide clear no-results feedback.
- FR25: Implement efficient Spring Data JPA queries, indexes, pagination or bounded retrieval for policy search.
- FR26: Use Records for applicable request/response DTOs; LocalDate/Java Time API; Optional repository lookups; Stream API/Collectors and appropriate collection operations; pattern matching with instanceof where applicable; YearMonth for premium periods; BigDecimal; and switch expressions or pattern matching for payment status.
- FR27: Use DTOs at REST boundaries; do not expose JPA entities; keep business logic in services; use the defined Controller, Service, Repository, Entity/DTO, and AI Integration layers.
- FR28: Implement React functional components and Hooks, validated forms, Axios REST integration, search/filtering, tables, loading indicators, success notifications, and error handling.
- FR29: Implement user interfaces for Login, Dashboard, Available Policies, AI Recommendations, Policy Registration, Premium Payment, and Policy Search with the UX specification's actions, validation, loading, error, and navigation behavior.

### NonFunctional Requirements

- NFR1 Security: Spring Security and JWT protect APIs; credentials are password hashes; ownership is enforced server-side; unauthorized access reveals no customer data; secrets and JWT values are not logged.
- NFR2 Data integrity: PostgreSQL normalized tables use consistent UUID or BIGINT identifiers, PKs, FKs, unique/check constraints, and indexes.
- NFR3 Financial/date precision: monetary values use BigDecimal and NUMERIC(19,2); dates use LocalDate/DATE; audit timestamps use TIMESTAMP WITH TIME ZONE.
- NFR4 Transaction reliability: registration and payment changes are atomic; failures roll back; success is never reported before persistence.
- NFR5 API reliability: use DTOs, Bean Validation, appropriate HTTP statuses, centralized safe error handling, and no entity/stack trace/SQL leakage.
- NFR6 Frontend usability: responsive React UI provides labels, form validation, clear loading/success/error/no-data states, tables, search/filter, accessible keyboard/focus behavior, and mobile layouts.
- NFR7 Performance: efficient JPA queries, indexes on specified fields, and pagination/bounded results; no unbounded result retrieval.
- NFR8 Maintainability: layered modular monolith; business logic in services; environment-specific properties; deterministic calculations separate from AI.
- NFR9 Auditability/AI safety: persist AI request/item/model/prompt/rank/explanation data and immutable payment transactions; AI only recommends active database products and never makes deterministic financial/eligibility decisions.

### Additional Requirements

- Mandatory stack: Java 21, Spring Boot 3.5.7, Spring Web, Spring Security, Spring Data JPA, PostgreSQL, Spring AI, React, Axios, Bootstrap.
- Use the layered modular-monolith paradigm with dependency direction UI → API/security/controllers → services → repositories/JPA → PostgreSQL; AI is called from services through an integration adapter.
- Authentication uses a public login endpoint and bearer JWT for protected APIs; resolve principal identity server-side and enforce ownership in services.
- [ASSUMPTION] The React client holds the access JWT only in in-memory authentication state; reloading the application requires login again. No browser storage or refresh-token flow is specified in the current API.
- REST endpoints and response contracts are defined in `docs/API-CONTRACT.md`; preserve request/response fields, status semantics, and common error shape.
- Database scope per assessment Sections 5.1 and 5.2 is exactly seven logical tables supporting FR-1 through FR-5: customer, insurance_product, customer_policy, premium_installment, premium_payment, ai_recommendation_request, and ai_recommendation_item.
- Add each entity/table in the first story that needs it; do not create all seven tables as upfront setup. Later stories may extend only tables required by their capability.
- Claim-related database tables are future enhancements and are not mandatory for the current assessment implementation; do not include claim tables in the current-scope design or backlog.
- Database uniqueness: customer email, product code, policy number, customer/product policy, policy/installment number, payment transaction reference, recommendation-request/product item.
- Database checks: DOB <= current date; product premium/sum insured positive; consistent dates; positive installment values; payment amount positive; payment status enum; nonnegative penalties/paid amount and applicable penalty bounds.
- Required indexes: customer.status; insurance_product.active; customer_policy.customer_id/status; premium_payment.installment_id/payment_date; AI request customer_id/requested_at; plus query support for policy identifier and customer-name/DOB search.
- Entity relationships: Customer→Policies, Product→Policies, Customer→RecommendationRequests, Policy→Installments, Installment→Payments, RecommendationRequest→Items, Product→RecommendationItems.
- Audit timestamps use Instant/TIMESTAMP WITH TIME ZONE; payment history is append-only; recommendation requests retain model and prompt metadata.
- Policy registration and payment are `@Transactional`; no external AI/payment provider participates in these database transactions.
- API errors include timestamp, status, code, safe message, path, `traceId`, and optional field errors; use appropriate 400/401/403/404/409/422/500/502/503 statuses.
- Structured logs include correlation/trace context and safe actor/operation identifiers; never log passwords, hashes, raw JWTs, payment credentials, or AI provider secrets.
- Environment-specific configuration includes database, security/JWT, AI model, and logging settings; test/dev/prod profiles.
- Deployment units are React SPA, Spring Boot API, PostgreSQL, and configured Spring AI provider; cloud/container/orchestration choice remains open.
- Current scope excludes claim tables/workflows as explicitly stated in assessment Section 5.1; do not reconstruct requirements from any unavailable assessment material.
- Product clarification for `ai_recommendation_item.selected_for_registration`: set the flag only after the corresponding policy registration succeeds; abandoned or failed registration must leave it unchanged. Registration must carry enough context to identify the exact recommendation item.
- Product clarification for recommendation DOB: the authenticated customer's stored profile DOB is authoritative; reject a differing submitted DOB. If DOB is omitted, use the stored profile value for age calculation.
- Product clarification for premium payment semantics: an installment becomes `OVERDUE` after its due date, while the grace period waives the penalty through its end; overdue installments remain payable while any balance remains; assess the 10% penalty once per installment on the first server-dated post-grace payment against principal then outstanding, rounded to two decimals using `RoundingMode.HALF_UP`; request `amountPaid` is total cash tendered including penalty; allocate penalty first and FIFO by ascending installment number across installments; partial penalty-only payments are allowed; `premium_payment.amount_paid` stores total cash tendered allocated to that installment and `penalty_amount` the part applied to penalty, while `premium_installment.paid_amount` tracks cumulative total cash applied; derive the one-time assessment from principal outstanding before the first post-grace payment and derive unpaid penalty from payment history, without adding a table; total premium paid excludes penalties, remaining due includes outstanding principal plus assessed unpaid penalties, and `customer_policy.status` becomes `FULLY_PAID` only when all installments' applicable obligations are paid; a multi-installment request creates one payment row and unique transaction reference per installment and returns the complete reference list; server processing date is authoritative and clients cannot choose or backdate it.
- Product clarification for premium schedule API: include each stable `installmentId` in the policy-schedule response because payment submission accepts `installmentIds`; the UI submits the returned IDs, not installment numbers.
- Product clarification for installment status precedence: `PAID` when all obligations are settled; otherwise `OVERDUE` for any outstanding balance after the due date (including partially paid installments); otherwise `PARTIALLY_PAID` when some amount is paid; otherwise `PENDING`.
- Product clarification for policy-search authorization: every search requires JWT authentication; a customer may search only policies belonging to the authenticated customer, while access to broader policy records requires an explicit `OPERATIONS` authority and remains limited to records that authority is allowed to access. Request parameters never establish customer identity or authorization.
- Product clarification for policy-search customer names: a supplied customer name uses case-insensitive substring matching anywhere in the name, supported by a PostgreSQL trigram index (`pg_trgm`).
- Product clarification for policy-search pagination: default to page `0` and size `20`, with a maximum size of `100`; reject invalid or over-limit page/size values with a validation error.
- Product clarification for registration UI: Policy Start Date is editable; the browser may display a non-authoritative maturity-date preview from the selected start date and product term, while the backend remains authoritative for the persisted maturity date and all premium calculations.
- Assessment sample data includes 3 customers, 3 products, 2 policies, 4 installments, 3 payments, 2 recommendation requests, and 3 recommendation items; placeholder passwords must be replaced with actual BCrypt hashes.

### UX Design Requirements

- UX-DR1 Login page: required email/username and password fields, submit/loading state, non-revealing invalid-credential alert, retained email on error, protected-route/session-expired handling, and success navigation to dashboard.
- UX-DR2 Protected application shell: authenticated header, customer context, current-page navigation, logout, and session-expiration route to login.
- UX-DR3 Dashboard: policy table with all ten required columns, no-policy empty state, loading skeleton, retryable API error, and links to discovery, recommendations, payment, and search.
- UX-DR4 Available Policies: active/non-duplicate product table with all eight required fields, per-row Register action, loading/empty/error states, and stale product refresh/revalidation.
- UX-DR5 AI Recommendation: DOB, goals/preferences, preferred term/type form; generation loading/disabled state; recommendations table with all ten fields; no-valid-results and model/API errors; Register navigation.
- UX-DR6 Policy Registration: read-only/pre-populated customer and product sections, start-date default, calculated maturity/total payable, inline validation, duplicate/eligibility errors, transactional loading, persistent success with policy ID, and cancellation to source page.
- UX-DR7 Premium Payment: policy identifier search, policy summary with required nine fields, installment schedule with six columns and selectable eligible installments, amount/method inputs, loading, penalty display, transaction confirmation, updated totals/status, and safe rollback errors.
- UX-DR8 Policy Search: name, identifier, and DOB fields; only supported combinations; clear/reset; eleven-field results table; no-results state; pagination/bounded-result controls; validation/loading/API errors.
- UX-DR9 Shared form patterns: persistent labels, required-field indicator, inline accessible errors, backend revalidation, retain user input after recoverable errors, disable duplicate submissions while loading.
- UX-DR10 Shared table patterns: exact field headers; desktop table; mobile labeled cards or horizontal scrolling without hiding required values; skeleton, empty, retryable error states.
- UX-DR11 Shared feedback patterns: success notification; validation summary; safe backend error; authorization message without protected data; accessible live-region alerts.
- UX-DR12 Accessibility floor: programmatic labels, semantic table headers, visible logical keyboard focus, text labels in addition to status color, accessible live regions, keyboard support for dialogs if used, and color not sole status signal.
- UX-DR13 Responsive behavior: desktop multi-column, tablet adaptive navigation/layout, mobile one-column and collapsible navigation, touch-friendly controls, no overflow, required values remain visible.
- UX-DR14 Content formatting: consistent date and currency precision; long names/reasons/references wrap or truncate with accessible full text; status labels remain visible.
- UX-DR15 UX voice: direct, neutral operational copy; AI recommendation is advisory and not guaranteed; errors are clear; no implication claims are approved.

### FR Coverage Map

FR1: Epic 1 - Customer authentication and protected identity; Epic 8 - authenticated application integration.
FR2: Epic 1 - Authenticated identity and ownership enforcement foundation; Epic 8 - protected application integration.
FR3: Epic 2 - Authenticated customer's policy dashboard; Epic 8 - dashboard navigation integration.
FR4: Epic 3 - Active products excluding products already registered.
FR5: Epic 3 - Product discovery to prefilled registration navigation.
FR6: Epic 4 - Customer recommendation preferences and DOB validation.
FR7: Epic 4 - Age calculation and eligible product context.
FR8: Epic 4 - AI recommendations restricted to eligible active products.
FR9: Epic 4 - Explainable recommendation results and registration action.
FR10: Epic 4 - Auditable recommendation request persistence.
FR11: Epic 4 - Auditable recommendation item persistence and constraints.
FR12: Epic 5 - Prefilled registration details and deterministic calculations.
FR13: Epic 5 - Registration field, age, date, and financial validation.
FR14: Epic 5 - Duplicate prevention and unique policy identifier.
FR15: Epic 5 - Premium calculation and transactional installment schedule.
FR16: Epic 5 - Registration confirmation and failure atomicity.
FR17: Epic 6 - Policy lookup and premium balance summary.
FR18: Epic 6 - Installment schedule and payment eligibility.
FR19: Epic 6 - Single/multiple installment payment submission.
FR20: Epic 6 - Deterministic late penalty calculation.
FR21: Epic 6 - Partial/full payment status and policy balance rules.
FR22: Epic 6 - Immutable payment history and transactional processing.
FR23: Epic 7 - Supported policy search criteria and validation.
FR24: Epic 7 - Search result fields and no-results behavior.
FR25: Epic 7 - Indexed, efficient, bounded/paginated search.
FR26: Epic 9 - Java 21 implementation expectations across the system.
FR27: Epic 9 - Layered architecture, DTO boundaries, and service ownership.
FR28: Epics 1-8 - React, Hooks, Axios, form, table, and feedback integration.
FR29: Epics 1-8 - Seven specified pages and their UX behavior.

## Epic List

### Epic 1: Authentication

Customers can securely authenticate and access protected capabilities as their own identity, with authorization enforced by the backend.
**FRs covered:** FR1, FR2, FR29

### Epic 2: Customer Dashboard

Authenticated customers can understand their current coverage by viewing their own policies, or a clear no-policy state, and navigating to relevant capabilities.
**FRs covered:** FR3, FR29

### Epic 3: Available Policy Discovery

Customers can discover active insurance products they have not registered and move into registration with the selected product pre-populated.
**FRs covered:** FR4, FR5, FR29

### Epic 4: AI Recommendation

Customers can submit preferences and receive explainable, auditable recommendations limited to eligible active database products; AI remains advisory and outside deterministic eligibility and financial decisions.
**FRs covered:** FR6, FR7, FR8, FR9, FR10, FR11, FR29

### Epic 5: Policy Registration

Customers can register an eligible, non-duplicate policy using validated customer/product details and receive a unique policy identifier only after the policy and installment schedule persist atomically.
**FRs covered:** FR12, FR13, FR14, FR15, FR16, FR29

### Epic 6: Premium Payment Management

Customers can review policy balances and installment obligations, make valid partial or full payments, understand applicable late penalties, and receive accurate transactional results.
**FRs covered:** FR17, FR18, FR19, FR20, FR21, FR22, FR29

### Epic 7: Policy Search

Authorized users can locate policies using only supported search combinations and review accurate, bounded results or a clear no-results state.
**FRs covered:** FR23, FR24, FR25

### Epic 8: Frontend Integration

Customers can complete the specified insurance journeys through a coherent React application with integrated API behavior, navigation, responsive layouts, accessibility, and consistent page states.
**FRs covered:** FR28, FR29; UX-DR1 through UX-DR15

### Epic 9: Testing & Hardening

The integrated system demonstrates the required Java 21 and architecture patterns and is verified and hardened for security, integrity, transactional reliability, error handling, performance, maintainability, auditability, and AI safety.
**FRs covered:** FR26, FR27; cross-cutting verification of NFR1 through NFR9 and technical constraints

## Epic 1: Authentication

**Goal:** Customers can securely authenticate and access protected capabilities as their own identity, with authorization enforced by the backend.
**FRs covered:** FR1–FR2

### Story 1.1: Verify Customer Credentials

**Estimate:** 2–4 hours

**Requirements:** FR1

**Description:** Add or complete the assessment-defined customer persistence model needed for authentication, then configure Spring Security to load a customer by email and verify the submitted password against the stored BCrypt hash. This provides credential verification; JWT issuance and the login endpoint are separate follow-on stories.

As a customer,
I want the system to verify my credentials securely,
So that only I can sign in to my account.

**Acceptance Criteria:**

**Given** a customer record with a valid BCrypt password hash  
**When** the submitted email and password match  
**Then** Spring Security authenticates that customer  
**And** the application can resolve the customer identity without exposing the password hash.

**Given** an unknown email or an incorrect password  
**When** authentication is attempted  
**Then** authentication fails with a generic credential failure  
**And** the failure does not distinguish an unknown email from an incorrect password.

**Given** any authentication attempt  
**When** credentials are handled or the event is logged  
**Then** the raw password and stored password hash are not returned or logged.

**Technical Tasks:**
- Add or complete only the assessment-defined `Customer` entity, `customer` table mapping/migration, and email lookup needed for authentication.
- Add or complete the Spring Security customer lookup adapter using `Optional`.
- Configure BCrypt password encoding and the authentication provider.
- Add focused tests for matching hash, unknown email, incorrect password, and secret non-disclosure.

**Definition Of Done:**
- Credential verification is wired into Spring Security.
- Focused tests pass.
- No credential/hash leakage occurs and no API response exposes a JPA entity.

### Story 1.2: Issue and Validate JWTs

**Estimate:** 2–4 hours

**Requirements:** FR1

**Description:** Add a JWT service and Spring Security request filter that issue and validate bearer tokens, resolve the customer identity from a valid token, and reject invalid or expired tokens. Signing key material and expiry are environment-configured; refresh-token and key-rotation lifecycles remain outside this story because the architecture defers them.

As an authenticated customer,
I want protected requests to use a signed, expiring JWT,
So that my account can be accessed securely without resending my password.

**Acceptance Criteria:**

**Given** a successfully authenticated customer  
**When** the JWT service issues a token  
**Then** it is signed and has an expiration represented in the API contract's `Instant` response field.

**Given** a protected request with a valid, unexpired bearer token  
**When** Spring Security processes it  
**Then** the authenticated principal resolves to the token's customer identity.

**Given** a missing, malformed, invalid-signature, or expired token  
**When** a protected request is processed  
**Then** the request is unauthorized  
**And** protected data is not returned.

**Given** JWT handling or logging  
**When** token values are processed  
**Then** raw JWTs and signing secrets are not logged.

**Technical Tasks:**
- Configure signing key and expiration via environment-specific properties.
- Implement token issuance and verification.
- Add a bearer-token security filter.
- Map the verified customer identifier into the authenticated principal.
- Test valid, malformed, bad-signature, and expired tokens.

**Definition Of Done:**
- Token issuance and verification work with externalized configuration.
- Focused tests pass.
- No token or secret leakage occurs.

### Story 1.3: Sign In Through the Login API

**Estimate:** 2–4 hours

**Requirements:** FR1

**Description:** Implement public `POST /api/auth/login` with validated Record request/response DTOs. Delegate credential verification to Spring Security and return the issued bearer JWT, expiration, and a customer summary on success; use the common safe error contract on failure.

As a customer,
I want to submit my email and password to the login API,
So that successful authentication gives me a token for protected HealthDekho features.

**Acceptance Criteria:**

**Given** a request with a nonblank, valid-format email and nonblank password matching a customer  
**When** it is posted to `/api/auth/login`  
**Then** the API returns `200 OK` with `accessToken`, `tokenType: Bearer`, `expiresAt`, and customer ID, full name, and email.

**Given** invalid credentials  
**When** login is attempted  
**Then** the API returns `401` with a generic invalid-credentials message  
**And** the response does not reveal whether the email exists.

**Given** a missing or malformed email/password field  
**When** the request is submitted  
**Then** the API returns `400` using the common error response shape  
**And** field validation details are included where applicable.

**Given** any login request or response  
**When** it is handled  
**Then** the password and JPA entities are never returned or logged.

**Technical Tasks:**
- Define `LoginRequest` and `LoginResponse` Records with Bean Validation.
- Implement the public login controller.
- Connect Spring Security authentication and JWT issuance.
- Map the safe customer summary.
- Add controller/security tests for success, invalid credentials, and validation errors.

**Definition Of Done:**
- The endpoint matches the API contract.
- Focused tests pass.
- Password/hash/entity data is not exposed.

### Story 1.4: Resolve the Authenticated Customer Identity Server-Side

**Estimate:** 2–4 hours

**Requirements:** FR2

**Description:** Provide a shared service/security helper for resolving the customer from the authenticated principal and establish a consistent ownership-check pattern for domain services. Customer identifiers supplied by a client are never authoritative. Feature-specific policy/recommendation/payment ownership checks remain in their corresponding epics.

As a customer,
I want protected services to derive my identity from my verified JWT,
So that I can access only my own insurance data.

**Acceptance Criteria:**

**Given** a protected request with a valid JWT  
**When** a service resolves its customer context  
**Then** the customer identity comes from the verified principal and persisted customer record  
**And** not from an untrusted request field.

**Given** an unauthenticated request to a protected operation  
**When** it is processed  
**Then** it is rejected with `401` before protected data is returned.

**Given** an authenticated customer attempting to act on a resource owned by a different customer  
**When** the feature service applies the shared ownership-check pattern  
**Then** access is denied with `403`  
**And** no protected resource data is exposed.

**Given** customer identity resolution fails because the customer record is missing  
**When** a protected operation is processed  
**Then** the operation fails safely with the API's appropriate error response.

**Technical Tasks:**
- Implement a principal-to-customer resolver using repository `Optional` lookups.
- Define or reuse a consistent ownership-check helper/pattern.
- Ensure request DTO customer IDs cannot override principal identity.
- Add focused authorization tests for unauthenticated, owner, and non-owner cases.

**Definition Of Done:**
- Services have a reusable server-side identity resolution pattern.
- Focused authorization tests pass.
- API error responses expose no protected data.

### Story 1.5: Sign In from the React Login Page

**Estimate:** 2–4 hours

**Requirements:** FR1, FR28, FR29, UX-DR1, NFR1, NFR6

**Description:** Implement the login form with required email/password fields, frontend email validation, Axios integration with `POST /api/auth/login`, loading/error feedback, and successful navigation to the dashboard. Hold the returned access JWT only in in-memory authentication state; reloading requires login again because no refresh-token flow is specified. Never log credentials or token values.

As a customer,
I want to sign in through the HealthDekho web page,
So that I can reach my personalized dashboard without calling the API directly.

**Acceptance Criteria:**

**Given** a customer opens the login page  
**When** the page is rendered  
**Then** email and password fields and a clearly labeled sign-in action are available.

**Given** required fields are missing or email format is invalid  
**When** the form is submitted  
**Then** inline validation is shown  
**And** no request is sent.

**Given** valid credentials  
**When** the API returns `200 OK`  
**Then** the returned bearer token is held in memory only  
**And** it is not written to browser storage  
**And** the customer is navigated to the dashboard.

**Given** invalid credentials or an API/network failure  
**When** login fails  
**Then** a safe error is shown  
**And** the email remains available for correction  
**And** the customer stays on the login page.

**Given** a login attempt is in progress  
**When** the request is pending  
**Then** duplicate submissions are prevented  
**And** a loading indicator is shown.

**Technical Tasks:**
- Build a React functional component using Hooks.
- Add required-field and email-format validation.
- Call the login endpoint with Axios.
- Handle success, `401`, and network errors.
- Add focused UI/API integration tests.
- Ensure credentials and JWTs are not logged.

**Definition Of Done:**
- The React login flow matches the API contract.
- All defined states are testable.
- Focused tests pass.

## Epic 2: Customer Dashboard

**Goal:** Authenticated customers can understand their current coverage by viewing their own policies or a clear no-policy state and navigating to relevant capabilities.
**FRs covered:** FR3

### Story 2.1: Retrieve the Authenticated Customer's Policy Summary

**Estimate:** 2–4 hours

**Requirements:** FR2, FR3

**Description:** Implement `GET /api/dashboard/policies`, derive the customer ID from the authenticated principal, query only that customer's policies, and return the API-contract Records/DTOs. An empty policy list is a normal successful result.

As a customer,
I want the dashboard API to return my registered policies,
So that I can review my coverage and policy dates.

**Acceptance Criteria:**

**Given** a valid authenticated customer with policies  
**When** `GET /api/dashboard/policies` is requested  
**Then** it returns `200 OK` with customer ID/name and each policy's identifier, name, type, term, start/maturity dates, premium frequency/amount, sum insured, and status.

**Given** a customer with no policies  
**When** the endpoint is requested  
**Then** it returns `200 OK` with an empty `policies` list.

**Given** the request  
**When** the service selects policies  
**Then** it derives customer identity from the JWT principal and returns only that customer's policies  
**And** no request-supplied identity can broaden access.

**Given** a missing, invalid, or expired JWT or a database failure  
**When** the endpoint is called  
**Then** it returns the specified `401` or safe `500` error shape  
**And** it does not expose entities or internals.

**Technical Tasks:**
- Add or complete only the assessment-defined `InsuranceProduct` and `CustomerPolicy` entities and their required table mappings/migrations for the dashboard read model, including their customer/product foreign keys.
- Add the owner-scoped JPA repository query.
- Define and map dashboard response Records.
- Implement the service and controller.
- Test owned-only data, empty result, unauthenticated access, and failure mapping.

**Definition Of Done:**
- The endpoint matches the API contract.
- Focused tests pass.
- No JPA entity or other customer's data is exposed.

### Story 2.2: Review Policies on the Dashboard

**Estimate:** 2–4 hours

**Requirements:** FR3, FR28, FR29, UX-DR3, NFR6

**Description:** Build the React dashboard policy view that calls `GET /api/dashboard/policies` through Axios and renders the ten required fields. Include loading, normal empty, safe error, and retry states; do not infer policies from product or recommendation data.

As a customer,
I want my policy details displayed in a readable dashboard table,
So that I can quickly understand my coverage.

**Acceptance Criteria:**

**Given** the dashboard loads successfully with policies  
**When** the response is rendered  
**Then** the table shows Policy Identifier, Policy Name, Policy Type, Policy Term, Policy Start Date, Policy Maturity Date, Premium Frequency, Premium Amount, Sum Insured, and Policy Status.

**Given** the API returns an empty policy list  
**When** the dashboard is rendered  
**Then** it shows an informational no-policy state rather than an error.

**Given** the dashboard request is pending  
**When** the page is loading  
**Then** a table skeleton or loading indicator is shown  
**And** duplicate reload actions are prevented.

**Given** the API request fails  
**When** the error is displayed  
**Then** it uses safe user-facing text  
**And** provides a retry action without exposing protected data.

**Given** policy values are displayed  
**When** dates and amounts are rendered  
**Then** they use consistent date and currency formatting  
**And** policy entries are sourced only from the dashboard API response.

**Technical Tasks:**
- Create the dashboard page/component with React Hooks.
- Load the API through Axios.
- Map response DTO fields to table columns.
- Implement loading, empty, error, and retry states.
- Add component tests for populated, empty, loading, and failed responses.

**Definition Of Done:**
- The dashboard renders all ten fields and required data states.
- API integration is covered by focused tests.
- Unauthorized/error responses do not reveal policy data.

## Epic 3: Available Policy Discovery

**Goal:** Customers can discover active insurance products they have not registered and initiate registration with the selected product.
**FRs covered:** FR4–FR5

### Story 3.1: List Eligible Available Products

**Estimate:** 2–4 hours

**Requirements:** FR4

**Description:** Implement authenticated `GET /api/policies/available` with bounded, zero-based pagination. Return only active products and exclude products already registered by the customer identified by the JWT principal; map to the API-contract response Records.

As a customer,
I want to retrieve active products that I have not registered,
So that I can compare available insurance options.

**Acceptance Criteria:**

**Given** an authenticated customer and active catalog products  
**When** the endpoint is requested  
**Then** it returns `200 OK` with product code, name, type, term, sum insured, premium frequency, premium amount, and Register action for each eligible product.

**Given** a product already registered by that customer or an inactive product  
**When** the available list is built  
**Then** that product is excluded.

**Given** no eligible products  
**When** the endpoint is requested  
**Then** it returns `200 OK` with an empty page response, not an error.

**Given** optional pagination parameters  
**When** they are invalid or exceed the configured bound  
**Then** the API returns `400` using the common error shape  
**And** valid results are bounded and paginated.

**Given** the request  
**When** customer identity is resolved  
**Then** it comes from the JWT principal  
**And** the response exposes no JPA entities.

**Technical Tasks:**
- Add an active-product query excluding the principal's registered products.
- Add bounded `Pageable` handling.
- Define and map response Records.
- Implement the service and controller.
- Test active/existing/no-product/pagination cases and authorization.

**Definition Of Done:**
- The endpoint matches the API contract.
- Focused tests pass.
- Only eligible active catalog rows are returned.

### Story 3.2: Compare Available Products

**Estimate:** 2–4 hours

**Requirements:** FR4, FR28, FR29, UX-DR4, NFR6

**Description:** Implement the Available Policies React page using Axios to call `GET /api/policies/available`; render the eight required fields and the expected loading, no-eligible-products, and retryable error states. The page consumes only the API's authenticated eligible results.

As a customer,
I want active eligible products shown in a comparison table,
So that I can understand their coverage and premium before choosing one.

**Acceptance Criteria:**

**Given** available products are returned  
**When** the page renders  
**Then** each row shows Product Code, Policy Name, Policy Type, Policy Term, Sum Insured, Premium Frequency, Premium Amount, and Register action.

**Given** the request is pending  
**When** data is loading  
**Then** a table skeleton or spinner appears  
**And** Register actions are unavailable until eligibility is loaded.

**Given** the response contains no products  
**When** the page renders  
**Then** it shows “No available policies to register” as an informational state.

**Given** the API fails  
**When** the page renders the failure  
**Then** a safe error and retry action are available  
**And** protected data is not exposed.

**Given** catalog data is displayed  
**When** product values are rendered  
**Then** they come from the API response  
**And** financial values use consistent currency formatting.

**Technical Tasks:**
- Build a React functional page with Hooks.
- Call the paginated endpoint through Axios.
- Render all eight columns.
- Add loading, empty, error, and retry states.
- Add component tests for populated, empty, loading, and failed responses.

**Definition Of Done:**
- The page accurately displays the API response and required states.
- Focused UI tests pass.

### Story 3.3: Load Registration Prefill for a Selected Product

**Estimate:** 2–4 hours

**Requirements:** FR5, FR12, FR13

**Description:** Implement authenticated `GET /api/policies/register/{productCode}` as the discovery-to-registration handoff. Resolve the customer from the JWT, verify that the product is active, eligible by entry age, and not already registered, then return the API-contract prefill Record. This endpoint never submits or persists a policy.

As a customer,
I want my selected product and customer details pre-populated when I start registration,
So that I can review the correct terms without re-entering known information.

**Acceptance Criteria:**

**Given** an authenticated customer and active eligible product not already registered  
**When** the prefill endpoint is requested  
**Then** it returns `200 OK` with customer name, DOB, and contact; product code, type, name, and term; current-date start; calculated maturity; premium frequency and amount; sum insured; and calculated total premium payable.

**Given** a missing or inactive product, out-of-range entry age, or duplicate customer/product policy  
**When** prefill is requested  
**Then** the appropriate not-found or business-rule error is returned  
**And** no policy identifier or record is created.

**Given** the request  
**When** customer data is resolved  
**Then** the customer comes from the authenticated principal  
**And** not client-supplied identity.

**Given** premium totals or dates are calculated  
**When** the response is built  
**Then** calculations are deterministic using `BigDecimal` and Java Time  
**And** product values match the product master.

**Technical Tasks:**
- Implement the owner-scoped prefill service and endpoint.
- Validate product active, duplicate, and age rules.
- Calculate dates and total payable using existing domain logic.
- Map to `PolicyRegistrationPrefillResponse`.
- Test eligible, inactive/not-found, age-boundary, duplicate, and no-persistence cases.

**Definition Of Done:**
- The endpoint matches the API contract.
- Prefill values are sourced/calculated server-side.
- Focused tests pass.
- No policy is persisted by prefill.

### Story 3.4: Open the Selected Product's Prefilled Registration View

**Estimate:** 2–4 hours

**Requirements:** FR5, FR12, FR28, FR29, UX-DR4, UX-DR6

**Description:** Wire each Available Policies Register action to the registration route using the selected product code, call the authenticated prefill endpoint, and display the returned customer/product and calculated summary. This story does not submit or persist a policy.

As a customer,
I want Register on a product to open its prefilled registration view,
So that I can verify the selected coverage and premium before enrollment.

**Acceptance Criteria:**

**Given** an eligible product row  
**When** its Register action is selected  
**Then** the registration route receives that product code  
**And** requests its prefill data.

**Given** prefill data is returned  
**When** the view renders  
**Then** customer/contact and selected product details are populated from the response  
**And** the start date, maturity date, and total premium payable are displayed as returned.

**Given** prefill is loading  
**When** the request is pending  
**Then** a loading state is shown  
**And** duplicate requests/submissions are prevented.

**Given** the product became inactive, duplicated, or ineligible  
**When** prefill fails  
**Then** a safe business-rule message is shown  
**And** no policy-success state or identifier is shown  
**And** the customer can return to refreshed availability.

**Given** a customer cancels the prefill view  
**When** Back/Return is selected  
**Then** the customer returns to Available Policies.

**Technical Tasks:**
- Add selected-product route/navigation.
- Call the prefill endpoint with Axios.
- Render response fields in the prefill view.
- Handle loading, business errors, and return navigation.
- Add tests for selection, populated response, and stale/ineligible product errors.

**Definition Of Done:**
- Register navigation carries the correct product.
- Prefill values are rendered from the server response.
- No policy is submitted or persisted by this prefill-view story.
- Focused UI tests pass.

## Epic 4: AI Recommendation

**Goal:** Customers can submit preferences and receive explainable, auditable recommendations limited to eligible active database products; AI remains advisory and does not make deterministic eligibility or financial decisions.
**FRs covered:** FR6–FR11

### Story 4.1: Build Validated Recommendation Context

**Estimate:** 2–4 hours

**Requirements:** FR6, FR7

**Description:** Validate the optional inputs to `POST /api/recommendations/generate`, resolve the authenticated customer's profile, calculate age using stored DOB and Java Time, load active products and owned policies, and exclude already-registered products before any AI call. Entry-age eligibility and all financial calculations remain deterministic registration/service rules, not AI decisions.

As a customer,
I want my recommendation request validated and prepared from my profile and eligible catalog,
So that recommendations use correct preferences and database products.

**Acceptance Criteria:**

**Given** optional DOB, goals, term, and policy type inputs  
**When** the request is validated  
**Then** the API enforces the specified maximum lengths and supported preference values  
**And** allows permitted optional inputs.

**Given** a submitted DOB in the future or different from the authenticated customer's profile DOB  
**When** the request is processed  
**Then** it is rejected with `400`  
**And** no AI call occurs.

**Given** DOB is omitted or matches the profile  
**When** age is calculated  
**Then** the stored profile DOB and Java Time API are used.

**Given** active products and existing customer policies  
**When** the recommendation context is prepared  
**Then** only active products not already registered by the authenticated customer are passed as candidates.

**Given** candidate products are prepared  
**When** eligibility context is built  
**Then** it is derived from PostgreSQL and deterministic service logic  
**And** AI is not allowed to introduce products or decide financial/registration eligibility.

**Technical Tasks:**
- Define and validate the request Record.
- Resolve customer via the authenticated principal.
- Verify optional DOB against the stored profile.
- Calculate age with `LocalDate`.
- Query active products and the customer's policies.
- Filter registered products with Stream API.
- Test boundaries, optional fields, profile DOB mismatch, and candidate exclusion.

**Definition of Done:**
- Validated context is built before model invocation.
- Profile DOB is authoritative.
- Focused tests pass.
- The response exposes no entities.

### Story 4.2: Generate and Validate Advisory Recommendations

**Estimate:** 2–4 hours

**Requirements:** FR7, FR8, FR9

**Description:** Use Spring AI through the configured integration layer to request ranked candidates from the deterministic eligible-product set. The model supplies only product references, rank, explanation, and suitability; product facts and financial values are joined from PostgreSQL. Reject invalid model output explicitly rather than silently presenting or persisting it.

As a customer,
I want AI to rank products from the eligible catalog and explain why they fit my preferences,
So that I can compare options without AI inventing products or making decisions.

**Acceptance Criteria:**

**Given** a non-empty validated eligible-product set  
**When** Spring AI is invoked  
**Then** the model receives only that set and the customer preferences for advisory ranking and explanations.

**Given** a model response  
**When** candidates are validated  
**Then** every reference maps to an active eligible database product  
**And** no product is repeated  
**And** rank, reason, and suitability are present.

**Given** a model response references a missing, inactive, already-registered, or otherwise ineligible product or has malformed required fields  
**When** post-validation runs  
**Then** the response is rejected with a safe AI integration error  
**And** nothing from it is persisted or shown as valid.

**Given** there are no eligible products  
**When** recommendation processing proceeds  
**Then** no AI call is made  
**And** no Register action is presented.

**Given** the model is unavailable or fails  
**When** the call fails  
**Then** the API returns the specified safe `502` or `503` error  
**And** it does not fabricate recommendations.

**Given** AI returns recommendations  
**When** response data is assembled  
**Then** product name, type, term, coverage, frequency, and premium come from the database  
**And** AI does not calculate eligibility or financial values.

**Technical Tasks:**
- Add the Spring AI adapter.
- Define typed model-output DTO and prompt/version configuration.
- Call the model with eligible product identifiers and preferences only.
- Post-validate uniqueness and eligibility.
- Enrich validated results from database product records.
- Test valid, invalid-product, duplicate, malformed, empty-set, and provider-failure behavior.

**Definition of Done:**
- Spring AI output is strictly post-validated.
- Product facts remain database-authoritative.
- Safe failures are observable.
- Focused tests pass.

### Story 4.3: Persist Recommendation Audit Records

**Estimate:** 2–4 hours

**Requirements:** FR10, FR11, NFR9

**Description:** Persist the authenticated customer's valid recommendation interaction to `ai_recommendation_request` and validated database products to `ai_recommendation_item`, preserving model/prompt metadata, rank, reason, suitability, and the request/product uniqueness rule. Create items with `selected_for_registration = false`; only a successful policy-registration transaction may later change the matching item's flag.

As a customer and authorized reviewer,
I want validated recommendation requests and items recorded,
So that recommendations are explainable and auditable later.

**Acceptance Criteria:**

**Given** a valid recommendation interaction and validated result set  
**When** persistence completes  
**Then** the request stores customer, goals, preferred term/type, calculated age, model name/version, prompt version, and requested timestamp.

**Given** validated recommendation items  
**When** they are persisted  
**Then** each item links to the request and existing active product  
**And** stores rank, reason, suitability, and `selected_for_registration = false`.

**Given** a valid interaction with no eligible products  
**When** it is recorded  
**Then** the request is auditable with zero items  
**And** no model-generated product is invented.

**Given** persistence fails or the request/product combination violates uniqueness  
**When** the operation completes  
**Then** no partial request/item set is reported as successful.

**Given** a recommendation has not yet resulted in successful registration  
**When** its audit item is stored  
**Then** `selected_for_registration` remains false.

**Technical Tasks:**
- Add or complete only the two recommendation JPA entities, repositories, and migrations.
- Enforce customer/product/request foreign keys, request/product uniqueness, rank positivity, and indexes.
- Persist request/items atomically after result validation.
- Initialize selection as false.
- Test audit fields, empty-item request, constraints, and rollback.

**Definition of Done:**
- Both audit tables meet the seven-table schema contract and constraints.
- Persistence is coherent.
- Focused tests pass.
- No claim tables or extra database tables are added.

### Story 4.4: Expose Recommendation Generation Through the Authenticated API

**Estimate:** 2–4 hours

**Requirements:** FR6, FR8, FR9, FR10, FR11, NFR5

**Description:** Implement `POST /api/recommendations/generate` as the orchestration endpoint for validated context, Spring AI generation/post-validation, audit persistence, and response mapping to the contract Records. Use `201 Created` for a persisted interaction; return the persisted request ID and calculated age.

As a customer,
I want one authenticated request to generate and receive my recommendations,
So that I can review results tied to an auditable interaction.

**Acceptance Criteria:**

**Given** a valid authenticated recommendation request  
**When** it is posted  
**Then** the endpoint runs deterministic preparation, AI generation, output validation, and audit persistence in order  
**And** returns a DTO containing recommendation request ID, calculated age, and ranked recommendations.

**Given** there are no eligible products  
**When** a valid request is posted  
**Then** the endpoint returns the request ID, calculated age, and an empty recommendation list  
**And** does not call the model.

**Given** invalid preferences, missing/invalid JWT, a model failure, invalid model output, or database failure  
**When** the request is processed  
**Then** it returns the corresponding safe `400`, `401`, `502`/`503`, or `500` API error  
**And** does not report unpersisted results as successful.

**Given** recommendation results are returned  
**When** the response is serialized  
**Then** it uses Records/DTOs  
**And** contains only validated products with database-authoritative financial/product values.

**Technical Tasks:**
- Implement endpoint/controller orchestration.
- Map the specified request and response Records.
- Coordinate context, AI adapter, post-validation, and persistence services.
- Map known failures to common error codes and statuses.
- Add endpoint tests for success, empty eligible set, invalid request, AI failure, invalid output, and persistence failure.

**Definition of Done:**
- The endpoint matches the API contract with consistent `201 Created` behavior.
- Focused integration tests pass.
- No entity or unvalidated AI content is exposed.

### Story 4.5: Submit Preferences and Review Recommendations

**Estimate:** 2–4 hours

**Requirements:** FR6, FR8, FR9, FR28, FR29, UX-DR5, NFR6

**Description:** Implement the React recommendation form and results table using Axios. Prefill/confirm DOB from the authenticated profile (a differing DOB is rejected), accept permitted optional goals/term/type inputs, show all ten recommendation fields, and handle loading, empty, validation, provider, and API error states.

As a customer,
I want to submit my preferences and review ranked, explained products,
So that I can compare advisory recommendations before deciding whether to register.

**Acceptance Criteria:**

**Given** the page loads  
**When** the recommendation form is shown  
**Then** it offers DOB, insurance goals/preferences, preferred term, and policy type inputs with the specified limits and clear labels.

**Given** a future or profile-mismatched DOB or invalid preference  
**When** the form is submitted  
**Then** validation is shown  
**And** the backend remains authoritative.

**Given** a valid request  
**When** generation is pending  
**Then** “Generating recommendations…” or equivalent is shown  
**And** duplicate requests are prevented  
**And** entered values remain visible.

**Given** valid results  
**When** they are displayed  
**Then** the table shows product code, policy name/type/term, sum insured, premium frequency/amount, recommendation reason, suitability, and Register action in returned rank order.

**Given** no eligible recommendations  
**When** the response is empty  
**Then** a clear informational state is shown  
**And** no Register actions appear.

**Given** validation, AI-provider, or API failure  
**When** the error is displayed  
**Then** safe explanatory feedback appears  
**And** no invalid product is shown  
**And** recoverable input remains available.

**Technical Tasks:**
- Build the React form/table with functional components and Hooks.
- Prefill and validate profile DOB.
- Enforce optional field limits.
- Call the recommendation API with Axios.
- Handle loading, empty, and error states.
- Add focused tests for valid, empty, future/mismatched DOB, and API/model errors.

**Definition of Done:**
- The page submits contract-compliant requests and displays only validated results and required states.
- Focused UI tests pass.

### Story 4.6: Start Registration from a Recommendation

**Estimate:** 2–4 hours

**Requirements:** FR9, FR11, FR28, FR29, UX-DR5, UX-DR6

**Description:** Wire each recommendation Register action to the same prefill flow used by Available Policies, carrying the `recommendationRequestId` and selected product code. Keep `selected_for_registration` false at click time; this story only preserves the audit context and does not change recommendation-item selection.

As a customer,
I want to start registration from a recommended product,
So that the selected product and recommendation audit context follow me into the registration flow.

**Acceptance Criteria:**

**Given** a validated recommendation result  
**When** its Register action is selected  
**Then** navigation opens the selected product's prefill flow  
**And** product code and recommendation request context are preserved.

**Given** the prefill flow loads  
**When** it calls the shared prefill API  
**Then** the product is revalidated  
**And** returned values are server-sourced.

**Given** the customer opens the prefill flow from a recommendation  
**When** the flow is displayed  
**Then** it retains the exact `recommendationRequestId` and selected product code for the subsequent registration request  
**And** it does not change `selected_for_registration`.

**Given** the selected product is no longer active or eligible  
**When** navigation prefill fails  
**Then** a safe error is shown  
**And** no registration or selection state is recorded.

**Technical Tasks:**
- Pass `recommendationRequestId` and product code through route state.
- Reuse the prefill API.
- Preserve the request ID for registration submission.
- Test matching context, cancellation/failure leaving selection false, and invalidated product behavior.

**Definition of Done:**
- Recommendation registration navigation preserves exact audit linkage and does not change the selection flag.
- Focused tests pass.

## Epic 5: Policy Registration

**Goal:** Customers can register an eligible, non-duplicate policy using validated customer/product details and receive a unique policy identifier only after the policy and installment schedule persist atomically.
**FRs covered:** FR12–FR16

### Story 5.1: Revalidate Registration Against Customer and Product Records

**Estimate:** 2–4 hours

**Requirements:** FR12, FR13, FR14

**Description:** Add Bean Validation and service-level registration validation for `POST /api/policies/register`. Resolve the customer from the JWT and treat stored DOB and active product master values as authoritative; reject tampered/mismatched values, future DOB, out-of-range entry age, invalid dates, nonpositive term/premium/coverage, inactive product, and duplicate customer/product registration before any persistence.

As a customer,
I want registration inputs checked against my authoritative profile and the selected product,
So that only valid and eligible policies can be created.

**Acceptance Criteria:**

**Given** a registration request  
**When** Bean Validation runs  
**Then** all mandatory fields and positive term/premium/sum-insured constraints are enforced  
**And** DOB cannot be future-dated.

**Given** an authenticated customer and selected product  
**When** service validation runs  
**Then** stored customer DOB and product master values are authoritative  
**And** mismatched DOB or product-derived values are rejected.

**Given** a customer age exactly at the product minimum or maximum entry age  
**When** registration is validated  
**Then** that inclusive boundary is eligible  
**And** ages outside the range are rejected.

**Given** an inactive or missing product or an existing customer/product policy  
**When** validation runs  
**Then** registration is rejected with the API's appropriate not-found or conflict/business-rule response.

**Given** start date and policy term  
**When** dates are validated  
**Then** maturity is derived consistently  
**And** must occur after commencement.

**Given** any rejected request  
**When** validation completes  
**Then** no policy, installment, identifier, or recommendation-selection update is persisted.

**Technical Tasks:**
- Define or complete the registration request Record and Bean Validation.
- Implement service validation against principal/customer/product repositories.
- Use Java Time for inclusive age calculation.
- Validate date, value, duplicate, and product-active rules.
- Add focused boundary, tampering, duplicate, inactive, and no-persistence tests.

**Definition of Done:**
- Backend validation covers the registration rules independently of frontend checks.
- Focused tests pass.
- Invalid requests cause no persistence side effects.

### Story 5.2: Calculate Registration Dates and Total Payable

**Estimate:** 2–4 hours

**Requirements:** FR12, FR13, FR15, NFR3

**Description:** Add a deterministic domain calculator for policy maturity date, installment count, and total premium payable from the validated start date, term, payment frequency, and premium. Use Java Time and `BigDecimal`; do not accept client-calculated totals.

As a customer,
I want maturity dates and total premium payable calculated consistently from the selected product,
So that my registration summary is financially accurate.

**Acceptance Criteria:**

**Given** a valid policy start date and product term  
**When** maturity is calculated  
**Then** the result follows the product term consistently  
**And** is after the start date, including the assessment's term-end-date convention shown by supplied examples.

**Given** a supported premium frequency and positive premium  
**When** total payable is calculated  
**Then** the installment count is derived from term/frequency  
**And** total equals per-installment premium multiplied by that count using `BigDecimal` precision.

**Given** the supplied products  
**When** calculations run  
**Then** monthly 240-month × 1,250 yields 300,000; yearly 12-month × 18,000 yields 18,000; quarterly 120-month × 7,500 yields 300,000.

**Given** unsupported frequency, invalid term, or a nonpositive schedule result  
**When** calculations run  
**Then** registration is rejected as a business-rule/validation failure  
**And** no inconsistent total is persisted.

**Given** the client submits a total payable or maturity value  
**When** server processing runs  
**Then** those values are recomputed from validated source values  
**And** are never trusted from the client.

**Technical Tasks:**
- Implement a reusable calculator using `LocalDate`, frequency-to-period mapping, and `BigDecimal`.
- Use the assessment's term-end convention.
- Derive installment count.
- Test each supplied frequency/product, date boundaries, invalid frequency, and precision.

**Definition of Done:**
- The calculator produces deterministic dates, counts, and totals matching the supplied product examples.
- Focused tests pass.
- Financial calculations use no floating-point types.

### Story 5.3: Generate the Premium Installment Schedule

**Estimate:** 2–4 hours

**Requirements:** FR15, NFR3

**Description:** Generate in-memory installment records from the validated policy term and premium frequency before persistence. Set sequential installment numbers, due dates from the policy start date, one-month grace-period end dates, positive scheduled amounts, zero paid amounts, and initial `PENDING` status.

As a customer,
I want my registered policy to include an accurate sequential installment schedule,
So that I can see when each premium is due.

**Acceptance Criteria:**

**Given** a valid policy/product and calculated installment count  
**When** a schedule is generated  
**Then** installment numbers are sequential from 1 through the count.

**Given** monthly, quarterly, half-yearly, or yearly frequency  
**When** due dates are generated  
**Then** each due date advances by the corresponding frequency period from the policy start date.

**Given** each installment  
**When** its grace period is calculated  
**Then** the grace-period end date is one calendar month after its due date  
**And** is not before the due date.

**Given** a generated schedule  
**When** its values are checked  
**Then** every scheduled amount is positive  
**And** paid amount starts at zero  
**And** status starts at `PENDING`  
**And** scheduled amounts sum exactly to total premium payable.

**Given** an invalid term/frequency or inconsistent schedule  
**When** generation fails  
**Then** no partial schedule is returned for persistence.

**Technical Tasks:**
- Implement schedule generation using Java Time (`LocalDate`/`YearMonth` as appropriate) and `BigDecimal`.
- Derive per-installment due/grace dates and amounts.
- Test supported frequencies, term counts, month-end transitions, total reconciliation, and invalid inputs.

**Definition of Done:**
- Schedule output is sequential, positive, date-consistent, and reconciles exactly to the calculated total.
- Focused tests pass.

### Story 5.4: Persist Policy and Installments Atomically

**Estimate:** 2–4 hours

**Requirements:** FR14, FR15, FR16, NFR2, NFR4

**Description:** Implement the registration application service and `POST /api/policies/register` persistence path using the calculator/schedule from stories 5.2–5.3. Persist `customer_policy` and all `premium_installment` rows in one transaction, enforce uniqueness/FKs, and return the API-contract response only after commit.

As a customer,
I want my valid registration to create a policy and its complete installment schedule together,
So that I receive a policy identifier only when enrollment is safely persisted.

**Acceptance Criteria:**

**Given** a fully validated request  
**When** registration is submitted  
**Then** the service generates a unique policy identifier  
**And** persists the policy and all installments in one transaction.

**Given** a successful commit  
**When** the API responds  
**Then** it returns `201 Created` with identifier, policy name, start/maturity dates, total premium payable, installment count, and confirmation message.

**Given** duplicate customer/product registration or policy-number collision  
**When** persistence is attempted  
**Then** the request fails with the appropriate conflict  
**And** no duplicate policy/schedule is committed.

**Given** a database or schedule-persistence failure  
**When** the transaction fails  
**Then** policy and installment writes roll back  
**And** no success or identifier is returned  
**And** a safe server error is returned.

**Given** any response  
**When** it is serialized  
**Then** it contains Records/DTOs  
**And** no JPA entities.

**Technical Tasks:**
- Implement `@Transactional` registration orchestration.
- Add or complete only `premium_installment` entity/repository/migration work and the policy relationship needed; reuse the `customer_policy` mapping created for the dashboard.
- Enforce policy number and customer/product uniqueness plus installment-number uniqueness/FKs.
- Generate identifier and persist the schedule.
- Map `PolicyRegistrationResponse`.
- Add integration tests for commit, conflicts, and rollback.

**Definition of Done:**
- Policy and schedule persist atomically under database constraints.
- Success follows commit only.
- Focused integration tests pass.
- No claim-related tables are created.

### Story 5.5: Mark a Recommendation Selected Only After Registration Succeeds

**Estimate:** 2–4 hours

**Requirements:** FR11, FR16, NFR4, NFR9

**Description:** Extend the registration request with an optional `recommendationRequestId` carried from Epic 4. When present, verify that the request belongs to the authenticated customer and contains the submitted product; after successful policy/schedule persistence, set only that matching `ai_recommendation_item.selected_for_registration` to true within the same transaction. Available-product registrations omit the reference.

As a customer,
I want my chosen recommendation marked selected only after policy enrollment succeeds,
So that recommendation audit data never claims an abandoned or failed registration.

**Acceptance Criteria:**

**Given** a recommendation-originated registration  
**When** the request includes a valid request ID owned by the authenticated customer and matching the product  
**Then** successful policy registration sets exactly that recommendation item to true.

**Given** a registration originating from Available Policies with no recommendation request ID  
**When** registration succeeds  
**Then** no recommendation item is changed.

**Given** policy/schedule persistence fails or the user abandons registration  
**When** the flow ends  
**Then** the recommendation item remains false.

**Given** the supplied request ID is not owned by the customer or does not contain the selected product  
**When** registration is submitted  
**Then** the request is rejected  
**And** no policy, schedule, or selection update is committed.

**Given** a valid matching reference  
**When** registration commits  
**Then** the policy, schedule, and item-selection update are atomic.

**Technical Tasks:**
- Add optional `recommendationRequestId` to registration DTO/contract.
- Carry it from the recommendation route.
- Query the owned request/product item.
- Update selection only after validated registration inside the existing transaction.
- Add tests for matching, absent, mismatched, cross-customer, and rollback cases.

**Definition of Done:**
- The selected flag changes only on successful registration.
- Exact request/product ownership is verified.
- Contract documentation is updated.
- Focused transaction tests pass.

### Story 5.6: Submit Policy Registration from the Prefilled Form

**Estimate:** 2–4 hours

**Requirements:** FR12, FR13, FR16, FR28, FR29, UX-DR6, NFR6

**Description:** Complete the Epic 3 prefill view with the permitted start-date input, frontend required/value/date validation, and Axios submission to `POST /api/policies/register`. Submit product/customer-derived values from the prefill response, plus optional recommendation context; rely on backend revalidation and calculations.

As a customer,
I want to review the prefilled registration details and submit them,
So that a valid policy can be registered without re-entering product facts.

**Acceptance Criteria:**

**Given** a successful prefill response  
**When** the registration form renders  
**Then** customer and product fields are populated/read-only as specified  
**And** the start date defaults to today  
**And** calculated maturity/total payable are displayed from authoritative server values.

**Given** a missing/invalid field or invalid date/value  
**When** the customer submits  
**Then** inline validation is shown  
**And** the client does not claim that backend rules are satisfied.

**Given** valid prefill data  
**When** Register Policy is selected  
**Then** the client submits the contract fields and optional recommendation request context to the authenticated registration endpoint  
**And** does not calculate a financial total.

**Given** submission is pending  
**When** the request is processed  
**Then** duplicate submissions are prevented  
**And** a “Registering policy…” loading state appears.

**Given** the API returns `201 Created`  
**When** registration is confirmed  
**Then** the generated policy identifier and success confirmation are shown only after the backend commit.

**Given** validation, duplicate, eligibility, database, or transaction failure  
**When** the API rejects the request  
**Then** a safe error is shown  
**And** form values are retained  
**And** no policy identifier or success state is displayed.

**Technical Tasks:**
- Add form submit and frontend validation to the prefill view.
- Map DTO fields to the API request.
- Preserve optional recommendation request ID.
- Call the endpoint with Axios.
- Handle loading, success, and error responses.
- Test success, validation, duplicate, and server failure.

**Definition of Done:**
- Registration form submits the contract payload and displays success only on committed `201`.
- Focused UI tests pass.
- No client-calculated financial value is authoritative.

## Epic 6: Premium Payment Management

**Goal:** Customers can review obligations, make valid partial/full payments, understand late penalties, and receive accurate transactional results.
**FRs covered:** FR17–FR22

### Story 6.1: Retrieve Owned Policy and Installment Balances

**Estimate:** 2–4 hours

**Requirements:** FR17, FR18

**Description:** Implement authenticated `GET /api/premium/policies/{policyIdentifier}`. Verify ownership from the JWT principal; return policy summary and every installment with principal paid, remaining obligation, status, and whether it is selectable. Do not expose another customer's policy.

As a customer,
I want to retrieve my policy schedule and current balances,
So that I can decide which installments to pay.

**Acceptance Criteria:**

**Given** a policy owned by the authenticated customer  
**When** the endpoint is requested  
**Then** it returns `200 OK` with the nine policy summary fields  
**And** all installments with stable ID, number, scheduled amount, due date, grace end, status, and selectable flag.

**Given** a missing or non-owned policy  
**When** it is requested  
**Then** the API returns `404` or `403` respectively  
**And** does not disclose protected details.

**Given** installment payment history  
**When** totals are computed  
**Then** total premium paid counts premium principal only  
**And** remaining due includes outstanding principal plus assessed unpaid penalties.

**Given** an installment  
**When** its status/selectability is computed  
**Then** it is `PAID` only when its applicable obligation is fully paid  
**And** otherwise it is `OVERDUE` after its due date if any balance remains, including a partially paid balance  
**And** otherwise it is `PARTIALLY_PAID` if some amount is paid  
**And** otherwise it is `PENDING`.

**Given** an overdue installment with an outstanding balance  
**When** selectability is computed  
**Then** it remains selectable for payment.

**Given** all applicable installments are paid  
**When** the policy status is derived/updated  
**Then** it is `FULLY_PAID` only if every installment is paid.

**Technical Tasks:**
- Add owner-scoped policy lookup and payment-history aggregates.
- Define and map response Records, including each installment ID required by the payment request.
- Implement consistent status/selectability calculation.
- Use switch expressions or pattern matching for payment-status mapping.
- Use bounded schedule retrieval and DTO mapping.
- Test owner/non-owner, missing policy, installment ID mapping, boundary dates, partial/overdue/paid states, totals, and full-policy status.

**Definition of Done:**
- Lookup matches the API contract.
- Balances/statuses use persisted records and clarified rules.
- Focused tests pass.

### Story 6.2: Review Policy Details and Installment Schedule

**Estimate:** 2–4 hours

**Requirements:** FR17, FR18, FR28, FR29, UX-DR7, NFR6

**Description:** Build the React policy lookup and schedule view using Axios with `GET /api/premium/policies/{policyIdentifier}`. Render the nine policy summary fields and six schedule columns, including readable text status labels and backend-provided selectability.

As a customer,
I want to look up my policy and review all installments,
So that I can see what is paid, pending, partial, overdue, or selectable.

**Acceptance Criteria:**

**Given** a policy identifier is entered  
**When** Retrieve Policy is selected  
**Then** the page requests the authenticated API  
**And** shows policy identifier, customer name, policy name, term, start/maturity dates, total payable, total premium paid, and remaining amount.

**Given** the response contains installments  
**When** the schedule renders  
**Then** it shows installment number, premium amount, due date, grace-period end date, payment status, and selection eligibility for every installment  
**And** retains each stable installment ID for the payment request rather than using the display number as an identifier.

**Given** policy retrieval is pending  
**When** the request runs  
**Then** “Searching policy…” or a skeleton is shown  
**And** duplicate requests are prevented.

**Given** policy not found, unauthorized access, or API failure  
**When** the response is an error  
**Then** safe feedback is shown without protected details  
**And** the page offers retry where appropriate.

**Given** statuses are presented  
**When** the table renders them  
**Then** text labels accompany colors  
**And** only the backend's selectable installments can be selected in the later payment step.

**Technical Tasks:**
- Build the policy lookup form and summary/schedule components.
- Call the endpoint through Axios.
- Format dates and currency consistently.
- Render four statuses with text.
- Preserve `installmentId` as the key for selectable rows and later payment submission.
- Add tests for loading, populated schedule, and errors.

**Definition of Done:**
- The policy review UI displays all required fields/states.
- It respects server-provided ownership/selectability.
- Focused UI tests pass.

### Story 6.3: Validate and Allocate Payment Amounts Deterministically

**Estimate:** 2–4 hours

**Requirements:** FR19, FR20, FR21, NFR3

**Description:** Implement a pure payment-calculation/validation service for the clarified rules. Treat the request amount as total tendered, assess a one-time 10% fee on the first payment after grace based on principal then outstanding, allow partial fee payments, apply fee before principal, and allocate FIFO by installment number. This story calculates a plan only; persistence is in the next story.

As a customer,
I want my payment amount allocated predictably across selected installments and fees,
So that partial and multi-installment payments produce correct balances.

**Acceptance Criteria:**

**Given** a payment request  
**When** Bean/service validation runs  
**Then** policy ID, nonempty distinct installment IDs, positive total amount, payment method, ownership, and installment membership/state are checked  
**And** the server processing date is authoritative; clients cannot choose or backdate it.

**Given** the server processing date is on or before grace end  
**When** a plan is calculated  
**Then** no 10% late fee is assessed.

**Given** the first server-dated payment after grace for an installment  
**When** a plan is calculated  
**Then** one 10% penalty is assessed on that installment's principal outstanding before payment  
**And** later partial payments do not reassess it.

**Given** a tender smaller than the assessed penalty  
**When** allocation runs  
**Then** it is accepted as a partial penalty-only payment  
**And** no principal is reduced until the penalty is satisfied.

**Given** several selected installments  
**When** a valid total tender is allocated  
**Then** it applies to ascending installment numbers  
**And** penalty is applied before principal within each installment  
**And** each per-installment allocation is identified separately.

**Given** total tender exceeds the combined due for selected installments, or any installment is fully paid, not owned, or not part of the policy  
**When** the plan is validated  
**Then** the request is rejected without side effects.

**Given** resulting obligations  
**When** statuses and totals are calculated  
**Then** premium-paid totals exclude penalties  
**And** remaining due includes outstanding principal and assessed unpaid fees  
**And** overdue status follows the approved precedence  
**And** fully paid requires every installment obligation to be settled.

**Technical Tasks:**
- Implement a pure `BigDecimal` calculator with scale-2 `RoundingMode.HALF_UP`.
- Derive prior principal/penalty history with Stream API/Collectors and compute one-time fees.
- Allocate by installment number and penalty-first.
- Use `YearMonth` to represent/aggregate payment periods where payment records are grouped.
- Calculate status and total updates.
- Test grace boundary, first/repeat late payments, fee-only partial, FIFO, excess, invalid state, and precision.

**Definition of Done:**
- Calculation is deterministic and side-effect-free.
- All clarified edge cases are covered by focused tests.
- No AI or floating-point math is used.

### Story 6.4: Commit Per-Installment Payments Atomically

**Estimate:** 2–4 hours

**Requirements:** FR19, FR21, FR22, NFR3, NFR4

**Description:** Implement `POST /api/premium/payments` as one transaction around the validated plan. Since each `premium_payment` row refers to one installment and transaction references are unique, create one immutable payment row with a unique reference per installment allocation; return the full reference list. `amount_paid` stores allocated total cash and `penalty_amount` its penalty portion.

As a customer,
I want one payment request for selected installments to update all related records together,
So that a failure cannot leave balances or history partially changed.

**Acceptance Criteria:**

**Given** a valid payment plan  
**When** it is committed  
**Then** each per-installment allocation creates a unique transaction reference and immutable payment row  
**And** installment `paid_amount` and status update consistently.

**Given** a multi-installment request  
**When** persistence succeeds  
**Then** the response returns all unique transaction references, updated installments, total premium paid excluding penalties, remaining due including unpaid penalties, and policy status.

**Given** every applicable installment obligation is paid  
**When** the policy is updated  
**Then** `customer_policy.status` becomes `FULLY_PAID`  
**And** otherwise it is not marked fully paid.

**Given** any insert/update, uniqueness, concurrency, or database failure  
**When** the transaction fails  
**Then** all payment rows and balance/status changes roll back  
**And** no success response is returned.

**Given** payment history  
**When** it is persisted  
**Then** rows cannot be updated/deleted  
**And** each installment's cumulative paid amount remains within scheduled principal plus applicable assessed penalty.

**Technical Tasks:**
- Implement transactional payment orchestration.
- Add or complete only `premium_payment` repository/entity/migration work.
- Lock or otherwise protect selected installment balances against concurrent overpayment.
- Persist one row/reference per allocation.
- Update installment and policy fields.
- Update the API contract so `paymentDate` is server-generated and response returns all unique transaction references.
- Add integration tests for single/multi, unique refs, full-paid condition, concurrent/excess attempts, immutability, and rollback.

**Definition of Done:**
- Multi-installment payments persist against the seven-table schema with unique immutable rows.
- Totals and statuses remain coherent, with safe rollback.
- Focused integration tests pass.

### Story 6.5: Submit Payment and Review the Result

**Estimate:** 2–4 hours

**Requirements:** FR19, FR21, FR22, FR28, FR29, UX-DR7, NFR6

**Description:** Complete the Premium Payment React flow with selectable PENDING/PARTIALLY_PAID/OVERDUE installments, a positive total-tender amount and payment method, and Axios submission to `POST /api/premium/payments`. The server supplies the authoritative processing date; the client does not choose or backdate it.

As a customer,
I want to submit a total payment for one or more eligible installments and see the updated result,
So that I can keep my premium obligations current.

**Acceptance Criteria:**

**Given** a policy schedule is loaded  
**When** installment selection is shown  
**Then** only backend-selectable installments with outstanding balance can be checked  
**And** this includes `OVERDUE` installments.

**Given** no installment is selected, an invalid amount, or a missing payment method  
**When** the customer submits  
**Then** clear client validation is shown  
**And** no request is sent.

**Given** a valid total tender for one or multiple selected installments  
**When** payment is submitted  
**Then** the client sends the selected IDs, total amount including any penalty, policy identifier, and method  
**And** it does not supply a payment date.

**Given** the request is pending  
**When** it is processed  
**Then** inputs and submit are disabled  
**And** “Processing payment…” is shown to prevent duplicate submission.

**Given** a successful response  
**When** the page updates  
**Then** it displays all transaction references, penalty amount, updated installment statuses, total premium paid, remaining due, and policy status  
**And** refreshes the schedule.

**Given** excess payment, duplicate/invalid installment, ownership, or transaction failure  
**When** the API rejects the request  
**Then** a safe actionable error is shown  
**And** no local balance/status is optimistically committed.

**Technical Tasks:**
- Add installment selection and payment form.
- Validate amount, method, and selection.
- Send DTO through Axios without `paymentDate`.
- Handle the reference list and totals.
- Refresh data after commit.
- Test single/multi selection, loading, success, and API errors.

**Definition of Done:**
- Payment UI matches the clarified total-tender/server-date contract.
- It shows committed balances and all references.
- Focused UI tests pass.

## Epic 7: Policy Search

**Goal:** Authorized users can locate policies using only supported search combinations and review accurate, bounded results or a clear no-results state.
**FRs covered:** FR23–FR25

### Story 7.1: Search an Authorized Policy by Identifier

**Estimate:** 2–4 hours

**Requirements:** FR23, FR24, FR25, NFR1, NFR7

**Description:** Implement the first usable search slice for `GET /api/policies/search`: exact policy-identifier search, server-side customer/operations authorization, a bounded paginated DTO response, and the defined empty-result response. Later Epic 7 stories can add the other approved criteria without leaving this slice dependent on future work.

As an authenticated user,
I want to find a policy by its identifier within my authorized scope,
So that I can retrieve its current coverage and premium summary safely.

**Acceptance Criteria:**

**Given** a request with a valid JWT and policy identifier  
**When** a customer searches  
**Then** only a policy belonging to the authenticated customer can be returned  
**And** request parameters cannot change that identity.

**Given** an authenticated principal with explicit `OPERATIONS` authority  
**When** it searches by identifier  
**Then** results are limited to records that authority is allowed to access.

**Given** missing/invalid identity, malformed or blank identifier, or invalid page/size  
**When** the request is processed  
**Then** it returns the API contract's appropriate safe `401`/`400`/`403` response  
**And** reveals no unauthorized policy data.

**Given** a valid identifier and page/size  
**When** matches exist  
**Then** the response uses the contract's paginated `PolicySearchResponse`/`PolicySearchResultDto` fields, including policy/customer details, dates, total payable, payment status, total paid, and remaining premium  
**And** no JPA entity is exposed.

**Given** no authorized matching record  
**When** the search completes  
**Then** it returns `200` with empty `content` and correct page metadata.

**Given** page/size are omitted or supplied  
**When** results are returned  
**Then** omitted values default to page `0` and size `20`  
**And** size is limited to `100`  
**And** invalid or over-limit values return a validation error to keep retrieval bounded.

**Technical Tasks:**
- Add identifier-only criteria validation and `PolicySearchRequest`/response Records.
- Implement the authenticated search endpoint and enforce customer ownership versus explicit `OPERATIONS` authority server-side.
- Add an efficient paginated repository query and map results to DTOs with current policy/premium summary values.
- Add focused tests for customer isolation, operations access, invalid criteria/pagination, DTO fields, and no-results behavior.

**Definition Of Done:**
- Identifier search works end-to-end with bounded results and safe authorization behavior.
- Response matches the API contract and exposes no JPA entities or unauthorized data.
- Focused tests pass.

### Story 7.2: Add Name and Identifier-plus-DOB Search

**Estimate:** 2–4 hours

**Requirements:** FR23, FR24, FR25, NFR1, NFR7

**Description:** Extend the working policy search endpoint with the other two approved search combinations: case-insensitive customer-name substring matching anywhere in the name and exact policy-identifier plus date-of-birth matching. Keep the existing pagination defaults, result DTO, no-results behavior, and server-side authorization boundary.

As an authenticated user,
I want to search policies by customer name or by policy identifier and date of birth,
So that I can locate an authorized policy when I do not have its identifier alone.

**Acceptance Criteria:**

**Given** a nonblank customer name as the only search criterion  
**When** the request is valid  
**Then** matching is case-insensitive and matches the supplied substring anywhere in the name  
**And** results remain restricted to the authenticated customer or the explicit `OPERATIONS` authority's allowed scope.

**Given** a policy identifier and a DOB on or before today  
**When** both match the same policy/customer  
**Then** the policy is returned using the existing paginated result contract.

**Given** a future DOB, DOB without an identifier, or any unsupported combination (including name with another criterion)  
**When** submitted  
**Then** the API returns a safe validation error  
**And** does not run an unrestricted search.

**Given** valid name or identifier-plus-DOB criteria with no authorized matches  
**When** the query completes  
**Then** it returns `200` with empty `content` and correct page metadata.

**Given** any supported criterion  
**When** results are returned  
**Then** the existing DTO field set, bounded pagination, and authorization rules remain unchanged.

**Technical Tasks:**
- Extend the criteria validator for exactly the three contract-approved combinations.
- Add case-insensitive substring-name query and exact identifier-plus-DOB query with authority/customer scoping.
- Reuse the existing page bounds and response mapping.
- Add tests for all supported combinations, future/absent DOB, unsupported combinations, no results, and customer/operations isolation.

**Definition Of Done:**
- All three approved combinations work with the agreed name-match semantics.
- Unsupported and future-DOB searches are rejected safely.
- Focused tests pass without unbounded results or data exposure.

### Story 7.3: Index Search for Efficient Retrieval

**Estimate:** 2–4 hours

**Requirements:** FR25, NFR2, NFR7

**Description:** Support FR25 by adding the PostgreSQL trigram index needed for case-insensitive substring name searches, while relying on the existing unique policy-identifier index for exact identifier and identifier-plus-DOB lookups. Keep the assessment's seven logical tables unchanged.

As a customer or authorized operations user,
I want policy searches to use appropriate database indexes,
So that bounded searches remain efficient as records grow.

**Acceptance Criteria:**

**Given** the database migration/setup is applied  
**When** the schema is inspected  
**Then** `pg_trgm` is available  
**And** a GIN trigram index exists on normalized `customer.full_name` for the case-insensitive substring query.

**Given** identifier or identifier-plus-DOB search  
**When** the query executes  
**Then** it uses the existing unique policy-identifier index rather than creating a redundant index.

**Given** the migration is applied  
**When** the assessment schema is checked  
**Then** no logical tables are added or removed  
**And** the current seven-table model remains intact.

**Given** representative search data  
**When** the name-search query plan is checked  
**Then** the GIN index is eligible for the substring predicate  
**And** the query remains paginated/bounded  
**And** no unsupported latency target is introduced.

**Given** PostgreSQL cannot provide the required extension/index  
**When** setup runs  
**Then** it fails explicitly rather than silently leaving substring search unindexed.

**Technical Tasks:**
- Add migration/setup for PostgreSQL `pg_trgm` and GIN index `idx_customer_full_name_lower_trgm` on `lower(customer.full_name)` using `gin_trgm_ops`.
- Keep name-query normalization consistent with the indexed expression.
- Confirm identifier lookup uses the existing unique `policy_number` index; avoid redundant indexes.
- Add focused migration/query-plan checks and verify paginated search results remain correct.

**Definition Of Done:**
- Search indexes match the final supported search semantics and do not change the seven-table scope.
- Migrations and query tests pass against PostgreSQL; missing extension capability fails visibly.
- No unapproved performance threshold is assumed.

## Epic 8: Frontend Integration

**Goal:** Integrate the feature pages implemented in their respective epics into a coherent React application, provide shared authenticated navigation and policy search, and apply consistent accessibility, responsive behavior, and content presentation.
**FRs covered:** FR28–FR29; cross-feature integration for FR1, FR2, FR3, and FR23–FR25; UX-DR1 through UX-DR15
**Scope boundary:** Feature-specific pages remain with their domain stories in Epics 1–7. Epic 8 owns the shared shell, dashboard navigation integration, Policy Search UI, and cross-cutting UI standards; it does not rebuild feature pages.

### Story 8.1: Protect Routes and Build the Authenticated Shell

**Estimate:** 2–4 hours

**Requirements:** FR1, FR2, FR28, FR29, UX-DR2, NFR1, NFR5, NFR6

**Description:** Add the shared authenticated application shell and Axios behavior using Story 1.5's approved in-memory auth state. Protected page access, logout, session expiration, and global authorization/error handling must not expose customer data; backend remains authoritative for role and ownership enforcement.

As an authenticated user,
I want a protected application shell that keeps my session and navigation clear,
So that I can move between insurance features without exposing protected data.

**Acceptance Criteria:**

**Given** a user opens a protected route without in-memory authentication  
**When** the route guard runs  
**Then** the user is routed to Login  
**And** no protected page data is rendered.

**Given** an authenticated user navigates within the app  
**When** an API request is sent  
**Then** Axios adds the current bearer JWT to protected requests  
**And** does not add it to the public login request.

**Given** a protected request returns `401`  
**When** the response is handled  
**Then** auth state is cleared and the user is routed to Login with a session-expired message  
**And** no prior protected data remains visible.

**Given** a protected request returns `403`  
**When** the response is handled  
**Then** a safe authorization error is shown without treating the user as logged out  
**And** unauthorized data is not rendered.

**Given** the user selects Logout  
**When** logout completes  
**Then** in-memory auth state and protected page data are cleared  
**And** the user is routed to Login.

**Given** the authenticated shell renders  
**When** navigation is used  
**Then** the header identifies HealthDekho, the authenticated customer context, current page, and the specified feature navigation  
**And** keyboard focus and mobile navigation remain usable.

**Given** the page is fully reloaded under the approved memory-only token assumption  
**When** the protected route is revisited  
**Then** the user must authenticate again.

**Technical Tasks:**
- Add protected route/auth guard and shared authenticated header/navigation.
- Configure an Axios instance/interceptor to attach in-memory JWT and centralize safe `401`/`403` behavior.
- Implement logout and clear cached protected data on logout/session expiration.
- Make the shell responsive and keyboard accessible; preserve server-side authorization as the security boundary.
- Add focused tests for route guard, bearer header behavior, `401`, `403`, logout, and reload behavior.

**Definition Of Done:**
- Protected routes and API calls use the in-memory authenticated state consistently.
- Logout/expiry removes visible protected data and routes correctly.
- Shell and navigation meet the relevant UX accessibility/responsive requirements.
- Focused tests pass.

### Story 8.2: Connect Dashboard Navigation to Feature Journeys

**Estimate:** 2–4 hours

**Requirements:** FR3, FR28, FR29, UX-DR2, UX-DR3, NFR6

**Description:** Integrate the dashboard page from Epic 2 with the authenticated application routes and the feature journeys. The policy data table, API states, and ownership behavior remain implemented by Story 2.2; this story adds only cross-feature navigation and transfer of the selected policy identifier to Premium Payment.

As an authenticated customer,
I want dashboard actions to open the corresponding feature journeys,
So that I can continue from my coverage summary without re-entering identifiers.

**Acceptance Criteria:**

**Given** the Dashboard page from Story 2.2 is available  
**When** the authenticated shell renders  
**Then** Dashboard actions navigate to Available Policies, AI Recommendations, Premium Payment, and Policy Search.

**Given** a customer selects a policy payment action  
**When** navigation opens Premium Payment  
**Then** the selected policy identifier is carried to the payment lookup  
**And** no customer identity or financial amount is used as client authority.

**Given** a user opens a feature route from Dashboard  
**When** navigation completes  
**Then** the active route is reflected in the shared navigation  
**And** protected routes remain subject to Story 8.1's guard.

**Given** Dashboard contains no policies or its API is in an error state  
**When** the page renders  
**Then** the states from Story 2.2 remain intact  
**And** no unavailable policy action is presented.

**Technical Tasks:**
- Connect the existing Dashboard component to the shared authenticated route/navigation map.
- Wire the required feature links and the selected policy identifier handoff to Premium Payment.
- Preserve the API-driven data, loading, empty, and error states from Story 2.2.
- Add focused route and navigation tests, including no-policy behavior.

**Definition Of Done:**
- Dashboard navigation reaches all required feature journeys without rebuilding its data view.
- The selected policy identifier is passed to Premium Payment without client-side authority.
- Existing Dashboard API states remain unchanged and route tests pass.

### Story 8.3: Search Policies from the React Application

**Estimate:** 2–4 hours

**Requirements:** FR23, FR24, FR25, FR28, FR29, UX-DR8, NFR6, NFR7

**Description:** Implement the Policy Search page against `GET /api/policies/search`, with the three supported criteria combinations, the agreed case-insensitive substring name behavior, bounded pagination, and the 11-field results table. Premium Payment's lookup/schedule/payment UI is already covered by approved Epic 6 Stories 6.2 and 6.5; Epic 8 reuses it rather than building it twice. The policy-schedule API provides stable installment IDs for payment submission.

As an authenticated customer or authorized operations user,
I want to search policies using approved criteria and review paginated results,
So that I can locate policies within the records I am allowed to access.

**Acceptance Criteria:**

**Given** the page opens  
**When** it renders  
**Then** it shows Customer Name, Policy Identifier, Date of Birth, Search, and Clear/Reset controls.

**Given** the user submits a supported combination  
**When** search runs  
**Then** the client calls the authenticated search endpoint for exactly one of: identifier; name alone; identifier plus DOB  
**And** does not send an identity override.

**Given** a name is supplied  
**When** search runs  
**Then** the backend's case-insensitive substring-anywhere semantics are used  
**And** the frontend does not attempt to alter result scope.

**Given** a future DOB, DOB without identifier, or any unsupported combination  
**When** submit is attempted  
**Then** accessible validation appears  
**And** no request is sent.

**Given** a valid search  
**When** the request is pending  
**Then** the button shows "Searching..."  
**And** repeat submissions are disabled  
**And** previous results are not misrepresented as current.

**Given** results are returned  
**When** the table renders  
**Then** it displays all eleven fields: Policy Identifier, Customer Name, Date of Birth, Policy Name, Policy Type, Policy Start Date, Policy Maturity Date, Total Premium Payable, Premium Payment Status, Total Premium Paid, and Remaining Premium.

**Given** pagination controls are used  
**When** a page is requested  
**Then** page defaults to `0`, size to `20`, size cannot exceed `100`  
**And** response metadata drives the controls.

**Given** no results, a recoverable API failure, or authorization failure  
**When** the response is handled  
**Then** the page shows an informational no-results state or safe retryable/authorization message without exposing unauthorized data  
**And** Clear resets criteria and results.

**Technical Tasks:**
- Implement the Policy Search form and 11-field responsive result table with React Hooks.
- Integrate the authenticated Axios query with supported criteria and agreed pagination bounds.
- Add client validation matching supported combinations and future-DOB rules; keep backend validation/authorization authoritative.
- Implement loading, no-results, safe error/retry, pagination, and clear/reset states.
- Add focused UI tests for all supported/unsupported combinations, table fields, pagination, no results, errors, and clear/reset.

**Definition Of Done:**
- The page supports all three combinations and matches the API response shape.
- Results remain within the backend-enforced customer/operations authorization scope.
- All eleven fields, bounded pagination, and required states are accessible and responsive.
- Focused tests pass.

### Story 8.4: Standardize Accessible Forms and Feedback

**Estimate:** 2–4 hours

**Requirements:** FR28, FR29, UX-DR9, UX-DR11, UX-DR12, NFR6

**Description:** Apply the UX specification's shared form, table-status, and feedback patterns across the React journeys, reusing existing components where possible. Include the Premium Payment page built in Epic 6 rather than duplicating its workflow.

As a customer,
I want consistent, accessible validation and feedback on every page,
So that I can understand errors and complete actions without losing my work.

**Acceptance Criteria:**

**Given** a form is rendered on Login, recommendation, registration, payment, or search  
**When** it is used  
**Then** labels remain visible  
**And** required fields are identified  
**And** inline errors are programmatically associated  
**And** input is retained after recoverable failures.

**Given** a request is pending  
**When** the page is processing it  
**Then** duplicate submissions are disabled  
**And** the relevant loading indicator/action label is shown.

**Given** success, validation, API, database, or authorization feedback is displayed  
**When** it is announced  
**Then** copy is safe and clear  
**And** alerts use accessible live regions  
**And** no protected details, stack traces, SQL, passwords, or JWTs are exposed.

**Given** a table or status is rendered on any page  
**When** it is read with keyboard/screen-reader navigation  
**Then** semantic headers are present  
**And** focus is visible/logical  
**And** status is conveyed with text as well as color.

**Given** a shared state component is needed  
**When** it is used  
**Then** loading, empty, retryable error, and success states remain distinct  
**And** failures are not disguised as success.

**Technical Tasks:**
- Reuse or add shared accessible form-field/inline-error, notification, loading/empty, and retry patterns where they reduce duplication.
- Apply semantic table headers, visible keyboard focus, and text status labels across page tables and the Epic 6 payment UI.
- Ensure alerts are announced through appropriate live regions and backend field errors are mapped without dropping user input.
- Add focused component/accessibility tests for labels, errors, announcements, status text, and loading/duplicate-submit behavior.

**Definition Of Done:**
- UX-DR9, UX-DR11, and the shared accessibility floor of UX-DR12 are consistently met across the seven journeys.
- Errors are safe, distinguishable from empty/success states, and preserve recoverable input.
- Focused tests pass; no unrelated UI abstraction is introduced.

### Story 8.5: Make Insurance Pages Responsive

**Estimate:** 2–4 hours

**Requirements:** FR28, FR29, UX-DR10, UX-DR13, NFR6

**Description:** Bring the integrated React journeys into conformance with the UX specification's desktop, tablet, and mobile layouts, including the Premium Payment page already built in Epic 6. Keep required fields visible at all widths and use Bootstrap's responsive layout patterns.

As a customer,
I want insurance pages and tables to remain usable on desktop, tablet, and mobile,
So that I can complete tasks without losing required information or controls.

**Acceptance Criteria:**

**Given** any required page is viewed at desktop width  
**When** it renders  
**Then** navigation and content are clear  
**And** required table fields are visible in the full table layout.

**Given** pages are viewed at tablet width  
**When** they render  
**Then** navigation/layout adapts without obscuring controls or data.

**Given** pages are viewed at mobile width  
**When** they render  
**Then** layouts use one column and collapsible accessible navigation  
**And** tables use labeled cards or horizontal scrolling without hiding required values.

**Given** a table or action is used on a touch device  
**When** it is operated  
**Then** touch targets are usable  
**And** no required action is overlapped or unreachable.

**Given** any page changes viewport  
**When** content reflows  
**Then** there is no unintended page-level horizontal overflow  
**And** form/error/loading/success content remains readable.

**Given** premium schedule or registration is displayed  
**When** the layout adapts  
**Then** the policy summary remains before the schedule  
**And** registration customer/product sections remain clearly grouped.

**Technical Tasks:**
- Apply Bootstrap responsive grid/navigation patterns to all seven pages, including the Epic 6 Premium Payment UI.
- Implement labeled responsive table cards or contained horizontal scrolling while preserving every required field/header.
- Verify form controls and primary actions remain visible, touch-friendly, and keyboard operable.
- Add focused responsive UI checks at the project's desktop, tablet, and mobile breakpoints.

**Definition Of Done:**
- UX-DR10 responsive table behavior and UX-DR13 are satisfied across all seven journeys.
- Required data and actions remain available at desktop, tablet, and mobile sizes without unintended overflow.
- Focused responsive checks pass.

### Story 8.6: Standardize Content and Financial Formatting

**Estimate:** 2–4 hours

**Requirements:** FR28, FR29, UX-DR14, UX-DR15, NFR6

**Description:** Apply consistent presentation and neutral operational language across the seven journeys, including the Epic 6 Premium Payment UI. Display values supplied by the backend accurately; formatting must not become an alternative source of financial or eligibility decisions.

As a customer,
I want dates, money, statuses, and messages to be consistent and clear,
So that I can understand my policies and actions without misleading presentation.

**Acceptance Criteria:**

**Given** dates or monetary values appear on any page  
**When** they are formatted  
**Then** the same application format is used consistently  
**And** monetary precision is preserved to two decimals without client-side recalculation or currency conversion.

**Given** a long policy name, customer name, recommendation reason, or transaction reference appears  
**When** it exceeds available space  
**Then** it wraps or truncates accessibly with the full value still available to the user.

**Given** policy or payment status is displayed  
**When** it is rendered  
**Then** the text label remains visible  
**And** is not replaced by color alone.

**Given** AI recommendation copy appears  
**When** guidance is presented  
**Then** it is described as advisory and not guaranteed.

**Given** any error or success copy appears  
**When** a customer reads it  
**Then** language is direct, neutral, and operational  
**And** does not imply claims are approved or imply an uncommitted registration/payment succeeded.

**Technical Tasks:**
- Add/reuse shared date and monetary formatters that preserve backend values and the defined precision.
- Apply accessible wrapping/truncation behavior to long names, reasons, and transaction references.
- Review page copy/status labels for consistent HealthDekho terminology, advisory AI language, and no claim-approval implication.
- Add focused formatter/component checks for dates, two-decimal values, long text, and status text.

**Definition Of Done:**
- UX-DR14 and UX-DR15 are applied across all seven journeys, including Premium Payment.
- Monetary displays preserve backend precision and do not calculate business values in the browser.
- Long text remains accessible and statuses remain understandable without color.
- Focused tests pass.

## Epic 9: Testing & Hardening

**Goal:** The integrated system demonstrates the required Java 21 and architecture patterns and is verified and hardened for security, integrity, transactional reliability, error handling, performance, maintainability, auditability, and AI safety.
**FRs covered:** FR26–FR27; cross-cutting verification of NFR1 through NFR9 and technical constraints

### Story 9.1: Verify JWT and Data-Access Boundaries

**Estimate:** 2–4 hours

**Requirements:** FR1, FR2, NFR1, NFR5

**Description:** Add cross-feature Spring integration tests for protected API authentication, customer ownership, and the explicit `OPERATIONS` search authority. These tests complement feature-level tests by checking the security boundary across the integrated API.

As a customer,
I want every protected API to enforce my authenticated identity,
So that another customer cannot view or change my insurance data.

**Acceptance Criteria:**

**Given** a protected API request has no token, an invalid token, or an expired token  
**When** it is processed  
**Then** the API returns `401`  
**And** no protected response data.

**Given** a customer token  
**When** that customer attempts to access another customer's policy, recommendation, registration, or payment data  
**Then** the endpoint applies its contract-defined `403`/`404` behavior  
**And** reveals no other-customer data.

**Given** a customer submits a search criterion matching another customer's policy  
**When** search completes  
**Then** only the authenticated customer's results are returned.

**Given** a principal without `OPERATIONS` authority  
**When** it attempts broader policy search  
**Then** access is denied safely; **given** explicit `OPERATIONS` authority  
**Then** results remain within its allowed scope.

**Given** request data includes a customer identity override  
**When** an operation is performed  
**Then** server-side principal identity remains authoritative  
**And** cannot be changed by the request.

**Given** authorization fails  
**When** the response is generated  
**Then** it uses the safe API error contract  
**And** exposes no JPA entity or protected field.

**Technical Tasks:**
- Add reusable integration-test fixtures for customer and `OPERATIONS` principals/tokens.
- Exercise missing/invalid/expired JWT cases across protected endpoint groups.
- Exercise cross-customer ownership and search-scope cases, including request identity spoofing.
- Assert safe status/error shapes and absence of protected response data.

**Definition Of Done:**
- Authentication, customer isolation, and operations-search boundary have focused integration coverage.
- Tests pass against Spring Security and do not rely solely on UI route guards.
- Failures expose no protected customer data or JPA entities.

### Story 9.2: Verify PostgreSQL Schema Integrity

**Estimate:** 2–4 hours

**Requirements:** FR27, NFR2, NFR3

**Description:** Add database-level verification that the implemented schema and migrations preserve the assessment's exactly seven logical tables and required key, check, type, and index constraints. Claim-management tables remain outside current scope.

As a system owner,
I want database constraints verified against the assessment,
So that invalid or structurally incompatible insurance data cannot be persisted silently.

**Acceptance Criteria:**

**Given** migrations are applied to a clean PostgreSQL test database  
**When** schema verification runs  
**Then** exactly the seven in-scope tables exist: `customer`, `insurance_product`, `customer_policy`, `premium_installment`, `premium_payment`, `ai_recommendation_request`, and `ai_recommendation_item`  
**And** no claim tables are added.

**Given** schema metadata is inspected  
**When** constraints are verified  
**Then** primary keys, documented foreign keys, uniqueness rules, and check constraints for DOB, positive product/coverage/term values, consistent dates, positive installments/payments, valid payment status, and nonnegative paid/penalty amounts are present.

**Given** financial/date/audit columns are inspected  
**When** their database types are verified  
**Then** financial values use `NUMERIC(19,2)`  
**And** dates use `DATE`  
**And** audit timestamps use `TIMESTAMP WITH TIME ZONE` as specified.

**Given** required indexes are inspected  
**When** schema verification runs  
**Then** documented dashboard, product, payment-history, AI-audit, policy-identifier, and policy-search indexes are present  
**And** include the approved name-search trigram index.

**Given** invalid data violates a database constraint  
**When** persistence is attempted  
**Then** PostgreSQL rejects it  
**And** the test observes no invalid row.

**Technical Tasks:**
- Add PostgreSQL integration assertions against the clean migrated schema/catalog.
- Verify exact table scope, keys, unique/check constraints, column types, and required indexes.
- Add focused negative persistence tests for representative DOB, financial, date, and status constraints.
- Keep tests aligned with the assessment schema; do not create test-only tables in the product schema.

**Definition Of Done:**
- The seven-table scope and required relational constraints/types/indexes are verified on PostgreSQL.
- Invalid data is rejected at the database boundary.
- Focused integration tests pass without adding claim tables or changing schema scope.

### Story 9.3: Verify Transactional Policy Registration

**Estimate:** 2–4 hours

**Requirements:** FR13, FR14, FR15, FR16, NFR2, NFR4

**Description:** Add PostgreSQL-backed integration coverage for the full registration transaction: policy creation, sequential installment schedule, and optional recommendation-item selection. Confirm the whole operation commits or rolls back as one unit.

As a customer,
I want registration to either persist completely or not at all,
So that I never receive a policy confirmation for incomplete coverage data.

**Acceptance Criteria:**

**Given** a valid registration  
**When** the API returns `201`  
**Then** the policy and its complete sequential installment schedule are committed  
**And** the response reflects committed values.

**Given** an injected/real persistence failure during schedule creation  
**When** registration fails  
**Then** the policy and all generated installments are rolled back  
**And** no success identifier/confirmation is returned.

**Given** a recommendation-originated registration  
**When** policy, schedule, and item-selection update succeed  
**Then** the matching item becomes selected in the same transaction.

**Given** recommendation-originated registration fails or is duplicate/ineligible  
**When** the transaction rolls back  
**Then** no partial policy/schedule exists  
**And** `selected_for_registration` remains false.

**Given** duplicate registration or policy-identifier/constraint conflict  
**When** persistence fails  
**Then** a safe contract error is returned without partial data.

**Technical Tasks:**
- Add PostgreSQL integration tests around `POST /api/policies/register` and `@Transactional` service behavior.
- Verify atomic creation of `customer_policy`, sequential `premium_installment` rows, and optional recommendation selection.
- Force schedule/persistence failure in a controlled test and assert rollback of all affected rows.
- Assert success identifiers are returned only after commit and failures use safe HTTP errors.

**Definition Of Done:**
- Registration, schedule, and optional recommendation selection are proven atomic against PostgreSQL.
- Failure injection leaves no partial rows or selected recommendation state.
- Focused integration tests pass.

### Story 9.4: Verify Transactional Payment Processing

**Estimate:** 2–4 hours

**Requirements:** FR19, FR20, FR21, FR22, NFR3, NFR4

**Description:** Add PostgreSQL-backed integration coverage for payment persistence and concurrency. Verify payment-history rows, installment updates, policy totals/status, and transaction references commit atomically, including multi-installment requests.

As a customer,
I want a payment request to commit completely or roll back,
So that balances and immutable payment history never disagree.

**Acceptance Criteria:**

**Given** a valid payment for one installment  
**When** processing succeeds  
**Then** the payment row, installment state, and policy totals are committed together with a unique transaction reference.

**Given** a valid payment spanning multiple installments  
**When** processing succeeds  
**Then** one immutable payment row/reference is created per allocation  
**And** all references are returned  
**And** all installments/policy totals update atomically.

**Given** persistence fails after one or more allocations are written  
**When** the transaction fails  
**Then** every payment row and balance/status update from that request is rolled back  
**And** no success-shaped response is returned.

**Given** concurrent or repeated requests compete for the same outstanding balance  
**When** both are processed  
**Then** persisted totals never exceed applicable obligations  
**And** the rejected request returns a safe conflict/validation error.

**Given** an existing payment-history row  
**When** update/delete is attempted through application persistence operations  
**Then** immutable history cannot be changed or removed.

**Given** a payment request  
**When** processing date is assigned  
**Then** it is server-authoritative  
**And** the client cannot backdate or choose it.

**Technical Tasks:**
- Add PostgreSQL integration tests for single/multi-allocation commit and unique references.
- Inject a failure after partial persistence and assert complete transaction rollback.
- Exercise concurrent/repeated payment requests against shared outstanding balances.
- Verify payment rows are append-only and server-date behavior matches the updated API contract.

**Definition Of Done:**
- Payment history, installment updates, and policy totals are proven atomic and coherent under PostgreSQL.
- Concurrency and failure tests show no overpayment or partial success.
- Focused integration tests pass.

### Story 9.5: Verify Premium Calculation and Status Rules

**Estimate:** 2–4 hours

**Requirements:** FR15, FR18, FR20, FR21, NFR3

**Description:** Add regression coverage for the clarified premium rules through the calculation and persistence boundary. Verify penalty timing, one-time assessment, allocation order, cumulative amounts, and status/balance precedence without introducing a new table or client-supplied payment date.

As a customer,
I want premium balances and statuses to reflect the exact payment rules,
So that I can trust the amount due and the effect of every payment.

**Acceptance Criteria:**

**Given** a payment is processed on or before the grace-period end  
**When** its penalty is computed  
**Then** the grace period waives the penalty; after the grace-period end, a 10% penalty is assessed only once on principal outstanding before the first server-dated post-grace payment and rounded to two decimals with `RoundingMode.HALF_UP`.

**Given** a post-grace tender smaller than the assessed penalty  
**When** it is allocated  
**Then** it may pay penalty only  
**And** does not reduce principal until penalty is satisfied  
**And** later payments do not reassess the penalty.

**Given** a payment covers multiple installments  
**When** the amount is allocated  
**Then** allocation is FIFO by ascending installment number  
**And** penalty is applied before principal within each installment.

**Given** a payment is persisted  
**When** amount fields are checked  
**Then** `premium_payment.amount_paid` is total cash allocated to that installment  
**And** `penalty_amount` is the penalty portion  
**And** `premium_installment.paid_amount` is cumulative total cash applied.

**Given** policy totals are calculated  
**When** they are returned  
**Then** total premium paid excludes penalties  
**And** remaining due includes outstanding principal plus assessed unpaid penalties.

**Given** an installment has outstanding obligations  
**When** status is derived  
**Then** precedence is `PAID` when settled; else `OVERDUE` after due date, including partial balances; else `PARTIALLY_PAID` if some payment exists; else `PENDING`.

**Given** installments have mixed payment states  
**When** policy status is derived  
**Then** `FULLY_PAID` is set only when all applicable installment obligations are settled.

**Given** payment processing is invoked  
**When** its date is determined  
**Then** the server date is authoritative  
**And** no client-supplied date can backdate assessment.

**Technical Tasks:**
- Add focused regression cases for due/grace boundaries, one-time 10% penalty, half-up rounding, partial penalty-only payment, and repeated post-grace payments.
- Verify FIFO multi-installment allocation and persisted principal/penalty accounting.
- Assert total-paid, remaining-due, installment-status, and policy-status precedence from persisted payment history.
- Use existing schema/payment-history derivation; do not add a penalty-assessment table or client-controlled payment date.

**Definition Of Done:**
- All clarified penalty, allocation, balance, and status rules have executable regression coverage.
- Money remains `BigDecimal`/scale-2 deterministic and dates remain server-authoritative.
- Focused calculation/integration tests pass.

### Story 9.6: Verify AI Recommendation Safety and Auditability

**Estimate:** 2–4 hours

**Requirements:** FR6, FR7, FR8, FR9, FR10, FR11, NFR9

**Description:** Add deterministic integration tests using a stubbed Spring AI model to verify recommendations remain restricted to eligible active database products, persistence contains audit metadata, and AI/provider failures never create success-shaped unvalidated results.

As a customer and authorized reviewer,
I want recommendations to be safe and traceable,
So that AI guidance is advisory, database-grounded, and auditable.

**Acceptance Criteria:**

**Given** eligible active products and existing customer policies  
**When** a stubbed model returns valid recommendations  
**Then** only active database products not already registered are returned  
**And** product facts are enriched from PostgreSQL rather than trusted from model output.

**Given** the model returns unknown, inactive, already-registered, duplicate, or malformed products  
**When** post-validation runs  
**Then** invalid items are rejected/filtered per the API contract  
**And** are never presented or persisted as eligible results.

**Given** there are no eligible products  
**When** a valid request is processed  
**Then** the auditable request is persisted with zero items  
**And** the model is not called.

**Given** a valid recommendation interaction is persisted  
**When** audit records are inspected  
**Then** request/customer/preferences/age/model name/version/prompt version/timestamp and item/request/product/rank/reason/suitability fields are present  
**And** `selected_for_registration=false` until successful registration.

**Given** provider failure, invalid output, or persistence failure  
**When** the API responds  
**Then** it uses the defined safe error  
**And** never reports unpersisted or unvalidated results as successful.

**Given** recommendation results are used for registration  
**When** the customer cancels or registration fails  
**Then** selection remains false; successful registration updates only the matching item through the existing transaction.

**Given** recommendation tests run  
**When** product eligibility or financial values are asserted  
**Then** those decisions are deterministic service/database rules  
**And** are not delegated to AI.

**Technical Tasks:**
- Add a deterministic fake/stub model for valid, invalid, duplicate, malformed, empty-context, and failure cases.
- Assert allowlist post-validation and DB enrichment for product facts.
- Verify request/item audit metadata, empty request behavior, constraints, and no partial persistence.
- Assert safe provider/persistence errors and selected-item transitions across registration success/failure.

**Definition Of Done:**
- NFR8/NFR9 safety and audit behavior has integration coverage without live provider dependence.
- No model output can expand the eligible product set or make deterministic decisions.
- Focused tests pass and preserve exactly seven in-scope tables.

### Story 9.7: Verify Safe API Errors and Structured Logging

**Estimate:** 2–4 hours

**Requirements:** FR27, NFR1, NFR5, NFR8

**Description:** Verify the common error contract and structured logging across validation, authentication/authorization, business-rule, database, and AI-provider failures. The API contract includes `traceId` in every error example and defines `503` for temporary service unavailability, aligning it with the architecture.

As a customer and support operator,
I want failures to be understandable and traceable without exposing secrets,
So that customers can recover safely and support can diagnose issues.

**Acceptance Criteria:**

**Given** validation, authentication, authorization, missing-record, duplicate/business-rule, database, or AI-provider failures  
**When** the API responds  
**Then** it uses the appropriate documented HTTP status and common error fields: timestamp, status, code, safe message, path, `traceId`, and optional field errors.

**Given** a failure response is returned  
**When** its body is inspected  
**Then** SQL, stack traces, passwords/hashes, JWTs, provider secrets, and JPA entities are absent.

**Given** an API error includes `traceId`  
**When** corresponding structured logs are queried  
**Then** the same trace identifier links the request and its failure event.

**Given** a failure is logged  
**When** structured fields are inspected  
**Then** logs contain appropriate timestamp/severity/environment/actor-or-safe-identifier/operation/status/error-code context  
**And** contain no credentials, raw JWT, full payment credentials, or AI secrets.

**Given** recoverable failures occur in React  
**When** they are displayed  
**Then** safe actionable feedback is shown without converting failure into a success/empty state  
**And** recoverable inputs are not discarded.

**Technical Tasks:**
- Add API integration tests for documented error statuses and the common response shape, including `traceId` and `503`.
- Add log-capture/redaction tests for login, protected API, payment, and AI-provider failure paths.
- Verify request trace IDs correlate response errors and structured logs.
- Verify React mapping of common field/global errors preserves input and displays safe feedback.

**Definition Of Done:**
- API error responses and logs meet the updated API/architecture contract.
- Sensitive values are absent from response bodies and structured logs.
- Focused backend and UI error-state tests pass.

### Story 9.8: Verify Search Performance and Bounded Retrieval

**Estimate:** 2–4 hours

**Requirements:** FR23, FR24, FR25, NFR7

**Description:** Verify the indexed Spring Data JPA search paths and bounded retrieval on PostgreSQL, including policy identifier, name substring, and identifier-plus-DOB criteria. Check query behavior without inventing a latency target absent from the source requirements.

As a system owner,
I want search and list endpoints to remain indexed and bounded,
So that growth in customer and policy records does not cause unbounded retrieval or inefficient queries.

**Acceptance Criteria:**

**Given** representative policy/customer data  
**When** each supported policy-search combination executes  
**Then** results and pagination metadata are correct  
**And** each request is bounded to the configured page size (default 20, maximum 100).

**Given** the identifier criterion is used  
**When** the query plan is inspected  
**Then** the existing unique policy-identifier index is available  
**And** name substring queries can use the `pg_trgm` GIN index.

**Given** search or available-product results are paginated  
**When** a page is requested  
**Then** no endpoint returns the full unbounded result set  
**And** page/size validation is enforced.

**Given** representative data and query plans  
**When** retrieval is evaluated  
**Then** no avoidable N+1/entity-graph exposure or full-table materialization is introduced  
**And** no unsupported latency threshold is assumed.

**Given** results are serialized  
**When** the response is produced  
**Then** it uses DTOs  
**And** contains only the caller's authorized rows.

**Technical Tasks:**
- Add PostgreSQL query-plan and bounded-page integration checks for supported search criteria and product listing.
- Verify exact identifier and trigram index eligibility using representative data/statistics.
- Check query counts for avoidable N+1 behavior and ensure DTO projections/mapping do not materialize unbounded entities.
- Assert pagination validation, metadata, DTO serialization, and authorization scope.

**Definition Of Done:**
- Search performance and bounded retrieval requirements have repeatable PostgreSQL verification.
- Required indexes remain usable without adding latency goals not defined by the requirements.
- Focused integration tests pass and no entity graph is exposed.

### Story 9.9: Verify Java 21 and Layered Architecture Compliance

**Estimate:** 2–4 hours

**Requirements:** FR26, FR27, NFR8

**Description:** Add a focused compliance check that the integrated application builds with Java 21 and Spring Boot 3.5.7 and demonstrates the required Java 21 idioms and architecture boundaries in the features that need them, without adding artificial usage.

As a maintainer and assessment reviewer,
I want the required runtime, language features, and architecture boundaries to be verifiable,
So that the system remains compatible, understandable, and aligned with its technical constraints.

**Acceptance Criteria:**

**Given** the backend build runs  
**When** compilation/tests execute  
**Then** the project targets Java 21 and Spring Boot 3.5.7.

**Given** API boundaries are inspected/tested  
**When** request and response data is mapped  
**Then** applicable DTOs use Records  
**And** JPA entities are never exposed directly.

**Given** date, lookup, collection, and payment logic is inspected/tested  
**When** applicable features run  
**Then** they use `LocalDate`/Java Time, `Optional` repository lookups, Stream API/Collectors and appropriate collection operations, `YearMonth` for premium periods, `BigDecimal` for money, and switch expressions or pattern matching for status handling.

**Given** Java pattern matching is applicable to type checks  
**When** such checks are implemented  
**Then** Java 21 pattern matching with `instanceof` is used where it improves the required code rather than inserted artificially.

**Given** controllers, services, repositories, entities/DTOs, and AI integration are inspected  
**When** dependency boundaries are verified  
**Then** controllers delegate  
**And** business logic remains in services  
**And** AI calls use the integration layer.

**Given** registration and payment services are inspected/tested  
**When** state changes execute  
**Then** transaction boundaries are present at the service operations  
**And** environment-specific configuration is externalized.

**Technical Tasks:**
- Add/verify build checks for Java 21 and Spring Boot 3.5.7.
- Add lightweight architecture tests or focused verification for DTO/entity boundaries, layering, service-owned logic, AI adapter use, and transaction annotations.
- Verify Records, `LocalDate`, `Optional`, streams/collectors, applicable `instanceof` patterns, `YearMonth`, `BigDecimal`, and switch-based status logic in their relevant modules.
- Confirm environment-specific database/security/JWT/AI configuration is not hard-coded.

**Definition Of Done:**
- FR26–FR27 and NFR7 expectations are demonstrably satisfied without contrived constructs.
- Build and focused architecture checks pass under Java 21/Spring Boot 3.5.7.
- No JPA entity crosses the REST boundary or business logic moves into controllers.

### Story 9.10: Verify Assessment Sample Data

**Estimate:** 2–4 hours

**Requirements:** FR27, NFR2

**Description:** Verify that the assessment seed data initializes a clean PostgreSQL schema with the supplied sample record counts and valid test credentials, without adding out-of-scope tables or allowing demo data to become production data.

As an assessment reviewer,
I want the supplied sample data to be reproducible and valid,
So that required scenarios can be demonstrated consistently against the approved schema.

**Acceptance Criteria:**

**Given** schema and seed scripts are applied to a clean test database  
**When** initialization completes  
**Then** the database contains exactly 3 customers, 3 products, 2 policies, 4 installments, 3 payments, 2 AI recommendation requests, and 3 AI recommendation items.

**Given** seeded rows are inspected  
**When** relationships and unique values are checked  
**Then** sample primary/foreign keys and documented constraints are valid  
**And** no claim tables or extra logical tables are introduced.

**Given** customer sample records are initialized  
**When** authentication is tested  
**Then** each password is a valid BCrypt hash (not a plaintext or placeholder)  
**And** the configured test credential works through Spring Security.

**Given** demo/test data is loaded  
**When** production configuration is evaluated  
**Then** sample records and test credentials are not enabled as production customer data.

**Technical Tasks:**
- Add a clean-database initialization test for `schema.sql`/`data.sql` or the project's equivalent migration/seed mechanism.
- Assert exact assessment row counts, sample relationships, unique values, and valid BCrypt authentication.
- Verify no placeholder password or claim-table seed remains.
- Restrict seed data to an explicit development/test profile or otherwise prevent production initialization.

**Definition Of Done:**
- Assessment sample-data counts and relationships are reproducible and verified.
- Password hashes are valid BCrypt values and test-only credentials are not enabled in production.
- Focused PostgreSQL initialization tests pass while preserving the exact seven-table scope.

### Story 9.11: Test the Customer Discovery-to-Registration Journey

**Estimate:** 2–4 hours

**Requirements:** FR4, FR5, FR12, FR13, FR14, FR15, FR16, FR28, FR29, UX-DR3, UX-DR4, UX-DR6, NFR4

**Description:** Add an end-to-end browser/API test for the primary customer onboarding path, using the test database and existing test runner: authenticate, review the dashboard, discover an eligible product, register it, and confirm the persisted policy appears on the dashboard.

As a customer,
I want discovery and registration to work as one connected journey,
So that selecting a valid product results in a complete policy I can see in my account.

**Acceptance Criteria:**

**Given** a valid test customer and eligible active product  
**When** the customer signs in  
**Then** the login flow reaches the authenticated Dashboard  
**And** displays only that customer's policies.

**Given** the customer opens Available Policies  
**When** eligible products load  
**Then** active products already registered by the customer are excluded  
**And** the eligible product can open prefilled registration.

**Given** the customer reviews the prefilled details and registers  
**When** the server commits the policy and schedule  
**Then** the UI displays the returned policy identifier and registration confirmation.

**Given** registration succeeds  
**When** the customer returns to Dashboard  
**Then** the new policy appears with server-persisted values  
**And** is no longer listed as available.

**Given** registration fails validation or persistence  
**When** the workflow ends  
**Then** no success identifier is shown  
**And** no partial policy/schedule is visible.

**Given** the test journey runs  
**When** state is isolated/reset  
**Then** it uses only test data  
**And** does not rely on a live external provider.

**Technical Tasks:**
- Add an end-to-end scenario using the existing browser/API test runner and a clean test fixture.
- Drive login, dashboard, product discovery, prefill, registration, and dashboard refresh through user-visible controls.
- Assert backend persistence/result consistency and duplicate product exclusion after commit.
- Add a failure-path assertion for no success UI or partial persisted data.

**Definition Of Done:**
- The customer login-to-registration journey is repeatable against the integrated React/Spring/PostgreSQL stack.
- UI confirmation matches committed backend state.
- Focused end-to-end tests pass without live external dependencies.

### Story 9.12: Test the AI Recommendation Journey End-to-End

**Estimate:** 2–4 hours

**Requirements:** FR6, FR7, FR8, FR9, FR10, FR11, FR28, FR29, UX-DR5, NFR9

**Description:** Add an integrated browser/API scenario for submitting preferences, reviewing validated advisory recommendations, and starting registration with the exact recommendation context. Use the deterministic stub model from the test profile; never call a live provider.

As a customer,
I want recommendations and registration to remain connected and traceable,
So that the product I choose is the one the system records and enrolls.

**Acceptance Criteria:**

**Given** an authenticated customer and eligible active products  
**When** recommendations are generated with the test model  
**Then** the page shows only validated database products with reason/suitability  
**And** the request is auditable.

**Given** a recommendation is selected for registration  
**When** the flow opens  
**Then** `recommendationRequestId` and product code reach the registration request  
**And** AI-supplied product facts are not trusted.

**Given** registration is abandoned or fails  
**When** records are checked  
**Then** `selected_for_registration` remains false.

**Given** registration succeeds  
**When** the committed result is checked  
**Then** only the matching request/product item is marked selected.

**Given** no eligible product or a provider failure occurs  
**When** the workflow completes  
**Then** the user sees the defined empty/safe error state  
**And** no invalid result is presented or recorded as a successful recommendation.

**Given** DOB is omitted  
**When** the recommendation runs  
**Then** the stored customer profile DOB is authoritative; a future or profile-mismatched supplied DOB is rejected.

**Technical Tasks:**
- Use the deterministic model stub and isolated test customer/product data.
- Drive form submission, loading/result/error states, Register navigation, and registration through user-visible controls.
- Verify request/item audit metadata and selected flag before/after cancellation, failure, and success.
- Assert DOB profile authority and absence of live provider calls.

**Definition Of Done:**
- Recommendation-to-registration is verified end-to-end with deterministic AI and persisted audit state.
- No invalid/inactive/already-registered product can enter the registration path.
- Focused end-to-end tests pass without live AI credentials/provider.

### Story 9.13: Test the Premium Payment Journey End-to-End

**Estimate:** 2–4 hours

**Requirements:** FR17, FR18, FR19, FR20, FR21, FR22, FR28, FR29, UX-DR7, NFR4

**Description:** Verify the integrated Payment page against the authenticated lookup/payment APIs: retrieve an owned policy, select an eligible installment by its stable `installmentId`, submit total cash with a method, and review the committed transaction response and refreshed schedule.

As a customer,
I want to pay an eligible installment and see the committed result,
So that my payment history and displayed balances remain consistent.

**Acceptance Criteria:**

**Given** an authenticated customer enters an owned policy identifier  
**When** policy retrieval succeeds  
**Then** the page shows the nine policy summary fields  
**And** six schedule fields with backend-provided selectability.

**Given** an eligible installment is selected  
**When** payment is submitted  
**Then** the request uses the returned `installmentId`, positive total-cash amount, and payment method  
**And** does not send a client-selected payment date.

**Given** payment commits  
**When** the response is rendered  
**Then** all transaction references, penalty amount, updated installment statuses, total premium paid, remaining due, and policy status are shown  
**And** the schedule is refreshed from the server.

**Given** an invalid/excess amount, no selection, unauthorized policy, or persistence failure occurs  
**When** the request is rejected  
**Then** safe feedback is shown  
**And** no uncommitted balance/status is displayed.

**Given** the test journey runs  
**When** its state is isolated/reset  
**Then** it uses only test data and the internal payment workflow  
**And** no live external provider.

**Technical Tasks:**
- Add an end-to-end scenario using the existing browser/API test runner and isolated PostgreSQL data.
- Drive policy lookup, selection, payment submission, confirmation, and schedule refresh through user-visible controls.
- Assert request DTO uses stable installment IDs and omits payment date; assert displayed totals match committed database state.
- Add a rejection-path assertion proving rollback/error display does not optimistically update the page.

**Definition Of Done:**
- Payment lookup-to-confirmation works against the integrated React/Spring/PostgreSQL stack.
- The UI displays only committed server results and uses stable installment IDs.
- Focused end-to-end tests pass without live external dependencies.

### Story 9.14: Test Policy Search End-to-End

**Estimate:** 2–4 hours

**Requirements:** FR23, FR24, FR25, FR28, FR29, UX-DR8, NFR7

**Description:** Verify the React search form, authenticated search API, role-based result scope, and paginated response together using isolated PostgreSQL data. This complements the backend query-plan tests with a user-visible flow.

As an authenticated customer or authorized operations user,
I want policy search to return accurate results within my allowed scope,
So that I can find records without seeing unauthorized customer data.

**Acceptance Criteria:**

**Given** a customer searches by identifier, name, or identifier-plus-DOB  
**When** the supported query is submitted  
**Then** the page displays the matching result fields and pagination metadata for that authenticated customer's own policies only.

**Given** an authorized `OPERATIONS` user searches  
**When** the same query executes  
**Then** results follow the authority's allowed scope.

**Given** a customer submits a criterion matching another customer's policy  
**When** search completes  
**Then** that policy is not displayed.

**Given** a future DOB or unsupported criteria combination  
**When** search is submitted  
**Then** validation is shown  
**And** no request is sent.

**Given** a valid query has no matches  
**When** the response completes  
**Then** an informational no-results state appears  
**And** not an error-shaped success.

**Given** results span multiple pages  
**When** pagination is used  
**Then** the UI respects default page `0`, default size `20`, and maximum size `100`  
**And** renders the correct page/total metadata.

**Technical Tasks:**
- Add end-to-end cases for customer and `OPERATIONS` sessions using controlled PostgreSQL fixtures.
- Drive all three supported search combinations, unsupported/future-DOB validation, no-results, and pagination in the browser.
- Assert visible result rows remain within backend authorization scope and match the API response DTO.
- Use deterministic isolated data and the existing test runner.

**Definition Of Done:**
- Search criteria, result display, no-results, and pagination work end-to-end for both access modes.
- No unauthorized rows are visible to a customer.
- Focused end-to-end tests pass without live external dependencies.
