# HealthDekho – Insurance Management System

# Business Analysis

**Document Status:** Derived exclusively from the authoritative `docs/ASSESSMENT-REQUIREMENTS.md`

**Project:** HealthDekho – Insurance Management System

**Assessment Type:** Java Full-Stack with AI – Capstone Assessment

**Technology Stack:** Java 21, Spring Boot 3.5.7, Spring Web, Spring Security, Spring Data JPA, PostgreSQL, Spring AI, React.js

**Document Purpose:** Define the executive, business, stakeholder, customer, functional, technical, risk, assumption, and success-measurement context required to design and implement the HealthDekho application.

**Authoritative-Source Coverage:** This document covers the Business Scenario, Technology and Implementation Requirements, FR-1 through FR-5, Java 21 implementation expectations, database design, entity relationships, and supplied sample data. The source explicitly states that Section 5.4 was not visible and is therefore not reconstructed or invented.

---

## 1. Executive Summary

### 1.1 Project Overview

HealthDekho is an insurance service provider seeking to modernize its insurance operations through a centralized, web-based Insurance Management System. The current manual operating model manages customer information, policy registration, premium collection, policy search, insurance-product recommendation, and claim processing through inefficient workflows with limited information visibility.

The solution is a complete enterprise-oriented full-stack application using Java 21, Spring Boot 3.5.7, Spring Web, Spring Security, Spring Data JPA, PostgreSQL, Spring AI, and React.js. The system will centralize policy information, automate registration and premium schedules, provide secure customer access, support personalized AI recommendations, and support customer and policy searches.

### 1.2 Business Problems

The assessment identifies the following problems with the existing manual operations:

1. Inefficient operational workflows.
2. Difficulties in monitoring premium payment compliance.
3. Limited visibility into customer information and preferences.
4. Delays in evaluating insurance claims.
5. Lack of centralized insurance management.

Although claim processing is described as part of the current manual operating environment, claim-management database tables are explicitly outside the current assessment implementation scope. The system must therefore not claim claim-processing completion as an in-scope outcome.

### 1.3 Expected Outcomes

The application must deliver the following operational capabilities:

1. Secure customer authentication and controlled access.
2. A personalized dashboard showing insurance policies registered by the authenticated customer.
3. A listing of active insurance products that the customer has not already registered for.
4. AI-powered insurance recommendations based on customer information and preferences.
5. Policy registration from both available-product listings and AI-generated recommendations.
6. Premium-payment management, including payment history and outstanding balances.
7. Insurance-policy search using relevant customer and policy information.

### 1.4 Architecture and Delivery Principles

The solution must use a layered architecture consisting of:

1. Controller Layer
2. Service Layer
3. Repository Layer
4. Entity and DTO Layer
5. AI Integration Layer

The implementation must:

- Use DTOs for frontend/backend transfers.
- Define appropriate entity relationships and database constraints.
- Keep business logic in the service layer.
- Do not expose JPA entities through REST APIs.
- Use environment-specific application properties.
- Apply transactions where required.
- Store AI-generated recommendations wherever the requirements specify.
- Keep AI advisory; it must not replace deterministic business validations or financial calculations.

### 1.5 Assessment Objective

The objective is to design and implement a complete, enterprise-oriented insurance management application that demonstrates modern full-stack development, proper architectural separation, data integrity, business-rule enforcement, effective frontend/backend communication, and AI-assisted recommendation capabilities.

---

## 2. Business Analysis

### 2.1 Current-State Analysis

The current operation relies on manual processes for:

- Customer information management.
- Insurance-policy registration.
- Premium payment collection.
- Policy search.
- Insurance-product recommendation.
- Claim processing.

This operating model creates no centralized view of customer policies, no consistent operational workflow, limited customer-preference visibility, difficult premium-compliance monitoring, and delayed claim evaluation. The implementation scope will replace the manual handling of customer policy discovery, registration, payment, and search with centralized web workflows.

### 2.2 Future-State Analysis

The future state centralizes operational data in PostgreSQL and exposes controlled functionality through React and REST APIs.

The customer future-state journey is:

1. Authenticate through the React login interface.
2. Enter a dashboard restricted to the customer's own data.
3. View registered policies and payment status.
4. View active products not already registered by the customer.
5. Generate AI recommendations with customer preferences.
6. Register an eligible policy from a product or recommendation.
7. Receive a generated policy identifier.
8. View generated installment obligations.
9. Search and review policies.
10. Pay one or more eligible installments and review payment history.

### 2.3 Core Business Domains

| Domain | Business Responsibility |
|---|---|
| Customer | Identity, login profile, date of birth, contact information, status, policy ownership |
| Insurance Product | Product catalog, terms, premium details, sum insured, entry ages, active status |
| Customer Policy | Customer ownership of a registered product, dates, financial terms, status |
| Premium Installment | Scheduled obligations, due date, grace period, payment status and paid amount |
| Premium Payment | Immutable transaction history, amount, penalty, method and date |
| AI Recommendation | Request metadata and explainable, ranked product recommendations |

### 2.4 Business Rules

#### Customer and Authentication Rules

- Customers authenticate using configured credentials.
- The customer password is stored as a password hash.
- Invalid login credentials produce an appropriate error message.
- An authenticated customer may access only their own dashboard information.
- `customer.date_of_birth` must be less than or equal to the current date.
- Customer status is a controlled attribute and should be indexed.

#### Product Eligibility and Discovery Rules

- Available products are active products in the PostgreSQL catalog.
- Products already registered by the authenticated customer are excluded according to the duplicate-registration rule.
- The duplicate-registration constraint is enforced by the customer-policy relationship and a unique customer/product combination.
- Product premium amount must be greater than zero.
- Product sum insured must be greater than zero.
- Product active status should be indexed.
- AI recommendations must contain only active products retrieved from the application database.

#### Registration Rules

- All mandatory fields must be validated before submission.
- Customer date of birth must not be in the future.
- Customer age must be within the product's minimum and maximum entry ages.
- Policy commencement and maturity dates must be logically consistent.
- Premium amount, sum insured, and policy term must be positive.
- Every successful registration receives a unique policy identifier.
- The same insurance product cannot be registered twice by the same customer according to the defined duplicate-registration rule.
- Total premium payable is calculated from premium amount, payment frequency, and policy term.
- A premium installment schedule is generated for the registered policy.
- Customer policy and its associated installment schedule are stored in PostgreSQL in a transactional process.
- Successful registration returns the policy identifier and confirmation.
- Validation errors, database failures, and business-rule violations receive appropriate handling.

#### Premium Rules

