# HealthDekho Backend Build Plan

## 1. Purpose and Source of Truth

This document defines the production implementation plan for the HealthDekho Spring Boot backend. It derives the implementation contract from:

- `docs/ASSESSMENT-REQUIREMENTS.md`
- `docs/PRD.md`
- `docs/SPEC.md`
- `docs/ARCHITECTURE-SPINE.md`
- `docs/API-CONTRACT.md`
- `docs/DATABASE-DESIGN.md`

The backend shall use Java 21, Spring Boot 3.5.7, Spring Web, Spring Security, Spring Data JPA, PostgreSQL, Spring AI, and Bean Validation. The assessment's claims scope, claim tables, and unseen assessment Section 5.4 are not implemented.

## 2. Architecture Principles

- Implement a layered modular monolith.
- Controllers handle HTTP transport, DTO validation, and delegation only.
- Services own business rules and orchestration.
- Repositories perform persistence queries.
- JPA entities represent persistence only and are never returned by controllers.
- Request and response DTOs use Java 21 Records or explicit DTO classes.
- JWT principal data determines customer identity; client-supplied customer identifiers are not authorization inputs.
- `BigDecimal` and `NUMERIC(19,2)` are used for financial values.
- `LocalDate` and Java Time handle dates and age.
- `@Transactional` protects registration and payment operations.
- AI is advisory only and is never authoritative for eligibility or financial outcomes.

## 3. Package Structure

Use Maven or Gradle with the package root `com.healthdekho.insurance`.

```text
src/main/java/com/healthdekho/insurance/
  HealthDekhoApplication.java

  config/
    CorsConfig.java
    JacksonConfig.java
    OpenApiConfig.java
    PasswordEncoderConfig.java
    JpaConfig.java

  security/
    JwtAuthenticationFilter.java
    JwtService.java
    JwtProperties.java
    SecurityConfig.java
    CustomerPrincipal.java
    CustomerUserDetailsService.java
    SecurityUtils.java
    AuthenticationEntryPointHandler.java
    AccessDeniedHandler.java

  controller/
    AuthController.java
    DashboardController.java
    AvailablePolicyController.java
    RecommendationController.java
    PolicyRegistrationController.java
    PremiumPaymentController.java
    PolicySearchController.java

  dto/
    common/
      ApiErrorResponse.java
      FieldErrorDto.java
      PageResponse.java
    auth/
      LoginRequest.java
      LoginResponse.java
      CustomerSummaryDto.java
    dashboard/
      CustomerDashboardResponse.java
      CustomerPolicySummaryDto.java
    product/
      AvailablePolicyPageResponse.java
      AvailablePolicyDto.java
    recommendation/
      RecommendationRequestDto.java
      RecommendationResponseDto.java
      RecommendationItemDto.java
    registration/
      PolicyRegistrationPrefillResponse.java
      PolicyRegistrationRequest.java
      PolicyRegistrationResponse.java
    premium/
      PremiumPolicyResponse.java
      PremiumInstallmentDto.java
      PremiumPaymentRequest.java
      PremiumPaymentResponse.java
      PremiumInstallmentStatusDto.java
    search/
      PolicySearchRequest.java
      PolicySearchResponse.java
      PolicySearchResultDto.java

  service/
    auth/
      AuthService.java
    dashboard/
      DashboardService.java
    product/
      AvailablePolicyService.java
    recommendation/
      RecommendationService.java
    registration/
      PolicyRegistrationService.java
    premium/
      PremiumPaymentService.java
      PremiumCalculationService.java
      PremiumScheduleService.java
    search/
      PolicySearchService.java
    ownership/
      OwnershipService.java

  repository/
    CustomerRepository.java
    InsuranceProductRepository.java
    CustomerPolicyRepository.java
    PremiumInstallmentRepository.java
    PremiumPaymentRepository.java
    AiRecommendationRequestRepository.java
    AiRecommendationItemRepository.java

  entity/
    Customer.java
    InsuranceProduct.java
    CustomerPolicy.java
    PremiumInstallment.java
    PremiumPayment.java
    AiRecommendationRequest.java
    AiRecommendationItem.java

  ai/
    RecommendationPromptBuilder.java
    RecommendationChatClient.java
    RecommendationCandidateParser.java
    RecommendationCandidateValidator.java
    AiProperties.java

  exception/
    ApiException.java
    DomainException.java
    ResourceNotFoundException.java
    ConflictException.java
    BusinessValidationException.java
    GlobalExceptionHandler.java

  validation/
    SearchCombinationValidator.java
    RegistrationValidationService.java
    PaymentValidationService.java
    SupportedEnumValidator.java

  mapper/
    DashboardMapper.java
    AvailablePolicyMapper.java
    RecommendationMapper.java
    PolicyRegistrationMapper.java
    PremiumPaymentMapper.java
    PolicySearchMapper.java

  util/
    FinancialUtils.java
    DateUtils.java
    PolicyIdentifierGenerator.java
    TransactionReferenceGenerator.java

src/main/resources/
  application.properties
  application-dev.properties
  application-test.properties
  application-prod.properties
  db/migration/
    V1__create_healthdekho_schema.sql
    V2__load_assessment_seed_data.sql

src/test/java/com/healthdekho/insurance/
  controller/
  service/
  repository/
  security/
  ai/
  integration/
```

