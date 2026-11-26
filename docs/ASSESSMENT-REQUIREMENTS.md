# Java FDE Capstone Assessment

# HealthDekho – Insurance Management System

## Application Overview

**Application Name:** HealthDekho – Insurance Management System

**Assessment Type:** Java Full-Stack with AI – Capstone Assessment

**Technology Stack:** Java 21 | Spring Boot 3.5.7 | Spring Data JPA | PostgreSQL | Spring AI | React

**Assessment Objective:** To design and develop a complete, enterprise-oriented insurance management application using modern full-stack technologies and AI-assisted capabilities.

---

# 1. Business Scenario

HealthDekho is an insurance service provider looking to modernize its existing insurance operations by introducing a centralized, web-based Insurance Management System.

At present, the organization depends on manual processes to manage customer information, register insurance policies, collect premiums, search policies, recommend suitable insurance products and process claims.

These manual operations have created several challenges, including:

- Inefficient operational workflows.
- Difficulties in monitoring premium payment compliance.
- Limited visibility into customer information and preferences.
- Delays in evaluating insurance claims.
- Lack of centralized insurance management.

To overcome these limitations, HealthDekho plans to introduce a modern full-stack application that automates its insurance operations and uses AI to provide personalized insurance policy recommendations.

You are responsible for designing and implementing this application using the specified technology stack.

### Expected Application Capabilities

The application should support the following functionalities:

1. Secure customer authentication and controlled access.
2. A personalized dashboard showing all insurance policies registered by the customer.
3. A listing of available insurance products that the customer has not previously registered for.
4. AI-powered insurance recommendations based on customer information and preferences.
5. Registration of insurance policies from both available-product listings and AI-generated recommendations.
6. Premium payment management, including payment history and outstanding balances.
7. Insurance policy searching using relevant customer and policy information.

The solution should follow enterprise-level development practices, maintain proper architectural separation, ensure data integrity, enforce business rules and provide effective communication between the frontend and backend.

---

# 2. Technology and Implementation Requirements

## 2.1 Backend Technologies

The backend must use the following technologies:

- Java 21 (Mandatory).
- Spring Boot 3.5.7.
- Spring Web for developing REST APIs.
- Spring Security for authentication and authorization.
- Spring Data JPA for database operations.
- PostgreSQL for relational database management.
- Spring AI for AI-powered functionality.
- Bean Validation for validating incoming requests.
- Appropriate exception handling and HTTP response status codes.

## 2.2 Frontend Technologies

The frontend should be developed using React.js and must include:

- Functional components and React Hooks.
- Form handling and validation.
- REST API integration using Axios.
- Search and filtering functionality.
- Tabular presentation of information.
- Loading indicators.
- Success notifications.
- Appropriate error handling.

## 2.3 Application Architecture Guidelines

The application must follow a layered architecture consisting of:

1. Controller Layer
2. Service Layer
3. Repository Layer
4. Entity and DTO Layer
5. AI Integration Layer

The following architectural guidelines must be followed:

- Use DTOs to transfer information between the frontend and backend.
- Define appropriate entity relationships and database constraints.
- Keep business logic within the service layer.
- Do not expose JPA entities directly through REST APIs.
- Maintain environment-specific configurations using appropriate application properties.
- Apply transaction management wherever required.
- Store AI-generated recommendations in the database wherever specified.
- AI must not replace deterministic business validations or financial calculations.

---

# 3. Functional Requirements

## FR-1: Customer Dashboard, Policy Discovery and Registration

**Business Objective:** Provide customers with a personalized dashboard where they can review their existing insurance policies, discover available insurance products and initiate registration for suitable policies.

### A. Customer Authentication

The application must provide a secure customer login mechanism.

Requirements:

- Develop a login interface using React.js.
- Implement authentication through Spring Security.
- Verify customers using the configured credentials.
- Redirect authenticated customers to their dashboard.
- Display an appropriate error message when invalid credentials are provided.
- Ensure customers can access only their own dashboard information.

### B. Customer Dashboard

Develop a personalized dashboard displaying all insurance policies registered by the currently authenticated customer.

The backend must retrieve policies associated with the logged-in customer.

The dashboard should display the following information:

