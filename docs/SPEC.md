---
id: SPEC-healthdekho-insurance-management-system
companions: []
sources:
  - docs/ASSESSMENT-REQUIREMENTS.md
  - docs/PRD.md
---

> **Canonical contract.** This SPEC is the complete implementation and verification contract for the HealthDekho Insurance Management System. Build and validate against this document and the two sources listed in frontmatter. Source documents are retained for traceability and rationale.

# HealthDekho – Insurance Management System

## WHY

HealthDekho is modernizing manual insurance operations that depend on disconnected handling of customer information, policy registration, premium collection, policy search, product recommendations, and claims. The manual model produces inefficient workflows, weak premium-compliance visibility, limited customer-preference insight, claim evaluation delays, and no centralized insurance view.

Build a centralized, secure, web-based Java and React insurance management application that gives customers a single view of owned policies, eligible products, AI guidance, registrations, premium schedules, payments, balances, and policy search. The mandate is to deliver enterprise-oriented architecture, deterministic rule enforcement, accurate financial processing, PostgreSQL integrity, controlled access, and auditable AI recommendations.

## CAPABILITIES

- **CAP-1: Customer authentication and authorized dashboard**
  - **intent:** A customer can authenticate and view only their own registered insurance policies.
  - **success:** Valid JWT-authenticated credentials redirect to the dashboard; invalid credentials produce an appropriate error; dashboard policy queries return only policies owned by the authenticated customer; no-policy customers see an informational state.

- **CAP-2: Dashboard policy presentation**
  - **intent:** A customer can review registered policy identifiers, names, types, terms, dates, premium frequency and amount, sum insured, and status.
  - **success:** Every dashboard result shows all required fields: Policy Identifier, Policy Name, Policy Type, Policy Term, Policy Start Date, Policy Maturity Date, Premium Frequency, Premium Amount, Sum Insured, and Policy Status.

- **CAP-3: Available active-product discovery**
  - **intent:** A customer can discover active insurance products they have not already registered.
  - **success:** The system retrieves active PostgreSQL products and the customer's existing policies, excludes products already registered under the duplicate-registration rule, and presents Product Code, Policy Name, Policy Type, Policy Term, Sum Insured, Premium Frequency, Premium Amount, and Register Action.

- **CAP-4: Product-to-registration handoff**
  - **intent:** A customer can open a pre-populated registration form from an available-product row.
  - **success:** Every eligible product has a Register action that navigates to registration and pre-populates customer and selected-product fields.

- **CAP-5: Personalized AI recommendations**
  - **intent:** A customer can request an explainable insurance recommendation using DOB, goals/preferences, preferred term, and insurance type.
  - **success:** The system calculates age with Java Time, retrieves active products and existing policies, excludes already availed products, invokes configured Spring AI, rejects any generated product outside the eligible database set, and displays Product Code, Policy Name, Policy Type, Policy Term, Sum Insured, Premium Frequency, Premium Amount, Recommendation Reason, Suitability, and Register Action.

- **CAP-6: Recommendation persistence and audit**
  - **intent:** HealthDekho can retain each recommendation interaction and ranked product item for audit.
  - **success:** A recommendation request stores customer, goals, preferred term/type, calculated age, model name/version, prompt version, and timestamp; each item stores request, product, rank, reason, suitability, and selected-for-registration status; request/product uniqueness and active product integrity are enforced.

- **CAP-7: Policy registration**
  - **intent:** A customer can register an eligible insurance product with correct customer, product, date, coverage, and premium values.
  - **success:** The React form pre-populates customer and product values, defaults Policy Start Date to the current date, calculates Maturity Date and Total Premium Payable, validates mandatory fields and business rules, creates a unique policy identifier, and persists policy plus installments in one transaction.

- **CAP-8: Registration validation and duplicate prevention**
  - **intent:** The system can prevent invalid, duplicate, or ineligible policies.
  - **success:** Mandatory fields pass validation; DOB is not future-dated; age is within the product minimum and maximum entry ages; commencement precedes maturity; premium amount, sum insured, and term are positive; customer/product duplicate registration is rejected; no partial policy or schedule is retained after failure.

- **CAP-9: Premium installment generation**
  - **intent:** A successful policy registration can produce a complete deterministic premium schedule.
  - **success:** Each policy has sequential installments with due date, grace-period end date, scheduled amount, paid amount, and status; `(policy_id, installment_number)` is unique; schedule creation is transactional with policy registration.

- **CAP-10: Premium policy lookup and schedule review**
  - **intent:** A customer can retrieve an existing policy by unique policy identifier and review its financial position and installments.
  - **success:** The system displays Policy Identifier, Customer Name, Policy Name, Policy Term, Policy Start Date, Policy Maturity Date, Total Premium Payable, Total Premium Paid, Total Remaining Premium, plus every installment's number, scheduled amount, due date, grace-period end date, payment status, and selection control.

