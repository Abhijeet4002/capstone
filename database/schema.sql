BEGIN;

CREATE TABLE IF NOT EXISTS customer (
    customer_id BIGINT PRIMARY KEY,
    email VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    date_of_birth DATE NOT NULL,
    phone VARCHAR(20) NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_customer_email UNIQUE (email),
    CONSTRAINT chk_customer_dob_not_future CHECK (date_of_birth <= CURRENT_DATE)
);

CREATE INDEX idx_customer_status ON customer (status);

CREATE TABLE IF NOT EXISTS insurance_product (
    product_id BIGINT PRIMARY KEY,
    product_code VARCHAR(50) NOT NULL,
    policy_name VARCHAR(255) NOT NULL,
    policy_type VARCHAR(50) NOT NULL,
    term_months INTEGER NOT NULL,
    premium_frequency VARCHAR(20) NOT NULL,
    premium_amount NUMERIC(19,2) NOT NULL,
    sum_insured NUMERIC(19,2) NOT NULL,
    min_entry_age INTEGER NOT NULL,
    max_entry_age INTEGER NOT NULL,
    active BOOLEAN NOT NULL,
    CONSTRAINT uk_insurance_product_code UNIQUE (product_code),
    CONSTRAINT chk_product_term_positive CHECK (term_months > 0),
    CONSTRAINT chk_product_premium_positive CHECK (premium_amount > 0),
    CONSTRAINT chk_product_sum_insured_positive CHECK (sum_insured > 0),
    CONSTRAINT chk_product_entry_age_range CHECK (
        min_entry_age >= 0
        AND max_entry_age >= min_entry_age
    )
);

CREATE INDEX idx_insurance_product_active ON insurance_product (active);