| Field                | Description                               |
| -------------------- | ----------------------------------------- |
| Policy Identifier    | Unique insurance policy number            |
| Policy Name          | Name of the registered insurance product  |
| Policy Type          | Insurance category                        |
| Policy Term          | Total duration of the policy              |
| Policy Start Date    | Date on which the policy begins           |
| Policy Maturity Date | Date on which the policy matures          |
| Premium Frequency    | Monthly, Quarterly, Half-Yearly or Yearly |
| Premium Amount       | Amount payable for each installment       |
| Sum Insured          | Total insurance coverage                  |
| Policy Status        | Current status of the insurance policy    |

If the customer has not registered any insurance policy, the application must display an appropriate informational message.

### C. View Available Insurance Policies

The application must provide a section where customers can explore insurance products available for registration.

Requirements:

- Retrieve all active insurance products from the PostgreSQL database.
- Retrieve the insurance policies already registered by the authenticated customer.
- Exclude products for which the customer has already registered a policy according to the defined duplicate-registration rules.
- Display the remaining eligible products in a tabular format.

The table should contain:

| Field             | Description                                   |
| ----------------- | --------------------------------------------- |
| Product Code      | Unique code assigned to the insurance product |
| Policy Name       | Name of the insurance product                 |
| Policy Type       | Insurance category                            |
| Policy Term       | Duration of the insurance policy              |
| Sum Insured       | Total insurance coverage                      |
| Premium Frequency | Frequency of premium payments                 |
| Premium Amount    | Amount payable per installment                |
| Action            | Register button                               |

Additional requirements:

- Provide a Register button for every available insurance product.
- When the customer clicks Register, navigate to the policy registration interface.
- Automatically populate the registration form with the selected product's information.

---

## FR-2: AI-Based Insurance Policy Recommendation

**Business Objective:** Generate personalized and explainable insurance recommendations using Spring AI while ensuring that recommendations are restricted to eligible insurance products available in the application's database.

### A. Generate AI-Based Recommendations

Provide an option on the customer dashboard that allows customers to generate personalized insurance policy recommendations.

Customers should be able to provide one or more of the following inputs:

- Date of Birth (DOB).
- Insurance goals and preferences.
- Preferred policy term.
- Insurance type, wherever applicable.

### B. Recommendation Processing

The application must perform the following operations:

1. Calculate the customer's current age using the Java Time API.
2. Retrieve all active insurance products from the database.
3. Retrieve the customer's existing registered policies.
4. Exclude insurance products that the customer has already availed.
5. Integrate Spring AI with a configured AI model.
6. Generate personalized recommendations based on customer information, preferences and available insurance products.
7. Ensure that recommendations contain only products retrieved from the application database.
8. Save generated recommendations against the respective customer.

### C. Display AI Recommendations

Display the generated recommendations in a tabular format.

| Field                 | Description                                              |
| --------------------- | -------------------------------------------------------- |
| Product Code          | Unique insurance product code                            |
| Policy Name           | Name of the recommended insurance product                |
| Policy Type           | Insurance category                                       |
| Policy Term           | Duration of the policy                                   |
| Sum Insured           | Insurance coverage amount                                |
| Premium Frequency     | Frequency of premium payment                             |
| Premium Amount        | Amount payable per installment                           |
| Recommendation Reason | AI-generated explanation for the recommendation          |
| Suitability           | How well the product matches the customer's requirements |
| Action                | Register button                                          |

Additional requirements:

- Provide a Register button against every recommended product.
- On clicking Register, navigate to the policy registration interface.
- Pre-populate the registration form with the selected product information.
- Persist generated recommendations in the database against the respective customer.

### D. Java 21 Implementation Expectations

The implementation should demonstrate the following Java 21 features:

- Records for request and response DTOs.
- LocalDate and Java Time API for date-related calculations.
- Optional for repository lookups.
- Stream API for filtering available insurance products and excluding existing policies.
- Collectors and appropriate collection operations.
- Pattern matching with instanceof wherever applicable.

---

## FR-3: Insurance Policy Registration

**Business Objective:** Allow customers to register new insurance policies while automatically calculating policy-related financial information and important dates.

### A. Policy Registration Interface

Develop a React-based registration form that displays customer information and the selected insurance product details.

The following information must be captured and displayed:

| Field                     | Expected Behaviour                                                 |
| ------------------------- | ------------------------------------------------------------------ |
| Customer Name             | Automatically populated using the authenticated customer's details |
| Date of Birth             | Retrieved from customer information                                |
| Contact Information       | Automatically populated from customer details                      |
| Policy Type               | Retrieved from the selected insurance product                      |
| Policy Name               | Pre-populated using the selected product                           |
| Policy Term               | Automatically populated from product information                   |
| Policy Start Date         | Defaults to the current date                                       |
| Policy Maturity Date      | Automatically calculated using the policy term                     |
| Premium Payment Frequency | Retrieved from the selected product                                |
| Premium Amount            | Retrieved from the selected insurance product                      |
| Sum Insured               | Automatically populated from product information                   |
| Total Premium Payable     | Calculated using premium amount, payment frequency and policy term |