- Installments have sequential installment numbers.
- A policy-level unique constraint prevents duplicate installment numbers.
- Payment may apply to one or multiple selected pending or eligible installments.
- A 10% penalty applies to the outstanding premium amount when payment is made after the one-month grace period.
- Payment status is one of `PAID`, `PENDING`, `PARTIALLY_PAID`, or `OVERDUE`.
- No duplicate payment may be recorded against the same scheduled installment beyond the permitted outstanding amount.
- Payment cannot exceed the outstanding amount.
- Partial payments are supported.
- A policy is marked fully paid only when all applicable installments are paid.
- Premium payment history is immutable and retained as a transaction record.

#### Search Rules

- Policy search supports policy identifier, customer name, and policy identifier plus date of birth.
- Search criteria must be validated before processing.
- No-match searches produce an appropriate informational message.
- Larger result sets use efficient Spring Data JPA queries and pagination or bounded retrieval.

### 2.5 Process Scope

**In scope:**

- Authentication.
- Customer dashboard.
- Available-product discovery.
- AI recommendation request and persistence.
- Policy registration.
- Premium installment generation.
- Premium payment and history.
- Customer/policy search.
- PostgreSQL persistence.
- React UI and REST integration.

**Out of current scope:**

- Claim-management database tables and claim-processing implementation.
- Reconstruction or invention of Section 5.4, which was not visible in the supplied source material.

### 2.6 Business Objectives and Traceability

| Objective | Supporting Requirements |
|---|---|
| Centralize customer insurance operations | FR-1, FR-3, FR-4, FR-5, database design |
| Restrict access to the authenticated customer's data | FR-1 Authentication |
| Improve policy discovery | FR-1 Available Insurance Policies |
| Personalize insurance selection | FR-2 AI Recommendations |
| Automate policy registration calculations | FR-3 Registration |
| Improve premium compliance visibility | FR-4 Payment Management |
| Improve policy retrieval efficiency | FR-5 Customer Insurance Policy Search |
| Ensure auditability and data integrity | Database constraints, immutable payment history, recommendation audit fields |

---

## 3. Stakeholder Analysis

### 3.1 Stakeholder Register

| Stakeholder | Role and Interest | Key Needs | Influence / Concern |
|---|---|---|---|
| Authenticated Customer | Primary application user | Secure login, own-policy visibility, product discovery, AI guidance, registration, premium payment, policy search | Data privacy, accurate calculations, clear errors and confirmations |
| HealthDekho | Insurance service provider and system owner | Centralized policy operations, compliance visibility, accurate financial data, auditable recommendations | Data integrity, enterprise architecture, maintainability |
| HealthDekho Operations User | Potential user of customer/policy search | Retrieve customers and policies using defined search criteria | Accuracy and controlled access |
| Product/Policy Administrator | Source owner for insurance-product master data | Active product catalog, codes, terms, premiums, coverage, entry ages | Master-data accuracy, active-product control |
| Development Team | Implements backend and frontend | Clear functional rules and architecture | Java 21, Spring Boot, JPA, React, Spring AI compliance |
| Database Administrator | Designs and maintains PostgreSQL data structures | Normalization, constraints, indexes, data types | Referential integrity and query performance |
| AI/Model Configuration Owner | Configures the Spring AI model and metadata | Configured model, model/version, prompt/version auditability | Available product restriction and explainability |
| Assessment Evaluator | Reviews implementation against assessment requirements | Complete FR-1 through FR-5, Java 21 usage, database design | Requirement coverage and demonstrable behavior |

### 3.2 Stakeholder Requirements

#### Customer

- React login interface.
- A dashboard showing only the customer's policies.
- Clear display of policy details and an informational state when no policy exists.
- Available products with register actions.
- AI recommendations with reasons and suitability.
- Pre-populated registration forms.
- Clear validation and success/error feedback.
- Policy search and premium payment capabilities.

#### HealthDekho

- Automated policy registration.
- Centralized customer-policy and premium data.
- Controlled duplicate registration.
- Accurate premium totals and installment schedules.
- Payment history and penalty calculation.
- AI recommendations tied to database products.
- Audit metadata for AI interactions.
- Normalized, constrained, indexed PostgreSQL data.

#### Development and Operations Stakeholders

- Clear separation of controller, service, repository, entity/DTO, and AI integration layers.
- Appropriate exception handling and HTTP status codes.
- Environment-specific configuration.
- Transaction boundaries for registration and payment operations.
- React loading indicators, success notifications, and error handling.

### 3.3 Stakeholder Concerns and Mitigations

| Concern | Mitigation |
|---|---|
| Customer sees another customer's information | Spring Security authentication; retrieve policies for the logged-in customer; enforce backend ownership checks |
| AI recommends unavailable or duplicate products | Retrieve active database products and existing policies; exclude registered products; restrict AI output to eligible database records |
| AI overrides legal or financial rules | AI only provides ranking and explanation; service-layer validation and BigDecimal calculations remain deterministic |
| Invalid financial or date values enter the system | Bean Validation, BigDecimal arithmetic, LocalDate validation, positive-value checks, database constraints |
| Duplicate or repeated payment is recorded | Unique transaction and installment rules; duplicate-payment checks; transaction-based payment processing |
| Poor search performance | JPA queries, indexes on searched fields, pagination or bounded retrieval |
| Password exposure | BCrypt password hashing; no plaintext credential storage or entity exposure |
| Database or API failure | Appropriate exception handling and HTTP response status codes; clear frontend error handling |

---

## 4. User Personas

The following personas are derived from the customer behavior described in the assessment.

### 4.1 Persona 1: Aarav Sharma – Active Term Insurance Customer

**Source sample profile:**

- Customer ID: `1001`
- Email: `aarav.sharma@example.com`
- Date of Birth: `1990-04-15`
- Phone: `9876501001`
- Status: `ACTIVE`
- Existing policy: `HDP-2026-0001`
- Existing product: HealthDekho Secure Term

**Goals:**

- Review his term policy.
- Understand premium obligations.
- Generate recommendations aligned with family income protection.
- Register suitable additional products if not already held.
- View premium payment status.

**Needs:**

- Clear policy identifier and maturity date.
- Accurate scheduled, paid, and remaining premium values.
- A recommendation reason for a term policy.
- Self-service registration and payment.

**Frustrations:**

- Manual policy lookup.
- Unclear premium compliance.
- Limited visibility into outstanding balances.

**Acceptance Perspective:**

- Aarav may register products only within entry-age and duplicate-registration rules.
- Existing term product `HD-TERM-001` should be excluded from available or AI-recommended duplicate results.
- He must only see his own policy data.

### 4.2 Persona 2: Meera Iyer – Health Insurance Customer

**Source sample profile:**

- Customer ID: `1002`
- Email: `meera.iyer@example.com`
- Date of Birth: `1985-09-22`
- Phone: `9876501002`
- Status: `ACTIVE`
- Existing policy: `HDP-2026-0002`
- Existing product: HealthDekho Family Health

**Goals:**