The final build tool can use Maven or Gradle, but the selected wrapper and commands shall be committed and documented.

## 4. Dependency List

Maven is recommended for straightforward assessment reproducibility. Use Spring Boot 3.5.7 dependency management.

Required dependencies:

```text
org.springframework.boot:spring-boot-starter-web
org.springframework.boot:spring-boot-starter-security
org.springframework.boot:spring-boot-starter-data-jpa
org.springframework.boot:spring-boot-starter-validation
org.springframework.boot:spring-boot-starter-actuator
org.postgresql:postgresql
org.flywaydb:flyway-core
org.flywaydb:flyway-database-postgresql
com.nimbusds:nimbus-jose-jwt or io.jsonwebtoken:jjwt-... 
org.springframework.ai:spring-ai-starter-model-* (provider-specific)
org.projectlombok:lombok (optional; Records and explicit constructors preferred)
org.springdoc:springdoc-openapi-starter-webmvc-ui (optional)
net.logstash.logback:logstash-logback-encoder (optional structured JSON logging)
```

Test dependencies:

```text
org.springframework.boot:spring-boot-starter-test
org.springframework.security:spring-security-test
org.springframework.ai:spring-ai-spring-boot-testcontainers (only if provider package is compatible)
org.testcontainers:junit-jupiter
org.testcontainers:postgresql
com.h2database:h2 (unit-only; not a substitute for PostgreSQL behavior)
io.rest-assured:rest-assured (optional API integration testing)
```

Dependency decisions:

- Select and pin the Spring AI provider starter after the provider is selected.
- Do not add a live-provider dependency to test classpaths without deterministic test configuration or mock provider support.
- Pin PostgreSQL Testcontainers to a supported PostgreSQL version.
- Use one JWT library consistently.
- Keep secrets and provider credentials outside `pom.xml`, source control, and committed properties.
- The exact Spring AI provider/model/version is an environment choice and shall be recorded in environment configuration rather than invented here.

## 5. Database Migration Plan

Recommended migration mechanism: Flyway. Existing `database/schema.sql` and `database/data.sql` remain source reference scripts until converted and verified.

Migration sequence:

1. `V1__create_healthdekho_schema.sql`
   - Create all seven current-scope tables.
   - Create primary and alternate keys.
   - Create foreign keys with `ON UPDATE CASCADE` and `ON DELETE RESTRICT`.
   - Add all required check constraints.
   - Add required indexes and search indexes.
   - Create the customer `updated_at` trigger.
   - Create the immutable `premium_payment` update/delete trigger.

2. `V2__load_assessment_seed_data.sql`
   - Load only deterministic assessment/development data.
   - Replace every `{bcrypt}` sample password with valid BCrypt development hashes.
   - Do not treat placeholder passwords as production credentials.
   - Keep sample data out of production migration execution or gate it behind environment-specific data initialization.

