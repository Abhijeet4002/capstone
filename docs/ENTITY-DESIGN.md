# HealthDekho – JPA Entity Design

**Sources:** `docs/ASSESSMENT-REQUIREMENTS.md`, `docs/DATABASE-DESIGN.md`

**Database:** PostgreSQL

**Java Data Types:**

- Identifiers: `Long`
- Monetary values: `BigDecimal`
- Calendar dates: `LocalDate`
- Audit timestamps: `Instant`
- Text: `String`
- Booleans: `Boolean`

This design maps JPA entities to the seven current-scope tables. REST controllers shall use DTO Records and shall not expose these entities directly.

---

## 1. Common JPA Conventions

- Use `@Entity` and `@Table`.
- Use `GenerationType.IDENTITY` or the configured BIGINT sequence strategy consistently for new IDs.
- Use `FetchType.LAZY` for collection and many-to-one relationships unless a view explicitly requires eager retrieval.
- Use `@JoinColumn` for foreign keys.
- Use `@Column(nullable = false)` for NOT NULL fields.
- Use `@UniqueConstraint` for alternate keys.
- Use `@Table(indexes = ...)` for required frequently searched fields.
- Use `@Enumerated(EnumType.STRING)` for enum-backed status fields.
- Use `@Column(precision = 19, scale = 2)` for every financial value.
- Use `@Column(columnDefinition = "TIMESTAMP WITH TIME ZONE")` or Hibernate's `Instant` PostgreSQL mapping for audit timestamps.
- Use `@PrePersist` and `@PreUpdate` only for application-owned audit fields where database defaults or triggers are not sufficient.
- Use no cascading delete for any assessed relationship.
- Use service and transaction boundaries to enforce rules not fully enforced by SQL constraints.

---

## 2. Customer

**Purpose:** Stores an authenticated customer profile.

**Table:** `customer`

**Java Entity:** `com.healthdekho.insurance.entity.Customer`

### Fields

| Java Field | Java Type | PostgreSQL Column | Constraints | JPA Annotations |
|---|---|---|---|---|
| `customerId` | `Long` | `customer_id` | Primary key | `@Id`, `@GeneratedValue(strategy = GenerationType.IDENTITY)`, `@Column(name = "customer_id", nullable = false)` |
| `email` | `String` | `email` | Unique, required | `@Column(name = "email", nullable = false, unique = true, length = 255)`, `@NaturalId` optional |
| `passwordHash` | `String` | `password_hash` | Required, never expose in responses | `@Column(name = "password_hash", nullable = false, length = 255)` |
| `fullName` | `String` | `full_name` | Required | `@Column(name = "full_name", nullable = false, length = 255)` |
| `dateOfBirth` | `LocalDate` | `date_of_birth` | Required, not future-dated | `@Column(name = "date_of_birth", nullable = false)`, `@PastOrPresent` optional |
| `phone` | `String` | `phone` | Required | `@Column(name = "phone", nullable = false, length = 20)` |
| `status` | `CustomerStatus` or `String` | `status` | Required | `@Enumerated(EnumType.STRING)` or `@Column` |
| `createdAt` | `Instant` | `created_at` | Required audit timestamp | `@Column(name = "created_at", nullable = false, updatable = false)` |
| `updatedAt` | `Instant` | `updated_at` | Required audit timestamp | `@Column(name = "updated_at", nullable = false)` |
| `policies` | `List<CustomerPolicy>` | `customer_id` child foreign key | One customer to many policies | `@OneToMany(mappedBy = "customer", fetch = FetchType.LAZY)` |
| `recommendationRequests` | `List<AIRecommendationRequest>` | `customer_id` child foreign key | One customer to many requests | `@OneToMany(mappedBy = "customer", fetch = FetchType.LAZY)` |

### Relationships

- One `Customer` has zero or many `CustomerPolicy` records.
- One `Customer` has zero or many `AIRecommendationRequest` records.
- Both collections use `mappedBy` on the owning many side.

### Constraints

- `customer_id` is the primary key.
- `email` is unique.
- `dateOfBirth <= LocalDate.now()` at business validation and database check.
- `status` is indexed.
- `passwordHash` must not be serialized or returned by DTOs.
- `createdAt` is not updated after insert.
- `updatedAt` changes on customer updates.

### JPA Annotations