- Review annual health-policy maturity and premium status.
- Confirm payment history.
- Search for the policy when needed.
- Discover additional eligible products.

**Needs:**

- Health-policy coverage and term visibility.
- Accurate yearly premium calculation.
- Search by policy identifier, name, or policy identifier plus DOB.

**Acceptance Perspective:**

- Meera's current health product must be considered already availed and excluded from duplicate discovery.
- The annual premium information must remain accurate.

### 4.3 Persona 3: Rohan Verma – New/Prospective Insurance Customer

**Source sample profile:**

- Customer ID: `1003`
- Email: `rohan.verma@example.com`
- Date of Birth: `2000-01-10`
- Phone: `9876501003`
- Status: `ACTIVE`
- Existing policy in sample data: None

**Goals:**

- Find health coverage for himself and parents.
- Receive a suitable, explainable recommendation.
- Register an eligible policy.
- Understand future premium schedules and dates.

**Needs:**

- AI input for DOB, health preference, term, and type.
- Eligibility feedback.
- Pre-populated product registration details.
- Clear maturity and installment calculations.

**Acceptance Perspective:**

- Rohan's AI request is restricted to active products and must not recommend products he already owns.
- Entry-age eligibility must be checked for the selected product.

### 4.4 Persona 4: HealthDekho Policy Operations User

**Role:** Authorized operations/search user.

**Goals:**

- Locate policies using policy identifier, customer name, or policy identifier plus date of birth.
- Review policy and cumulative payment status.
- Identify missing or outstanding payments.

**Needs:**

- A React search interface.
- Validated search criteria.
- Tabular result presentation.
- Pagination or bounded results.
- Appropriate no-results feedback.

**Constraints:**

- Search access must remain consistent with the application's authentication and authorization model.
- FR-1 requires a customer to access only their own dashboard, but the FR-5 operations/search behavior must still be implemented and restricted according to the application's controlled-access model.

### 4.5 Persona 5: Product and AI Configuration Owner

**Role:** Maintains catalog and recommendation configuration.

**Goals:**

- Keep product master data accurate and current.
- Ensure AI recommendations cite current database products.
- Retain model, prompt, rank, rationale, and suitability metadata.

**Needs:**

- Normalized product catalog.
- Active product control.
- Unique product codes.
- Recommendation request and item audit records.

**Constraints:**

- The AI cannot create a product not present in the database.
- AI recommendation data is stored separately from transaction and product-master data.

---

## 5. Customer Journey

### 5.1 Journey Overview

| Stage | Customer Action | System Response | Customer Value |
|---|---|---|---|
| 1. Authenticate | Enter configured credentials | Spring Security validates credentials; valid customer reaches the dashboard; invalid credentials receive an error | Secure access |
| 2. Dashboard | Open the dashboard | Backend retrieves only policies owned by the logged-in customer | Centralized policy visibility |
| 3. Discover | View available products | Active products are shown minus already registered products | Relevant discovery |
| 4. Recommend | Provide DOB, goals, preferred term and/or type | Spring AI generates ranked, explainable recommendations restricted to eligible database products | Personalized guidance |
| 5. Select | Choose a product or recommendation | React navigates to registration and pre-populates product information | Reduced re-entry |
| 6. Register | Submit registration | System validates, calculates dates/amount, prevents duplicate purchase, creates policy and installment schedule | Accurate policy creation |
| 7. Confirm | Review success | System returns unique policy identifier and confirmation | Traceable registration |
| 8. Pay | Search/open policy and select installments | System calculates outstanding amount and records one or multiple payments | Premium compliance |
| 9. Review | Inspect schedule/history/search | System presents statuses, paid amount, outstanding amount, and matching policies | Financial visibility |

### 5.2 Stage 1: Login

**Customer steps:**

1. Open the React login interface.
2. Enter credentials.
3. Submit for authentication.

**System behavior:**

- Verify the customer through configured credentials and Spring Security.
- Redirect an authenticated customer to the dashboard.
- Display an appropriate error for invalid credentials.
- Prevent access to another customer's dashboard information.

**Journey outcome:** Authenticated and authorized entry into a personalized application.

### 5.3 Stage 2: Dashboard and Policy Review

**Customer steps:**

1. View all registered insurance policies.
2. Review policy names, terms, dates, frequencies, amounts, coverage, and status.
3. Continue if no policy is registered and see an informational message.

**System behavior:**

- Identify the authenticated customer.
- Retrieve policies associated with that customer.
- Render:
  - Policy Identifier
  - Policy Name
  - Policy Type
  - Policy Term
  - Policy Start Date
  - Policy Maturity Date
  - Premium Frequency
  - Premium Amount
  - Sum Insured
  - Policy Status

**Journey outcome:** The customer has a complete personal policy view.

### 5.4 Stage 3: Available-Product Discovery

**Customer steps:**

1. Open the available insurance-products section.
2. Review products not already registered.
3. Select Register for an eligible product.

**System behavior:**

- Retrieve all active products.
- Retrieve the customer's registered policies.
- Exclude duplicate or already-availed products.
- Display product code, name, type, term, sum insured, premium frequency, and premium amount.
- Navigate to registration with product details pre-populated.

**Journey outcome:** The customer can discover products they are eligible to register.

### 5.5 Stage 4: AI Recommendation

**Customer steps:**

1. Provide Date of Birth.
2. Enter insurance goals/preferences.
3. Provide preferred term.
4. Provide insurance type where applicable.
5. Generate recommendations.

**System behavior:**

1. Calculate current age using the Java Time API.
2. Retrieve active products.
3. Retrieve existing policies.
4. Exclude already-availed products.
5. Send eligible product/customer context to the configured Spring AI model.
6. Ensure every recommendation references an existing, active database product.
7. Save the recommendation request and ranked items.

**Customer sees:**

- Product Code
- Policy Name
- Policy Type
- Policy Term
- Sum Insured
- Premium Frequency
- Premium Amount
- AI-generated Recommendation Reason
- Suitability
- Register action

**Journey outcome:** Explainable and auditable product guidance.

### 5.6 Stage 5: Policy Registration

**Customer steps:**

1. Review customer and product details.
2. Confirm or submit registration.

**System behavior:**

- Pre-populate customer name, DOB, contact information, product type/name, term, frequency, premium, and coverage.
- Default policy start date to the current date.
- Calculate maturity date from policy term.
- Calculate total premium payable from premium amount, frequency, and policy duration.
- Validate mandatory fields and all business rules.
- Generate a unique policy number.
- Generate the installment schedule.
- Persist the policy and schedule together.
- Return policy identifier and success confirmation.

**Journey outcome:** A registered, traceable policy with a complete payment schedule.

### 5.7 Stage 6: Premium Payment

**Customer steps:**

1. Search for a policy by unique policy identifier.
2. Review policy totals and all installments.
3. Select one or multiple eligible pending installments.
4. Enter the premium amount and payment details.
5. Submit payment.