Migration principles:

- Never add claim tables or reconstruction for assessment Section 5.4.
- Never edit an applied migration; add a later numbered migration for changes.
- Run migrations before application startup in controlled deployments.
- Reject startup or mark deployment failed if migration verification fails.
- Test migrations against a fresh PostgreSQL database in `test`.
- Verify constraints, indexes, triggers, foreign keys, and seed data after migration.
- Production migrations require backed-up data and a rollback/forward-fix runbook.

Required schema coverage:

| Table | Main constraints |
|---|---|
| `customer` | unique email, DOB check, status index |
| `insurance_product` | unique product code, positive term/premium/sum insured, valid entry-age range, active index |
| `customer_policy` | unique policy number, unique customer/product, date/value checks, ownership/status indexes |
| `premium_installment` | unique policy/installment, positive schedule, paid bounds, grace date, status check |
| `premium_payment` | unique transaction reference, positive amount, non-negative penalty, immutability trigger |
| `ai_recommendation_request` | customer foreign key, non-negative age, customer/time indexes |
| `ai_recommendation_item` | unique request/product, positive rank, active/product integrity enforced by application |

Add the customer-name trigram/GIN index or another approved indexed search implementation only if query profiling proves name substring search needs it. Keep policy identifier and customer-name search bounded and paginated.

## 6. Entity Creation Plan

Create exactly seven JPA entities. Use BIGINT primary keys consistently; sequence naming shall match PostgreSQL sequences or identity strategy selected during implementation.

### 6.1 `Customer`

Fields:

- `customerId`
- `email`
- `passwordHash`
- `fullName`
- `dateOfBirth`
- `phone`
- `status`
- `createdAt`
- `updatedAt`
- One-to-many policies
- One-to-many recommendation requests

Use `Instant` or `OffsetDateTime` for audited time fields and map to `TIMESTAMP WITH TIME ZONE`.

### 6.2 `InsuranceProduct`

Fields include product code, name, type, term months, premium frequency, premium amount, sum insured, entry ages, and active flag.

Use `NUMERIC(19,2)` mappings for monetary values.

### 6.3 `CustomerPolicy`

Fields include policy number, customer, product, start/maturity dates, premium frequency/amount, sum insured, total payable, status, and created timestamp.

Enforce customer/product uniqueness at the database and in services.

### 6.4 `PremiumInstallment`

Fields include policy, sequence number, due/grace dates, scheduled amount, paid amount, and payment status.

Use an enum-like permitted status mapping backed by constrained database values.

### 6.5 `PremiumPayment`

Fields include installment, transaction reference, date, amount, penalty, method, and created timestamp.

Mark immutable in service/repository design and rely on database triggers for final enforcement.

### 6.6 `AiRecommendationRequest`

Store goals/preferences, age, model name/version, prompt version, customer, and requested timestamp.

### 6.7 `AiRecommendationItem`

Store request, product, rank, reason, suitability, and selected-for-registration status.

JPA relationships:

- Use lazy loading for collections and DTO projections.
- Never expose entities through controller signatures or response bodies.
- Use fetch joins or projected queries where required to avoid N+1 access.
- Do not model claim entities.

## 7. Repository Plan

Implement seven Spring Data repositories plus any custom projection interfaces or `@Query` methods needed.

Required repository operations:

| Repository | Required operations |
|---|---|
| `CustomerRepository` | find by normalized email, find by ID |
| `InsuranceProductRepository` | find active products, find by unique product code |
| `CustomerPolicyRepository` | policies by customer, ownership lookup, duplicate `(customer, product)`, policy number lookup |
| `PremiumInstallmentRepository` | installments by policy, selected installments, policy/installment uniqueness |
| `PremiumPaymentRepository` | append payment and payment history queries |
| `AiRecommendationRequestRepository` | request lookup and customer/time audit indexing |
| `AiRecommendationItemRepository` | request item persistence, request/product uniqueness |

Repository conventions:

- Use `Optional` for single-result lookup.
- Use `Pageable` for available products and search results.
- Use parameterized JPA queries or named native SQL only where JPA paths are impractical.
- Add query methods for indexed customer, status, policy number, active product, and payment-date fields.
- Use database locking with a pessimistic or atomic strategy for concurrent payment and registration duplicate protection where required.
- Do not use entity fetches merely to convert a record to DTO; use fetch joins or projections when efficient.

## 8. Service Plan

### 8.1 Authentication Service

`AuthService`:

- Authenticate email/password with Spring Security.
- Reject inactive customers.
- Return a JWT, expiry, token type, and customer summary.
- Use `PasswordEncoder` configured for BCrypt.
- Never return or log password or password hash values.

### 8.2 Dashboard Service

`DashboardService`:

- Resolve the customer from JWT principal.
- Load only policies owned by that customer.
- Map entities to `CustomerDashboardResponse`.
- Return an empty policies list rather than an error when no policy exists.

### 8.3 Available Policy Service

`AvailablePolicyService`:

- Load active products.
- Load existing customer-product relationships.
- Exclude already registered products using Stream API or set operations.
- Return bounded `Page` response DTO data.

### 8.4 Recommendation Service

`RecommendationService`:

- Resolve the authenticated customer.
- Calculate age with `Period.between`/Java Time.
- Load active products and existing policies.
- Build an eligible-product context excluding duplicate registrations.
- Invoke the Spring AI adapter.
- Parse model output.
- Reject or filter candidates outside the eligible set.
- Persist request and validated items transactionally.
- Return only active database products with reason and suitability.

### 8.5 Policy Registration Service

`PolicyRegistrationService`:

Execution:

1. Resolve authenticated customer.
2. Load active product.
3. Validate DOB, entry-age range, start/maturity dates, positive values, and duplicate registration.
4. Revalidate submitted master values against database product values.
5. Calculate maturity date deterministically.
6. Calculate total payable using BigDecimal and the configured frequency term.
7. Generate a unique policy identifier.
8. Generate the complete installment schedule.
9. Optionally update matching recommendation item only after successful registration commit.
10. Persist policy and schedule in one transaction.

Use `@Transactional(rollbackFor = Exception.class)`.

### 8.6 Premium Calculation and Schedule Services

`PremiumCalculationService`:

- Use `BigDecimal` with scale 2 and an explicit rounding mode.
- Calculate maturity dates.
- Calculate total premium payable.
- Calculate payment penalty and outstanding amounts.
- Keep all calculation rules outside controllers and UI code.

`PremiumScheduleService`:

- Generate sequential installments.
- Derive due dates from the start date and supported frequency.
- Set grace period end date to one month after due date.
- Use deterministic `YearMonth`/`LocalDate` operations.
- Calculate scheduled amounts consistently.

### 8.7 Premium Payment Service

`PremiumPaymentService`:

- Resolve owned/authorized policy.
- Validate policy identifier and eligible selected installments.
- Reject duplicate, already paid, wrong-policy, and excess payments.
- Support partial and full installments.
- Apply exactly 10% penalty to outstanding premium after grace-period end where applicable.
- Allocate payment deterministically using policy/frequency rules.
- Recalculate paid, remaining, installment status, and policy status.
- Append one immutable `PremiumPayment`.
- Update installments and policy totals in the same transaction.

Use transaction, locking, and database constraints to prevent concurrent double payment.

### 8.8 Policy Search Service

`PolicySearchService`:

- Accept only policy identifier, customer name, or policy identifier plus DOB.
- Reject unsupported combinations.
- Resolve authorized customer/operations scope.
- Apply page 0 by default and a maximum size of 100.
- Execute indexed repository queries.
- Map entities to search response DTOs.
- Return an empty page for no matches.

### 8.9 Ownership Service

Centralize ownership and authorization checks:

- Dashboard: current customer.
- Registration: current customer.
- Recommendation: current customer.
- Premium lookup/payment: owner or configured operations authority.
- Search: customer-owned records by default; operations authority may broaden access under server rules.

