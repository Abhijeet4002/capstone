# HealthDekho – API Contract

**Base URL:** `/api`

**Authentication:** JWT in `Authorization: Bearer <jwt>` for every endpoint except login.

**Media Type:** `application/json`

**DTO Rule:** Request and response bodies use Records or DTO classes. JPA entities are not exposed through REST APIs.

**Financial Format:** JSON financial values use strings or exact decimal values with `NUMERIC(19,2)` precision. Clients shall not perform insurance financial calculations.

**Date Format:** ISO-8601 `YYYY-MM-DD`.

**Timestamp Format:** ISO-8601 with offset or `Z`.

**Pagination Parameters:** `page` (zero-based), `size` (bounded positive integer), `sort` (optional).

---

## 1. Common Error Contract

All failures shall use an appropriate HTTP status and this response shape:

```json
{
  "timestamp": "2026-11-20T10:15:00+05:30",
  "status": 400,
  "code": "VALIDATION_ERROR",
  "message": "One or more fields are invalid.",
  "path": "/api/policies",
  "traceId": "trace-7f4a1",
  "fieldErrors": [
    {
      "field": "maturityDate",
      "message": "Maturity date must not be before start date."
    }
  ]
}
```

`traceId` is the request correlation identifier and is included in structured server logs for support and diagnosis.

| HTTP Status | Meaning |
|---|---|
| 400 | Validation or malformed request |
| 401 | Missing, invalid, or expired JWT; invalid credentials |
| 403 | Authenticated but unauthorized or ownership mismatch |
| 404 | Policy, product, customer, or installment not found |
| 409 | Duplicate registration, duplicate/excess payment, or business-rule conflict |
| 422 | Valid request format but determinable business validation failure |
| 500 | Database or unexpected server failure |
| 502 | AI provider/model integration failure |
| 503 | Required service temporarily unavailable |

`500` and provider responses shall not expose SQL, stack traces, credentials, JWT values, or JPA entities.

---

## 2. Authentication Module

### 2.1 Login

**URL:** `/api/auth/login`

**Method:** `POST`

**Authentication:** Public

**Request DTO:** `LoginRequest`

```java
public record LoginRequest(
    @NotBlank @Email String email,
    @NotBlank String password
) {}
```

**Request Example:**

```json
{
  "email": "aarav.sharma@example.com",
  "password": "customer-password"
}
```

**Validation Rules:**

- Email is required.
- Email format is valid.
- Password is required.
- Credentials are verified using Spring Security.
- Password is never returned or logged.
- Customer password is stored as a BCrypt hash.
- Placeholder `{bcrypt}` values in sample data are not valid production credentials.

**Response DTO:** `LoginResponse`

```java
public record LoginResponse(
    String accessToken,
    String tokenType,
    Instant expiresAt,
    CustomerSummaryDto customer
) {}
```

**Response Example:**

```json
{
  "accessToken": "<jwt>",
  "tokenType": "Bearer",
  "expiresAt": "2026-11-20T12:15:00+05:30",
  "customer": {
    "customerId": 1001,
    "fullName": "Aarav Sharma",
    "email": "aarav.sharma@example.com"
  }
}
```

**Success HTTP Status:** `200 OK`

**Error Response:**

- `400 BAD_REQUEST` for blank or malformed login fields.
- `401 UNAUTHORIZED` for invalid credentials or inactive customer.
- `500 INTERNAL_SERVER_ERROR` for authentication/database failure.

Example invalid credentials:

```json
{
  "timestamp": "2026-11-20T10:15:00+05:30",
  "status": 401,
  "code": "INVALID_CREDENTIALS",
  "message": "Email or password is invalid.",
  "path": "/api/auth/login",
  "traceId": "trace-7f4a2",
  "fieldErrors": []
}
```

---

## 3. Customer Dashboard Module

### 3.1 Get Authenticated Customer Dashboard

**URL:** `/api/dashboard/policies`

**Method:** `GET`

**Authentication:** JWT required

**Request DTO:** No request body.

**Response DTO:** `CustomerDashboardResponse`

