---
title: "PRD: HealthDekho – Insurance Management System"
status: final
created: 2026-11-25
updated: 2026-11-25
---

# PRD: HealthDekho – Insurance Management System

## 1. Document Purpose

This Product Requirements Document defines the complete product scope for the HealthDekho Insurance Management System. It is the implementation specification for the Java Full-Stack with AI capstone assessment. It preserves the authoritative requirements from `ASSESSMENT-REQUIREMENTS.md` and the derived analysis in `BUSINESS-ANALYSIS.md`, including every mandatory functional requirement, validation and business rule, Java 21 implementation expectation, database constraint, architecture requirement, and AI recommendation restriction.

The target readers are product stakeholders, UX and frontend developers, backend developers, database engineers, AI integration developers, testers, and assessment reviewers.

The authoritative source is `docs/ASSESSMENT-REQUIREMENTS.md`. `docs/BUSINESS-ANALYSIS.md` provides supporting analysis and traceability. If either supporting document conflicts with the assessment, the assessment requirements prevail.

---

## 2. Product Vision

HealthDekho is a centralized, web-based Insurance Management System that replaces inefficient manual insurance operations with secure, auditable, and accurate digital workflows.

Customers will be able to authenticate, view their own policies, discover active products they have not already registered, receive personalized and explainable insurance recommendations, register eligible policies, review premium schedules and balances, submit premium payments, and search policies using the approved criteria.

HealthDekho will use Java 21 and Spring Boot 3.5.7 on the backend, Spring Security for authentication and controlled access, Spring Data JPA and PostgreSQL for normalized and transactional persistence, Spring AI for recommendation guidance, and React.js for the customer interface.

The product vision is not to replace deterministic insurance rules with AI. AI will provide personalized ranking and explanation only; eligibility, duplicate prevention, age, dates, total premiums, penalties, outstanding amounts, payment status, and database restrictions remain deterministic service-layer responsibilities.

---

## 3. Product Objectives

1. Centralize customer, policy, product, installment, payment, and recommendation information.
2. Provide secure authentication and ensure customers can access only their own dashboard information.
3. Show customers a complete personalized policy dashboard.
4. Exclude already registered products from available-product and AI-recommendation discovery.
5. Generate relevant, explainable, persisted AI recommendations only from active database products.
6. Automate policy registration, dates, total premium payable, policy identifiers, and installment schedules.
7. Enforce age, date, value, uniqueness, eligibility, and duplicate-registration rules.
8. Enable accurate premium payment processing, including partial payments and late-payment penalties.
9. Maintain immutable, auditable premium payment history.
10. Enable customer and policy search by policy identifier, customer name, and policy identifier plus date of birth.
11. Demonstrate enterprise architecture, Java 21 capabilities, PostgreSQL integrity, transaction management, and React REST integration.
12. Keep claim-management functionality outside the current assessment scope.

---

## 4. Business Goals

| Business Goal | Required Product Result |
|---|---|
| Reduce inefficient manual policy workflows | Centralized dashboard, discovery, registration, payment, and search journeys |
| Improve premium compliance monitoring | Installment schedule, statuses, outstanding balances, penalties, and payment history |
| Improve customer information visibility | Authenticated customer and policy views with controlled access |
| Reduce claim-evaluation delay | No claim-processing implementation is in scope; this goal remains outside the current assessment |
| Replace decentralized insurance management | PostgreSQL-backed master and transactional records |
| Provide personalized insurance guidance | Spring AI recommendations with reason and suitability, restricted to active database products |
| Protect financial accuracy | Deterministic `BigDecimal` calculations and transactional database updates |
| Improve operational traceability | Unique identifiers, audit timestamps, immutable payment records, and recommendation audit records |

---

## 5. Scope and Terminology

### 5.1 In-Scope Product

- Secure customer login.
- Personalized customer dashboard.
- Active-product discovery.
- AI recommendation generation and persistence.
- Policy registration.
- Premium installment generation.
- Premium search and payment processing.
- Customer/policy search.
- PostgreSQL database design and constraints.
- React frontend and Spring REST backend.
- Java 21 implementation demonstrations.

### 5.2 Explicitly Out of Scope

- Claim-management database tables.
- Claim-processing workflows.
- Reconstruction of assessment Section 5.4, which was not visible in the source material.
- Any AI-generated product that does not exist in the PostgreSQL product catalog.
- Any AI replacement of eligibility, duplicate, date, financial, payment, or outstanding-calculation rules.

### 5.3 Domain Terminology

- **Customer:** Authenticated insurance customer represented by the `customer` table.
- **Insurance Product:** Active or inactive master-catalog record in `insurance_product`.
- **Active Insurance Product:** Insurance product whose `active` value is true.
- **Customer Policy:** Registered policy owned by a customer in `customer_policy`.
- **Policy Identifier / Policy Number:** Unique business identifier for a registered policy.
- **Premium Installment:** One scheduled premium obligation associated with a customer policy.
- **Premium Payment:** Immutable transaction record associated with a premium installment.
- **Outstanding Premium:** Scheduled premium amount and applicable valid penalty less cumulative paid amount.
- **Recommendation Request:** One customer/AI recommendation interaction stored in `ai_recommendation_request`.
- **Recommendation Item:** One ranked database insurance product in `ai_recommendation_item`.
- **Grace Period End Date:** Date one month after the installment due date, representing the end of the applicable grace period.
- **Partial Payment:** A payment less than the remaining amount due on an installment.
- **Fully Paid Policy:** A policy for which all applicable premium installments are paid.

---

## 6. Product Principles

1. The authenticated customer is the ownership boundary for personalized policy data.
2. The database is the authoritative source for product eligibility and recommendation options.
3. Customer/product duplicate-registration is forbidden under the configured customer-policy uniqueness rule.
4. Every successful registration has a unique policy identifier.
5. Insurance calculations use `BigDecimal`, Java Time API types, and database `NUMERIC(19,2)` values.
6. AI provides explanation and ranking, not deterministic decisions.
7. JPA entities are never exposed directly through REST APIs.
8. Controllers do not own business logic.
9. Registration and payment changes are transactional.
10. Payment history is immutable.
11. All mandatory and conditional input is validated on both React and backend boundaries.
12. Search and retrieval are constrained, efficient, and paginated or bounded where appropriate.

