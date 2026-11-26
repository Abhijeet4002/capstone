# HealthDekho – Database Design

**Source of truth:** `docs/ASSESSMENT-REQUIREMENTS.md`

**Database:** PostgreSQL

**Scope:** Seven logical tables supporting FR-1 through FR-5

**Physical implementation:** `database/schema.sql` and `database/data.sql`

---

## 1. ER Diagram

```mermaid
erDiagram
    CUSTOMER ||--o{ CUSTOMER_POLICY : registers
    INSURANCE_PRODUCT ||--o{ CUSTOMER_POLICY : is_registered_as
    CUSTOMER ||--o{ AI_RECOMMENDATION_REQUEST : generates
    CUSTOMER_POLICY ||--o{ PREMIUM_INSTALLMENT : schedules
    PREMIUM_INSTALLMENT ||--o{ PREMIUM_PAYMENT : receives
    AI_RECOMMENDATION_REQUEST ||--o{ AI_RECOMMENDATION_ITEM : contains
    INSURANCE_PRODUCT ||--o{ AI_RECOMMENDATION_ITEM : is_recommended_as

    CUSTOMER {
        BIGINT customer_id PK
        VARCHAR email UK
        VARCHAR password_hash
        VARCHAR full_name
        DATE date_of_birth
        VARCHAR phone
        VARCHAR status
        TIMESTAMPTZ created_at
        TIMESTAMPTZ updated_at
    }

    INSURANCE_PRODUCT {
        BIGINT product_id PK
        VARCHAR product_code UK
        VARCHAR policy_name
        VARCHAR policy_type
        INTEGER term_months
        VARCHAR premium_frequency
        NUMERIC premium_amount
        NUMERIC sum_insured
        INTEGER min_entry_age
        INTEGER max_entry_age
        BOOLEAN active
    }

    CUSTOMER_POLICY {
        BIGINT policy_id PK
        VARCHAR policy_number UK
        BIGINT customer_id FK
        BIGINT product_id FK
        DATE start_date
        DATE maturity_date
        VARCHAR premium_frequency
        NUMERIC premium_amount
        NUMERIC sum_insured
        NUMERIC total_premium_payable
        VARCHAR status
        TIMESTAMPTZ created_at
    }

    PREMIUM_INSTALLMENT {
        BIGINT installment_id PK
        BIGINT policy_id FK
        INTEGER installment_number
        DATE due_date
        DATE grace_period_end_date
        NUMERIC scheduled_amount
        NUMERIC paid_amount
        VARCHAR payment_status
    }

    PREMIUM_PAYMENT {
        BIGINT payment_id PK
        BIGINT installment_id FK
        VARCHAR transaction_reference UK
        DATE payment_date
        NUMERIC amount_paid
        NUMERIC penalty_amount
        VARCHAR payment_method
        TIMESTAMPTZ created_at
    }

    AI_RECOMMENDATION_REQUEST {
        BIGINT recommendation_request_id PK
        BIGINT customer_id FK
        TEXT insurance_goals
        VARCHAR preferred_term
        VARCHAR preferred_policy_type
        INTEGER calculated_age
        VARCHAR model_name
        VARCHAR model_version
        VARCHAR prompt_version
        TIMESTAMPTZ requested_at
    }

    AI_RECOMMENDATION_ITEM {
        BIGINT recommendation_item_id PK
        BIGINT recommendation_request_id FK
        BIGINT product_id FK
        INTEGER rank_order
        TEXT recommendation_reason
        VARCHAR suitability
        BOOLEAN selected_for_registration
    }
```

---

## 2. Physical Data Model

The physical names preserve the assessment table and column concepts. BIGINT identifiers and PostgreSQL constraint names are used consistently.