**System behavior:**

- Return policy identifier, customer name, policy name, term, dates, total payable, total paid, and remaining amount.
- Display installment number, scheduled amount, due date, grace-period end date, status, and selection control.
- Apply late payment penalty rules.
- Record payment date, amount, penalty, method, and unique transaction reference.
- Prevent duplicate or excessive payment.
- Update installment status and policy totals.
- Mark the policy fully paid only after all applicable installments are paid.

**Journey outcome:** Accurate payment status and an immutable payment history.

### 5.8 Stage 7: Policy Search

**Customer/operations steps:**

1. Search by policy identifier.
2. Search by customer name.
3. Search by policy identifier and date of birth.

**System behavior:**

- Validate search criteria.
- Execute efficient JPA search logic.
- Return matching policies with all required fields.
- Display an appropriate no-match message.
- Apply pagination or bounded result retrieval for larger data sets.

**Journey outcome:** Reliable retrieval of policy information.

---

## 6. Functional Scope

### 6.1 Backend Technology Requirements

The backend must use:

- Java 21 as the mandatory language/runtime.
- Spring Boot 3.5.7.
- Spring Web REST APIs.
- Spring Security authentication and authorization.
- Spring Data JPA.
- PostgreSQL.
- Spring AI.
- Bean Validation.
- Appropriate exception handling and HTTP response status codes.

### 6.2 Frontend Technology Requirements

The React frontend must include:

- Functional components.
- React Hooks.
- Form handling and validation.
- Axios REST API integration.
- Search and filtering functionality.
- Tabular presentation.
- Loading indicators.
- Success notifications.
- Appropriate error handling.

### 6.3 FR-1: Customer Dashboard, Policy Discovery and Registration

#### FR-1.1 Customer Authentication

- Develop the login interface in React.
- Implement authentication with Spring Security.
- Verify customers using configured credentials.
- Redirect authenticated customers to their dashboard.
- Display an appropriate invalid-credentials error.
- Restrict dashboard data to the authenticated customer.

#### FR-1.2 Customer Dashboard

- Retrieve policies belonging to the logged-in customer.
- Display `Policy Identifier`, `Policy Name`, `Policy Type`, `Policy Term`, `Policy Start Date`, `Policy Maturity Date`, `Premium Frequency`, `Premium Amount`, `Sum Insured`, and `Policy Status`.
- Display an appropriate informational message when no policy is registered.

#### FR-1.3 Available Insurance Policies

- Retrieve active insurance products from PostgreSQL.
- Retrieve policies already registered by the authenticated customer.
- Exclude products already registered under the duplicate-registration rules.
- Display `Product Code`, `Policy Name`, `Policy Type`, `Policy Term`, `Sum Insured`, `Premium Frequency`, `Premium Amount`, and `Action`.
- Provide a Register button for every eligible product.
- Navigate to registration on selection.
- Pre-populate the registration form using the selected product.

### 6.4 FR-2: AI-Based Insurance Policy Recommendation

#### FR-2.1 Recommendation Inputs

The customer may provide one or more of:

- Date of Birth.
- Insurance goals/preferences.
- Preferred policy term.
- Insurance type, where applicable.

#### FR-2.2 Recommendation Processing

1. Calculate current age using the Java Time API.
2. Retrieve active database products.
3. Retrieve the customer's existing policies.
4. Exclude already-availed products.
5. Integrate configured Spring AI model support.
6. Generate personalized recommendations from customer information/preferences and available products.
7. Restrict all recommendations to product records retrieved from the application database.
8. Save recommendations against the respective customer.

#### FR-2.3 Recommendation Display

Display:

- Product Code
- Policy Name
- Policy Type
- Policy Term
- Sum Insured
- Premium Frequency
- Premium Amount
- Recommendation Reason
- Suitability
- Register action

Additional requirements:

- Provide Register against every recommendation.
- Navigate to policy registration.
- Pre-populate the registration form.
- Persist the generated recommendations.

#### FR-2.4 Java 21 Expectations

Demonstrate:

- Records for request/response DTOs.
- `LocalDate` and Java Time API.
- `Optional` for repository lookups.
- Stream API filtering and exclusion.
- `Collectors` and collection operations.
- Pattern matching with `instanceof` where applicable.

### 6.5 FR-3: Insurance Policy Registration

#### FR-3.1 Registration Form

The React form must display/capture:

- Customer Name: automatically populated.
- Date of Birth: retrieved from customer.
- Contact Information: automatically populated.
- Policy Type: selected product.
- Policy Name: selected product.
- Policy Term: selected product.
- Policy Start Date: defaults to current date.
- Policy Maturity Date: calculated from term.
- Premium Payment Frequency: selected product.
- Premium Amount: selected product.
- Sum Insured: selected product.
- Total Premium Payable: calculated from amount, frequency, and term.

#### FR-3.2 Registration Rules

1. Validate all mandatory fields.
2. Reject future date of birth.
3. Validate product minimum and maximum entry ages.
4. Validate policy commencement/maturity consistency.
5. Require positive premium amount, sum insured, and term.
6. Generate a unique policy identifier.
7. Prevent duplicate customer/product registration.
8. Calculate total premium payable.
9. Generate the premium installment schedule.
10. Persist policy and schedule in PostgreSQL using Spring Data JPA.
11. Display policy identifier and successful confirmation.
12. Handle validation, database, and business-rule failures appropriately.

#### FR-3.3 Java 21 Expectations

Demonstrate:

- Immutable request/response Records.
- `LocalDate` and Java Time API.
- `BigDecimal` financial calculations.
- `Optional` repository lookups.
- Stream API and collection operations.

### 6.6 FR-4: Insurance Premium Payment Management

#### FR-4.1 Policy Search

Provide React policy lookup by unique policy identifier and display:

- Policy Identifier
- Customer Name
- Policy Name
- Policy Term
- Policy Start Date
- Policy Maturity Date
- Total Premium Payable
- Total Premium Paid
- Total Remaining Premium Amount

#### FR-4.2 Premium Schedule

Display:

- Installment Number
- Premium Amount
- Due Date
- Grace Period End Date
- Payment Status: `PAID`, `PENDING`, `PARTIALLY_PAID`, or `OVERDUE`
- Payment Selection checkbox for eligible pending installments

#### FR-4.3 Payment Processing

- Capture premium amount paid.
- Update payment status after success.
- Record payment date and transaction details.
- Apply 10% penalty to the outstanding premium amount when payment is made after the one-month grace period.
- Recalculate outstanding premium.
- Maintain accurate payment history.
- Prevent duplicate payments for the same scheduled installment.
- Prevent payment above the outstanding amount.
- Support partial payments.
- Mark policy fully paid only when all applicable installments are paid.