```java
@Entity
@Table(
    name = "customer",
    uniqueConstraints = {
        @UniqueConstraint(name = "uk_customer_email", columnNames = "email")
    },
    indexes = {
        @Index(name = "idx_customer_status", columnList = "status")
    }
)
public class Customer {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "customer_id", nullable = false)
    private Long customerId;

    @Column(name = "email", nullable = false, length = 255)
    private String email;

    @Column(name = "password_hash", nullable = false, length = 255)
    private String passwordHash;

    @Column(name = "full_name", nullable = false, length = 255)
    private String fullName;

    @Column(name = "date_of_birth", nullable = false)
    private LocalDate dateOfBirth;

    @Column(name = "phone", nullable = false, length = 20)
    private String phone;

    @Column(name = "status", nullable = false, length = 20)
    private String status;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;

    @OneToMany(mappedBy = "customer", fetch = FetchType.LAZY)
    private List<CustomerPolicy> policies = new ArrayList<>();

    @OneToMany(mappedBy = "customer", fetch = FetchType.LAZY)
    private List<AIRecommendationRequest> recommendationRequests = new ArrayList<>();
}
```

Use `@PrePersist` and `@PreUpdate` for timestamps only if database defaults/triggers are not used by the application build.

---

## 3. InsuranceProduct

**Purpose:** Maintains the active insurance product master catalog.

**Table:** `insurance_product`

**Java Entity:** `com.healthdekho.insurance.entity.InsuranceProduct`

### Fields

| Java Field | Java Type | PostgreSQL Column | Constraints | JPA Annotations |
|---|---|---|---|---|
| `productId` | `Long` | `product_id` | Primary key | `@Id`, `@GeneratedValue(strategy = GenerationType.IDENTITY)`, `@Column` |
| `productCode` | `String` | `product_code` | Unique, required | `@Column(... unique=true, length=50)` |
| `policyName` | `String` | `policy_name` | Required | `@Column(nullable=false, length=255)` |
| `policyType` | `String` | `policy_type` | Required | `@Column(nullable=false, length=50)` |
| `termMonths` | `Integer` | `term_months` | Positive | `@Column(nullable=false)`, `@Positive` |
| `premiumFrequency` | `String` or enum | `premium_frequency` | Required | `@Enumerated(EnumType.STRING)` or `@Column` |
| `premiumAmount` | `BigDecimal` | `premium_amount` | Positive | `@Column(precision=19, scale=2, nullable=false)`, `@Positive` |
| `sumInsured` | `BigDecimal` | `sum_insured` | Positive | `@Column(precision=19, scale=2, nullable=false)`, `@Positive` |
| `minEntryAge` | `Integer` | `min_entry_age` | Required | `@Column(nullable=false)`, `@Min(0)` |
| `maxEntryAge` | `Integer` | `max_entry_age` | At least minimum age | `@Column(nullable=false)`, `@Min(0)` |
| `active` | `Boolean` | `active` | Required | `@Column(nullable=false)` |
| `customerPolicies` | `List<CustomerPolicy>` | `product_id` child foreign key | One product to many policies | `@OneToMany(mappedBy = "product", fetch = FetchType.LAZY)` |
| `recommendationItems` | `List<AIRecommendationItem>` | `product_id` child foreign key | One product to many recommendation items | `@OneToMany(mappedBy = "product", fetch = FetchType.LAZY)` |

### Relationships

- One `InsuranceProduct` has zero or many `CustomerPolicy` records.
- One `InsuranceProduct` has zero or many `AIRecommendationItem` records.

### Constraints

- `productCode` is unique.
- `premiumAmount > 0`.
- `sumInsured > 0`.
- `termMonths > 0`.
- `minEntryAge <= maxEntryAge`.
- `active` is indexed.
- Product master values remain separate from customer policy transaction values.

### JPA Annotations