## 9. Controller Plan

### 9.1 Endpoint Mapping

| Controller | Endpoint | Method | Success |
|---|---|---|---|
| `AuthController` | `/api/auth/login` | POST | 200 |
| `DashboardController` | `/api/dashboard/policies` | GET | 200 |
| `AvailablePolicyController` | `/api/policies/available` | GET | 200 |
| `RecommendationController` | `/api/recommendations/generate` | POST | 200/201 |
| `PolicyRegistrationController` | `/api/policies/register/{productCode}` | GET | 200 |
| `PolicyRegistrationController` | `/api/policies/register` | POST | 201 |
| `PremiumPaymentController` | `/api/premium/policies/{policyIdentifier}` | GET | 200 |
| `PremiumPaymentController` | `/api/premium/payments` | POST | 201 |
| `PolicySearchController` | `/api/policies/search` | GET | 200 |

Controller rules:

- Use `@Valid` on all request bodies and constrained request parameters.
- Use records for request/response DTOs where applicable.
- Do not accept `CustomerPrincipal` values from request body or URL query for ownership.
- Return exact response status codes.
- No JPA entity appears in controller signatures or bodies.

## 10. Security Plan

### 10.1 Authentication

- Public access: `/api/auth/login`.
- All other endpoints require JWT authentication unless explicitly exempted.
- Implement a stateless `SecurityFilterChain`.
- Configure JWT parsing and signature verification.
- Verify token expiration and required issuer/audience claims if configured.
- Use a Spring `UserDetailsService` backed by `Customer`.
- Store only BCrypt password hashes.
- Replace sample placeholders before any environment use.

### 10.2 Authorization

Roles/authorities shall include at minimum:

- `CUSTOMER`
- `OPERATIONS`

Use these server-side roles for policy search only where operations access is explicitly required. Every ownership-sensitive service call shall recheck principal/customer/policy relationships.

### 10.3 JWT and Session Configuration

Environment properties:

```properties
healthdekho.security.jwt.secret-or-key-source
healthdekho.security.jwt.issuer
healthdekho.security.jwt.audience
healthdekho.security.jwt.expiration
```

Use a secrets source or environment variable for key material. No key, refresh token behavior, or JWT lifetime is currently specified by the assessment; choose a reviewable default and document it in deployment configuration.

### 10.4 Security Responses

- `401`: missing, invalid, inactive, or expired credentials/token.
- `403`: valid authority but unauthorized ownership or missing authority.
- No sensitive data or token values in login or authorization failure response.

### 10.5 CORS and HTTP

- Allow only the approved React origin in `dev`/`prod`.
- Permit only required headers and methods.
- Deploy behind HTTPS in production.
- Disable insecure endpoint exposure and stack-trace responses.

## 11. AI Plan

### 11.1 AI Integration Boundary

All Spring AI code belongs in `ai/` and is called only by `RecommendationService`.

Implementation sequence:

1. Load customer profile, calculated age, active products, and existing policies.
2. Build the eligibility set.
3. Exclude already registered products.
4. Build a versioned prompt with preferences and eligible products.
5. Invoke the configured chat model.
6. Parse structured/known model output.
7. Validate every candidate against active eligible products.
8. Reject or filter invalid, inactive, duplicate, or unknown products.
9. Persist the request and validated items.
10. Return DTOs containing database-master values and advisory reasons/suitability.

### 11.2 AI Configuration

Environment properties:

```properties
spring.ai.model...
healthdekho.ai.model-name
healthdekho.ai.model-version
healthdekho.ai.prompt-version
```

Provider credentials shall come from environment variables or a secret manager.

### 11.3 AI Safety Invariants

- AI never calculates age.
- AI never determines entry age.
- AI never determines duplicate registration.
- AI never calculates dates or financial values.
- AI never calculates penalties or outstanding balances.
- AI never sets paid status or policy status.
- AI output may contain only eligible active database products.
- Invalid model output does not create a recommendation request or item audit record.
- Provider or parsing failure returns `502`/`503` and performs no unvalidated persistence.
- Request/item audit records retain model and prompt metadata.