- **CAP-11: Premium payment processing**
  - **intent:** A customer can pay one or multiple eligible pending premium installments accurately.
  - **success:** The system captures amount, date, transaction details, and method; records each immutable transaction; updates paid amount and status; recalculates outstanding premium; supports partial payments; rejects duplicate or above-outstanding payments; and marks the policy fully paid only when every applicable installment is paid.

- **CAP-12: Late-payment penalty**
  - **intent:** The system can apply the mandated grace-period penalty without letting AI or UI calculations determine policy finance.
  - **success:** Grace-period end date is shown as one month after the applicable due date; payments made after that date add exactly 10% of the outstanding premium amount; deterministic `BigDecimal` calculations update balances and status.

- **CAP-13: Customer and policy search**
  - **intent:** A customer or authorized operations user can find policies using Policy Identifier, Customer Name, or Policy Identifier plus Date of Birth.
  - **success:** Search criteria are validated, Spring Data JPA returns all matching records, pagination or bounded retrieval is supported, required result fields are displayed, and no-match results produce an appropriate message.

- **CAP-14: Database integrity and auditability**
  - **intent:** HealthDekho can persist normalized customer, product, policy, installment, payment, and recommendation records with enforced relationships and audit history.
  - **success:** PostgreSQL enforces the defined primary/foreign keys, unique constraints, indexes, positive financial values, date rules, paid bounds, and audit timestamps across all seven current-scope logical tables.

- **CAP-15: Enterprise API and frontend behavior**
  - **intent:** React users can interact with a secure, validated Spring REST application with clear asynchronous feedback.
  - **success:** Axios calls reach DTO-based REST endpoints; frontend validation and backend validation both operate; loading, success, and error states are shown; validation, database, business-rule, missing-record, authentication, and authorization failures return appropriate HTTP responses and user feedback.

## CONSTRAINTS

- Java 21 is mandatory.
- Spring Boot 3.5.7 is mandatory.
- Spring Web shall expose REST APIs.
- Spring Data JPA shall perform database operations and support pagination or bounded retrieval.
- PostgreSQL shall be the relational database.
- Spring Security shall authenticate customers and authorize access to customer-owned data.
- JWT authentication shall be used for authenticated API access; Spring Security shall verify and enforce the token and customer ownership boundary.
- Spring AI shall integrate with a configured chat model for recommendation generation.
- React shall use functional components, React Hooks, validated forms, Axios, search/filter controls, tables, loading indicators, success notifications, and appropriate error handling.
- REST communication shall use DTOs. JPA entities shall not be exposed directly through REST APIs.
- Request and response DTOs shall use Java 21 records where applicable, including AI, registration, payment, and search records.
- Financial calculations shall use `BigDecimal`; database financial values shall use `NUMERIC(19,2)`.
- Dates and age calculations shall use `LocalDate` and the Java Time API.
- Repository lookups shall use `Optional` where applicable.
- Product filtering, existing-policy exclusion, entity-to-DTO conversion, and payment/installment processing shall use Stream API and appropriate collection operations.
- `Collectors` and `Collectors.groupingBy()` shall be used where grouping or collection transformation is appropriate.
- Policy registration and premium payment processing shall use transaction management.
- AI shall not replace deterministic DOB, entry-age, duplicate, date, premium, penalty, outstanding balance, or payment-status calculations.
- AI output shall contain only active products retrieved from the application database and shall exclude already availed products.
- AI recommendation request and item data shall be stored separately.
- A recommendation item shall reference a product that exists and was active when generated.
- Request and item audit data shall retain goals, preferred term/type, age, model name/version, prompt version, rank, reason, suitability, selected status, and timestamp.
- Password data shall be stored as password hashes; supplied `{bcrypt}$2a$10$sample...` placeholders shall be replaced with actual BCrypt hashes.
- Database identifiers shall use UUID or BIGINT consistently.
- Date columns shall use `DATE`; audit timestamps shall use `TIMESTAMP WITH TIME ZONE`.
- The database shall separate insurance product master rules from customer policy transactions.
- Premium, policy duration, and sum-insured rules shall not be duplicated into transactional tables.
- `customer.email` shall be unique; `customer.date_of_birth <= CURRENT_DATE`; `customer.status` shall be indexed.
- `insurance_product.product_code` shall be unique; premium amount and sum insured shall be greater than zero; `insurance_product.active` shall be indexed.
- `customer_policy.policy_number` shall be unique; `(customer_id, product_id)` shall be unique for duplicate-registration prevention; customer and status fields shall be indexed.
- `premium_installment` shall have unique `(policy_id, installment_number)` and paid amount between zero and scheduled amount plus applicable penalty.
- `premium_payment.transaction_reference` shall be unique; `amount_paid > 0`; installment and payment-date fields shall be indexed.
- `ai_recommendation_request.customer_id` and `requested_at` shall be indexed.
- `(recommendation_request_id, product_id)` shall be unique in `ai_recommendation_item`.
- Customer policy and installment data shall be persisted in the same registration transaction.
- Premium payment history and installment/policy updates shall be persisted in the same payment transaction.
- A 10% penalty shall apply to the outstanding premium amount when payment occurs after the one-month grace period.
- `PAID`, `PENDING`, `PARTIALLY_PAID`, and `OVERDUE` are the permitted premium installment statuses.
- Duplicate payments and payments exceeding outstanding amount are forbidden.
- Partial payments are allowed.
- A policy is fully paid only when all applicable installments are paid.
- The controller, service, repository, entity/DTO, and AI integration layers shall remain separated.
- Business logic shall remain in the service layer.
- Environment-specific database, security, JWT, and AI settings shall use application properties.
- Validation, database, business-rule, missing-record, authentication, and authorization failures shall use appropriate exception handling and HTTP response status codes.
- Indexed JPA queries and pagination or bounded retrieval shall support policy and customer search.
- Claim-management database tables and claim-processing workflows are not in the current implementation scope.
- Section 5.4 of the assessment source was unavailable and shall not be reconstructed or invented.