```java
@Entity
@Table(
    name = "insurance_product",
    uniqueConstraints = {
        @UniqueConstraint(
            name = "uk_insurance_product_code",
            columnNames = "product_code"
        )
    },
    indexes = {
        @Index(
            name = "idx_insurance_product_active",
            columnList = "active"
        )
    }
)
public class InsuranceProduct {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "product_id", nullable = false)
    private Long productId;

    @Column(name = "product_code", nullable = false, length = 50)
    private String productCode;

    @Column(name = "policy_name", nullable = false, length = 255)
    private String policyName;

    @Column(name = "policy_type", nullable = false, length = 50)
    private String policyType;

    @Positive
    @Column(name = "term_months", nullable = false)
    private Integer termMonths;

    @Column(name = "premium_frequency", nullable = false, length = 20)
    private String premiumFrequency;

    @Positive
    @Column(name = "premium_amount", nullable = false, precision = 19, scale = 2)
    private BigDecimal premiumAmount;

    @Positive
    @Column(name = "sum_insured", nullable = false, precision = 19, scale = 2)
    private BigDecimal sumInsured;

    @Min(0)
    @Column(name = "min_entry_age", nullable = false)
    private Integer minEntryAge;

    @Min(0)
    @Column(name = "max_entry_age", nullable = false)
    private Integer maxEntryAge;

    @Column(name = "active", nullable = false)
    private Boolean active;

    @OneToMany(mappedBy = "product", fetch = FetchType.LAZY)
    private List<CustomerPolicy> customerPolicies = new ArrayList<>();

    @OneToMany(mappedBy = "product", fetch = FetchType.LAZY)
    private List<AIRecommendationItem> recommendationItems = new ArrayList<>();
}
```

---

## 4. CustomerPolicy

**Purpose:** Stores a policy registered and owned by a customer.

**Table:** `customer_policy`

**Java Entity:** `com.healthdekho.insurance.entity.CustomerPolicy`

### Fields

| Java Field | Java Type | PostgreSQL Column | Constraints | JPA Annotations |
|---|---|---|---|---|
| `policyId` | `Long` | `policy_id` | Primary key | `@Id`, `@GeneratedValue`, `@Column` |
| `policyNumber` | `String` | `policy_number` | Unique, required | `@Column(... unique=true, length=50)` |
| `customer` | `Customer` | `customer_id` | Required many-to-one | `@ManyToOne(fetch = FetchType.LAZY, optional=false)`, `@JoinColumn` |
| `product` | `InsuranceProduct` | `product_id` | Required many-to-one | `@ManyToOne(fetch = FetchType.LAZY, optional=false)`, `@JoinColumn` |
| `startDate` | `LocalDate` | `start_date` | Required | `@Column(nullable=false)` |
| `maturityDate` | `LocalDate` | `maturity_date` | Required, >= start | `@Column(nullable=false)` |
| `premiumFrequency` | `String` or enum | `premium_frequency` | Required | `@Enumerated(EnumType.STRING)` or `@Column` |
| `premiumAmount` | `BigDecimal` | `premium_amount` | Positive | `@Column(precision=19, scale=2, nullable=false)`, `@Positive` |
| `sumInsured` | `BigDecimal` | `sum_insured` | Positive | `@Column(precision=19, scale=2, nullable=false)`, `@Positive` |
| `totalPremiumPayable` | `BigDecimal` | `total_premium_payable` | Required | `@Column(precision=19, scale=2, nullable=false)`, `@PositiveOrZero` |
| `status` | `PolicyStatus` or `String` | `status` | Required | `@Enumerated(EnumType.STRING)` or `@Column` |
| `createdAt` | `Instant` | `created_at` | Required audit timestamp | `@Column(nullable=false, updatable=false)` |
| `installments` | `List<PremiumInstallment>` | `policy_id` child foreign key | One policy to many installments | `@OneToMany(mappedBy = "policy", fetch = FetchType.LAZY)` |

### Relationships

- Many `CustomerPolicy` records belong to one `Customer`.
- Many `CustomerPolicy` records belong to one `InsuranceProduct`.
- One `CustomerPolicy` has zero or many `PremiumInstallment` records.

### Constraints

- `policyNumber` is unique.
- `(customer, product)` is unique.
- `maturityDate >= startDate`.
- `premiumAmount > 0`.
- `sumInsured > 0`.
- `totalPremiumPayable >= 0`.
- `customer_id` and `status` are indexed.

### JPA Annotations