#### FR-4.4 Java 21 Expectations

Demonstrate:

- Records for premium-payment requests/responses.
- `YearMonth` for payment periods.
- `BigDecimal`.
- Switch expressions or pattern matching with `switch`.
- Stream API and collection operations.
- Transaction management.

### 6.7 FR-5: Customer Insurance Policy Search

#### FR-5.1 Search Interface

Provide:

- Customer Name
- Policy Identifier
- Date of Birth

Support:

1. Search using Policy Identifier.
2. Search using Customer Name.
3. Search using Policy Identifier and Date of Birth.

#### FR-5.2 Search Results

Display:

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

#### FR-5.3 Search Requirements

- Retrieve all policies matching supplied criteria.
- Display an appropriate no-record message.
- Validate search criteria.
- Use efficient Spring Data JPA queries.
- Support pagination or bounded retrieval.

#### FR-5.4 Java 21 Expectations

Demonstrate:

- Records for search response DTOs.
- Stream API entity-to-DTO conversion.
- `Collectors.groupingBy()` or appropriate collectors where required.
- `Optional` for single-record lookups.
- Pagination.

### 6.8 Database Design Scope

#### 6.8.1 Database Principles

- PostgreSQL is the RDBMS.
- Normalize data.
- Maintain primary keys, foreign keys, unique constraints, and indexes.
- Use UUID or BIGINT consistently.
- Use `NUMERIC(19,2)` for financial values.
- Use `DATE` for dates.
- Use `TIMESTAMP WITH TIME ZONE` for audit timestamps.
- Separate product master data from customer-policy transactions.
- Avoid duplicating premium, term, and coverage rules into transactional tables.
- Store AI requests and items separately.
- Preserve recommendation prompts, model metadata, explanations, and selected products.

#### 6.8.2 Logical Tables

| Table | Purpose | Required Key/Constraint Information |
|---|---|---|
| `customer` | Authenticated customer profile | customer_id PK; unique email; password_hash; full_name; DOB; phone; status; created/updated audit timestamps; DOB <= current date; status index |
| `insurance_product` | Active product master | product_id PK; unique product_code; policy name/type; term_months; frequency; premium; coverage; entry ages; active; positive premium/coverage; active index |
| `customer_policy` | Registered customer policies | policy_id PK; unique policy_number; customer FK; product FK; dates; frequency; premium; coverage; total payable; status; created_at; unique customer/product; customer/status indexes |
| `premium_installment` | Scheduled policy obligations | installment_id PK; policy FK; number; due/grace dates; scheduled/paid amounts; status; unique policy/installment number; paid amount range constraint |
| `premium_payment` | Immutable premium transaction history | payment_id PK; installment FK; unique transaction_reference; payment date; paid/penalty amounts; payment method; created_at; positive paid amount; installment/payment-date indexes |
| `ai_recommendation_request` | AI interaction audit | request_id PK; customer FK; goals; preferred term/type; calculated age; model name/version; prompt version; requested_at; customer/requested-at indexes |
| `ai_recommendation_item` | Ranked recommended products | item_id PK; request FK; product FK; rank; reason; suitability; selected; unique request/product; active existing product at generation time |

#### 6.8.3 Entity Relationships

- CUSTOMER 1-to-many CUSTOMER_POLICY.
- INSURANCE_PRODUCT 1-to-many CUSTOMER_POLICY.
- CUSTOMER 1-to-many AI_RECOMMENDATION_REQUEST.
- CUSTOMER_POLICY 1-to-many PREMIUM_INSTALLMENT.
- PREMIUM_INSTALLMENT 1-to-many PREMIUM_PAYMENT.
- AI_RECOMMENDATION_REQUEST 1-to-many AI_RECOMMENDATION_ITEM.
- INSURANCE_PRODUCT 1-to-many AI_RECOMMENDATION_ITEM.

#### 6.8.4 Claim Scope

Claim-related database tables are future enhancements and are not mandatory for this assessment implementation.

### 6.9 Java 21 and Application Demonstration Requirements

The implementation must demonstrate the following Java 21 features where specified:

- Records for immutable request/response DTOs.
- Records for AI, registration, payment, and search DTO structures where applicable.
- `LocalDate` and Java Time API for dates and age calculations.
- `Optional` for repository lookups.
- Stream API and `Collectors` for filtering and entity-to-DTO conversion.
- `Collectors.groupingBy()` or equivalent appropriate collection operations where required.
- `BigDecimal` for accurate financial calculations.
- `YearMonth` for premium periods.
- Switch expressions or pattern matching with `switch` for payment-status processing.
- Pattern matching with `instanceof` where applicable.
- Spring Data JPA pagination and bounded retrieval.
- Transaction management for policy registration and payment processing.

### 6.10 Architectural Requirements

- Controller layer handles REST/API requests and responses.
- Service layer owns business logic and transaction boundaries.
- Repository layer manages PostgreSQL persistence.
- Entity and DTO layer models persistence and API data separately.
- AI integration layer communicates with Spring AI.
- Business logic stays out of controllers and AI integration code.
- JPA entities are not returned directly by REST APIs.
- DTOs transfer frontend/backend data.
- Environment configuration uses application properties.
- AI never replaces deterministic validations or financial calculations.
- AI recommendations and request/item audit data are persisted.

### 6.11 Supplied Sample Data

The supplied assessment includes internally consistent illustrative data for database initialization, API demonstration, and functional testing.

#### Customer Sample Records

| customer_id | Email | Full Name | Date of Birth | Phone | Status |
|---|---|---|---|---|---|
| 1001 | aarav.sharma@example.com | Aarav Sharma | 1990-04-15 | 9876501001 | ACTIVE |
| 1002 | meera.iyer@example.com | Meera Iyer | 1985-09-22 | 9876501002 | ACTIVE |
| 1003 | rohan.verma@example.com | Rohan Verma | 2000-01-10 | 9876501003 | ACTIVE |

The supplied password values are placeholders and must be replaced with actual BCrypt password hashes during implementation.

#### Insurance Product Sample Records

| product_id | product_code | policy_name | policy_type | term_months | premium_frequency | premium_amount | sum_insured | age_range | active |
|---|---|---|---|---|---|---|---|---|---|
| 201 | HD-TERM-001 | HealthDekho Secure Term | TERM | 240 | MONTHLY | 1250.00 | 5000000.00 | 18-60 | TRUE |
| 202 | HD-HEALTH-001 | HealthDekho Family Health | HEALTH | 12 | YEARLY | 18000.00 | 1000000.00 | 18-65 | TRUE |
| 203 | HD-SAV-001 | HealthDekho Smart Savings | SAVINGS | 120 | QUARTERLY | 7500.00 | 1500000.00 | 21-55 | TRUE |

#### Customer Policy Sample Records