---

# 7. Functional Requirements

## FR-1: Secure Authentication and Customer Dashboard

### FR-1.1: React Login

The system shall provide a React login interface for customer credentials.

**Consequences:**
- Spring Security authenticates the configured customer credentials.
- A valid customer is redirected to the personalized dashboard.
- An invalid credential submission displays an appropriate error message.
- Customer password values are stored as password hashes, not plaintext.
- Placeholder password values supplied in sample data are replaced with actual BCrypt hashes before implementation use.

### FR-1.2: Customer Access Isolation

The system shall ensure that an authenticated customer can access only that customer's dashboard information.

**Consequences:**
- The backend retrieves policies associated with the logged-in customer.
- Frontend hiding alone is insufficient; backend authorization and ownership checks are mandatory.
- Unauthorized or mismatched ownership requests receive appropriate exception handling and HTTP response status.

### FR-1.3: Personalized Dashboard

The system shall retrieve and display all insurance policies registered by the authenticated customer.

**The dashboard shall display:**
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

**Consequences:**
- The backend shall retrieve policies only through the authenticated customer's association.
- Premium Frequency shall be displayed as Monthly, Quarterly, Half-Yearly, or Yearly as applicable.
- A customer with no registered policy shall see an appropriate informational message.

### FR-1.4: Available Insurance Product Discovery

The system shall allow the authenticated customer to view active insurance products not already registered.

**Consequences:**
- The system retrieves all active products from PostgreSQL.
- The system retrieves the authenticated customer's registered policies.
- The system excludes products already registered according to the duplicate-registration rule.
- The result is presented in a tabular format.

**The available-product table shall display:**
- Product Code
- Policy Name
- Policy Type
- Policy Term
- Sum Insured
- Premium Frequency
- Premium Amount
- Register Action

### FR-1.5: Product-to-Registration Navigation

The system shall provide a Register button for every available insurance product.

**Consequences:**
- Selecting Register navigates to the React policy-registration interface.
- The form is automatically populated with the selected product's policy type, name, term, premium frequency, premium amount, and sum insured.

---

## FR-2: AI-Based Insurance Policy Recommendation

### FR-2.1: Recommendation Input

The customer dashboard shall provide an option to generate personalized insurance recommendations.

**The customer may provide one or more of:**
- Date of Birth.
- Insurance goals and preferences.
- Preferred policy term.
- Insurance type, wherever applicable.

**Consequences:**
- The frontend collects valid optional and conditional input.
- The backend validates the recommendation request.
- Supplied DOB that is in the future shall be rejected.

### FR-2.2: Deterministic Recommendation Preparation

Before invoking Spring AI, the system shall prepare a deterministic eligible-product set.

**Consequences:**
1. Customer age is calculated from Date of Birth using the Java Time API.
2. All active insurance products are retrieved from PostgreSQL.
3. The customer's existing registered policies are retrieved.
4. Insurance products already availed are excluded.
5. Optional and Stream API filtering is used as applicable.
6. The eligible-product set is passed to Spring AI as application database context.

### FR-2.3: Spring AI Recommendation Generation

The system shall integrate Spring AI with a configured AI model.

**Consequences:**
- Recommendations are generated using customer information, preferences, and eligible database products.
- The AI cannot add a product outside the retrieved database product set.
- The AI cannot return an already registered product.
- The AI cannot replace or alter deterministic eligibility and financial rules.
- Recommendation generation produces explainable text and suitability data.

### FR-2.4: Recommendation Persistence

The system shall persist each recommendation interaction against the authenticated customer.

**Recommendation Request data shall include:**
- Insurance goals.
- Preferred term.
- Preferred policy type.
- Calculated age.
- Model name.
- Model version.
- Prompt version.
- Requested timestamp.

**Recommendation Item data shall include:**
- Linked recommendation request.
- Linked insurance product.
- Rank order.
- Recommendation reason.
- Suitability.
- Selected-for-registration status.

**Consequences:**
- Recommendation request and recommendation item records are stored separately.
- Request/item combinations are unique.
- A recommendation item references an existing product that was active when generated.
- The model, version, prompt, timestamp, and explanations remain auditable.

### FR-2.5: Recommendation Display

The system shall display AI recommendations in a table.

**The table shall display:**
- Product Code
- Policy Name
- Policy Type
- Policy Term
- Sum Insured
- Premium Frequency
- Premium Amount
- AI-generated Recommendation Reason
- Suitability
- Register Action

**Consequences:**
- Every recommended product has a Register button.
- Register navigation opens the policy registration interface.
- The registration form is pre-populated with the recommended product.
- Generated recommendations are persisted against the customer.

### FR-2.6: Java 21 AI Implementation

The AI recommendation implementation shall demonstrate:
- Java records for request and response DTOs.
- `LocalDate` and Java Time API for age and date calculations.
- `Optional` for repository lookups.
- Stream API filtering and exclusion of existing policies.
- `Collectors` and appropriate collection operations.
- Pattern matching with `instanceof` where applicable.

---

## FR-3: Insurance Policy Registration

### FR-3.1: Registration Form

The React registration form shall display the authenticated customer and selected insurance product.

**The form shall capture/display:**

| Field | Required Behavior |
|---|---|
| Customer Name | Automatically populated from authenticated customer details |
| Date of Birth | Retrieved from customer information |
| Contact Information | Automatically populated from customer details |
| Policy Type | Retrieved from selected insurance product |
| Policy Name | Pre-populated from selected product |
| Policy Term | Automatically populated from product |
| Policy Start Date | Defaults to the current date |
| Policy Maturity Date | Automatically calculated using policy term |
| Premium Payment Frequency | Retrieved from selected product |
| Premium Amount | Retrieved from selected product |
| Sum Insured | Automatically populated from product |
| Total Premium Payable | Calculated using premium amount, payment frequency, and policy term |

### FR-3.2: Mandatory Registration Validation

The registration process shall validate all mandatory fields before submission.

**Consequences:**
- Bean Validation and service-level validation are applied.
- Missing or invalid mandatory fields are rejected.
- Frontend validation does not replace backend validation.

### FR-3.3: Customer Date-of-Birth Validation