### B. Business and Validation Requirements

The registration process must enforce the following rules:

1. Validate all mandatory fields before submitting the registration request.
2. Ensure that the customer's date of birth is not a future date.
3. Verify customer eligibility against the minimum and maximum entry ages configured for the insurance product.
4. Validate the logical consistency of policy commencement and maturity dates.
5. Ensure that premium amount, sum insured and policy term are positive.
6. Generate a unique policy identifier for every successfully registered policy.
7. Prevent duplicate registration of the same insurance product by the same customer according to the defined business rules.
8. Calculate the total premium payable using the selected premium frequency and policy duration.
9. Generate a premium installment schedule for the newly registered policy.
10. Store customer policy information and its associated installment schedule in PostgreSQL using Spring Data JPA.
11. Display the generated policy identifier and a successful registration confirmation.
12. Handle validation errors, database failures and business-rule violations appropriately.

### C. Java 21 Implementation Expectations

The registration module should demonstrate:

- Records for immutable request and response DTOs.
- LocalDate and Java Time API for date calculations and validation.
- BigDecimal for accurate financial calculations.
- Optional for repository lookup operations.
- Stream API and suitable collection operations.

---

## FR-4: Insurance Premium Payment Management

**Business Objective:** Allow customers to retrieve an existing insurance policy, review its premium installment schedule and update payment information whenever a premium payment is made.

### A. Policy Search

Develop a React interface that allows customers to search for an existing insurance policy using its unique policy identifier.

After retrieving the policy, display:

1. Policy Identifier.
2. Customer Name.
3. Policy Name.
4. Policy Term.
5. Policy Start Date.
6. Policy Maturity Date.
7. Total Premium Payable.
8. Total Premium Paid.
9. Total Remaining Premium Amount.

### B. Premium Payment Schedule

Display all premium installments associated with the selected policy in a tabular format.

| Field                 | Description                                          |
| --------------------- | ---------------------------------------------------- |
| Installment Number    | Sequential installment number                        |
| Premium Amount        | Scheduled premium amount                             |
| Due Date              | Premium installment due date                         |
| Grace Period End Date | Last date of the applicable grace period             |
| Payment Status        | PAID / PENDING / PARTIALLY_PAID / OVERDUE            |
| Payment Selection     | Checkbox for selecting eligible pending installments |

### C. Premium Payment Processing

Allow customers to select one or multiple pending premium installments and update their payment information.

The application must implement the following functionality:

- Capture the premium amount paid by the customer.
- Automatically update the payment status after successful payment.
- Record the payment date and transaction details.
- Apply a 10% penalty to the outstanding premium amount when payment is made after the one-month grace period.
- Automatically recalculate the outstanding premium amount.
- Maintain an accurate premium payment history.
- Prevent duplicate payments against the same scheduled installment.
- Prevent payments exceeding the outstanding amount.
- Support partial payments wherever applicable.
- Mark a policy as fully paid only when all applicable premium installments have been paid.

### D. Java 21 Implementation Expectations

The payment management module should demonstrate:

- Records for premium payment request and response DTOs.
- YearMonth for representing premium payment periods.
- BigDecimal for financial calculations.
- Switch expressions or pattern matching with switch for payment-status processing.
- Stream API and collection operations for processing payment records.
- Transaction management for payment processing.

---

## FR-5: Customer Insurance Policy Search

**Business Objective:** Enable users to retrieve and review insurance policies associated with customers using different search criteria.

### A. Search Interface

Develop a React-based search interface containing the following fields:

- Customer Name.
- Policy Identifier.
- Date of Birth.

The application must support the following search options:

1. Search using Policy Identifier.
2. Search using Customer Name.
3. Search using Policy Identifier and Date of Birth.

### B. Search Results

Retrieve all matching insurance policies and display them in a tabular format.