```java
public record CustomerDashboardResponse(
    Long customerId,
    String customerName,
    List<CustomerPolicySummaryDto> policies
) {}

public record CustomerPolicySummaryDto(
    String policyIdentifier,
    String policyName,
    String policyType,
    Integer policyTerm,
    LocalDate policyStartDate,
    LocalDate policyMaturityDate,
    String premiumFrequency,
    BigDecimal premiumAmount,
    BigDecimal sumInsured,
    String policyStatus
) {}
```

**Response Example:**

```json
{
  "customerId": 1001,
  "customerName": "Aarav Sharma",
  "policies": [
    {
      "policyIdentifier": "HDP-2026-0001",
      "policyName": "HealthDekho Secure Term",
      "policyType": "TERM",
      "policyTerm": 240,
      "policyStartDate": "2026-11-20",
      "policyMaturityDate": "2046-11-19",
      "premiumFrequency": "MONTHLY",
      "premiumAmount": "1250.00",
      "sumInsured": "5000000.00",
      "policyStatus": "ACTIVE"
    }
  ]
}
```

**Success HTTP Status:** `200 OK`

**Validation Rules:**

- JWT must identify the authenticated customer.
- The service shall derive the customer ID from the authenticated principal.
- A body or path customer ID shall not override JWT ownership.
- Policies shall belong to the authenticated customer.
- No-policy customers receive a successful response with an empty `policies` list.

**Error Response:**

- `401 UNAUTHORIZED` for missing, invalid, or expired JWT.
- `403 FORBIDDEN` for an ownership mismatch or missing authority.
- `500 INTERNAL_SERVER_ERROR` for database failure.

No-policy example:

```json
{
  "customerId": 1003,
  "customerName": "Rohan Verma",
  "policies": []
}
```

HTTP status remains `200 OK`.

---

## 4. Available Policies Module

### 4.1 List Eligible Available Policies

**URL:** `/api/policies/available`

**Method:** `GET`

**Authentication:** JWT required

**Optional Query:** `page`, `size`, `sort`

**Request DTO:** No body. Optional `Pageable`.

**Response DTO:** `AvailablePolicyPageResponse`

```java
public record AvailablePolicyPageResponse(
    List<AvailablePolicyDto> content,
    int page,
    int size,
    long totalElements,
    int totalPages
) {}

public record AvailablePolicyDto(
    String productCode,
    String policyName,
    String policyType,
    Integer policyTerm,
    BigDecimal sumInsured,
    String premiumFrequency,
    BigDecimal premiumAmount,
    String action
) {}
```

**Response Example:**

```json
{
  "content": [
    {
      "productCode": "HD-TERM-001",
      "policyName": "HealthDekho Secure Term",
      "policyType": "TERM",
      "policyTerm": 240,
      "sumInsured": "5000000.00",
      "premiumFrequency": "MONTHLY",
      "premiumAmount": "1250.00",
      "action": "REGISTER"
    }
  ],
  "page": 0,
  "size": 20,
  "totalElements": 1,
  "totalPages": 1
}
```

**Success HTTP Status:** `200 OK`

**Validation Rules:**

- Only active insurance products are returned.
- Existing policies owned by the authenticated customer are retrieved.
- Products already registered by the customer are excluded.
- Duplicate registration uses `(customer_id, product_id)`.
- `page` is at least zero.
- `size` is positive and bounded.
- `premiumAmount > 0`.
- `sumInsured > 0`.

**Error Response:**

- `401 UNAUTHORIZED` for missing or invalid JWT.
- `403 FORBIDDEN` for unauthorized access.
- `400 BAD_REQUEST` for invalid pagination.
- `500 INTERNAL_SERVER_ERROR` for database failure.

No eligible products:

```json
{
  "content": [],
  "page": 0,
  "size": 20,
  "totalElements": 0,
  "totalPages": 0
}
```

HTTP status remains `200 OK`.

---

## 5. AI Recommendation Module

### 5.1 Generate Recommendations

**URL:** `/api/recommendations/generate`

**Method:** `POST`