| Table | Primary Key | Main Foreign Keys | Purpose |
|---|---|---|---|
| `customer` | `customer_id` | None | Customer authentication and profile |
| `insurance_product` | `product_id` | None | Active product master |
| `customer_policy` | `policy_id` | `customer_id`, `product_id` | Registered customer policies |
| `premium_installment` | `installment_id` | `policy_id` | Scheduled premium obligations |
| `premium_payment` | `payment_id` | `installment_id` | Immutable transaction history |
| `ai_recommendation_request` | `recommendation_request_id` | `customer_id` | AI recommendation interaction |
| `ai_recommendation_item` | `recommendation_item_id` | `recommendation_request_id`, `product_id` | Ranked recommendation products |

---

## 3. Entity Definitions

### 3.1 customer

Purpose:

- Store authenticated customer profile information.

Columns:

| Column | PostgreSQL Type | Nullability | Meaning |
|---|---|---|---|
| `customer_id` | BIGINT | NOT NULL | Primary key |
| `email` | VARCHAR(255) | NOT NULL | Unique customer email |
| `password_hash` | VARCHAR(255) | NOT NULL | BCrypt or configured password hash |
| `full_name` | VARCHAR(255) | NOT NULL | Customer full name |
| `date_of_birth` | DATE | NOT NULL | Customer date of birth |
| `phone` | VARCHAR(20) | NOT NULL | Customer phone |
| `status` | VARCHAR(20) | NOT NULL | Customer status |
| `created_at` | TIMESTAMP WITH TIME ZONE | NOT NULL | Creation audit timestamp |
| `updated_at` | TIMESTAMP WITH TIME ZONE | NOT NULL | Update audit timestamp |

Constraints:

- `customer_id` primary key.
- `email` unique.
- `date_of_birth <= CURRENT_DATE`.
- `status` indexed.

### 3.2 insurance_product

Purpose:

- Maintain the insurance product master catalog.

Columns:

| Column | PostgreSQL Type | Nullability | Meaning |
|---|---|---|---|
| `product_id` | BIGINT | NOT NULL | Primary key |
| `product_code` | VARCHAR(50) | NOT NULL | Unique product code |
| `policy_name` | VARCHAR(255) | NOT NULL | Product/policy name |
| `policy_type` | VARCHAR(50) | NOT NULL | Product category |
| `term_months` | INTEGER | NOT NULL | Term in months |
| `premium_frequency` | VARCHAR(20) | NOT NULL | Payment frequency |
| `premium_amount` | NUMERIC(19,2) | NOT NULL | Amount per installment |
| `sum_insured` | NUMERIC(19,2) | NOT NULL | Insurance coverage |
| `min_entry_age` | INTEGER | NOT NULL | Minimum entry age |
| `max_entry_age` | INTEGER | NOT NULL | Maximum entry age |
| `active` | BOOLEAN | NOT NULL | Availability flag |

Constraints:

- `product_id` primary key.
- `product_code` unique.
- `premium_amount > 0`.
- `sum_insured > 0`.
- `term_months > 0`.
- Minimum entry age and maximum entry age are logically consistent.
- `active` indexed.

### 3.3 customer_policy

Purpose:

- Store policies registered and owned by customers.

Columns:

| Column | PostgreSQL Type | Nullability | Meaning |
|---|---|---|---|
| `policy_id` | BIGINT | NOT NULL | Primary key |
| `policy_number` | VARCHAR(50) | NOT NULL | Unique policy identifier |
| `customer_id` | BIGINT | NOT NULL | Foreign key to customer |
| `product_id` | BIGINT | NOT NULL | Foreign key to insurance product |
| `start_date` | DATE | NOT NULL | Policy commencement date |
| `maturity_date` | DATE | NOT NULL | Policy maturity date |
| `premium_frequency` | VARCHAR(20) | NOT NULL | Premium payment frequency |
| `premium_amount` | NUMERIC(19,2) | NOT NULL | Premium per installment |
| `sum_insured` | NUMERIC(19,2) | NOT NULL | Policy coverage |
| `total_premium_payable` | NUMERIC(19,2) | NOT NULL | Total policy premium |
| `status` | VARCHAR(20) | NOT NULL | Policy status |
| `created_at` | TIMESTAMP WITH TIME ZONE | NOT NULL | Creation audit timestamp |

Constraints:

- `policy_id` primary key.
- `policy_number` unique.
- `customer_id` foreign key to `customer`.
- `product_id` foreign key to `insurance_product`.
- Unique `(customer_id, product_id)` duplicate-registration constraint.
- `maturity_date >= start_date`.
- `premium_amount > 0`.
- `sum_insured > 0`.
- `total_premium_payable >= 0`.
- `customer_id` and `status` indexed.

### 3.4 premium_installment

Purpose:

- Store scheduled premium obligations associated with a policy.

Columns:

| Column | PostgreSQL Type | Nullability | Meaning |
|---|---|---|---|
| `installment_id` | BIGINT | NOT NULL | Primary key |
| `policy_id` | BIGINT | NOT NULL | Foreign key to customer policy |
| `installment_number` | INTEGER | NOT NULL | Sequential installment number |
| `due_date` | DATE | NOT NULL | Scheduled due date |
| `grace_period_end_date` | DATE | NOT NULL | One-month grace-period end |
| `scheduled_amount` | NUMERIC(19,2) | NOT NULL | Base scheduled premium |
| `paid_amount` | NUMERIC(19,2) | NOT NULL | Cumulative amount paid |
| `payment_status` | VARCHAR(20) | NOT NULL | `PAID`, `PENDING`, `PARTIALLY_PAID`, or `OVERDUE` |

Constraints:

- `installment_id` primary key.
- `policy_id` foreign key to `customer_policy`.
- Unique `(policy_id, installment_number)`.
- `installment_number > 0`.
- `scheduled_amount > 0`.
- `paid_amount >= 0`.
- `paid_amount` must not exceed `scheduled_amount + applicable penalty`, enforced by the payment application transaction.
- `grace_period_end_date >= due_date`.
- Payment status is one of the four assessment values.

### 3.5 premium_payment

Purpose:

- Store immutable premium payment transaction history.

Columns:

| Column | PostgreSQL Type | Nullability | Meaning |
|---|---|---|---|
| `payment_id` | BIGINT | NOT NULL | Primary key |
| `installment_id` | BIGINT | NOT NULL | Foreign key to premium installment |
| `transaction_reference` | VARCHAR(100) | NOT NULL | Unique transaction reference |
| `payment_date` | DATE | NOT NULL | Payment date |
| `amount_paid` | NUMERIC(19,2) | NOT NULL | Transaction paid amount |
| `penalty_amount` | NUMERIC(19,2) | NOT NULL | Applicable penalty amount |
| `payment_method` | VARCHAR(50) | NOT NULL | UPI, NET_BANKING, CARD, or other configured method |
| `created_at` | TIMESTAMP WITH TIME ZONE | NOT NULL | Creation audit timestamp |

Constraints:

- `payment_id` primary key.
- `installment_id` foreign key to `premium_installment`.
- `transaction_reference` unique.
- `amount_paid > 0`.
- `penalty_amount >= 0`.
- `installment_id` and `payment_date` indexed.

### 3.6 ai_recommendation_request

Purpose:

- Store each customer AI recommendation interaction.

Columns:

| Column | PostgreSQL Type | Nullability | Meaning |
|---|---|---|---|
| `recommendation_request_id` | BIGINT | NOT NULL | Primary key |
| `customer_id` | BIGINT | NOT NULL | Foreign key to customer |
| `insurance_goals` | TEXT | NOT NULL | Customer insurance goal text |
| `preferred_term` | VARCHAR(100) | | Optional preferred term |
| `preferred_policy_type` | VARCHAR(50) | | Optional preferred policy type |
| `calculated_age` | INTEGER | NOT NULL | Age calculated with Java Time |
| `model_name` | VARCHAR(255) | NOT NULL | Configured model name |
| `model_version` | VARCHAR(255) | NOT NULL | Model/deployment version |
| `prompt_version` | VARCHAR(100) | NOT NULL | Prompt version |
| `requested_at` | TIMESTAMP WITH TIME ZONE | NOT NULL | Request audit timestamp |

Constraints:

- `recommendation_request_id` primary key.
- `customer_id` foreign key to `customer`.
- `calculated_age >= 0`.
- `customer_id` and `requested_at` indexed.

### 3.7 ai_recommendation_item

Purpose:

- Store ranked insurance products generated for a recommendation request.

Columns:

| Column | PostgreSQL Type | Nullability | Meaning |
|---|---|---|---|
| `recommendation_item_id` | BIGINT | NOT NULL | Primary key |
| `recommendation_request_id` | BIGINT | NOT NULL | Foreign key to recommendation request |
| `product_id` | BIGINT | NOT NULL | Foreign key to insurance product |
| `rank_order` | INTEGER | NOT NULL | Ranking position |
| `recommendation_reason` | TEXT | NOT NULL | AI-generated explanation |
| `suitability` | VARCHAR(20) | NOT NULL | Suitability classification |
| `selected_for_registration` | BOOLEAN | NOT NULL | Whether selected for registration |

Constraints:

- `recommendation_item_id` primary key.
- Foreign key to `ai_recommendation_request`.
- Foreign key to `insurance_product`.
- Unique `(recommendation_request_id, product_id)`.
- `rank_order > 0`.
- The referenced product must exist and be active when generated.

---

## 4. Constraints

### 4.1 Primary and Alternate Key Constraints

| Entity | Primary Key | Unique Constraint |
|---|---|---|
| Customer | `customer_id` | `email` |
| Insurance Product | `product_id` | `product_code` |
| Customer Policy | `policy_id` | `policy_number`; `(customer_id, product_id)` |
| Premium Installment | `installment_id` | `(policy_id, installment_number)` |
| Premium Payment | `payment_id` | `transaction_reference` |
| AI Recommendation Request | `recommendation_request_id` | None |
| AI Recommendation Item | `recommendation_item_id` | `(recommendation_request_id, product_id)` |

### 4.2 Check Constraints

- Customer DOB is not in the future.
- Product premium amount is positive.
- Product sum insured is positive.
- Product term is positive.
- Product minimum and maximum entry ages are valid.
- Policy maturity is not before policy commencement.
- Policy premium amount and sum insured are positive.
- Policy total premium is not negative.
- Installment number is positive.
- Scheduled premium is positive.
- Paid amount is non-negative and remains within the scheduled amount plus applicable penalty; the application transaction applies the penalty-dependent upper bound.
- Grace-period end date is not before due date.
- Payment status is `PAID`, `PENDING`, `PARTIALLY_PAID`, or `OVERDUE`.
- Payment amount is positive.
- Penalty amount is non-negative.
- Recommendation calculated age is non-negative.
- Recommendation rank is positive.

### 4.3 Duplicate-Registration Constraint

`UNIQUE (customer_id, product_id)` on `customer_policy` prevents duplicate registration of the same insurance product for the same customer under the defined duplicate-registration rule.

### 4.4 AI Active-Product Constraint

An item may reference only an existing product and the application shall verify that the product is active when the recommendation is generated. The SQL foreign key guarantees product existence; the application recommendation transaction verifies and persists active-product selection.

---

## 5. Indexes

Required indexes:

| Table | Index | Purpose |
|---|---|---|
| `customer` | `idx_customer_status` | Customer status lookup |
| `customer` | `uk_customer_email` | Unique email lookup |
| `insurance_product` | `idx_insurance_product_active` | Active catalog retrieval |
| `insurance_product` | `uk_insurance_product_code` | Unique product-code lookup |
| `customer_policy` | `idx_customer_policy_customer_id` | Customer dashboard and ownership lookup |
| `customer_policy` | `idx_customer_policy_status` | Policy status lookup |
| `customer_policy` | `uk_customer_policy_number` | Unique policy-number lookup |
| `customer_policy` | `uk_customer_policy_customer_product` | Duplicate-registration prevention |
| `premium_installment` | `uk_premium_installment_policy_number` | Policy/installment uniqueness |
| `premium_installment` | `idx_premium_installment_policy_id` | Schedule retrieval |
| `premium_payment` | `idx_premium_payment_installment_id` | Payment history lookup |
| `premium_payment` | `idx_premium_payment_payment_date` | Payment-date lookup |
| `premium_payment` | `uk_premium_payment_transaction_reference` | Unique transaction lookup |
| `ai_recommendation_request` | `idx_ai_request_customer_id` | Customer recommendation history |
| `ai_recommendation_request` | `idx_ai_request_requested_at` | Request time lookup |
| `ai_recommendation_item` | `uk_ai_item_request_product` | Request/product uniqueness |