### 11.4 AI Testing

Test with a deterministic mock chat client or stub provider. Do not depend on live provider availability for unit or integration tests. Test:

- Valid eligible candidates.
- Inactive and unknown candidates.
- Already registered candidates.
- Malformed model output.
- Provider failure.
- Partial valid and invalid output.
- Audit persistence after successful post-validation.

## 12. Validation Plan

### 12.1 Bean Validation

Login:

- Email required and valid.
- Password required.

Recommendations:

- DOB not future-dated.
- Goals maximum 2000 characters.
- Preferred term maximum 100 characters.
- Preferred type maximum 50 characters.

Registration:

- Product code required.
- DOB required and not future-dated.
- Start date required.
- Term positive.
- Premium frequency required.
- Premium amount positive.
- Sum insured positive.

Payment:

- Policy identifier required.
- Installment ID list not empty.
- Amount paid positive.
- Payment method required.
- Payment date required.

Search:

- One supported criterion combination.
- Policy identifier valid.
- Customer name maximum 255 characters.
- DOB not future-dated.
- Page zero or positive.
- Page size positive and bounded.

### 12.2 Service Validation

Service validation is authoritative and repeats all transport checks:

- Product exists and is active.
- Customer is eligible by age.
- Start/maturity dates are consistent.
- Submitted registration master values match database values.
- Duplicate customer/product registration is prohibited.
- Selected policy belongs to the caller or authorized operations role.
- Selected installments belong to the policy and are pending/partial.
- Amount is positive and no more than outstanding.
- Payment date and grace period status are valid.
- Payment remains within scheduled amount plus applicable penalty.
- Search criteria combination is supported.

### 12.3 Database Validation

PostgreSQL constraints provide final integrity:

- Primary/foreign keys.
- Unique keys.
- Positive financial/check constraints.
- Date consistency.
- Paid/status constraints.
- Payment immutability trigger.
- Customer update-audit trigger.

## 13. Exception and Response Plan

Use `@RestControllerAdvice` with a stable `ApiErrorResponse`.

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

Status mapping:

| Condition | HTTP |
|---|---:|
| Bean validation/malformed input | 400 |
| Invalid credentials or JWT | 401 |
| Authority/ownership failure | 403 |
| Missing customer/product/policy/installment | 404 |
| Duplicate registration/payment conflict | 409 |
| Eligibility/date/positive-value/payment-outstanding failure | 422 |
| Unexpected/database failure | 500 |
| AI provider/model failure | 502/503 |

Do not expose SQL, stack traces, JPA entities, credentials, password hashes, JWT values, or full payment credentials.

## 14. Logging and Observability Plan

Use structured application logging with:

- Timestamp.
- Severity.
- Environment/application name.
- Trace/correlation ID.
- Actor/customer ID when safe.
- Operation name.
- HTTP status for failures.
- Stable business error code.
- Policy/installment identifier where safe.

Log:

- Login success/failure.
- Dashboard and protected ownership decisions.
- Registration start/success/failure/rollback.
- Recommendation context, model call, invalid output, and persistence.
- Payment start/success/rejection/rollback.
- Search execution and no-results.
- Unauthorized/ownership violation attempts.
- Database and AI provider failures.

Never log passwords, password hashes, raw JWTs, full payment credentials, or provider secrets.

## 15. Testing Plan

Use unit, slice, repository, security, integration, and end-to-end API tests.

### 15.1 Unit Tests

Priority areas:

- Age calculation.
- Maturity date calculation.
- Total premium calculation.
- Frequency-based schedule generation.
- Grace-period calculation.
- 10% penalty calculation.
- Outstanding balance calculation.
- Partial payment allocation.
- Full-payment status.
- Search combination validation.
- AI candidate eligibility post-validation.
- Error code mapping.

Test with representative and boundary values, including zero/negative amounts, future DOB, start/maturity mismatches, and payment at grace-period boundaries.

### 15.2 Repository Tests