| policy_id | policy_number | customer_id | product_id | start_date | maturity_date | frequency | premium_amount | sum_insured | total_premium | status |
|---|---|---|---|---|---|---|---|---|---|---|
| 3001 | HDP-2026-0001 | 1001 | 201 | 2026-11-20 | 2046-11-19 | MONTHLY | 1250.00 | 5000000.00 | 300000.00 | ACTIVE |
| 3002 | HDP-2026-0002 | 1002 | 202 | 2026-11-20 | 2027-11-19 | YEARLY | 18000.00 | 1000000.00 | 18000.00 | ACTIVE |

#### Premium Installment Sample Records

| installment_id | policy_id | installment_no | due_date | grace_end_date | scheduled_amount | paid_amount | payment_status |
|---|---|---|---|---|---|---|---|
| 4001 | 3001 | 1 | 2026-11-20 | 2026-12-20 | 1250.00 | 1250.00 | PAID |
| 4002 | 3001 | 2 | 2026-12-20 | 2027-01-20 | 1250.00 | 500.00 | PARTIALLY_PAID |
| 4003 | 3001 | 3 | 2027-01-20 | 2027-02-20 | 1250.00 | 0.00 | PENDING |
| 4004 | 3002 | 1 | 2026-11-20 | 2026-12-20 | 18000.00 | 18000.00 | PAID |

#### Premium Payment Sample Records

| payment_id | installment_id | transaction_reference | payment_date | amount_paid | penalty_amount | payment_method |
|---|---|---|---|---|---|---|
| 5001 | 4001 | TXN-HD-000001 | 2026-11-20 | 1250.00 | 0.00 | UPI |
| 5002 | 4002 | TXN-HD-000002 | 2026-12-20 | 500.00 | 0.00 | NET_BANKING |
| 5003 | 4004 | TXN-HD-000003 | 2026-11-20 | 18000.00 | 0.00 | CARD |

#### AI Recommendation Request Sample Records

| request_id | customer_id | insurance_goals | preferred_term | preferred_type | calculated_age | model_name | model_version | prompt_version | requested_at |
|---|---|---|---|---|---|---|---|---|---|
| 6001 | 1001 | Family income protection | 20 years | TERM | 36 | configured-chat-model | deployment-v1 | rec-v1 | 2026-11-20 10:15:00+05:30 |
| 6002 | 1003 | Health coverage for self and parents | 1 year | HEALTH | 26 | configured-chat-model | deployment-v1 | rec-v1 | 2026-11-20 10:30:00+05:30 |

#### AI Recommendation Item Sample Records

| item_id | request_id | product_id | rank_order | recommendation_reason | suitability | selected |
|---|---|---|---|---|---|---|
| 7001 | 6001 | 201 | 1 | Long-term protection aligned with income-replacement goal | HIGH | TRUE |
| 7002 | 6001 | 203 | 2 | Savings option supports a secondary wealth goal | MEDIUM | FALSE |
| 7003 | 6002 | 202 | 1 | Annual family health cover matches stated preference | HIGH | FALSE |

---

## 7. Non-Functional Requirements

### 7.1 Security Requirements

- Implement authentication through Spring Security.
- Verify configured customer credentials.
- Return an appropriate login error for invalid credentials.
- Restrict customer dashboard retrieval to the authenticated customer.
- Store customer passwords as password hashes.
- Replace placeholder passwords with actual BCrypt hashes before use.
- Do not expose JPA entities through REST APIs.
- Use DTOs for frontend/backend communication.
- Enforce backend authorization, not only UI hiding.
- Protect payment, policy, and customer search operations from unauthorized access appropriate to the application's controlled-access model.
- Record immutable payment and auditable AI recommendation information.

### 7.2 Data Integrity Requirements

- Use PostgreSQL primary keys and foreign keys.
- Use UUID or BIGINT identifiers consistently.
- Use unique constraints for email, product code, policy number, transaction reference, customer/product registration, policy/installment number, and request/product recommendation item.
- Store financial values using `NUMERIC(19,2)`.
- Store date values using `DATE`.
- Store audit timestamps using `TIMESTAMP WITH TIME ZONE`.
- Enforce positive premium and sum-insured values.
- Enforce DOB on or before current date.
- Constrain paid amount from zero through scheduled amount plus applicable penalty.
- Keep insurance product rules in the product master and avoid duplicating them into policy transactions.
- Keep AI requests and items separate.

### 7.3 Transaction Requirements

- Apply transaction management to policy registration and premium payment processing.
- Persist a policy and associated installment schedule as a coherent registration unit.
- Update installment and policy payment totals as a coherent payment unit.
- Avoid partial persistence from failed payment or registration operations.
- Prevent duplicate and excessive payments through service and database controls.

### 7.4 Reliability and Error Handling

- Use appropriate HTTP response status codes.
- Provide appropriate exception handling for:
  - Validation failures.
  - Database failures.
  - Business-rule violations.
  - Missing records.
  - Unauthorized access.
- React must present appropriate error handling for REST failures.
- React must present loading indicators while requests are in progress.
- React must present success notifications after successful operations.
- Invalid search criteria must be rejected before processing.

### 7.5 Usability Requirements

- Use React functional components and Hooks.
- Use validated forms.
- Integrate APIs using Axios.
- Provide search and filtering.
- Present information in tables.
- Pre-populate registration data from available products and recommendations.
- Provide clear register actions.
- Display no-policy, no-results, success, loading, and error states.
- Make policy, product, recommendation, installment, and search fields clearly labeled.

### 7.6 Performance and Scalability

- Use efficient Spring Data JPA queries.
- Create indexes on frequently searched fields:
  - Customer status.
  - Insurance-product active status.
  - Customer-policy customer and status.
  - Premium-installment policy and installment number.
  - Premium-payment installment and payment date.
  - AI recommendation customer and request date.
- Use pagination or bounded result retrieval for policy search and larger result sets.
- Avoid exposing entity graphs directly in REST responses.
- Use DTO projections or response mapping as appropriate.

### 7.7 Maintainability and Architecture

- Follow Controller, Service, Repository, Entity/DTO, and AI Integration separation.
- Keep business logic in the service layer.
- Keep deterministic financial and eligibility calculations outside the AI integration.
- Use Records for immutable DTOs where required.
- Keep environment-specific configuration separate using application properties.
- Maintain clear entity relationships and constraints.
- Use Java 21 idioms and features specified in FR-1 through FR-5.

### 7.8 Auditability

- Store AI recommendation request metadata, including goals, term/type preference, age, model name/version, prompt version, and timestamp.
- Store recommendation items, rank, reason, suitability, and selected status.
- Record AI request and item records against the customer and product.
- Maintain an immutable premium payment history.
- Retain unique transaction references.
- Retain audit timestamps for customer and payment records where specified.

### 7.9 AI Constraints