```java
@Entity
@Table(
    name = "customer_policy",
    uniqueConstraints = {
        @UniqueConstraint(
            name = "uk_customer_policy_number",
            columnNames = "policy_number"
        ),
        @UniqueConstraint(
            name = "uk_customer_policy_customer_product",
            columnNames = {"customer_id", "product_id"}
        )
    },
    indexes = {
        @Index(
            name = "idx_customer_policy_customer_id",
            columnList = "customer_id"
        ),
        @Index(
            name = "idx_customer_policy_status",
            columnList = "status"
        )
    }
)
public class CustomerPolicy {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "policy_id", nullable = false)
    private Long policyId;

    @Column(name = "policy_number", nullable = false, length = 50)
    private String policyNumber;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(
        name = "customer_id",
        nullable = false,
        foreignKey = @ForeignKey(name = "fk_customer_policy_customer")
    )
    private Customer customer;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(
        name = "product_id",
        nullable = false,
        foreignKey = @ForeignKey(name = "fk_customer_policy_product")
    )
    private InsuranceProduct product;

    @Column(name = "start_date", nullable = false)
    private LocalDate startDate;

    @Column(name = "maturity_date", nullable = false)
    private LocalDate maturityDate;

    @Column(name = "premium_frequency", nullable = false, length = 20)
    private String premiumFrequency;

    @Positive
    @Column(name = "premium_amount", nullable = false, precision = 19, scale = 2)
    private BigDecimal premiumAmount;

    @Positive
    @Column(name = "sum_insured", nullable = false, precision = 19, scale = 2)
    private BigDecimal sumInsured;

    @PositiveOrZero
    @Column(name = "total_premium_payable", nullable = false, precision = 19, scale = 2)
    private BigDecimal totalPremiumPayable;

    @Column(name = "status", nullable = false, length = 20)
    private String status;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;

    @OneToMany(mappedBy = "policy", fetch = FetchType.LAZY)
    private List<PremiumInstallment> installments = new ArrayList<>();
}
```

The uniqueness and financial constraints shall be rechecked in the registration service and database.

---

## 5. PremiumInstallment

**Purpose:** Stores a scheduled premium obligation for a policy.

**Table:** `premium_installment`

**Java Entity:** `com.healthdekho.insurance.entity.PremiumInstallment`

### Fields

| Java Field | Java Type | PostgreSQL Column | Constraints | JPA Annotations |
|---|---|---|---|---|
| `installmentId` | `Long` | `installment_id` | Primary key | `@Id`, `@GeneratedValue`, `@Column` |
| `policy` | `CustomerPolicy` | `policy_id` | Required many-to-one | `@ManyToOne(fetch=LAZY, optional=false)`, `@JoinColumn` |
| `installmentNumber` | `Integer` | `installment_number` | Positive and unique with policy | `@Column(nullable=false)`, `@Positive` |
| `dueDate` | `LocalDate` | `due_date` | Required | `@Column(nullable=false)` |
| `gracePeriodEndDate` | `LocalDate` | `grace_period_end_date` | >= due date | `@Column(nullable=false)` |
| `scheduledAmount` | `BigDecimal` | `scheduled_amount` | Positive | `@Column(precision=19, scale=2, nullable=false)`, `@Positive` |
| `paidAmount` | `BigDecimal` | `paid_amount` | Non-negative | `@Column(precision=19, scale=2, nullable=false)`, `@PositiveOrZero` |
| `paymentStatus` | `PremiumPaymentStatus` or `String` | `payment_status` | Required status enum | `@Enumerated(EnumType.STRING)` or `@Column` |
| `payments` | `List<PremiumPayment>` | `installment_id` child foreign key | One installment to many payments | `@OneToMany(mappedBy = "installment", fetch = FetchType.LAZY)` |

### Relationships

- Many `PremiumInstallment` records belong to one `CustomerPolicy`.
- One `PremiumInstallment` has zero or many `PremiumPayment` records.

### Constraints

- `(policy, installmentNumber)` is unique.
- `installmentNumber > 0`.
- `scheduledAmount > 0`.
- `paidAmount >= 0`.
- `paidAmount <= scheduledAmount + applicable penalty`, enforced by payment service and database bounds.
- `gracePeriodEndDate >= dueDate`.
- Payment status is `PAID`, `PENDING`, `PARTIALLY_PAID`, or `OVERDUE`.

### JPA Annotations

