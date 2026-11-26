# HealthDekho - Sprint Plan

## Purpose and Planning Basis

This plan assigns all 51 stories from [`EPICS.md`](./EPICS.md) to the seven requested sprints. Epic acceptance criteria remain authoritative; this document schedules work and records cross-sprint dependencies rather than restating or changing requirements.

All backlog stories are estimated at 2–4 hours. Sprint dates, timebox length, team capacity, and staffing were not specified, so none are assumed. “Project Setup” is included as Sprint 1 bootstrap work at the user's request; it is not currently a standalone Epic story and should be added to sprint tracking and estimated before commitment. Setup must not create all seven database tables upfront: create each entity/table with its first-use feature story as the backlog requires.

## Sprint Summary

| Sprint | Focus | Backlog stories | Story estimate |
|---|---|---:|---:|
| 1 | Project Setup + Authentication | 6 + setup work | 12–24 hours + setup |
| 2 | Dashboard + Available Policies | 7 | 14–28 hours |
| 3 | AI Recommendation Module | 6 | 12–24 hours |
| 4 | Policy Registration | 6 | 12–24 hours |
| 5 | Premium Payment Module | 5 | 10–20 hours |
| 6 | Policy Search | 4 | 8–16 hours |
| 7 | Testing + Bug Fixing | 17 | 34–68 hours, plus fixes |

The story estimates total 102–204 hours across the backlog. Sprint 7 is substantially larger than the feature sprints; confirm capacity or split its work across contributors/timeboxes without changing the requested sprint themes or omitting coverage. Feature stories still require their focused tests and DoD within their assigned sprint; Sprint 7 adds cross-feature verification and hardening rather than deferring all testing.

## Sprint 1 — Project Setup + Authentication

### Sprint Goal

Establish a runnable Java 21 / Spring Boot 3.5.7 and React foundation, then let a customer authenticate securely and reach a protected application shell.

### Stories

- **Project Setup (bootstrap work; not yet an Epic story):** establish the backend and frontend project skeletons, select and document Maven or Gradle as permitted by the architecture, configure Java 21 and required stack versions, establish environment-specific configuration without committing secrets, and verify both applications can build and start. Keep PostgreSQL and AI provider configuration externalized. Do not build all schema tables as upfront setup.
- **1.1 — Verify Customer Credentials**
- **1.2 — Issue and Validate JWTs**
- **1.3 — Sign In Through the Login API**
- **1.4 — Resolve the Authenticated Customer Identity Server-Side**
- **1.5 — Sign In from the React Login Page**
- **8.1 — Protect Routes and Build the Authenticated Shell**

### Dependencies

- Project bootstrap precedes application stories; resolve the build-tool choice during this work because the architecture leaves Maven versus Gradle open.
- Story 1.1 establishes customer credential verification; 1.2 establishes JWT issuance and validation. Story 1.3 needs both.
- Story 1.4 establishes the principal-to-customer identity pattern used by protected features.
- Story 1.5 consumes the login API from 1.3. Story 8.1 builds on 1.5's memory-only authentication state.
- No later feature sprint can begin protected customer workflows until the authentication and ownership foundation is usable.

### Deliverables

- Reproducible backend and frontend build/start instructions with the selected build tool recorded.
- Java 21 / Spring Boot 3.5.7 backend foundation and React application foundation.
- Secure credential verification, bearer JWT authentication, login API, and login page.
- In-memory JWT state, protected routes, shared shell, logout, and safe session-expiry handling.
- Environment-based configuration for database, JWT, and AI settings; no credentials or tokens logged or committed.

## Sprint 2 — Dashboard + Available Policies

### Sprint Goal

Allow authenticated customers to review their own policies, discover active products they have not registered, and open a server-prefilled registration view.

### Stories