The system shall reject a customer date of birth later than the current date.

**Consequences:**
- DOB on or before the current date is the only valid database/frontend state.
- Database constraint must enforce DOB less than or equal to `CURRENT_DATE`.

### FR-3.4: Entry-Age Validation

The system shall calculate the customer's age and verify it against the selected insurance product's minimum and maximum entry ages.

**Consequences:**
- Age is calculated using Java Time API/`LocalDate`.
- The customer is eligible only when age is at or above minimum entry age and at or below maximum entry age.
- An out-of-range customer cannot complete registration.

### FR-3.5: Date Consistency Validation

The system shall validate the logical consistency of policy commencement and maturity dates.

**Consequences:**
- Policy Start Date is the current date by default.
- Policy Maturity Date is derived from the policy term.
- Maturity occurs after commencement.
- Invalid date combinations are rejected.

### FR-3.6: Positive Financial and Term Validation

The system shall ensure that:
- Premium amount is positive.
- Sum insured is positive.
- Policy term is positive.
- Applicable schedule values are positive and internally consistent.

**Consequences:**
- Database constraints enforce positive product premium and sum insured.
- Rejected values do not create a policy or installment.

### FR-3.7: Unique Policy Identifier

Every successfully registered policy shall receive a unique policy identifier.

**Consequences:**
- `policy_number` is unique.
- Identifier generation does not create an identifier for a failed registration.

### FR-3.8: Duplicate Registration Prevention

The system shall prevent duplicate registration of the same insurance product by the same customer according to the customer/product duplicate-registration rule.

**Consequences:**
- `customer_id` plus `product_id` has a unique constraint.
- Service logic checks for an existing customer/product policy before registration.
- A duplicate registration returns a business-rule violation and does not create a policy.

### FR-3.9: Total Premium Payable Calculation

The system shall calculate total premium payable using premium amount, payment frequency, and policy duration.

**Consequences:**
- Calculations use `BigDecimal` for accuracy.
- Financial values use `NUMERIC(19,2)`.
- The calculated result is stored in `customer_policy.total_premium_payable`.

### FR-3.10: Premium Installment Schedule

The system shall generate a premium installment schedule for every newly registered policy.

**Consequences:**
- Installments have sequential installment numbers.
- Each installment has due date, grace period end date, scheduled amount, paid amount, and status.
- `policy_id` plus `installment_number` is unique.
- Schedule values are persisted with the customer policy.

### FR-3.11: Transactional Registration Persistence

The system shall store customer policy information and associated installment schedule in PostgreSQL using Spring Data JPA.

**Consequences:**
- Policy and schedule creation is transactional.
- Database failure or business-rule failure leaves no partial successful registration.
- A failed registration does not return a success confirmation or policy identifier.

### FR-3.12: Registration Confirmation

The system shall display the generated policy identifier and a successful registration confirmation.

**Consequences:**
- Confirmation occurs only after successful persistence.
- Validation, database, and business-rule errors receive appropriate user-facing and HTTP responses.

### FR-3.13: Java 21 Registration Implementation

The registration module shall demonstrate:
- Records for immutable request and response DTOs.
- `LocalDate` and Java Time API for date calculations and validation.
- `BigDecimal` for accurate financial calculations.
- `Optional` for repository lookups.
- Stream API and suitable collection operations.
- Transaction management.

---

## FR-4: Insurance Premium Payment Management

### FR-4.1: Policy Lookup for Payment

The React interface shall allow a customer to search for an existing policy using its unique policy identifier.

**The retrieved policy view shall display:**
- Policy Identifier
- Customer Name
- Policy Name
- Policy Term
- Policy Start Date
- Policy Maturity Date
- Total Premium Payable
- Total Premium Paid
- Total Remaining Premium Amount

### FR-4.2: Premium Installment Schedule Display

The system shall display all premium installments associated with the selected policy in a table.

**The table shall display:**
- Installment Number
- Premium Amount
- Due Date
- Grace Period End Date
- Payment Status
- Payment Selection

**Payment Status values shall be limited to:**
- `PAID`
- `PENDING`
- `PARTIALLY_PAID`
- `OVERDUE`

**Consequences:**
- A checkbox is available for selecting eligible pending installments.
- Sequential installment numbers are maintained.

### FR-4.3: Payment Selection and Input

The customer shall be able to select one or multiple pending premium installments and capture the premium amount paid.

**Consequences:**
- The request identifies one or more installments.
- The payment amount is validated as positive and within the outstanding amount.
- Partial payment is supported.
- Payment selection and transaction data are handled through Records and DTOs.

### FR-4.4: Transaction Recording

Every successful payment shall record:
- Installment.
- Unique transaction reference.
- Payment date.
- Amount paid.
- Penalty amount.
- Payment method.
- Created audit timestamp.

**Consequences:**
- `transaction_reference` is unique.
- `amount_paid` is greater than zero.
- Premium payment history is immutable.
- Each installment can have multiple payment transactions.

### FR-4.5: 10 Percent Late-Payment Penalty

When payment is made after the one-month grace period, the system shall apply a 10% penalty to the outstanding premium amount.

**Consequences:**
- Payment before or on the grace-period end date has zero penalty unless another policy rule establishes an applicable penalty.
- Payment after the grace-period end date calculates a 10% penalty on the outstanding premium amount.
- `penalty_amount` and recalculated outstanding amount use `BigDecimal` and `NUMERIC(19,2)`.
- Penalty calculation is deterministic and is not delegated to AI.

### FR-4.6: Payment Status Update

After successful payment, the system shall update installment and policy payment status.

**Consequences:**
- An installment with paid amount equal to all applicable scheduled and penalty amounts becomes `PAID`.
- An installment with paid amount greater than zero but less than its applicable obligation becomes `PARTIALLY_PAID`.
- A pending installment with no payment and future or current applicable due/grace state remains `PENDING`.
- An overdue state is applied for an unpaid or outstanding installment under the overdue business rule.
- Status processing may use switch expressions or pattern matching with switch.

### FR-4.7: Outstanding Premium Recalculation

The system shall automatically recalculate outstanding premium after every successful payment.

**Consequences:**
- Total paid is cumulative across payment transactions.
- Remaining premium is total premium payable less cumulative paid amount plus or minus applicable penalty logic as defined for the installment.
- The UI is updated with the recalculated balance.