CREATE TABLE IF NOT EXISTS customer_policy (
    policy_id BIGINT PRIMARY KEY,
    policy_number VARCHAR(50) NOT NULL,
    customer_id BIGINT NOT NULL,
    product_id BIGINT NOT NULL,
    start_date DATE NOT NULL,
    maturity_date DATE NOT NULL,
    premium_frequency VARCHAR(20) NOT NULL,
    premium_amount NUMERIC(19,2) NOT NULL,
    sum_insured NUMERIC(19,2) NOT NULL,
    total_premium_payable NUMERIC(19,2) NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_customer_policy_number UNIQUE (policy_number),
    CONSTRAINT uk_customer_policy_customer_product UNIQUE (customer_id, product_id),
    CONSTRAINT fk_customer_policy_customer
        FOREIGN KEY (customer_id)
        REFERENCES customer (customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_customer_policy_product
        FOREIGN KEY (product_id)
        REFERENCES insurance_product (product_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_policy_dates_consistent CHECK (maturity_date >= start_date),
    CONSTRAINT chk_policy_premium_positive CHECK (premium_amount > 0),
    CONSTRAINT chk_policy_sum_insured_positive CHECK (sum_insured > 0),
    CONSTRAINT chk_policy_total_premium_nonnegative CHECK (total_premium_payable >= 0)
);

CREATE INDEX idx_customer_policy_customer_id ON customer_policy (customer_id);
CREATE INDEX idx_customer_policy_status ON customer_policy (status);

CREATE TABLE IF NOT EXISTS premium_installment (
    installment_id BIGINT PRIMARY KEY,
    policy_id BIGINT NOT NULL,
    installment_number INTEGER NOT NULL,
    due_date DATE NOT NULL,
    grace_period_end_date DATE NOT NULL,
    scheduled_amount NUMERIC(19,2) NOT NULL,
    paid_amount NUMERIC(19,2) NOT NULL DEFAULT 0,
    payment_status VARCHAR(20) NOT NULL,
    CONSTRAINT uk_premium_installment_policy_number
        UNIQUE (policy_id, installment_number),
    CONSTRAINT fk_premium_installment_policy
        FOREIGN KEY (policy_id)
        REFERENCES customer_policy (policy_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_installment_number_positive CHECK (installment_number > 0),
    CONSTRAINT chk_installment_scheduled_positive CHECK (scheduled_amount > 0),
    CONSTRAINT chk_installment_paid_nonnegative
        CHECK (paid_amount >= 0),
    CONSTRAINT chk_installment_grace_after_due
        CHECK (grace_period_end_date >= due_date),
    CONSTRAINT chk_installment_payment_status
        CHECK (
            payment_status IN (
                'PAID',
                'PENDING',
                'PARTIALLY_PAID',
                'OVERDUE'
            )
        )
);

CREATE INDEX idx_premium_installment_policy_id
    ON premium_installment (policy_id);

CREATE TABLE IF NOT EXISTS premium_payment (
    payment_id BIGINT PRIMARY KEY,
    installment_id BIGINT NOT NULL,
    transaction_reference VARCHAR(100) NOT NULL,
    payment_date DATE NOT NULL,
    amount_paid NUMERIC(19,2) NOT NULL,
    penalty_amount NUMERIC(19,2) NOT NULL DEFAULT 0,
    payment_method VARCHAR(50) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_premium_payment_transaction_reference
        UNIQUE (transaction_reference),
    CONSTRAINT fk_premium_payment_installment
        FOREIGN KEY (installment_id)
        REFERENCES premium_installment (installment_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_payment_amount_positive CHECK (amount_paid > 0),
    CONSTRAINT chk_payment_penalty_nonnegative CHECK (penalty_amount >= 0)
);

CREATE INDEX idx_premium_payment_installment_id
    ON premium_payment (installment_id);
CREATE INDEX idx_premium_payment_payment_date
    ON premium_payment (payment_date);

CREATE TABLE IF NOT EXISTS ai_recommendation_request (
    recommendation_request_id BIGINT PRIMARY KEY,
    customer_id BIGINT NOT NULL,
    insurance_goals TEXT NOT NULL,
    preferred_term VARCHAR(100),
    preferred_policy_type VARCHAR(50),
    calculated_age INTEGER NOT NULL,
    model_name VARCHAR(255) NOT NULL,
    model_version VARCHAR(255) NOT NULL,
    prompt_version VARCHAR(100) NOT NULL,
    requested_at TIMESTAMP WITH TIME ZONE NOT NULL,
    CONSTRAINT fk_ai_request_customer
        FOREIGN KEY (customer_id)
        REFERENCES customer (customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_ai_request_age_nonnegative
        CHECK (calculated_age >= 0)
);

CREATE INDEX idx_ai_request_customer_id
    ON ai_recommendation_request (customer_id);
CREATE INDEX idx_ai_request_requested_at
    ON ai_recommendation_request (requested_at);

CREATE TABLE IF NOT EXISTS ai_recommendation_item (
    recommendation_item_id BIGINT PRIMARY KEY,
    recommendation_request_id BIGINT NOT NULL,
    product_id BIGINT NOT NULL,
    rank_order INTEGER NOT NULL,
    recommendation_reason TEXT NOT NULL,
    suitability VARCHAR(20) NOT NULL,
    selected_for_registration BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT uk_ai_item_request_product
        UNIQUE (recommendation_request_id, product_id),
    CONSTRAINT fk_ai_item_request
        FOREIGN KEY (recommendation_request_id)
        REFERENCES ai_recommendation_request (recommendation_request_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_ai_item_product
        FOREIGN KEY (product_id)
        REFERENCES insurance_product (product_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_ai_item_rank_positive CHECK (rank_order > 0)
);

CREATE OR REPLACE FUNCTION set_customer_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_customer_set_updated_at ON customer;

CREATE TRIGGER trg_customer_set_updated_at
BEFORE UPDATE ON customer
FOR EACH ROW
EXECUTE FUNCTION set_customer_updated_at();

CREATE OR REPLACE FUNCTION prevent_premium_payment_mutation()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    RAISE EXCEPTION 'premium_payment records are immutable';
END;
$$;

DROP TRIGGER IF EXISTS trg_premium_payment_immutable_update
    ON premium_payment;
DROP TRIGGER IF EXISTS trg_premium_payment_immutable_delete
    ON premium_payment;

CREATE TRIGGER trg_premium_payment_immutable_update
BEFORE UPDATE ON premium_payment
FOR EACH ROW
EXECUTE FUNCTION prevent_premium_payment_mutation();

CREATE TRIGGER trg_premium_payment_immutable_delete
BEFORE DELETE ON premium_payment
FOR EACH ROW
EXECUTE FUNCTION prevent_premium_payment_mutation();

COMMIT;