**Authentication:** JWT required

**Request DTO:** `RecommendationRequestDto`

```java
public record RecommendationRequestDto(
    @PastOrPresent LocalDate dateOfBirth,
    @Size(max = 2000) String insuranceGoals,
    @Size(max = 100) String preferredTerm,
    @Size(max = 50) String preferredPolicyType
) {}
```

**Request Example:**

```json
{
  "dateOfBirth": "2000-01-10",
  "insuranceGoals": "Health coverage for self and parents",
  "preferredTerm": "1 year",
  "preferredPolicyType": "HEALTH"
}
```

**Validation Rules:**

- DOB, if supplied, is not future-dated.
- DOB, goals, term, and type are supplied according to customer preference inputs.
- Preferred term and type, if supplied, use supported application values.
- Insurance goals, if supplied, meet configured length limits.
- Current age is calculated using Java Time API.
- All active products are retrieved.
- Existing customer policies are retrieved.
- Existing/registered products are excluded.
- AI recommendations are restricted to eligible active database products.
- AI does not replace entry-age or duplicate validation.
- The recommendation request and items are persisted only after eligible product validation.

**Response DTO:** `RecommendationResponseDto`

```java
public record RecommendationResponseDto(
    Long recommendationRequestId,
    Integer calculatedAge,
    List<RecommendationItemDto> recommendations
) {}

public record RecommendationItemDto(
    String productCode,
    String policyName,
    String policyType,
    Integer policyTerm,
    BigDecimal sumInsured,
    String premiumFrequency,
    BigDecimal premiumAmount,
    String recommendationReason,
    String suitability,
    String action
) {}
```

**Response Example:**

```json
{
  "recommendationRequestId": 6002,
  "calculatedAge": 26,
  "recommendations": [
    {
      "productCode": "HD-HEALTH-001",
      "policyName": "HealthDekho Family Health",
      "policyType": "HEALTH",
      "policyTerm": 12,
      "sumInsured": "1000000.00",
      "premiumFrequency": "YEARLY",
      "premiumAmount": "18000.00",
      "recommendationReason": "Annual family health cover matches stated preference",
      "suitability": "HIGH",
      "action": "REGISTER"
    }
  ]
}
```

**Success HTTP Status:** `200 OK` or `201 CREATED` if the recommendation request is treated as a newly created audit resource.

**Error Response:**

- `400 BAD_REQUEST` for malformed or future DOB/preferences.
- `401 UNAUTHORIZED` for missing/invalid JWT.
- `403 FORBIDDEN` for customer ownership mismatch.
- `404 NOT_FOUND` if no eligible customer/product context exists.
- `502 BAD_GATEWAY` or `503 SERVICE_UNAVAILABLE` for AI provider failure.
- `409 CONFLICT` if eligible database context changes during processing.
- `500 INTERNAL_SERVER_ERROR` for database/persistence failure.

AI/provider failure example:

```json
{
  "timestamp": "2026-11-20T10:30:00+05:30",
  "status": 503,
  "code": "AI_RECOMMENDATION_UNAVAILABLE",
  "message": "AI recommendations are temporarily unavailable.",
  "path": "/api/recommendations/generate",
  "traceId": "trace-7f4a3",
  "fieldErrors": []
}
```

No valid recommendation example:

```json
{
  "recommendationRequestId": 6001,
  "calculatedAge": 36,
  "recommendations": []
}
```

---

## 6. Policy Registration Module

### 6.1 Get Registration Prefill

**URL:** `/api/policies/register/{productCode}`

**Method:** `GET`

**Authentication:** JWT required

**Path Parameter:** `productCode`

**Request DTO:** No body.

**Response DTO:** `PolicyRegistrationPrefillResponse`

```java
public record PolicyRegistrationPrefillResponse(
    String customerName,
    LocalDate dateOfBirth,
    String contactInformation,
    String productCode,
    String policyType,
    String policyName,
    Integer policyTerm,
    LocalDate policyStartDate,
    LocalDate policyMaturityDate,
    String premiumFrequency,
    BigDecimal premiumAmount,
    BigDecimal sumInsured,
    BigDecimal totalPremiumPayable
) {}
```