### FR-4.8: Duplicate and Excess-Payment Prevention

The system shall prevent:
- Duplicate payments against the same scheduled installment beyond the allowed outstanding amount.
- Payments exceeding the outstanding amount.

**Consequences:**
- Duplicate payment means creating a repeated payment transaction when no outstanding amount remains or when the same payment operation is invalid under transaction rules.
- Above-outstanding requests are rejected.
- Partial payments remain valid while an outstanding amount remains.

### FR-4.9: Full-Payment Policy Status

The system shall mark a policy as fully paid only when all applicable premium installments have been paid.

**Consequences:**
- Payment of one or multiple installments does not mark the policy fully paid unless every applicable installment is paid.
- Policy status and total balances remain consistent after rollback or failure.

### FR-4.10: Transactional Payment Processing

Premium payment processing shall use transaction management.

**Consequences:**
- Payment history, installment status/amount, and policy totals update coherently.
- A failure rolls back the transaction.
- No partial payment or status update is confirmed after failure.

### FR-4.11: Java 21 Payment Implementation

The premium payment module shall demonstrate:
- Records for premium payment request and response DTOs.
- `YearMonth` for representing premium payment periods.
- `BigDecimal` for financial calculations.
- Switch expressions or pattern matching with switch for payment-status processing.
- Stream API and collection operations for payment records.
- Transaction management.

---

## FR-5: Customer Insurance Policy Search

### FR-5.1: Search Interface

The React search interface shall contain:
- Customer Name
- Policy Identifier
- Date of Birth

### FR-5.2: Supported Search Combinations

The system shall support:
1. Search using Policy Identifier.
2. Search using Customer Name.
3. Search using Policy Identifier and Date of Birth.

### FR-5.3: Search Validation

The system shall validate search criteria before processing.

**Consequences:**
- Unsupported, blank, or invalid combinations are rejected or produce clear frontend/backend validation feedback.
- DOB cannot be a future date in a DOB-based search.
- The backend repeats validation even if the React form performs validation.

### FR-5.4: Search Results

The system shall retrieve all policies matching supplied criteria and display:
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

### FR-5.5: No-Results Behavior

The system shall display an appropriate message when no matching policies are found.

### FR-5.6: Search Performance

The system shall use efficient Spring Data JPA queries.

**Consequences:**
- Search uses appropriate indexed fields.
- Pagination or bounded retrieval is supported for larger result sets.
- Search responses use Records/DTOs, not JPA entities.

### FR-5.7: Java 21 Search Implementation

The search module shall demonstrate:
- Records for search response DTOs.
- Stream API for entity-to-DTO conversion.
- `Collectors.groupingBy()` or other appropriate collectors where required.
- `Optional` for single-record lookups.
- Pagination for larger result sets.

---

# 8. Cross-Cutting Functional and Technical Requirements

## 8.1 Architecture

The system shall use a layered architecture with:
1. Controller Layer
2. Service Layer
3. Repository Layer
4. Entity and DTO Layer
5. AI Integration Layer

**Consequences:**
- REST requests are handled by controllers.
- Business logic is contained in the service layer.
- Repositories perform database operations.
- Entities model persistence.
- Records/DTOs transfer API information.
- JPA entities are not exposed directly through REST APIs.
- Spring AI interaction occurs through the AI integration layer.

## 8.2 Backend Technology

The backend shall use:
- Java 21, mandatory.
- Spring Boot 3.5.7.
- Spring Web.
- Spring Security.
- Spring Data JPA.
- PostgreSQL.
- Spring AI.
- Bean Validation.
- Appropriate exception handling and HTTP response status codes.

## 8.3 Frontend Technology

The frontend shall use React.js with:
- Functional components.
- React Hooks.
- Form handling and validation.
- Axios REST API integration.
- Search and filtering.
- Tabular presentation.
- Loading indicators.
- Success notifications.
- Appropriate error handling.

## 8.4 Configuration

The system shall maintain environment-specific configurations using appropriate application properties.

**Consequences:**
- Database configuration is environment-specific.
- Spring Security credential configuration is environment-specific.
- Spring AI model configuration is environment-specific.
- Placeholder or sample credentials shall not be used in production.

## 8.5 Exception Handling

The system shall provide appropriate exception handling and HTTP status codes for:
- Validation failures.
- Invalid credentials.
- Database failures.
- Business-rule violations.
- Missing policy or customer records.
- Unauthorized access.
- Duplicate or excessive payment attempts.

The React frontend shall present appropriate errors and loading indicators for asynchronous operations.

---

# 9. Database Requirements

## 9.1 PostgreSQL and Data Organization

- PostgreSQL shall be the relational database management system.
- Database structure shall be normalized.
- Primary keys, foreign keys, unique constraints, and indexes shall maintain integrity.
- UUID or BIGINT identifiers shall be used consistently.
- Financial values shall use `NUMERIC(19,2)`.
- Dates shall use `DATE`.
- Audit timestamps shall use `TIMESTAMP WITH TIME ZONE`.
- Insurance product master data is separate from customer policy transactions.
- Premium, policy duration, and insurance coverage rules are not duplicated across transactional tables.
- AI recommendation requests and items are stored separately.
- Recommendation prompts, model metadata, explanations, and selected products remain auditable.

## 9.2 Table: customer

**Purpose:** Store authenticated customer profile information.

**Columns:**
- `customer_id` – Primary Key.
- `email` – Unique.
- `password_hash`.
- `full_name`.
- `date_of_birth`.
- `phone`.
- `status`.
- `created_at`.
- `updated_at`.

**Constraints:**
- `date_of_birth <= CURRENT_DATE`.
- `email` is unique.
- `customer.status` is indexed.

## 9.3 Table: insurance_product

**Purpose:** Maintain the master catalog of available insurance products.

**Columns:**
- `product_id` – Primary Key.
- `product_code` – Unique.
- `policy_name`.
- `policy_type`.
- `term_months`.
- `premium_frequency`.
- `premium_amount`.
- `sum_insured`.
- `min_entry_age`.
- `max_entry_age`.
- `active`.