## NON-GOALS

- Claim processing and claim-management database implementation.
- Reconstruction or implementation of an unseen assessment Section 5.4.
- A claim that the manual claim-processing problem is solved by this assessment scope.
- AI as the authority for eligibility, duplicate prevention, date consistency, financial calculations, penalties, outstanding balances, or payment status.
- AI-generated products that do not exist in or are inactive in the PostgreSQL product catalog.
- Public or production disclosure of customer, policy, or payment data outside controlled access.
- Replacement of DTO/validation/transaction boundaries with direct JPA entity REST exposure.
- Unbounded policy or customer search results.
- A different payment, penalty, or duplicate-registration policy than stated in the assessment.

## SUCCESS SIGNALS

- **Authentication:** Valid credentials authenticate through JWT and Spring Security and open a dashboard containing only the customer's policies; invalid credentials produce a clear error.
- **Dashboard:** Registered policies show all ten required fields, and no-policy customers see an appropriate informational message.
- **Discovery:** Active, non-registered products are listed with all eight required fields and a working Register action.
- **Recommendation:** Every displayed recommendation exists in the active PostgreSQL catalog, excludes the customer's existing products, includes an explainable reason and suitability, has a working Register action, and creates persisted request/item audit records.
- **Registration:** Eligible customers register valid policies with pre-populated values, accurate maturity and total premium, unique policy identifiers, complete installment schedules, and no partial persistence after failure.
- **Validation:** Future DOB, out-of-range entry age, inconsistent dates, non-positive financial values, duplicates, and missing mandatory fields are demonstrably rejected.
- **Payment:** A selected policy shows the nine required policy totals and complete schedule; late payments add exactly 10% after grace; partial and full-payment statuses reconcile; duplicate/excess payments fail; policy status becomes fully paid only after all installments are paid.
- **Search:** Policy Identifier, Customer Name, and Policy Identifier plus DOB retrieve all matching policies or a clear no-results state with validated, bounded, paginated queries.
- **Database:** All seven current-scope logical tables, relationships, keys, uniqueness rules, checks, indexes, data types, and sample records are demonstrable.
- **Architecture:** Controller, service, repository, entity/DTO, and AI integration boundaries are separated; JPA entities are not exposed; REST failures are handled; registration and payment are transactional.
- **Technology:** The project compiles and runs with Java 21 and Spring Boot 3.5.7 and demonstrates Spring Security/JWT, Spring Data JPA, PostgreSQL, Spring AI, React, Records, `BigDecimal`, `LocalDate`, `Optional`, Stream API, and transaction management.
- **Assessment completeness:** FR-1 through FR-5, the full current-scope database design, all Java 21 implementation expectations, all AI constraints, and all supplied sample data requirements are implemented without claim scope or invented Section 5.4.

## ASSUMPTIONS

- The React application runs as a web client and uses JWT for authenticated API access.
- JWT configuration, expiration, secret/key source, and refresh-token behavior are deployment decisions that are not specified by the assessment.
- The supplied customer, product, policy, installment, payment, and AI records are illustrative initialization/test data.
- Password placeholder values are demonstration-only and are replaced with actual BCrypt hashes.
- The policy Start Date defaults to the current date and maturity is calculated from the selected product term.
- The grace-period end date is one month after the installment due date.
- Physical table names may differ while all relationships and constraints remain intact.
- The AI model name, version, prompt version, and deployment configuration are environment/configuration values that must be audited.
