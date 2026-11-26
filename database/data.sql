BEGIN;

INSERT INTO customer (
    customer_id,
    email,
    password_hash,
    full_name,
    date_of_birth,
    phone,
    status,
    created_at,
    updated_at
) VALUES
    (
        1001,
        'aarav.sharma@example.com',
        '{bcrypt}$2a$10$sample01',
        'Aarav Sharma',
        DATE '1990-04-15',
        '9876501001',
        'ACTIVE',
        TIMESTAMP WITH TIME ZONE '2026-11-20 09:00:00+05:30',
        TIMESTAMP WITH TIME ZONE '2026-11-20 09:00:00+05:30'
    ),
    (
        1002,
        'meera.iyer@example.com',
        '{bcrypt}$2a$10$sample02',
        'Meera Iyer',
        DATE '1985-09-22',
        '9876501002',
        'ACTIVE',
        TIMESTAMP WITH TIME ZONE '2026-11-20 09:00:00+05:30',
        TIMESTAMP WITH TIME ZONE '2026-11-20 09:00:00+05:30'
    ),
    (
        1003,
        'rohan.verma@example.com',
        '{bcrypt}$2a$10$sample03',
        'Rohan Verma',
        DATE '2000-01-10',
        '9876501003',
        'ACTIVE',
        TIMESTAMP WITH TIME ZONE '2026-11-20 09:00:00+05:30',
        TIMESTAMP WITH TIME ZONE '2026-11-20 09:00:00+05:30'
    );

INSERT INTO insurance_product (
    product_id,
    product_code,
    policy_name,
    policy_type,
    term_months,
    premium_frequency,
    premium_amount,
    sum_insured,
    min_entry_age,
    max_entry_age,
    active
) VALUES
    (
        201,
        'HD-TERM-001',
        'HealthDekho Secure Term',
        'TERM',
        240,
        'MONTHLY',
        NUMERIC '1250.00',
        NUMERIC '5000000.00',
        18,
        60,
        TRUE
    ),
    (
        202,
        'HD-HEALTH-001',
        'HealthDekho Family Health',
        'HEALTH',
        12,
        'YEARLY',
        NUMERIC '18000.00',
        NUMERIC '1000000.00',
        18,
        65,
        TRUE
    ),
    (
        203,
        'HD-SAV-001',
        'HealthDekho Smart Savings',
        'SAVINGS',
        120,
        'QUARTERLY',
        NUMERIC '7500.00',
        NUMERIC '1500000.00',
        21,
        55,
        TRUE
    );

INSERT INTO customer_policy (
    policy_id,
    policy_number,
    customer_id,
    product_id,
    start_date,
    maturity_date,
    premium_frequency,
    premium_amount,
    sum_insured,
    total_premium_payable,
    status,
    created_at
) VALUES
    (
        3001,
        'HDP-2026-0001',
        1001,
        201,
        DATE '2026-11-20',
        DATE '2046-11-19',
        'MONTHLY',
        NUMERIC '1250.00',
        NUMERIC '5000000.00',
        NUMERIC '300000.00',
        'ACTIVE',
        TIMESTAMP WITH TIME ZONE '2026-11-20 09:00:00+05:30'
    ),
    (
        3002,
        'HDP-2026-0002',
        1002,
        202,
        DATE '2026-11-20',
        DATE '2027-11-19',
        'YEARLY',
        NUMERIC '18000.00',
        NUMERIC '1000000.00',
        NUMERIC '18000.00',
        'ACTIVE',
        TIMESTAMP WITH TIME ZONE '2026-11-20 09:00:00+05:30'
    );

INSERT INTO premium_installment (
    installment_id,
    policy_id,
    installment_number,
    due_date,
    grace_period_end_date,
    scheduled_amount,
    paid_amount,
    payment_status
) VALUES
    (
        4001,
        3001,
        1,
        DATE '2026-11-20',
        DATE '2026-12-20',
        NUMERIC '1250.00',
        NUMERIC '1250.00',
        'PAID'
    ),
    (
        4002,
        3001,
        2,
        DATE '2026-12-20',
        DATE '2027-01-20',
        NUMERIC '1250.00',
        NUMERIC '500.00',
        'PARTIALLY_PAID'
    ),
    (
        4003,
        3001,
        3,
        DATE '2027-01-20',
        DATE '2027-02-20',
        NUMERIC '1250.00',
        NUMERIC '0.00',
        'PENDING'
    ),
    (
        4004,
        3002,
        1,
        DATE '2026-11-20',
        DATE '2026-12-20',
        NUMERIC '18000.00',
        NUMERIC '18000.00',
        'PAID'
    );

INSERT INTO premium_payment (
    payment_id,
    installment_id,
    transaction_reference,
    payment_date,
    amount_paid,
    penalty_amount,
    payment_method,
    created_at
) VALUES
    (
        5001,
        4001,
        'TXN-HD-000001',
        DATE '2026-11-20',
        NUMERIC '1250.00',
        NUMERIC '0.00',
        'UPI',
        TIMESTAMP WITH TIME ZONE '2026-11-20 09:00:00+05:30'
    ),
    (
        5002,
        4002,
        'TXN-HD-000002',
        DATE '2026-12-20',
        NUMERIC '500.00',
        NUMERIC '0.00',
        'NET_BANKING',
        TIMESTAMP WITH TIME ZONE '2026-12-20 09:00:00+05:30'
    ),
    (
        5003,
        4004,
        'TXN-HD-000003',
        DATE '2026-11-20',
        NUMERIC '18000.00',
        NUMERIC '0.00',
        'CARD',
        TIMESTAMP WITH TIME ZONE '2026-11-20 09:00:00+05:30'
    );

INSERT INTO ai_recommendation_request (
    recommendation_request_id,
    customer_id,
    insurance_goals,
    preferred_term,
    preferred_policy_type,
    calculated_age,
    model_name,
    model_version,
    prompt_version,
    requested_at
) VALUES
    (
        6001,
        1001,
        'Family income protection',
        '20 years',
        'TERM',
        36,
        'configured-chat-model',
        'deployment-v1',
        'rec-v1',
        TIMESTAMP WITH TIME ZONE '2026-11-20 10:15:00+05:30'
    ),
    (
        6002,
        1003,
        'Health coverage for self and parents',
        '1 year',
        'HEALTH',
        26,
        'configured-chat-model',
        'deployment-v1',
        'rec-v1',
        TIMESTAMP WITH TIME ZONE '2026-11-20 10:30:00+05:30'
    );

INSERT INTO ai_recommendation_item (
    recommendation_item_id,
    recommendation_request_id,
    product_id,
    rank_order,
    recommendation_reason,
    suitability,
    selected_for_registration
) VALUES
    (
        7001,
        6001,
        201,
        1,
        'Long-term protection aligned with income-replacement goal',
        'HIGH',
        TRUE
    ),
    (
        7002,
        6001,
        203,
        2,
        'Savings option supports a secondary wealth goal',
        'MEDIUM',
        FALSE
    ),
    (
        7003,
        6002,
        202,
        1,
        'Annual family health cover matches stated preference',
        'HIGH',
        FALSE
    );

COMMIT;