**Constraints:**
- `product_code` is unique.
- `premium_amount > 0`.
- `sum_insured > 0`.
- `active` is indexed.

## 9.4 Table: customer_policy

**Purpose:** Store insurance policies registered and owned by customers.

**Columns:**
- `policy_id` – Primary Key.
- `policy_number` – Unique.
- `customer_id` – Foreign Key.
- `product_id` – Foreign Key.
- `start_date`.
- `maturity_date`.
- `premium_frequency`.
- `premium_amount`.
- `sum_insured`.
- `total_premium_payable`.
- `status`.
- `created_at`.

**Constraints:**
- `policy_number` is unique.
- Unique constraint on `(customer_id, product_id)` under the duplicate-registration rule.
- Foreign key from `customer_id` to `customer`.
- Foreign key from `product_id` to `insurance_product`.
- `customer_id` is indexed.
- `status` is indexed.

## 9.5 Table: premium_installment

**Purpose:** Store scheduled premium obligations associated with a policy.

**Columns:**
- `installment_id` – Primary Key.
- `policy_id` – Foreign Key.
- `installment_number`.
- `due_date`.
- `grace_period_end_date`.
- `scheduled_amount`.
- `paid_amount`.
- `payment_status`.

**Constraints:**
- Unique combination of `(policy_id, installment_number)`.
- `paid_amount` must remain between zero and scheduled amount plus applicable penalty.
- Foreign key from `policy_id` to `customer_policy`.

## 9.6 Table: premium_payment

**Purpose:** Maintain immutable premium payment transaction history.

**Columns:**
- `payment_id` – Primary Key.
- `installment_id` – Foreign Key.
- `transaction_reference` – Unique.
- `payment_date`.
- `amount_paid`.
- `penalty_amount`.
- `payment_method`.
- `created_at`.

**Constraints:**
- `transaction_reference` is unique.
- `amount_paid > 0`.
- Foreign key from `installment_id` to `premium_installment`.
- `installment_id` is indexed.
- `payment_date` is indexed.

## 9.7 Table: ai_recommendation_request

**Purpose:** Store each customer interaction involving AI-based insurance recommendations.

**Columns:**
- `recommendation_request_id` – Primary Key.
- `customer_id` – Foreign Key.
- `insurance_goals`.
- `preferred_term`.
- `preferred_policy_type`.
- `calculated_age`.
- `model_name`.
- `model_version`.
- `prompt_version`.
- `requested_at`.

**Constraints:**
- Foreign key from `customer_id` to `customer`.
- `customer_id` is indexed.
- `requested_at` is indexed.

## 9.8 Table: ai_recommendation_item

**Purpose:** Store insurance products generated for a recommendation request.

**Columns:**
- `recommendation_item_id` – Primary Key.
- `recommendation_request_id` – Foreign Key.
- `product_id` – Foreign Key.
- `rank_order`.
- `recommendation_reason`.
- `suitability`.
- `selected_for_registration`.

**Constraints:**
- Unique combination of `(recommendation_request_id, product_id)`.
- Foreign key from `recommendation_request_id` to `ai_recommendation_request`.
- Foreign key from `product_id` to `insurance_product`.
- The referenced product must exist and be active when generated.

## 9.9 Entity Relationships

- One `customer` can register multiple `customer_policy` records.
- One `insurance_product` can be associated with multiple `customer_policy` records.
- One `customer` can generate multiple `ai_recommendation_request` records.
- One `customer_policy` can contain multiple `premium_installment` records.
- One `premium_installment` can have multiple `premium_payment` records.
- One `ai_recommendation_request` can generate multiple `ai_recommendation_item` records.
- One `insurance_product` can be associated with multiple `ai_recommendation_item` records.

## 9.10 Required Indexes

The database shall provide indexes for:
- `customer.status`
- `insurance_product.active`
- `customer_policy.customer_id`
- `customer_policy.status`
- `premium_payment.installment_id`
- `premium_payment.payment_date`
- `ai_recommendation_request.customer_id`
- `ai_recommendation_request.requested_at`

Additional indexes shall support dashboard, policy lookup, and customer name/DOB search.

## 9.11 Supplied Sample Data

The assessment supplies illustrative, internally consistent records for:
- Three customers.
- Three insurance products.
- Two customer policies.
- Four premium installments.
- Three premium payment transactions.
- Two AI recommendation requests.
- Three AI recommendation items.

Implementations shall initialize and demonstrate these records when appropriate.

Customer placeholders:
- Aarav Sharma: customer ID `1001`, DOB `1990-04-15`, phone `9876501001`.
- Meera Iyer: customer ID `1002`, DOB `1985-09-22`, phone `9876501002`.
- Rohan Verma: customer ID `1003`, DOB `2000-01-10`, phone `9876501003`.

Password values are placeholders and must be replaced with actual BCrypt password hashes.

The supplied insurance products are:
- `HD-TERM-001`, HealthDekho Secure Term, TERM, 240 months, MONTHLY, `1250.00`, sum insured `5000000.00`, age 18–60.
- `HD-HEALTH-001`, HealthDekho Family Health, HEALTH, 12 months, YEARLY, `18000.00`, sum insured `1000000.00`, age 18–65.
- `HD-SAV-001`, HealthDekho Smart Savings, SAVINGS, 120 months, QUARTERLY, `7500.00`, sum insured `1500000.00`, age 21–55.

---

# 10. Non-Functional Requirements

## NFR-1: Security

- Use Spring Security for authentication and authorization.
- Return an appropriate invalid-credentials error.
- Restrict each customer's dashboard and policies to that logged-in customer.
- Store password hashes.
- Do not expose JPA entities through REST APIs.
- Use DTOs.
- Protect policy, payment, and search operations within the controlled-access model.
- Enforce authorization in backend services, not only in UI controls.

## NFR-2: Data Integrity

- Use explicit primary and foreign keys.
- Use unique constraints and indexes.
- Use consistent UUID or BIGINT identifiers.
- Use `NUMERIC(19,2)` for financial values.
- Use `DATE` for dates.
- Use `TIMESTAMP WITH TIME ZONE` for audit timestamps.
- Keep paid amount within zero through scheduled amount plus applicable penalty.
- Keep product rules in the master and policy financial values in the transactional record.

## NFR-3: Transaction Reliability