| Field                  | Description                  |
| ---------------------- | ---------------------------- |
| Policy Identifier      | Unique policy reference      |
| Customer Name          | Customer's full name         |
| Date of Birth          | Customer's date of birth     |
| Policy Name            | Registered insurance product |
| Policy Type            | Insurance category           |
| Policy Start Date      | Policy commencement date     |
| Policy Maturity Date   | Policy maturity date         |
| Total Premium Payable  | Total policy premium         |
| Premium Payment Status | Current payment status       |
| Total Premium Paid     | Cumulative paid amount       |
| Remaining Premium      | Outstanding premium amount   |

### C. Additional Requirements

- Retrieve all insurance policies matching the supplied search criteria.
- Display an appropriate message when no matching records are found.
- Validate search criteria before processing.
- Implement efficient database queries using Spring Data JPA.
- Support pagination or bounded result retrieval wherever appropriate.

### D. Java 21 Implementation Expectations

The search module should demonstrate:

- Records for search response DTOs.
- Stream API for converting entity objects into DTOs.
- Collectors.groupingBy() or other appropriate collectors wherever required.
- Optional for single-record lookups.
- Pagination for handling larger result sets.

---

# 5. Database Design

## 5.1 Database Design Principles

The application must use PostgreSQL as its relational database management system.

The database should follow proper normalization and maintain data integrity through explicit primary keys, foreign keys, unique constraints and indexes on frequently searched fields.

### Identifier and Data-Type Standards

- Use UUID or BIGINT identifiers consistently across the database.
- Store financial values using NUMERIC(19,2).
- Store dates using the DATE data type.
- Store audit timestamps using TIMESTAMP WITH TIME ZONE.

### Data Organization

- Keep insurance product master information separate from customer policy transactions.
- Avoid duplicating premium, policy duration and insurance coverage rules across transactional tables.
- Store AI recommendation requests and recommendation items separately.
- Maintain recommendation prompts, model metadata, generated explanations and selected products for auditability.

### Claim Management Scope

Claim-related database tables are considered part of future enhancements and are not mandatory for the current assessment implementation.

---

## 5.2 Current-Scope Database Tables

The following seven logical database tables support functional requirements FR-1 through FR-5.

Physical table names can be modified if required, provided that the defined relationships, constraints and auditability are maintained.

### 1. customer

**Purpose:** Stores authenticated customer profile information.

**Key Columns:**

- customer_id – Primary Key.
- email – Unique.
- password_hash.
- full_name.
- date_of_birth.
- phone.
- status.
- created_at.
- updated_at.

**Core Constraints and Indexes:**

- date_of_birth must be less than or equal to CURRENT_DATE.
- Customer status should be indexed.

### 2. insurance_product

**Purpose:** Maintains the master catalog of available insurance products.

**Key Columns:**

- product_id – Primary Key.
- product_code – Unique.
- policy_name.
- policy_type.
- term_months.
- premium_frequency.
- premium_amount.
- sum_insured.
- min_entry_age.
- max_entry_age.
- active.

**Core Constraints and Indexes:**

- premium_amount must be greater than zero.
- sum_insured must be greater than zero.
- The active field should be indexed.

### 3. customer_policy

**Purpose:** Stores insurance policies registered and owned by customers.

**Key Columns:**

- policy_id – Primary Key.
- policy_number – Unique.
- customer_id – Foreign Key.
- product_id – Foreign Key.
- start_date.
- maturity_date.
- premium_frequency.
- premium_amount.
- sum_insured.
- total_premium_payable.
- status.
- created_at.

**Core Constraints and Indexes:**

- Apply a unique constraint on customer_id and product_id according to the defined duplicate-registration rule.
- Index customer_id and status.

### 4. premium_installment

**Purpose:** Stores scheduled premium payment obligations associated with an insurance policy.

**Key Columns:**

- installment_id – Primary Key.
- policy_id – Foreign Key.
- installment_number.
- due_date.
- grace_period_end_date.
- scheduled_amount.
- paid_amount.
- payment_status.

**Core Constraints and Indexes:**

- Maintain a unique combination of policy_id and installment_number.
- paid_amount must remain between zero and the scheduled amount plus applicable penalty.

### 5. premium_payment

**Purpose:** Maintains an immutable history of premium payment transactions.

**Key Columns:**

- payment_id – Primary Key.
- installment_id – Foreign Key.
- transaction_reference – Unique.
- payment_date.
- amount_paid.
- penalty_amount.
- payment_method.
- created_at.

**Core Constraints and Indexes:**

- amount_paid must be greater than zero.
- Index installment_id and payment_date.

### 6. ai_recommendation_request

**Purpose:** Stores each customer interaction involving AI-based insurance recommendations.