```java
@Entity
@Table(
    name = "premium_installment",
    uniqueConstraints = {
        @UniqueConstraint(
            name = "uk_premium_installment_policy_number",
            columnNames = {"policy_id", "installment_number"}
        )
    },
    indexes = {
        @Index(
            name = "idx_premium_installment_policy_id",
            columnList = "policy_id"
        )
    }
)
public class PremiumInstallment {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "installment_id", nullable = false)
    private Long installmentId;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(
        name = "policy_id",
        nullable = false,
        foreignKey = @ForeignKey(name = "fk_premium_installment_policy")
    )
    private CustomerPolicy policy;

    @Positive
    @Column(name = "installment_number", nullable = false)
    private Integer installmentNumber;

    @Column(name = "due_date", nullable = false)
    private LocalDate dueDate;

    @Column(name = "grace_period_end_date", nullable = false)
    private LocalDate gracePeriodEndDate;

    @Positive
    @Column(name = "scheduled_amount", nullable = false, precision = 19, scale = 2)
    private BigDecimal scheduledAmount;

    @PositiveOrZero
    @Column(name = "paid_amount", nullable = false, precision = 19, scale = 2)
    private BigDecimal paidAmount = BigDecimal.ZERO;

    @Column(name = "payment_status", nullable = false, length = 20)
    private String paymentStatus;

    @OneToMany(mappedBy = "installment", fetch = FetchType.LAZY)
    private List<PremiumPayment> payments = new ArrayList<>();
}
```

Payment-status transitions shall use service logic and switch expressions/pattern matching where suitable.

---

## 6. PremiumPayment

**Purpose:** Maintains immutable premium payment transaction history.

**Table:** `premium_payment`

**Java Entity:** `com.healthdekho.insurance.entity.PremiumPayment`

### Fields

| Java Field | Java Type | PostgreSQL Column | Constraints | JPA Annotations |
|---|---|---|---|---|
| `paymentId` | `Long` | `payment_id` | Primary key | `@Id`, `@GeneratedValue`, `@Column` |
| `installment` | `PremiumInstallment` | `installment_id` | Required many-to-one | `@ManyToOne(fetch=LAZY, optional=false)`, `@JoinColumn` |
| `transactionReference` | `String` | `transaction_reference` | Unique, required | `@Column(... unique=true, length=100)` |
| `paymentDate` | `LocalDate` | `payment_date` | Required | `@Column(nullable=false)` |
| `amountPaid` | `BigDecimal` | `amount_paid` | Positive | `@Column(precision=19, scale=2, nullable=false)`, `@Positive` |
| `penaltyAmount` | `BigDecimal` | `penalty_amount` | Non-negative | `@Column(precision=19, scale=2, nullable=false)`, `@PositiveOrZero` |
| `paymentMethod` | `String` | `payment_method` | Required | `@Column(nullable=false, length=50)` |
| `createdAt` | `Instant` | `created_at` | Required audit timestamp | `@Column(nullable=false, updatable=false)` |

### Relationships

- Many `PremiumPayment` records belong to one `PremiumInstallment`.

### Constraints

- `transactionReference` is unique.
- `amountPaid > 0`.
- `penaltyAmount >= 0`.
- `installment_id` and `payment_date` are indexed.
- Payment records are immutable after successful creation.

### JPA Annotations

```java
@Entity
@Table(
    name = "premium_payment",
    uniqueConstraints = {
        @UniqueConstraint(
            name = "uk_premium_payment_transaction_reference",
            columnNames = "transaction_reference"
        )
    },
    indexes = {
        @Index(
            name = "idx_premium_payment_installment_id",
            columnList = "installment_id"
        ),
        @Index(
            name = "idx_premium_payment_payment_date",
            columnList = "payment_date"
        )
    }
)
public class PremiumPayment {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "payment_id", nullable = false)
    private Long paymentId;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(
        name = "installment_id",
        nullable = false,
        foreignKey = @ForeignKey(name = "fk_premium_payment_installment")
    )
    private PremiumInstallment installment;

    @Column(name = "transaction_reference", nullable = false, length = 100)
    private String transactionReference;

    @Column(name = "payment_date", nullable = false)
    private LocalDate paymentDate;

    @Positive
    @Column(name = "amount_paid", nullable = false, precision = 19, scale = 2)
    private BigDecimal amountPaid;

    @PositiveOrZero
    @Column(name = "penalty_amount", nullable = false, precision = 19, scale = 2)
    private BigDecimal penaltyAmount = BigDecimal.ZERO;

    @Column(name = "payment_method", nullable = false, length = 50)
    private String paymentMethod;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;
}
```