- Registration policy and installment creation must be transactional.
- Payment history and installment/policy updates must be transactional.
- Failure must roll back partial changes.
- No success confirmation is issued for an unsuccessful transaction.

## NFR-4: Reliability and Error Handling

- Use appropriate HTTP response status codes.
- Handle validation, database, business-rule, missing-record, authentication, and unauthorized-access failures.
- React shall present appropriate loading, success, and error states.
- Invalid search criteria shall be rejected before processing.

## NFR-5: Usability

- React functional components and Hooks shall be used.
- Forms shall include frontend validation and clear field labels.
- Axios shall integrate REST APIs.
- Search and filtering shall be available.
- Information shall be presented in tables.
- Loading indicators, success notifications, and error handling shall be present.
- No-policy and no-results states shall be clear.

## NFR-6: Performance

- Use efficient Spring Data JPA queries.
- Apply indexes to frequent search and foreign-key fields.
- Use pagination or bounded retrieval for larger result sets.
- Avoid direct entity graph exposure through REST APIs.
- Use DTO projections or response mapping where appropriate.

## NFR-7: Maintainability

- Preserve Controller, Service, Repository, Entity/DTO, and AI Integration separation.
- Keep business logic in the service layer.
- Keep deterministic eligibility and financial logic outside AI.
- Use environment-specific application properties.
- Demonstrate Java 21 idioms specified in the assessment.

## NFR-8: Auditability

- Persist AI request and item metadata.
- Persist recommendation rank, reason, suitability, and selected status.
- Maintain immutable premium payment history.
- Preserve unique transaction references.
- Retain audit timestamps where defined.

## NFR-9: AI Safety

- Spring AI recommendations are limited to active database products.
- Existing policy products are excluded.
- Deterministic rules determine eligibility and financial values.
- AI explanations and suitability values are advisory.
- AI recommendations and request/item records are persisted.

---

# 11. User Stories

## Authentication and Dashboard

**US-1:** As a customer, I can log in securely so that I can access my insurance account.

**Acceptance:**
- Valid credentials redirect to the dashboard.
- Invalid credentials display an appropriate error.
- Spring Security performs authentication.

**US-2:** As a customer, I can view only my registered policies so that I can review my insurance coverage and dates.

**Acceptance:**
- Only policies associated with the logged-in customer are returned.
- The ten required dashboard fields are displayed.
- No-policy data displays an informational message.

**US-3:** As a customer, I can view active insurance products that I have not registered so that I can choose an eligible product.

**Acceptance:**
- Active products are retrieved.
- Already registered products are excluded.
- The eight required product fields are displayed.
- Every eligible product has Register.

## AI Recommendations

**US-4:** As a customer, I can provide DOB, goals, preferred term, and policy type so that the system can understand my insurance preferences.

**Acceptance:**
- All supported inputs are accepted by the React interface.
- Age is calculated using Java Time API.
- Future DOB is rejected.

**US-5:** As a customer, I can generate and review AI recommendations restricted to eligible database products.

**Acceptance:**
- Existing-policy products are excluded.
- Recommendations reference active products only.
- Product, reason, and suitability fields are displayed.
- Every recommendation has Register.

**US-6:** As a customer or HealthDekho reviewer, I can audit persisted recommendation requests and items.

**Acceptance:**
- Request and item tables are separate.
- Request stores goals, age, preferred values, model, prompt, and timestamp.
- Item stores rank, reason, suitability, selected status, and product.

## Registration

**US-7:** As a customer, I can open registration from an available or recommended product with relevant fields pre-populated.

**Acceptance:**
- Customer details are populated.
- Product fields are populated.
- Start date defaults to current date.
- Maturity date and total payable are calculated.

**US-8:** As a customer, I can register only an eligible, non-duplicate, valid policy.

**Acceptance:**
- All mandatory fields are present.
- Future DOB is rejected.
- Entry age is inside product min/max.
- Maturity is consistent.
- Premium, term, and sum insured are positive.
- Duplicate customer/product registration is rejected.

**US-9:** As a customer, I receive a unique policy identifier and confirmation after successful registration.

**Acceptance:**
- Policy identifier is unique.
- Policy and installment schedule are persisted.
- Success is displayed only after persistence.

## Payment

**US-10:** As a customer, I can open a policy by policy identifier and review its balance.

**Acceptance:**
- Nine required policy fields are displayed.
- All associated installments are shown.

**US-11:** As a customer, I can pay one or multiple eligible installments.

**Acceptance:**
- Eligible installments are selectable.
- Payment amount is captured.
- Status and outstanding amount update after success.
- Payment history is created.

**US-12:** As a customer, I am charged the 10% late penalty only when payment is made after the one-month grace period.

**Acceptance:**
- Grace-period date is shown.
- Payment after grace period adds 10% of outstanding premium.
- Payment before or on grace period receives no late penalty unless otherwise applicable.

**US-13:** As a customer, I can make partial payments but cannot pay twice without an outstanding amount or pay above the outstanding amount.

**Acceptance:**
- Partial payment updates `PARTIALLY_PAID`.
- Excess and invalid duplicate payment attempts are rejected.
- Paid amount remains within allowed bounds.

**US-14:** As a customer, I can see a policy as fully paid only after all installments are paid.

**Acceptance:**
- One paid installment does not mark the entire policy paid.
- Policy status changes only after all applicable installments are paid.

## Search

**US-15:** As a customer or authorized operations user, I can search policies by policy identifier.

**Acceptance:**
- Criteria are validated.
- All matching policies are returned.
- Required result fields are displayed.
- No results display an appropriate message.

**US-16:** As a customer or authorized operations user, I can search policies by customer name.

**Acceptance:**
- Valid name search uses efficient JPA queries.
- All matching policies are returned.
- Pagination or bounded retrieval is supported.

**US-17:** As a customer or authorized operations user, I can search policies by policy identifier and date of birth.

**Acceptance:**
- Both criteria are validated.
- Future DOB is rejected.
- Matching records show all required fields.

---

# 12. Acceptance Criteria and Use Cases

## UC-1: Customer Login

**Actor:** Customer

**Preconditions:**
- Customer record exists.
- Credentials are configured.