- Integrate Spring AI with a configured model.
- Send active product and existing-policy context to recommendations.
- Exclude already registered products.
- Restrict recommendations to products retrieved from PostgreSQL.
- Store recommendation requests and items separately.
- Ensure the referenced recommendation product exists and is active when generated.
- Use AI for recommendations and explanations only.
- Do not let AI replace age, entry-age, duplicate, date, total premium, penalty, or outstanding-amount calculations.

### 7.10 Observability and Operations

The assessment requires appropriate application behavior, but does not prescribe a specific logging/monitoring platform. Operations should at minimum provide application-level errors that are visible to support and clear API/frontend failure responses. No claim-processing functionality or monitoring platform is inferred beyond this scope.

---

## 8. Business Risks

| Risk | Likelihood | Impact | Mitigation | Contingency / Trigger |
|---|---|---|---|---|
| Customer data access is not properly isolated | Medium | High | Spring Security; logged-in-customer policy queries; backend authorization and ownership checks | Block release if a customer can retrieve another customer's dashboard or policy |
| AI recommends inactive, unavailable, or duplicated products | Medium | High | Retrieve active products and existing policies; filter with Stream API; validate recommendation product IDs before persistence | Reject and do not display products outside the eligible database set |
| AI produces inaccurate financial or suitability claims | Medium | High | Keep deterministic calculations out of AI; store explainable reason/suitability; validate against product data | Correct prompt/model output handling and show only database-supported product values |
| Premium calculations are inaccurate | Medium | High | Use BigDecimal, defined frequency/term calculations, database NUMERIC values, service-level validation | Recalculate and reconcile before payment completion; block invalid totals |
| Penalty is applied incorrectly | Medium | High | Compare payment date against grace-period end date; apply exactly 10% to outstanding amount only after grace period | Recalculate and block transaction if penalty/result cannot be verified |
| Duplicate or excessive payment is accepted | Medium | High | Database uniqueness and constraints; duplicate-payment checks; outstanding-amount checks; transactions | Roll back payment and return business-rule/validation error |
| Partial-payment status is incorrect | Medium | Medium | Track scheduled/paid amounts; process PAID/PARTIALLY_PAID/PENDING/OVERDUE deterministically | Reconcile installment and policy totals |
| Policy is duplicated | Medium | High | Unique customer/product constraint and pre-save duplicate check | Return duplicate-registration business-rule error |
| Maturity or installment dates are inconsistent | Medium | High | Java Time API calculations; verify commencement before maturity; generate deterministic schedule | Reject registration and retain no partial policy data |
| Entry-age eligibility is incorrect | Medium | High | Calculate age with LocalDate/Java Time; compare with product min/max ages | Reject product registration outside configured range |
| Passwords or credentials are mishandled | Medium | High | BCrypt password hashes, Spring Security, no entity exposure, environment configuration | Revoke/rotate exposed credentials and replace placeholder hashes |
| Database constraints are insufficient | Medium | High | Enforced PK/FK, unique constraints, check constraints, indexes, and entity mappings | Correct schema and migrate data before deployment |
| Database failure causes partial registration/payment | Medium | High | Transaction boundaries and rollback | Return database failure; do not confirm success; reconcile affected records |
| Search exposes too much or returns poor performance | Medium | Medium | Authorization, JPA queries, indexes, pagination/bounded retrieval | Review query plans and narrow retrieval |
| React submits invalid or stale product values | Medium | Medium | Frontend validation and backend revalidation against database product | Reject stale/invalid request and re-fetch current product |
| AI model configuration is unavailable or metadata is incomplete | Medium | Medium | Configured Spring AI model, model/prompt version fields, environment configuration | Log request failure and allow no unverified recommendation persistence |
| Product master data conflicts with policy history | Medium | Medium | Separate master and transaction data; avoid copying rules into transaction where prohibited | Flag master-data change for reconciliation; retain current policy terms |
| Sample data uses placeholder credentials | Low | High | Replace all placeholders with BCrypt hashes before implementation/demo | Do not start demo with placeholder password hashes |
| Scope expands into claim management | Medium | Medium | Explicitly exclude claims and 5.4 reconstruction | Keep claim tables future-enhancement work |
| Requirement coverage is incomplete | Medium | High | Maintain FR traceability and demonstrable tests for FR-1 through FR-5 | Add only missing in-scope implementation; do not alter source requirements |

---

## 9. Assumptions

### 9.1 Assessment and Scope Assumptions

1. `docs/ASSESSMENT-REQUIREMENTS.md` is the authoritative source of truth.
2. FR-1 through FR-5 and database design sections are mandatory implementation scope.
3. Claim-management tables are not mandatory for the current assessment.
4. Section 5.4 was not visible in the source material and has not been reconstructed or invented.
5. Physical database table names may differ if relationships and constraints remain maintained.
6. UUID or BIGINT may be used consistently for database identifiers.

### 9.2 Business and Data Assumptions

1. A customer can register multiple policies.
2. A customer policy can have multiple premium installments.
3. An installment can have multiple payment transactions.
4. A duplicate registration is prevented by the customer/product unique rule.
5. The insurance product master is authoritative for policy term, premium, sum insured, and entry ages.
6. Customer policy transactions preserve the financial values used at registration rather than being recomputed by a live product update.
7. Maturity date is calculated from policy start date and product term.
8. Total premium payable is calculated from the product premium amount, payment frequency, and policy duration.
9. A policy is not marked fully paid until every applicable installment is paid.
10. The supplied sample records are illustrative and internally consistent.

### 9.3 Authentication Assumptions

1. Configured Spring Security credentials identify customers.
2. Customer status supports active/inactive access decisions according to implementation.
3. Placeholder customer passwords are not production credentials.
4. Actual BCrypt password hashes replace every `{bcrypt}$2a$10$sample...` value.

### 9.4 AI Assumptions

1. Spring AI is configured with an available chat model.
2. The model name and version can be captured for audit.
3. Prompt version is managed in application configuration or code.
4. AI recommendations are advisory and must pass database eligibility and duplicate filters.
5. Recommendation results can include rank, explanation, and suitability metadata.

### 9.5 Payment Assumptions

1. Payment grace end date is one month after the relevant due date under the supplied rule.
2. A 10% penalty applies to outstanding premium when payment occurs after the one-month grace period.
3. Paid amount, penalty amount, and outstanding amount use `BigDecimal` and `NUMERIC(19,2)`.
4. A payment transaction has a unique transaction reference.
5. Partial payments do not complete an installment until the scheduled amount plus applicable valid penalty is paid.

### 9.6 Search and UI Assumptions

1. React is responsible for interactive validation and presentation.
2. Backend services revalidate all submitted requests.
3. Policy search supports all supplied combinations.
4. Pagination or bounded retrieval may be used even where the UI does not require every row.
5. No-match and no-policy states are presented as user-readable information.