**Response Example:**

```json
{
  "customerName": "Aarav Sharma",
  "dateOfBirth": "1990-04-15",
  "contactInformation": "9876501001",
  "productCode": "HD-TERM-001",
  "policyType": "TERM",
  "policyName": "HealthDekho Secure Term",
  "policyTerm": 240,
  "policyStartDate": "2026-11-20",
  "policyMaturityDate": "2046-11-19",
  "premiumFrequency": "MONTHLY",
  "premiumAmount": "1250.00",
  "sumInsured": "5000000.00",
  "totalPremiumPayable": "300000.00"
}
```

**Success HTTP Status:** `200 OK`

**Validation Rules:**

- Product code exists.
- Product is active.
- Customer is authenticated.
- Product is not already registered for the customer.
- Customer age is within product entry-age range.
- Start date defaults to current date.
- Maturity date is calculated from policy term.
- Total premium payable is calculated deterministically.

**Error Response:**

- `400 BAD_REQUEST` for malformed product code.
- `401 UNAUTHORIZED` for missing/invalid JWT.
- `403 FORBIDDEN` for ownership/authority failure.
- `404 NOT_FOUND` for missing/inactive product.
- `409 CONFLICT` for duplicate registration or out-of-entry-age conflict.
- `500 INTERNAL_SERVER_ERROR` for database failure.

### 6.2 Register Policy

**URL:** `/api/policies/register`

**Method:** `POST`

**Authentication:** JWT required

**Request DTO:** `PolicyRegistrationRequest`

```java
public record PolicyRegistrationRequest(
    @NotBlank String productCode,
    @NotNull @PastOrPresent LocalDate dateOfBirth,
    @NotNull LocalDate policyStartDate,
    @NotNull @Positive Integer policyTerm,
    @NotBlank String premiumFrequency,
    @NotNull @Positive BigDecimal premiumAmount,
    @NotNull @Positive BigDecimal sumInsured
) {}
```

**Request Example:**

```json
{
  "productCode": "HD-TERM-001",
  "dateOfBirth": "1990-04-15",
  "policyStartDate": "2026-11-20",
  "policyTerm": 240,
  "premiumFrequency": "MONTHLY",
  "premiumAmount": "1250.00",
  "sumInsured": "5000000.00"
}
```

**Validation Rules:**

1. All mandatory fields are validated.
2. DOB is not future-dated.
3. Customer age is inside selected product min/max entry ages.
4. Commencement and maturity dates are logically consistent.
5. Premium amount, sum insured, and policy term are positive.
6. Product and submitted values are revalidated against database master data.
7. Duplicate `(customer_id, product_id)` registration is prevented.
8. Total premium payable is calculated from premium amount, frequency, and policy duration.
9. A unique policy identifier is generated.
10. A premium installment schedule is generated.
11. Policy and schedule are stored transactionally.

**Response DTO:** `PolicyRegistrationResponse`

```java
public record PolicyRegistrationResponse(
    String policyIdentifier,
    String policyName,
    LocalDate policyStartDate,
    LocalDate policyMaturityDate,
    BigDecimal totalPremiumPayable,
    Integer installmentCount,
    String message
) {}
```

**Response Example:**

```json
{
  "policyIdentifier": "HDP-2026-0003",
  "policyName": "HealthDekho Secure Term",
  "policyStartDate": "2026-11-20",
  "policyMaturityDate": "2046-11-19",
  "totalPremiumPayable": "300000.00",
  "installmentCount": 240,
  "message": "Policy registered successfully."
}
```

**Success HTTP Status:** `201 CREATED`

**Error Response:**

- `400 BAD_REQUEST` for missing or malformed fields.
- `401 UNAUTHORIZED` for missing/invalid JWT.
- `403 FORBIDDEN` for ownership mismatch.
- `404 NOT_FOUND` for missing product/customer.
- `409 CONFLICT` for duplicate registration or database unique violation.
- `422 UNPROCESSABLE_ENTITY` for entry age, DOB, date, positive-value, or eligibility failure.
- `500 INTERNAL_SERVER_ERROR` for database or transaction failure.