**Key Columns:**

- recommendation_request_id – Primary Key.
- customer_id – Foreign Key.
- insurance_goals.
- preferred_term.
- preferred_policy_type.
- calculated_age.
- model_name.
- model_version.
- prompt_version.
- requested_at.

**Core Constraints and Indexes:**

- Index customer_id and requested_at.

### 7. ai_recommendation_item

**Purpose:** Stores insurance products generated as recommendations for a particular recommendation request.

**Key Columns:**

- recommendation_item_id – Primary Key.
- recommendation_request_id – Foreign Key.
- product_id – Foreign Key.
- rank_order.
- recommendation_reason.
- suitability.
- selected_for_registration.

**Core Constraints and Indexes:**

- Maintain a unique combination of recommendation_request_id and product_id.
- The referenced product must exist and be active when the recommendation is generated.

---

## 5.3 Entity Relationship Diagram

The database entity relationship diagram represents the current implementation scope of the HealthDekho application.

The primary relationships are:

- One customer can register multiple insurance policies.
- One customer can generate multiple AI recommendation requests.
- One insurance product can be associated with multiple customer policies.
- One insurance policy can contain multiple premium installments.
- Each premium installment can have multiple payment transactions.
- One AI recommendation request can generate multiple recommendation items.
- Each recommendation item references an insurance product from the product master.

### Entity Relationships

| Parent Entity             | Child Entity              | Relationship |
| ------------------------- | ------------------------- | ------------ |
| CUSTOMER                  | CUSTOMER_POLICY           | One-to-Many  |
| INSURANCE_PRODUCT         | CUSTOMER_POLICY           | One-to-Many  |
| CUSTOMER                  | AI_RECOMMENDATION_REQUEST | One-to-Many  |
| CUSTOMER_POLICY           | PREMIUM_INSTALLMENT       | One-to-Many  |
| PREMIUM_INSTALLMENT       | PREMIUM_PAYMENT           | One-to-Many  |
| AI_RECOMMENDATION_REQUEST | AI_RECOMMENDATION_ITEM    | One-to-Many  |
| INSURANCE_PRODUCT         | AI_RECOMMENDATION_ITEM    | One-to-Many  |

### Important Entity Fields

**CUSTOMER**

- PK: customer_id
- email (Unique)
- date_of_birth
- status

**CUSTOMER_POLICY**

- PK: policy_id
- FK: customer_id
- FK: product_id
- policy_number (Unique)

**INSURANCE_PRODUCT**

- PK: product_id
- product_code (Unique)
- premium_amount
- sum_insured

**AI_RECOMMENDATION_REQUEST**

- PK: recommendation_request_id
- FK: customer_id
- model_name / version
- requested_at

**PREMIUM_INSTALLMENT**

- PK: installment_id
- FK: policy_id
- due_date
- payment_status

**AI_RECOMMENDATION_ITEM**

- PK: recommendation_item_id
- FK: recommendation_request_id
- FK: product_id
- rank / rationale

**PREMIUM_PAYMENT**

- PK: payment_id
- FK: installment_id
- transaction_reference
- amount_paid

*Figure 1: HealthDekho Current-Scope Database Entity Relationships.*

---

## 5.5 Sample Data

The following sample records are provided for database initialization, API demonstrations and functional testing.

All records are illustrative and internally consistent as supplied in the assessment material.

Password values are placeholders and must be replaced with actual BCrypt password hashes during implementation.

### 5.5.1 customer

| customer_id | email                                                       | password_hash           | full_name    | date_of_birth | phone      | status |
| ----------- | ----------------------------------------------------------- | ----------------------- | ------------ | ------------- | ---------- | ------ |
| 1001        | [aarav.sharma@example.com](mailto:aarav.sharma@example.com) | {bcrypt}$2a$10$sample01 | Aarav Sharma | 1990-04-15    | 9876501001 | ACTIVE |
| 1002        | [meera.iyer@example.com](mailto:meera.iyer@example.com)     | {bcrypt}$2a$10$sample02 | Meera Iyer   | 1985-09-22    | 9876501002 | ACTIVE |
| 1003        | [rohan.verma@example.com](mailto:rohan.verma@example.com)   | {bcrypt}$2a$10$sample03 | Rohan Verma  | 2000-01-10    | 9876501003 | ACTIVE |

### 5.5.2 insurance_product