### 9.7 Technology Assumptions

1. Java 21 is available for the build and runtime.
2. Spring Boot 3.5.7 is used for the backend.
3. PostgreSQL is the database.
4. React communicates with the backend through Axios.
5. Environment-specific application properties exist for database, security, and AI configuration.

---

## 10. Success Metrics

### 10.1 Functional Success Metrics

| Metric | Target/Acceptance Evidence |
|---|---|
| Authentication success | Valid configured customer credentials redirect to the dashboard; invalid credentials display an error |
| Dashboard isolation | 100% of tested dashboard requests return only the logged-in customer's policies |
| Empty dashboard state | A customer with no policy receives the specified informational message |
| Available-product filtering | 100% of active products are considered; all already-registered products are excluded |
| Registration from product | Register action opens registration with product fields pre-populated |
| Registration from recommendation | Register action opens registration with recommendation product fields pre-populated |
| Unique policy identifier | Every successful registration creates a unique policy number |
| Duplicate prevention | Re-registering the same customer/product returns a business-rule violation and creates no duplicate policy |
| Entry-age validation | Future DOB and out-of-range entry ages are rejected |
| Date/term validation | Maturity and commencement consistency and positive-term checks pass |
| Installment generation | Every successful policy receives the complete schedule for its term/frequency |
| Total premium accuracy | Total premium equals deterministic premium amount/frequency/term calculation |
| Payment status accuracy | Every installment ends in `PAID`, `PENDING`, `PARTIALLY_PAID`, or `OVERDUE` under the correct rule |
| Payment history | Successful payment records unique transaction, date, amount, penalty, and method |
| Payment constraints | Duplicate and above-outstanding payments are rejected |
| Policy fully paid status | Policy changes to fully paid only when all applicable installments are paid |
| Search coverage | Policy ID, customer name, and policy ID + DOB searches return all matching records |
| No-result handling | No-match and no-record searches display an appropriate message |

### 10.2 AI Success Metrics

| Metric | Acceptance Evidence |
|---|---|
| Age calculation | Current age is calculated with the Java Time API and stored in the request |
| Existing-policy exclusion | Recommended products exclude products already registered by the customer |
| Database restriction | 100% of generated recommendations reference active products present in PostgreSQL |
| Explainability | Each recommendation item includes a recommendation reason and suitability value |
| Registration integration | Every recommendation row contains a working Register action |
| Recommendation persistence | Request and item records are created and linked to the customer/product |
| Audit metadata | Model name, model version, prompt version, rank, and request time are stored |

### 10.3 Technical Success Metrics

| Metric | Acceptance Evidence |
|---|---|
| Java 21 usage | Implementation compiles and runs on Java 21 and demonstrates applicable Java 21 features |
| Spring Boot version | Backend is based on Spring Boot 3.5.7 |
| Backend stack | Spring Web, Spring Security, Spring Data JPA, and PostgreSQL are integrated |
| AI integration | Spring AI is configured and used for recommendation generation |
| React implementation | Functional components, Hooks, Axios, forms, tables, loading/error/success states are present |
| Architecture | Controller, service, repository, entity/DTO, and AI integration layers are separated |
| DTO safety | REST APIs do not expose JPA entities directly |
| Transactions | Registration and payment operations use transactional boundaries |
| Validation | Incoming request validation uses Bean Validation and service-level rules |
| Database | Required tables, relationships, constraints, and indexes exist |
| Data types | Financial values use NUMERIC(19,2), dates use DATE, and audit timestamps use TIMESTAMP WITH TIME ZONE |

### 10.4 Data Quality Success Metrics

| Metric | Acceptance Evidence |
|---|---|
| Unique identifiers | Duplicate email, product code, policy number, and transaction references are prevented |
| Referential integrity | Invalid customer, product, policy, installment, request, or item references are rejected |
| Positive financial values | Premium, coverage, and positive payment validations pass |
| Paid amount bounds | Paid amount remains from zero through scheduled amount plus applicable penalty |
| Recommendation integrity | Request/product combinations are unique and products exist and are active |
| Date integrity | Customer DOB is not future-dated |

### 10.5 Operational Readiness Success Metrics

| Metric | Acceptance Evidence |
|---|---|
| Error handling | Validation, database, missing-record, authentication, and business-rule failures return clear responses |
| Environment separation | Database, security, and AI settings are externally/environment configurable |
| UI feedback | Loading, success, and error states are visible for asynchronous operations |
| Search performance | Indexed JPA queries and pagination/bounded retrieval are demonstrable |
| Payment reconciliation | Total paid and remaining premium equal the sum of transaction/installment state |
| Requirement coverage | FR-1 through FR-5 are demonstrably implemented and linked to tests/UI/API behavior |

### 10.6 Assessment Completion Criteria

The project is complete when:

1. All five functional requirement areas are implemented.
2. React frontend and Spring backend communicate through REST APIs.
3. Spring Security authentication and customer-data isolation are demonstrated.
4. PostgreSQL contains the seven current-scope logical tables and relationships.
5. Database constraints, indexes, and data types are applied.
6. Policy registration creates policy and schedule records correctly.
7. Premium installments can be searched and paid according to all status and penalty rules.
8. AI recommendations are personalized, explainable, persisted, and restricted to active database products.
9. Policy search supports each required search criterion and handles no results.
10. Java 21 implementation expectations are demonstrably used.
11. No JPA entities are exposed directly by REST APIs.
12. Business validations and financial calculations remain independent of AI.
13. Sample records and BCrypt password preparation are available for initialization and demonstration.
14. No claim-processing or invented Section 5.4 scope is represented as implemented.

---

## 11. Requirement Traceability Summary

| Requirement Area | Primary Business Outcome | Key Functional Evidence | Key Database Evidence |
|---|---|---|---|
| FR-1 | Secure personalized policy view and product discovery | Login, dashboard, available products, registration navigation | customer, insurance_product, customer_policy |
| FR-2 | Personalized, explainable, persisted recommendations | Age calculation, eligible filtering, Spring AI recommendation, register action | ai_recommendation_request, ai_recommendation_item, insurance_product |
| FR-3 | Accurate policy registration | Pre-populated form, entry/financial/date validation, schedule generation | customer_policy, premium_installment |
| FR-4 | Accurate premium payment and history | Policy lookup, installment schedule, payment, penalty, status updates | premium_installment, premium_payment |
| FR-5 | Efficient policy/customer search | Policy ID, name, and DOB search with results and no-match state | customer_policy, customer, insurance_product |
| Database Design | Integrity and auditability | Entity relationships and constraints | Seven current-scope logical tables |
| Java 21 | Modern implementation | Records, Java Time, Optional, Streams, BigDecimal, switch/pattern matching | Not applicable |

---

**End of HealthDekho Business Analysis**