Duplicate example:

```json
{
  "timestamp": "2026-11-20T11:00:00+05:30",
  "status": 409,
  "code": "DUPLICATE_POLICY_REGISTRATION",
  "message": "The customer is already registered for this insurance product.",
  "path": "/api/policies/register",
  "traceId": "trace-7f4a4",
  "fieldErrors": [
    {
      "field": "productCode",
      "message": "This insurance product is already registered."
    }
  ]
}
```

---

## 7. Premium Payment Module

### 7.1 Get Policy and Premium Schedule

**URL:** `/api/premium/policies/{policyIdentifier}`

**Method:** `GET`

**Authentication:** JWT required

**Path Parameter:** `policyIdentifier`

**Request DTO:** No body.

**Response DTO:** `PremiumPolicyResponse`

```java
public record PremiumPolicyResponse(
    String policyIdentifier,
    String customerName,
    String policyName,
    Integer policyTerm,
    LocalDate policyStartDate,
    LocalDate policyMaturityDate,
    BigDecimal totalPremiumPayable,
    BigDecimal totalPremiumPaid,
    BigDecimal totalRemainingPremium,
    List<PremiumInstallmentDto> installments
) {}

public record PremiumInstallmentDto(
    Long installmentId,
    Integer installmentNumber,
    BigDecimal premiumAmount,
    LocalDate dueDate,
    LocalDate gracePeriodEndDate,
    String paymentStatus,
    boolean selectable
) {}
```

**Response Example:**

```json
{
  "policyIdentifier": "HDP-2026-0001",
  "customerName": "Aarav Sharma",
  "policyName": "HealthDekho Secure Term",
  "policyTerm": 240,
  "policyStartDate": "2026-11-20",
  "policyMaturityDate": "2046-11-19",
  "totalPremiumPayable": "300000.00",
  "totalPremiumPaid": "1750.00",
  "totalRemainingPremium": "298250.00",
  "installments": [
    {
      "installmentId": 4001,
      "installmentNumber": 1,
      "premiumAmount": "1250.00",
      "dueDate": "2026-11-20",
      "gracePeriodEndDate": "2026-12-20",
      "paymentStatus": "PAID",
      "selectable": false
    },
    {
      "installmentId": 4002,
      "installmentNumber": 2,
      "premiumAmount": "1250.00",
      "dueDate": "2026-12-20",
      "gracePeriodEndDate": "2027-01-20",
      "paymentStatus": "PARTIALLY_PAID",
      "selectable": true
    }
  ]
}
```

**Success HTTP Status:** `200 OK`

**Validation Rules:**

- Policy identifier is required and valid.
- The authenticated customer must own or be authorized to view the policy.
- Total paid is cumulative.
- Remaining premium is the calculated outstanding amount.
- Payment status is `PAID`, `PENDING`, `PARTIALLY_PAID`, or `OVERDUE`.
- Only eligible pending or partial installments are selectable.

**Error Response:**

- `400 BAD_REQUEST` for malformed policy identifier.
- `401 UNAUTHORIZED` for missing/invalid JWT.
- `403 FORBIDDEN` for policy ownership mismatch.
- `404 NOT_FOUND` if the policy identifier does not exist.
- `500 INTERNAL_SERVER_ERROR` for database failure.

### 7.2 Submit Premium Payment

**URL:** `/api/premium/payments`

**Method:** `POST`

**Authentication:** JWT required

**Request DTO:** `PremiumPaymentRequest`

```java
public record PremiumPaymentRequest(
    @NotBlank String policyIdentifier,
    @NotEmpty List<@PositiveOrZero Long> installmentIds,
    @NotNull @Positive BigDecimal amountPaid,
    @NotBlank String paymentMethod,
    @NotNull LocalDate paymentDate
) {}
```

**Request Example:**