| product_id | product_code  | policy_name               | policy_type | term_months | premium_frequency | premium_amount | sum_insured | age_range | active |
| ---------- | ------------- | ------------------------- | ----------- | ----------- | ----------------- | -------------- | ----------- | --------- | ------ |
| 201        | HD-TERM-001   | HealthDekho Secure Term   | TERM        | 240         | MONTHLY           | 1250.00        | 5000000.00  | 18-60     | TRUE   |
| 202        | HD-HEALTH-001 | HealthDekho Family Health | HEALTH      | 12          | YEARLY            | 18000.00       | 1000000.00  | 18-65     | TRUE   |
| 203        | HD-SAV-001    | HealthDekho Smart Savings | SAVINGS     | 120         | QUARTERLY         | 7500.00        | 1500000.00  | 21-55     | TRUE   |

### 5.5.3 customer_policy

| policy_id | policy_number | customer_id | product_id | start_date | maturity_date | frequency | premium_amount | sum_insured | total_premium | status |
| --------- | ------------- | ----------- | ---------- | ---------- | ------------- | --------- | -------------- | ----------- | ------------- | ------ |
| 3001      | HDP-2026-0001 | 1001        | 201        | 2026-11-20 | 2046-11-19    | MONTHLY   | 1250.00        | 5000000.00  | 300000.00     | ACTIVE |
| 3002      | HDP-2026-0002 | 1002        | 202        | 2026-11-20 | 2027-11-19    | YEARLY    | 18000.00       | 1000000.00  | 18000.00      | ACTIVE |

### 5.5.4 premium_installment

| installment_id | policy_id | installment_no | due_date   | grace_end_date | scheduled_amount | paid_amount | payment_status |
| -------------- | --------- | -------------- | ---------- | -------------- | ---------------- | ----------- | -------------- |
| 4001           | 3001      | 1              | 2026-11-20 | 2026-12-20     | 1250.00          | 1250.00     | PAID           |
| 4002           | 3001      | 2              | 2026-12-20 | 2027-01-20     | 1250.00          | 500.00      | PARTIALLY_PAID |
| 4003           | 3001      | 3              | 2027-01-20 | 2027-02-20     | 1250.00          | 0.00        | PENDING        |
| 4004           | 3002      | 1              | 2026-11-20 | 2026-12-20     | 18000.00         | 18000.00    | PAID           |

### 5.5.5 premium_payment

| payment_id | installment_id | transaction_reference | payment_date | amount_paid | penalty_amount | payment_method |
| ---------- | -------------- | --------------------- | ------------ | ----------- | -------------- | -------------- |
| 5001       | 4001           | TXN-HD-000001         | 2026-11-20   | 1250.00     | 0.00           | UPI            |
| 5002       | 4002           | TXN-HD-000002         | 2026-12-20   | 500.00      | 0.00           | NET_BANKING    |
| 5003       | 4004           | TXN-HD-000003         | 2026-11-20   | 18000.00    | 0.00           | CARD           |

### 5.5.6 ai_recommendation_request

| request_id | customer_id | insurance_goals                      | preferred_term | preferred_type | calculated_age | model_name            | model_version | prompt_version | requested_at              |
| ---------- | ----------- | ------------------------------------ | -------------- | -------------- | -------------- | --------------------- | ------------- | -------------- | ------------------------- |
| 6001       | 1001        | Family income protection             | 20 years       | TERM           | 36             | configured-chat-model | deployment-v1 | rec-v1         | 2026-11-20 10:15:00+05:30 |
| 6002       | 1003        | Health coverage for self and parents | 1 year         | HEALTH         | 26             | configured-chat-model | deployment-v1 | rec-v1         | 2026-11-20 10:30:00+05:30 |

### 5.5.7 ai_recommendation_item

| item_id | request_id | product_id | rank_order | recommendation_reason                                     | suitability | selected |
| ------- | ---------- | ---------- | ---------- | --------------------------------------------------------- | ----------- | -------- |
| 7001    | 6001       | 201        | 1          | Long-term protection aligned with income-replacement goal | HIGH        | TRUE     |
| 7002    | 6001       | 203        | 2          | Savings option supports a secondary wealth goal           | MEDIUM      | FALSE    |
| 7003    | 6002       | 202        | 1          | Annual family health cover matches stated preference      | HIGH        | FALSE    |

---

# End of HealthDekho Capstone Assessment

**Document Coverage:** Business Scenario, Technology Requirements, Application Architecture, FR-1 through FR-5, Java 21 Implementation Expectations, Database Design, Entity Relationships and Sample Data.