**Main Flow:**
1. Customer opens React login.
2. Customer enters credentials.
3. System submits credentials through Spring Security.
4. System validates customer.
5. System redirects to dashboard.

**Alternative/Exception:**
- Invalid credentials display an appropriate error.
- Unauthorized access is rejected.

**Postconditions:**
- Authenticated session exists.
- Dashboard is restricted to the customer.

## UC-2: Dashboard and Available-Product View

**Actor:** Customer

**Preconditions:**
- Customer is authenticated.

**Main Flow:**
1. Customer opens dashboard.
2. System retrieves customer policies.
3. System displays policy data.
4. System retrieves active products.
5. System excludes products already owned.
6. System displays remaining products.

**Alternative/Exception:**
- No policy: display informational message.
- No eligible product: display appropriate empty state.
- Backend error: display appropriate error.

**Postconditions:**
- Customer sees own policies and eligible products.

## UC-3: AI Recommendation

**Actor:** Customer

**Preconditions:**
- Customer is authenticated.
- AI model is configured.
- Active products exist.

**Main Flow:**
1. Customer provides optional recommendation inputs.
2. System calculates age.
3. System retrieves active products and existing policies.
4. System excludes duplicate/availed products.
5. Spring AI generates recommendations.
6. System validates all items against eligible database products.
7. System persists request and items.
8. System displays ranked recommendations with reason and suitability.

**Alternative/Exception:**
- Future DOB is rejected.
- AI/model failure provides appropriate error.
- AI output outside database set is rejected or filtered.
- Duplicate products are not shown.

**Postconditions:**
- No invalid product is recommended.
- Recommendation request and items are auditably persisted.

## UC-4: Policy Registration

**Actor:** Customer

**Preconditions:**
- Customer is authenticated.
- Selected product is active and eligible.

**Main Flow:**
1. Customer selects Register.
2. System navigates to registration form.
3. System pre-populates customer/product fields.
4. System calculates maturity date and total payable.
5. Customer submits.
6. System validates mandatory fields, DOB, age, dates, values, and duplicate rule.
7. System generates policy identifier.
8. System generates installment schedule.
9. Transaction persists policy and schedule.
10. System displays identifier and success confirmation.

**Alternative/Exception:**
- Validation or eligibility failure is returned.
- Duplicate customer/product registration is rejected.
- Database failure rolls back and returns error.

**Postconditions:**
- Policy and schedule exist only after successful transaction.

## UC-5: Premium Policy Review and Payment

**Actor:** Customer

**Preconditions:**
- Customer owns policy.
- Policy has installments.

**Main Flow:**
1. Customer opens policy lookup by identifier.
2. System retrieves policy and totals.
3. System displays installments.
4. Customer selects one or multiple eligible installments.
5. Customer enters premium amount and method.
6. System validates outstanding amount and installment state.
7. System calculates penalty if payment is late.
8. System records payment and updates status/totals.
9. System displays recalculated balances and history.

**Alternative/Exception:**
- Policy not found returns appropriate message/status.
- Excess or duplicate payment is rejected.
- Transaction failure rolls back changes.

**Postconditions:**
- Payment history remains accurate.
- Policy status is fully paid only if all installments are paid.

## UC-6: Policy Search

**Actor:** Customer or authorized operations user

**Preconditions:**
- Search interface is available.

**Main Flow:**
1. User enters policy identifier, customer name, or both policy identifier and DOB.
2. System validates criteria.
3. System performs JPA search.
4. System returns matching policy records.
5. System displays required fields and applies pagination/bounds.

**Alternative/Exception:**
- Invalid search criteria is rejected.
- Future DOB is rejected.
- No matches display an appropriate message.

**Postconditions:**
- Search result is accurate and access-controlled.

---

# 13. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Customer can access another customer's policy data | Medium | High | Spring Security, backend ownership checks, authenticated-customer repository filters |
| AI recommends unavailable, inactive, or duplicate products | Medium | High | Eligible database set, duplicate filtering, post-generation database validation |
| AI makes incorrect financial or suitability claims | Medium | High | AI is advisory; deterministic service calculations remain authoritative |
| Premium or penalty calculation is incorrect | Medium | High | `BigDecimal`, database NUMERIC data, transactional service logic, automated tests |
| Duplicate or excessive payment is accepted | Medium | High | Outstanding checks, uniqueness constraints, transactions |
| Policy registration is partially persisted | Medium | High | Registration transaction and rollback |
| Payment transaction is partially persisted | Medium | High | Payment transaction and rollback |
| Entry age is calculated incorrectly | Medium | High | Java Time API and product min/max age validation |
| Date or maturity schedule is inconsistent | Medium | High | LocalDate calculations and validation |
| Password hash data is exposed or placeholder credentials remain | Medium | High | BCrypt, environment config, no entity exposure |
| Database constraints do not enforce documented rules | Medium | High | Schema migrations/check constraints/unique constraints/indexes |
| Search is slow or exposes excessive records | Medium | Medium | JPA optimization, indexes, pagination/bounds |
| React submits stale or invalid product data | Medium | Medium | Frontend validation plus backend revalidation |
| AI model or metadata configuration is unavailable | Medium | Medium | Environment configuration and explicit model/prompt metadata persistence |
| Product master changes conflict with policy history | Medium | Medium | Master/transaction separation; preserve policy values |
| Claim scope accidentally expands | Medium | Medium | Explicit future-enhancement boundary |
| Section 5.4 or missing assessment details are invented | Low | Medium | Keep scope tied to visible requirements and state that 5.4 was unavailable |
| Placeholder sample passwords reach a demo or runtime | Low | High | Replace all sample password placeholders with real BCrypt hashes |
| Requirement coverage is incomplete | Medium | High | Stable FR IDs, acceptance criteria, and traceability review |

---

# 14. Constraints

## Mandatory Technology Constraints

- Java 21 is mandatory.
- Spring Boot 3.5.7 is mandatory.
- Spring Web is used for REST APIs.
- Spring Security is used for authentication and authorization.
- Spring Data JPA is used for database operations.
- PostgreSQL is used for persistence.
- Spring AI is used for AI recommendations.
- React.js is used for the frontend.

## Mandatory Architecture Constraints