```json
{
  "policyIdentifier": "HDP-2026-0001",
  "installmentIds": [4002, 4003],
  "amountPaid": "2500.00",
  "paymentMethod": "UPI",
  "paymentDate": "2026-11-20"
}
```

**Validation Rules:**

- Policy identifier exists and is owned by or authorized for the authenticated customer.
- One or multiple installments may be selected.
- Installments belong to the identified policy.
- Selected installments are eligible for pending/partial payment.
- Amount paid is positive.
- Amount paid cannot exceed outstanding premium.
- Duplicate or already fully paid installment payment is rejected.
- Payment after the one-month grace period applies a 10% penalty to the outstanding premium amount.
- A partial payment leaves the installment `PARTIALLY_PAID`.
- Full payment of all applicable installments marks the policy fully paid.
- Payment history is append-only.
- Payment processing is transactional.

**Response DTO:** `PremiumPaymentResponse`

```java
public record PremiumPaymentResponse(
    String transactionReference,
    String policyIdentifier,
    LocalDate paymentDate,
    BigDecimal amountPaid,
    BigDecimal penaltyAmount,
    BigDecimal totalPremiumPaid,
    BigDecimal totalRemainingPremium,
    List<PremiumInstallmentStatusDto> updatedInstallments,
    String policyStatus,
    String message
) {}

public record PremiumInstallmentStatusDto(
    Integer installmentNumber,
    String paymentStatus,
    BigDecimal paidAmount,
    BigDecimal remainingAmount
) {}
```

**Response Example:**

```json
{
  "transactionReference": "TXN-HD-000004",
  "policyIdentifier": "HDP-2026-0001",
  "paymentDate": "2026-11-20",
  "amountPaid": "2500.00",
  "penaltyAmount": "0.00",
  "totalPremiumPaid": "4250.00",
  "totalRemainingPremium": "295750.00",
  "updatedInstallments": [
    {
      "installmentNumber": 2,
      "paymentStatus": "PAID",
      "paidAmount": "1250.00",
      "remainingAmount": "0.00"
    },
    {
      "installmentNumber": 3,
      "paymentStatus": "PAID",
      "paidAmount": "1250.00",
      "remainingAmount": "0.00"
    }
  ],
  "policyStatus": "ACTIVE",
  "message": "Premium payment recorded successfully."
}
```

**Success HTTP Status:** `201 CREATED`

**Error Response:**

- `400 BAD_REQUEST` for missing or malformed fields.
- `401 UNAUTHORIZED` for missing/invalid JWT.
- `403 FORBIDDEN` for policy ownership mismatch.
- `404 NOT_FOUND` for policy or installment not found.
- `409 CONFLICT` for duplicate payment or already paid installment.
- `422 UNPROCESSABLE_ENTITY` for payment above outstanding amount or invalid installment state.
- `500 INTERNAL_SERVER_ERROR` for transaction/database failure.

Excess-payment example:

```json
{
  "timestamp": "2026-11-20T12:00:00+05:30",
  "status": 422,
  "code": "PAYMENT_EXCEEDS_OUTSTANDING",
  "message": "Payment amount exceeds the outstanding premium.",
  "path": "/api/premium/payments",
  "traceId": "trace-7f4a5",
  "fieldErrors": [
    {
      "field": "amountPaid",
      "message": "Amount paid cannot exceed the outstanding premium."
    }
  ]
}
```

---

## 8. Policy Search Module

### 8.1 Search Policies

**URL:** `/api/policies/search`

**Method:** `GET`

**Authentication:** JWT required

**Query Parameters:**

- `policyIdentifier` optional
- `customerName` optional
- `dateOfBirth` optional
- `page` optional
- `size` optional
- `sort` optional

**Request DTO:** `PolicySearchRequest`

```java
public record PolicySearchRequest(
    String policyIdentifier,
    @Size(max = 255) String customerName,
    @PastOrPresent LocalDate dateOfBirth,
    @PositiveOrZero Integer page,
    @Positive Integer size
) {}
```

**Supported Search Combinations:**

1. `policyIdentifier`
2. `customerName`
3. `policyIdentifier` and `dateOfBirth`