- Customer email lookup.
- Active product retrieval.
- Dashboard policy retrieval scoped to customer.
- Duplicate customer/product lookup.
- Installment and policy lookup.
- Search ID/name/ID+DOB combinations.
- Pagination bounds.
- Unique constraints and check constraints.
- Immutable payment trigger.

Prefer PostgreSQL Testcontainers rather than H2 for schema and concurrency behavior.

### 15.3 Security Tests

- Login success and invalid credentials.
- Inactive customer.
- Missing/invalid/expired JWT.
- Customer cannot read another customer's dashboard.
- Customer cannot read another customer's policy.
- Payment ownership mismatch.
- Operations/customer search authority boundaries.
- JWT values are not returned or logged.
- Public/private route behavior.

### 15.4 Controller Tests

Cover all nine endpoint operations and response status:

- 200 login/dashboard/available/retrieval/search.
- 200/201 recommendation.
- 200 prefill.
- 201 registration/payment.
- 400/401/403/404/409/422/500/502/503 where applicable.
- Field-level error shape.

Use MockMvc and `spring-security-test` for principal context.

### 15.5 Integration Tests

Test full Spring context with PostgreSQL:

- Migration from fresh database.
- Customer login to dashboard.
- Available-product filtering.
- Recommendation generation with mock provider.
- Registration prefill and duplicate prevention.
- Transactional registration rollback.
- Schedule completeness.
- Premium lookup and payment.
- Transactional payment rollback.
- Partial and full payment.
- Concurrent payment attempt.
- Policy search combinations and bounded pages.
- Sample-data verification.

### 15.6 Transaction Concurrency Tests

- Two simultaneous payment requests cannot double-pay.
- Duplicate registration cannot create two policies.
- Payment history and installment/policy totals commit atomically.
- Failed database operation restores policy, schedule, and payment state.

### 15.7 Acceptance Tests

Run end-to-end API journeys:

1. Login → Dashboard.
2. Dashboard → Available Policies → Registration.
3. Dashboard → AI Recommendations → Registration.
4. Dashboard → Premium Payment → schedule → payment.
5. Policy Search by ID/name/ID+DOB.

Use a deterministic model stub for recommendation acceptance tests.

## 16. Implementation Sequence

1. Scaffold Java 21/Spring Boot 3.5.7 Maven project.
2. Add PostgreSQL, JPA, Security, Validation, Flyway, and selected Spring AI dependencies.
3. Convert existing SQL scripts into versioned Flyway migrations.
4. Create entities, repositories, mappers, and DTO records.
5. Implement BCrypt login and JWT security.
6. Implement dashboard and available-policy discovery.
7. Implement Spring AI context, candidate validation, and audit persistence.
8. Implement registration calculations, schedule generation, and transactional persistence.
9. Implement premium lookup, penalty, allocation, payment history, and transactional payment.
10. Implement policy search and authorization.
11. Add global exception handling, field errors, trace IDs, and structured logging.
12. Run migration, unit, repository, security, integration, and acceptance tests.

## 17. Production Readiness Checklist

- Java 21 runtime and Spring Boot 3.5.7 confirmed.
- Maven/Gradle wrapper is committed and reproducible.
- Flyway migrations pass against a fresh PostgreSQL database.
- All seven tables and constraints exist; no claim tables exist.
- BCrypt sample credentials are replaced and production credentials are secret-backed.
- JWT key material is secret-backed and environment-specific.
- Spring AI provider/model/prompt versions are pinned or explicitly recorded.
- All protected endpoints require JWT.
- Ownership checks exist independently of frontend behavior.
- Registration and payment use tested database transactions and locking.
- Payment history immutability is enforced by database triggers.
- Financial values use scale 2 and explicit rounding.
- Search is bounded and query-indexed.
- AI output is restricted to eligible active database products.
- API errors have stable codes and no sensitive internals.
- Structured logs contain trace context but no secrets or full payment credentials.
- Unit, repository, security, integration, and end-to-end tests pass.
- `application-dev`, `application-test`, and `application-prod` contain no embedded secrets.