- Use Controller, Service, Repository, Entity/DTO, and AI Integration layers.
- DTOs transfer API data.
- JPA entities are not exposed directly through REST APIs.
- Business logic stays in the service layer.
- Environment-specific configuration uses application properties.
- Transaction management is applied wherever required.

## Mandatory Data Constraints

- Financial values use `NUMERIC(19,2)`.
- Dates use `DATE`.
- Audit timestamps use `TIMESTAMP WITH TIME ZONE`.
- Use UUID or BIGINT identifiers consistently.
- Use primary keys, foreign keys, unique constraints, and indexes.
- Keep product master data separate from transaction data.
- Store AI recommendation requests and items separately.

## Mandatory Java 21 Constraints

- Use Records for applicable request/response DTOs.
- Use `LocalDate` and Java Time API for dates.
- Use `Optional` for repository lookups.
- Use Stream API and appropriate collection operations.
- Use `Collectors` for grouping/conversion operations where required.
- Use `BigDecimal` for financial calculations.
- Use `YearMonth` for payment periods.
- Use switch expressions or pattern matching with switch for status processing.
- Use pattern matching with `instanceof` where applicable.

## Mandatory Scope Constraint

- Claim-related database tables and claim processing are outside current scope.
- Section 5.4 was not visible in source material and shall not be reconstructed or invented.

---

# 15. Success Criteria

## Functional Success

1. Valid configured customer credentials can authenticate and redirect to a dashboard.
2. Invalid credentials display an appropriate error.
3. A dashboard returns only authenticated customer's policies.
4. No-policy customers see a clear informational message.
5. Active, non-duplicate products are listed.
6. Available and recommended products navigate to pre-populated registration.
7. Future DOB is rejected.
8. Entry age is enforced against configured product ages.
9. Maturity date, total premium, and installment schedule are accurate.
10. Duplicate registration is prevented.
11. A successful policy registration has a unique identifier and confirmation.
12. The policy payment page shows totals and the complete installment schedule.
13. One or multiple installments can be selected and paid.
14. 10% late penalty is applied only after the one-month grace period.
15. Partial payment, outstanding amount, and policy fully-paid status are accurate.
16. Excess and invalid duplicate payments are rejected.
17. Search supports policy identifier, customer name, and policy identifier plus DOB.
18. No-match searches display an appropriate message.

## AI Success

1. Spring AI is configured and used.
2. Customer age is calculated using Java Time API.
3. Active and existing policies are retrieved and existing products are excluded.
4. Every AI recommendation references an active PostgreSQL product.
5. AI recommendations include reason and suitability.
6. Register actions pre-populate the registration form.
7. Recommendation requests and items are persisted.
8. Model name/version, prompt version, rank, request time, and explanations are auditable.
9. AI does not alter deterministic eligibility or financial calculations.

## Data and Technical Success

1. PostgreSQL includes all seven current-scope logical tables.
2. Primary/foreign keys, unique constraints, check constraints, and indexes are demonstrable.
3. Financial/date/audit data types meet the assessment.
4. JPA entities are not returned directly by APIs.
5. React communicates through Axios REST APIs.
6. Loading, success, validation, and error states are displayed.
7. Java 21, Spring Boot 3.5.7, Spring Security, JPA, PostgreSQL, Spring AI, and React are integrated.
8. Applicable Java 21 features are demonstrably implemented.
9. Registration and payment use transaction management.
10. Password placeholders are replaced by BCrypt hashes.

## Assessment Completion Criteria

The product is complete when FR-1 through FR-5 are implemented and demonstrable; all seven current-scope database tables, relationships, constraints, and indexes are present; AI recommendations are restricted and persisted; premium payment and penalty rules are accurate; React/API communication is complete; Java 21 expectations are demonstrable; no JPA entity is exposed; and no claim or Section 5.4 functionality is represented as implemented beyond the source.

---

# 16. Requirement Traceability Summary

| Requirement Area | Primary Functional Capabilities | Key Database Tables | Key Java 21/AI/Frontend Requirements |
|---|---|---|---|
| FR-1 | Login, dashboard, available products, registration navigation | `customer`, `insurance_product`, `customer_policy` | Spring Security, React, Records/DTOs |
| FR-2 | AI recommendations, filtering, explanation, persistence | `ai_recommendation_request`, `ai_recommendation_item`, `insurance_product` | Spring AI, Java Time, Stream, Optional, Collectors |
| FR-3 | Eligibility validation, registration, identifier, schedule | `customer_policy`, `premium_installment` | Records, LocalDate, BigDecimal, Optional, Stream |
| FR-4 | Policy lookup, installment review, payment, penalty | `premium_installment`, `premium_payment` | Records, YearMonth, BigDecimal, switch/pattern matching, transactions |
| FR-5 | Policy search and no-match handling | `customer`, `customer_policy`, `insurance_product` | Records, Stream, Collectors, Optional, pagination |
| Database Design | Integrity, relationships, auditability | All seven logical tables | PostgreSQL, JPA, numeric/date/timestamp types |
| Architecture | Separation and API safety | All tables | Controller/Service/Repository/DTO/AI layers |

---

# 17. Assumptions and Open Items

## Assumptions

- The customer, operations, and assessment stakeholders use the product's web interface on a modern browser.
- The supplied sample records are illustrative and internally consistent.
- Product master rules remain authoritative for entry ages, term, premium, and coverage.
- A policy's registration values remain transactional values even if the product master later changes.
- Search authorization follows the application's controlled-access model.
- The payment grace period is one month after each installment due date.
- A 10% penalty applies to the outstanding premium amount for a payment after the grace period.
- Physical table names may be modified while relationships and constraints remain correct.

## Open Items

- Exact REST endpoint paths are implementation decisions, not supplied requirements.
- Exact React component structure and visual design are implementation decisions.
- The specific Spring AI chat model and deployment identifier are environment/configuration decisions.
- Payment methods are not enumerated; supported methods may include UPI, NET_BANKING, CARD and similar values shown in sample data, but no additional restriction is supplied.
- The exact mapping of `OVERDUE` versus `PENDING` for each due-date boundary is expressed by the functional status rules; implementation must define the status transition consistently and verifiably.
- Section 5.4 is unavailable and no requirement for it is reconstructed.

---

**End of Product Requirements Document**