**Example Requests:**

```text
GET /api/policies/search?policyIdentifier=HDP-2026-0001&page=0&size=20
GET /api/policies/search?customerName=Aarav%20Sharma&page=0&size=20
GET /api/policies/search?policyIdentifier=HDP-2026-0001&dateOfBirth=1990-04-15&page=0&size=20
```

**Validation Rules:**

- At least one supported criterion combination is required.
- Policy Identifier is non-empty and correctly formatted.
- Customer Name is non-empty when used.
- DOB is not future-dated.
- Policy Identifier plus DOB requires both fields.
- Unsupported combinations are rejected.
- Page is zero-based and size is positive/bounded.
- The backend repeats all frontend validation.
- Search uses efficient Spring Data JPA queries.
- Results are paginated or bounded.

**Response DTO:** `PolicySearchResponse`

```java
public record PolicySearchResponse(
    List<PolicySearchResultDto> content,
    int page,
    int size,
    long totalElements,
    int totalPages
) {}

public record PolicySearchResultDto(
    String policyIdentifier,
    String customerName,
    LocalDate dateOfBirth,
    String policyName,
    String policyType,
    LocalDate policyStartDate,
    LocalDate policyMaturityDate,
    BigDecimal totalPremiumPayable,
    String premiumPaymentStatus,
    BigDecimal totalPremiumPaid,
    BigDecimal remainingPremium
) {}
```

**Example Response:**

```json
{
  "content": [
    {
      "policyIdentifier": "HDP-2026-0001",
      "customerName": "Aarav Sharma",
      "dateOfBirth": "1990-04-15",
      "policyName": "HealthDekho Secure Term",
      "policyType": "TERM",
      "policyStartDate": "2026-11-20",
      "policyMaturityDate": "2046-11-19",
      "totalPremiumPayable": "300000.00",
      "premiumPaymentStatus": "ACTIVE",
      "totalPremiumPaid": "1750.00",
      "remainingPremium": "298250.00"
    }
  ],
  "page": 0,
  "size": 20,
  "totalElements": 1,
  "totalPages": 1
}
```

**Success HTTP Status:** `200 OK`

**No-Results Response:**

```json
{
  "content": [],
  "page": 0,
  "size": 20,
  "totalElements": 0,
  "totalPages": 0
}
```

**Error Response:**

- `400 BAD_REQUEST` for invalid or unsupported search criteria.
- `401 UNAUTHORIZED` for missing/invalid JWT.
- `403 FORBIDDEN` for unauthorized customer-record access.
- `500 INTERNAL_SERVER_ERROR` for database/query failure.

---

## 9. Endpoint Summary

| Module | Endpoint | Method | Success |
|---|---|---|---|
| Authentication | `/api/auth/login` | POST | 200 |
| Customer Dashboard | `/api/dashboard/policies` | GET | 200 |
| Available Policies | `/api/policies/available` | GET | 200 |
| AI Recommendation | `/api/recommendations/generate` | POST | 200/201 |
| Policy Registration | `/api/policies/register/{productCode}` | GET | 200 |
| Policy Registration | `/api/policies/register` | POST | 201 |
| Premium Payment | `/api/premium/policies/{policyIdentifier}` | GET | 200 |
| Premium Payment | `/api/premium/payments` | POST | 201 |
| Policy Search | `/api/policies/search` | GET | 200 |

---

## 10. Cross-Cutting API Rules

- All protected endpoints require JWT.
- Services resolve the customer from the JWT principal.
- Request and response bodies use Records or DTOs.
- JPA entities are never returned directly.
- `LocalDate` uses `YYYY-MM-DD`.
- `Instant` audit timestamps use ISO-8601.
- `BigDecimal` uses scale 2 for financial values.
- Bean Validation runs before service business validation.
- Service logic revalidates policy, product, age, date, duplicate, payment, and outstanding rules.
- PostgreSQL constraints provide final data-integrity enforcement.
- Registration and payment operations are transactional.
- AI recommendation output is post-validated against active eligible database products.
- Pagination is zero-based and bounded.