To enforce immutability beyond database triggers, prohibit repository update/delete operations and optionally apply `@PreUpdate` and `@PreRemove` callbacks that throw an illegal-state exception.

---

## 7. AIRecommendationRequest

**Purpose:** Stores an interaction in which a customer requests AI insurance recommendations.

**Table:** `ai_recommendation_request`

**Java Entity:** `com.healthdekho.insurance.entity.AIRecommendationRequest`

### Fields

| Java Field | Java Type | PostgreSQL Column | Constraints | JPA Annotations |
|---|---|---|---|---|
| `recommendationRequestId` | `Long` | `recommendation_request_id` | Primary key | `@Id`, `@GeneratedValue`, `@Column` |
| `customer` | `Customer` | `customer_id` | Required many-to-one | `@ManyToOne(fetch=LAZY, optional=false)`, `@JoinColumn` |
| `insuranceGoals` | `String` | `insurance_goals` | Required | `@Column(nullable=false, columnDefinition="TEXT")` |
| `preferredTerm` | `String` | `preferred_term` | Optional | `@Column(length=100)` |
| `preferredPolicyType` | `String` | `preferred_policy_type` | Optional | `@Column(length=50)` |
| `calculatedAge` | `Integer` | `calculated_age` | Non-negative | `@Column(nullable=false)`, `@Min(0)` |
| `modelName` | `String` | `model_name` | Required | `@Column(nullable=false, length=255)` |
| `modelVersion` | `String` | `model_version` | Required | `@Column(nullable=false, length=255)` |
| `promptVersion` | `String` | `prompt_version` | Required | `@Column(nullable=false, length=100)` |
| `requestedAt` | `Instant` | `requested_at` | Required audit timestamp | `@Column(nullable=false, updatable=false)` |
| `items` | `List<AIRecommendationItem>` | `recommendation_request_id` child foreign key | One request to many items | `@OneToMany(mappedBy = "recommendationRequest", fetch = FetchType.LAZY)` |

### Relationships

- Many `AIRecommendationRequest` records belong to one `Customer`.
- One `AIRecommendationRequest` has zero or many `AIRecommendationItem` records.

### Constraints

- `customer_id` and `requested_at` are indexed.
- `calculatedAge >= 0`.
- Model name, model version, and prompt version are retained.
- AI request and items are stored separately.

### JPA Annotations

```java
@Entity
@Table(
    name = "ai_recommendation_request",
    indexes = {
        @Index(
            name = "idx_ai_request_customer_id",
            columnList = "customer_id"
        ),
        @Index(
            name = "idx_ai_request_requested_at",
            columnList = "requested_at"
        )
    }
)
public class AIRecommendationRequest {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "recommendation_request_id", nullable = false)
    private Long recommendationRequestId;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(
        name = "customer_id",
        nullable = false,
        foreignKey = @ForeignKey(name = "fk_ai_request_customer")
    )
    private Customer customer;

    @Column(name = "insurance_goals", nullable = false, columnDefinition = "TEXT")
    private String insuranceGoals;

    @Column(name = "preferred_term", length = 100)
    private String preferredTerm;

    @Column(name = "preferred_policy_type", length = 50)
    private String preferredPolicyType;

    @Min(0)
    @Column(name = "calculated_age", nullable = false)
    private Integer calculatedAge;

    @Column(name = "model_name", nullable = false, length = 255)
    private String modelName;

    @Column(name = "model_version", nullable = false, length = 255)
    private String modelVersion;

    @Column(name = "prompt_version", nullable = false, length = 100)
    private String promptVersion;

    @Column(name = "requested_at", nullable = false, updatable = false)
    private Instant requestedAt;

    @OneToMany(mappedBy = "recommendationRequest", fetch = FetchType.LAZY)
    private List<AIRecommendationItem> items = new ArrayList<>();
}
```

---

## 8. AIRecommendationItem

**Purpose:** Stores one ranked insurance product generated for an AI recommendation request.

**Table:** `ai_recommendation_item`

**Java Entity:** `com.healthdekho.insurance.entity.AIRecommendationItem`

### Fields