- **2.1 — Retrieve the Authenticated Customer's Policy Summary**
- **2.2 — Review Policies on the Dashboard**
- **3.1 — List Eligible Available Products**
- **3.2 — Compare Available Products**
- **3.3 — Load Registration Prefill for a Selected Product**
- **3.4 — Open the Selected Product's Prefilled Registration View**
- **8.2 — Connect Dashboard Navigation to Feature Journeys**

### Dependencies

- Stories 2.1 and 3.1 rely on Sprint 1 authentication and server-side identity resolution. Add only the customer, product, and policy persistence mappings required by these first-use stories.
- Story 2.2 follows the dashboard API in 2.1.
- Story 3.2 follows the eligible product API in 3.1. Stories 3.3 and 3.4 reuse the authoritative product/customer context; 3.4 requires both 3.2 and 3.3.
- Story 8.2 requires the shell in 8.1 and dashboard page in 2.2. Its links may route to features delivered by later sprints; do not treat a navigation link as an implemented feature.
- Registration prefill is read-only and does not submit or persist a policy; full registration remains in Sprint 4.

### Deliverables

- Owner-scoped dashboard API and responsive dashboard with all required policy fields and loading/empty/error states.
- Bounded available-product API and comparison UI excluding inactive and already-registered products.
- Product-to-registration prefill API and view with server-sourced customer/product values.
- Dashboard links to the discovery, recommendation, payment, and search journeys, with a policy identifier handoff to Premium Payment.

## Sprint 3 — AI Recommendation Module

### Sprint Goal

Generate and persist explainable recommendations using customer preferences and eligible database products, while keeping eligibility and all financial decisions deterministic.

### Stories

- **4.1 — Build Validated Recommendation Context**
- **4.2 — Generate and Validate Advisory Recommendations**
- **4.3 — Persist Recommendation Audit Records**
- **4.4 — Expose Recommendation Generation Through the Authenticated API**
- **4.5 — Submit Preferences and Review Recommendations**
- **4.6 — Start Registration from a Recommendation**

### Dependencies

- Story 4.1 depends on Sprint 1's authenticated identity and Sprint 2's stored customer, active-product, and owned-policy data.
- Story 4.2 consumes the validated eligible-product context from 4.1. Story 4.3 persists validated recommendations and request metadata from the generation flow.
- Story 4.4 orchestrates context building, model invocation/post-validation, persistence, and response mapping from 4.1–4.3.
- Story 4.5 uses the authenticated shell and endpoint from 4.4. Story 4.6 follows 4.5 and reuses the prefill flow from 3.3/3.4.
- Recommendation selection stays false when the customer merely clicks Register; successful selection is handled transactionally with registration in Sprint 4.

### Deliverables

- Validated recommendation context using the stored profile DOB, Java Time age calculation, and exclusions for already-registered products.
- Spring AI integration that only recommends eligible active database products and post-validates model output.
- Persisted request/item audit records with model/prompt metadata, rank, reason, and suitability.
- Authenticated recommendation API and React form/results UI with advisory language and safe loading/error/empty states.
- Recommendation-to-registration handoff preserving the exact request and product identifiers without prematurely changing audit state.

## Sprint 4 — Policy Registration

### Sprint Goal

Complete policy enrollment with authoritative validation and calculations, atomic policy-plus-installment persistence, and confirmation only after successful commit.

### Stories

- **5.1 — Revalidate Registration Against Customer and Product Records**
- **5.2 — Calculate Registration Dates and Total Payable**
- **5.3 — Generate the Premium Installment Schedule**
- **5.4 — Persist Policy and Installments Atomically**
- **5.5 — Mark a Recommendation Selected Only After Registration Succeeds**
- **5.6 — Submit Policy Registration from the Prefilled Form**

### Dependencies

- Story 5.1 builds on the customer/product/policy data and prefill validation established in Sprint 2. Server-side data remains authoritative.
- Story 5.2 follows validation in 5.1; schedule generation in 5.3 uses the validated dates, term, frequency, and premium.
- Story 5.4 persists the validated policy and schedule from 5.1–5.3 in one transaction, adding only the installment persistence needed at first use.
- Story 5.5 requires recommendation audit data and the request/product context from Stories 4.3/4.6; update the matching item only within successful registration persistence.
- Story 5.6 completes the prefill UI from 3.4 and, for recommendation-originated registrations, uses 4.6 context. It depends on the registration API behavior from 5.1–5.5.