Additional search indexes may be added for customer name and policy identifier as query analysis requires.

---

## 6. Foreign Keys

| Child | Foreign Key | Parent | Delete Rule |
|---|---|---|---|
| `customer_policy` | `customer_id` | `customer.customer_id` | No deletion of referenced customer |
| `customer_policy` | `product_id` | `insurance_product.product_id` | No deletion of referenced product |
| `premium_installment` | `policy_id` | `customer_policy.policy_id` | No deletion of referenced policy |
| `premium_payment` | `installment_id` | `premium_installment.installment_id` | No deletion of referenced installment |
| `ai_recommendation_request` | `customer_id` | `customer.customer_id` | No deletion of referenced customer |
| `ai_recommendation_item` | `recommendation_request_id` | `ai_recommendation_request.recommendation_request_id` | No deletion of referenced request |
| `ai_recommendation_item` | `product_id` | `insurance_product.product_id` | No deletion of referenced product |

The SQL scripts use `ON UPDATE CASCADE` and `ON DELETE RESTRICT` for referential integrity.

---

## 7. Cardinality Mapping

| Parent | Relationship | Child |
|---|---|---|
| Customer | 1-to-many | Customer Policy |
| Insurance Product | 1-to-many | Customer Policy |
| Customer | 1-to-many | AI Recommendation Request |
| Customer Policy | 1-to-many | Premium Installment |
| Premium Installment | 1-to-many | Premium Payment |
| AI Recommendation Request | 1-to-many | AI Recommendation Item |
| Insurance Product | 1-to-many | AI Recommendation Item |

Optionality:

- A customer may have zero or more policies.
- A product may have zero or more policies.
- A customer may generate zero or more recommendation requests.
- A policy must belong to one customer and one product.
- A policy may contain one or more installments.
- An installment may have one or more payment transactions.
- A recommendation request may contain one or more items.
- Every recommendation item references exactly one product.

---

## 8. Audit Strategy

### 8.1 Created and Updated Audit Fields

- `customer.created_at` and `customer.updated_at` use `TIMESTAMP WITH TIME ZONE`.
- `customer_policy.created_at` uses `TIMESTAMP WITH TIME ZONE`.
- `premium_payment.created_at` uses `TIMESTAMP WITH TIME ZONE`.
- `ai_recommendation_request.requested_at` uses `TIMESTAMP WITH TIME ZONE`.

### 8.2 Customer Update Audit

The schema creates a trigger to set `customer.updated_at` automatically whenever a customer row is updated.

### 8.3 Immutable Payment History

The schema creates a trigger that rejects updates or deletes of `premium_payment` rows. Payment history is append-only.

### 8.4 AI Auditability

AI recommendation requests retain:

- Insurance goals.
- Preferred term.
- Preferred policy type.
- Calculated age.
- Model name.
- Model version.
- Prompt version.
- Requested timestamp.

AI recommendation items retain:

- Product reference.
- Rank.
- Recommendation reason.
- Suitability.
- Selected-for-registration status.

### 8.5 Financial and Transaction Audit

- `premium_payment` retains amount, penalty, payment method, date, and immutable transaction reference.
- Registration and payment application operations use database transactions.
- Failed registration/payment operations roll back related database changes.

---

## 9. Script Execution

Run the schema before sample data:

```text
psql -d healthdekho -f database/schema.sql
psql -d healthdekho -f database/data.sql
```

The scripts create or load only the seven current-scope assessment tables. Claim-management tables are not included.