| Java Field | Java Type | PostgreSQL Column | Constraints | JPA Annotations |
|---|---|---|---|---|
| `recommendationItemId` | `Long` | `recommendation_item_id` | Primary key | `@Id`, `@GeneratedValue`, `@Column` |
| `recommendationRequest` | `AIRecommendationRequest` | `recommendation_request_id` | Required many-to-one | `@ManyToOne(fetch=LAZY, optional=false)`, `@JoinColumn` |
| `product` | `InsuranceProduct` | `product_id` | Required many-to-one | `@ManyToOne(fetch=LAZY, optional=false)`, `@JoinColumn` |
| `rankOrder` | `Integer` | `rank_order` | Positive | `@Column(nullable=false)`, `@Positive` |
| `recommendationReason` | `String` | `recommendation_reason` | Required | `@Column(nullable=false, columnDefinition="TEXT")` |
| `suitability` | `String` | `suitability` | Required | `@Column(nullable=false, length=20)` |
| `selectedForRegistration` | `Boolean` | `selected_for_registration` | Required | `@Column(nullable=false)` |

### Relationships

- Many `AIRecommendationItem` records belong to one `AIRecommendationRequest`.
- Many `AIRecommendationItem` records reference one `InsuranceProduct`.

### Constraints

- `(recommendationRequest, product)` is unique.
- `rankOrder > 0`.
- `recommendationReason` is required.
- The product must exist and be active when the recommendation is generated.
- Selected-for-registration status is persisted.

### JPA Annotations

```java
@Entity
@Table(
    name = "ai_recommendation_item",
    uniqueConstraints = {
        @UniqueConstraint(
            name = "uk_ai_item_request_product",
            columnNames = {"recommendation_request_id", "product_id"}
        )
    }
)
public class AIRecommendationItem {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "recommendation_item_id", nullable = false)
    private Long recommendationItemId;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(
        name = "recommendation_request_id",
        nullable = false,
        foreignKey = @ForeignKey(name = "fk_ai_item_request")
    )
    private AIRecommendationRequest recommendationRequest;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(
        name = "product_id",
        nullable = false,
        foreignKey = @ForeignKey(name = "fk_ai_item_product")
    )
    private InsuranceProduct product;

    @Positive
    @Column(name = "rank_order", nullable = false)
    private Integer rankOrder;

    @Column(name = "recommendation_reason", nullable = false, columnDefinition = "TEXT")
    private String recommendationReason;

    @Column(name = "suitability", nullable = false, length = 20)
    private String suitability;

    @Column(name = "selected_for_registration", nullable = false)
    private Boolean selectedForRegistration = false;
}
```

---

## 9. Relationship Summary

| Parent | Relationship | Child | Owning JPA Side |
|---|---|---|---|
| Customer | 1-to-many | CustomerPolicy | `CustomerPolicy.customer` |
| InsuranceProduct | 1-to-many | CustomerPolicy | `CustomerPolicy.product` |
| Customer | 1-to-many | AIRecommendationRequest | `AIRecommendationRequest.customer` |
| CustomerPolicy | 1-to-many | PremiumInstallment | `PremiumInstallment.policy` |
| PremiumInstallment | 1-to-many | PremiumPayment | `PremiumPayment.installment` |
| AIRecommendationRequest | 1-to-many | AIRecommendationItem | `AIRecommendationItem.recommendationRequest` |
| InsuranceProduct | 1-to-many | AIRecommendationItem | `AIRecommendationItem.product` |

---

## 10. Entity Mapping Rules

1. Do not map JPA entities directly into REST response bodies.
2. Use Records or DTO classes for API input and output.
3. Use `LAZY` fetching for relationship collections and many-to-one references.
4. Do not use cascading deletes.
5. Do not duplicate product master values onto transactional entities beyond the values preserved by the assessment in `CustomerPolicy`.
6. Store AI requests and AI items as separate entities.
7. Store premium payment history as immutable append-only records.
8. Apply customer ownership checks in service/repository layers.
9. Apply entry-age, duplicate-registration, date, financial, penalty, and outstanding checks in services and database constraints.
10. Use `BigDecimal` and `NUMERIC(19,2)` for financial values.
11. Use `LocalDate` and `DATE` for calendar dates.
12. Use `Instant` and `TIMESTAMP WITH TIME ZONE` for audit timestamps.