### Deliverables

- Server-side validation of customer/product eligibility, duplicate prevention, dates, and positive financial values.
- Deterministic `BigDecimal` premium calculations, maturity dates, and sequential installment schedules.
- Atomic policy and installment persistence with unique policy identifiers and rollback on failure.
- Registration form with only the permitted start-date edit, non-authoritative maturity preview, and server-authoritative totals.
- Success confirmation after commit; recommendation selection changes only after the matching registration succeeds.

## Sprint 5 — Premium Payment Module

### Sprint Goal

Enable customers to review owned policy balances and schedules, submit eligible partial or full payments, and receive correct transactional balances and payment history.

### Stories

- **6.1 — Retrieve Owned Policy and Installment Balances**
- **6.2 — Review Policy Details and Installment Schedule**
- **6.3 — Validate and Allocate Payment Amounts Deterministically**
- **6.4 — Commit Per-Installment Payments Atomically**
- **6.5 — Submit Payment and Review the Result**

### Dependencies

- Stories 6.1–6.2 depend on Sprint 4's persisted policy and installment schedule; 6.1 also depends on the authentication/ownership foundation.
- Story 6.3 calculates a payment plan from the owned policy/schedule and the agreed server-date, penalty, penalty-first, FIFO, and partial-payment rules.
- Story 6.4 persists the validated plan from 6.3 atomically, recording immutable per-installment payment rows.
- Story 6.5 integrates the lookup/schedule UI from 6.2 with the payment API from 6.4. The dashboard identifier handoff from 8.2 can prefill the lookup.

### Deliverables

- Owner-protected policy and full installment-schedule lookup, including stable installment IDs and payment eligibility.
- Deterministic payment validation/allocation, one-time post-grace 10% penalty, penalty-first/FIFO allocation, and partial payment behavior.
- Atomic payment history and balance/status updates with unique transaction references and rollback on failure.
- Premium Payment UI with current totals, selectable installments, method/amount input, loading/errors, and committed transaction confirmation.

## Sprint 6 — Policy Search

### Sprint Goal

Provide secure, bounded policy search using the supported criteria and render complete results without allowing search parameters to broaden access.

### Stories

- **7.1 — Search an Authorized Policy by Identifier**
- **7.2 — Add Name and Identifier-plus-DOB Search**
- **7.3 — Index Search for Efficient Retrieval**
- **8.3 — Search Policies from the React Application**

### Dependencies

- Story 7.1 needs authenticated ownership/operations authorization and the policy/customer/product records created in earlier sprints.
- Story 7.2 extends the working endpoint in 7.1 with the other supported criteria and validation rules.
- Story 7.3 adds the PostgreSQL `pg_trgm`/GIN index required by case-insensitive substring name matching; retain the seven-table scope.
- Story 8.3 depends on the supported API criteria, result DTO, authorization, and pagination semantics in 7.1–7.3 and the authenticated shell from Sprint 1.

### Deliverables

- Authenticated search by exact policy identifier, case-insensitive customer-name substring, or identifier plus DOB only.
- Customer-only results by default; broader access only with explicit `OPERATIONS` authority.
- Bounded pagination (page 0, size 20 by default, maximum size 100) and clear empty results.
- PostgreSQL trigram index and responsive React search/results UI with validation, safe errors, and all required result fields.

## Sprint 7 — Testing + Bug Fixing

### Sprint Goal

Verify cross-feature security, data integrity, transactions, calculations, AI safety, search behavior, and complete customer journeys; fix defects and close remaining shared UX requirements.

### Stories

- **8.4 — Standardize Accessible Forms and Feedback**
- **8.5 — Make Insurance Pages Responsive**
- **8.6 — Standardize Content and Financial Formatting**
- **9.1 — Verify JWT and Data-Access Boundaries**
- **9.2 — Verify PostgreSQL Schema Integrity**
- **9.3 — Verify Transactional Policy Registration**
- **9.4 — Verify Transactional Payment Processing**
- **9.5 — Verify Premium Calculation and Status Rules**
- **9.6 — Verify AI Recommendation Safety and Auditability**
- **9.7 — Verify Safe API Errors and Structured Logging**
- **9.8 — Verify Search Performance and Bounded Retrieval**
- **9.9 — Verify Java 21 and Layered Architecture Compliance**
- **9.10 — Verify Assessment Sample Data**
- **9.11 — Test the Customer Discovery-to-Registration Journey**
- **9.12 — Test the AI Recommendation Journey End-to-End**
- **9.13 — Test the Premium Payment Journey End-to-End**
- **9.14 — Test Policy Search End-to-End**

### Dependencies

- Stories 8.4–8.6 require the feature pages from Sprints 1–6 to exist; apply shared accessibility, feedback, responsive, formatting, and advisory-language rules across those pages.
- Stories 9.1–9.10 verify integrated backend/frontend and database capabilities delivered in Sprints 1–6. Their feature-specific integration tests depend on their corresponding feature implementations.
- Story 9.11 covers the dashboard/discovery work from Sprint 2 and committed registration from Sprint 4.
- Story 9.12 covers recommendation generation/audit from Sprint 3 and the registration handoff/selection behavior from Sprint 4; use a deterministic stub model, not a live provider.
- Story 9.13 covers policy lookup/payment UI and atomic payment processing from Sprint 5.
- Story 9.14 covers authorized search API/index behavior and the React search journey from Sprint 6.
- Fixes discovered by these checks must preserve the seven-table limit, approved API contracts, and authoritative business rules. Do not treat the Sprint 7 boundary as permission to defer focused story tests from earlier sprints.

### Deliverables

- Accessible, responsive, consistently formatted UI across all seven journeys, with advisory AI wording and no claim-approval implication.
- Integrated PostgreSQL tests for the seven-table schema, sample data, uniqueness/check/index constraints, transaction rollback, and payment concurrency.
- Verified auth/ownership/operations boundaries, safe error responses, structured logging, Java 21 expectations, and layered architecture.
- End-to-end discovery/registration, recommendation, payment, and search scenarios.
- Defect fixes and a final passing regression suite; no out-of-scope claim workflows or tables.

## Cross-Sprint Dependency Summary

1. **Sprint 1 → all protected capabilities:** JWT authentication and principal identity are prerequisites for owner-scoped customer workflows.
2. **Sprint 2 → Sprint 3:** AI recommendation context depends on stored customers, products, and existing policies.
3. **Sprints 2–3 → Sprint 4:** registration uses product prefill and may carry recommendation audit context.
4. **Sprint 4 → Sprint 5:** payment requires committed policy and installment records.
5. **Sprints 1–4 → Sprint 6:** search requires authenticated scope and persisted policy/customer/product data.
6. **Sprints 1–6 → Sprint 7:** hardening and end-to-end testing verify the integrated feature set.

## Planning Notes

- The canonical story-status tracker is [`../_bmad-output/implementation-artifacts/sprint-status.yaml`](../_bmad-output/implementation-artifacts/sprint-status.yaml). It tracks backlog story status by epic; this document records the requested seven-sprint allocation.
- The sprint-plan generator reported only two accepted parser warnings for the backlog title and “Epic List” overview heading; it parsed all nine epics and all 51 stories. No backlog headings were changed.
- The exact Spring AI provider/version, deployment target, and JWT key-management lifecycle remain documented implementation/deployment decisions; this plan does not select them.
- Confirm Sprint 7 capacity and create/estimate a tracked project-bootstrap story before starting Sprint 1.
