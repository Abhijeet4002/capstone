---
name: HealthDekho Insurance Management System
type: architecture-spine
purpose: build-substrate
altitude: initiative
paradigm: layered monolith
scope: End-to-end HealthDekho Java full-stack insurance management application
status: final
created: 2026-11-25
updated: 2026-11-25
binds:
  - CAP-1
  - CAP-2
  - CAP-3
  - CAP-4
  - CAP-5
  - CAP-6
  - CAP-7
  - CAP-8
  - CAP-9
  - CAP-10
  - CAP-11
  - CAP-12
  - CAP-13
  - CAP-14
  - CAP-15
sources:
  - docs/ASSESSMENT-REQUIREMENTS.md
  - docs/PRD.md
  - docs/SPEC.md
companions: []
---

# Architecture Spine — HealthDekho Insurance Management System

## Design Paradigm

HealthDekho is a **layered modular monolith** with a React single-page frontend and a Spring Boot REST backend. The backend uses Controller, Service, Repository, Entity/DTO, and AI Integration boundaries. A database transaction can span several repositories and service operations, but no external service participates in the policy-registration or premium-payment database transaction.

The architecture follows dependency direction:

```mermaid
flowchart TD
    UI[React UI] --> AX[Axios API Client]
    AX --> SEC[Spring Security and JWT Filter]
    SEC --> CTRL[Controller Layer]
    CTRL --> DTO[Request and Response DTOs]
    CTRL --> SVC[Service Layer]
    SVC --> REPO[Repository Layer]
    SVC --> AI[AI Integration Layer]
    SVC --> CALC[Deterministic Business and Calculation Services]
    REPO --> JPA[Spring Data JPA]
    JPA --> PG[(PostgreSQL)]
    AI --> LLM[Configured Spring AI Chat Model]
```

## Invariants & Rules

### AD-1 — DTO-only REST boundary

- **Binds:** CAP-1 through CAP-15
- **Prevents:** REST APIs leaking persistence models or independent frontend/backend data shapes
- **Rule:** Use request and response Records or DTO classes at controller boundaries. Never expose JPA entities through controllers or response bodies.

### AD-2 — Service owns business logic

- **Binds:** CAP-7, CAP-8, CAP-11, CAP-12, CAP-13
- **Prevents:** Controllers or AI code implementing insurance rules
- **Rule:** Eligibility, duplicate prevention, date and age validation, premium calculations, penalty calculations, payment status, and outstanding calculations belong in service classes. Controllers validate transport input and delegate.

### AD-3 — Transactional registration

- **Binds:** CAP-7, CAP-8, CAP-9
- **Prevents:** a policy being persisted without an associated installment schedule
- **Rule:** Policy registration and schedule creation execute in one `@Transactional` service operation. Roll back policy, schedule, and identifier allocation effects if persistence fails.

### AD-4 — Transactional premium payment

- **Binds:** CAP-11, CAP-12
- **Prevents:** payment history, installment status, and policy totals diverging
- **Rule:** Payment transaction recording and all installment/policy balance updates execute in one `@Transactional` service operation. A failed database operation rolls back the complete payment unit.

### AD-5 — AI is advisory only

- **Binds:** CAP-5, CAP-6
- **Prevents:** AI from authorizing eligibility or financial outcomes
- **Rule:** Spring AI receives only active products and customer information, existing policies, preferences, and calculated age. AI output is post-validated against eligible database products and existing-policy exclusions. AI never calculates age, entry age, dates, premium totals, penalties, outstanding amounts, or payment status.

### AD-6 — Authenticated customer ownership

- **Binds:** CAP-1, CAP-2, CAP-10, CAP-13
- **Prevents:** one customer reading or changing another customer's insurance data
- **Rule:** JWT-authenticated principal information is resolved server-side and used for customer identity. Dashboard, policy lookup, registration, recommendation, and payment services enforce principal/customer ownership; frontend identity values are not trusted for authorization.

### AD-7 — Financial representation

- **Binds:** CAP-7, CAP-9, CAP-11, CAP-12
- **Prevents:** binary floating-point or rounding discrepancies
- **Rule:** Use `BigDecimal` for application financial arithmetic and `NUMERIC(19,2)` for persisted financial values. Schedule and policy calculations use the same rounding policy and currency scale.

### AD-8 — Java 21 modern idioms

- **Binds:** CAP-5, CAP-7, CAP-11, CAP-13
- **Prevents:** architecture modules avoiding required language demonstrations
- **Rule:** Use Records for applicable immutable request/response DTOs, `LocalDate` and Java Time API for dates and age, `Optional` for repository lookups, Stream API and Collectors for filtering/aggregation/conversion, `YearMonth` for premium periods where applicable, and switch expressions or pattern matching where clear.

### AD-9 — Database authority and constraints

- **Binds:** CAP-14
- **Prevents:** invalid data bypassing service boundaries
- **Rule:** PostgreSQL enforces primary and foreign keys, unique constraints, positive-value checks, paid bounds, date bounds, and indexes. Product master rules remain in `insurance_product`; transactional policy values remain in `customer_policy`.

### AD-10 — Payment immutability

- **Binds:** CAP-11
- **Prevents:** payment history changing after submission
- **Rule:** `premium_payment` records are append-only business history. Updates are limited to installment paid amount/status and aggregate policy totals in the payment transaction.

### AD-11 — API failure contract

- **Binds:** CAP-15
- **Prevents:** inconsistent frontend handling and accidental sensitive-data disclosure
- **Rule:** REST failures use stable RFC-style problem/error fields, appropriate HTTP status codes, and a single global exception handler. Do not expose stack traces or JPA entities.

## Consistency Conventions

| Concern | Convention |
|---|---|
| Package root | `com.healthdekho.insurance` |
| Identifiers | Use consistent UUID or BIGINT IDs across all entities |
| DTO naming | Java records or `*RequestDto`/`*ResponseDto` classes |
| Date fields | `LocalDate`/`DATE` for calendar dates |
| Audit timestamps | `Instant`/`TIMESTAMP WITH TIME ZONE` |
| Financial fields | `BigDecimal`/`NUMERIC(19,2)` |
| Error response | HTTP status plus code, message, field details, correlation or trace identifier |
| API authentication | `Authorization: Bearer <jwt>` |
| Authorization | Principal resolved by JWT; service also validates customer/product/policy ownership |
| Policy/status values | Use Java enums for policy and installment status |
| Service transactions | `@Transactional` on policy registration and payment operations |
| Logging | Structured application logging with correlation and actor context, never passwords or payment secrets |

## Stack

| Name | Version |
|---|---|
| Java | 21 |
| Spring Boot | 3.5.7 |
| Spring Web | Managed by Spring Boot 3.5.7 |
| Spring Security | Managed by Spring Boot 3.5.7 |
| Spring Data JPA | Managed by Spring Boot 3.5.7 |
| Spring AI | Environment-compatible Spring AI version managed in project dependencies |
| PostgreSQL | Relational database; exact server version fixed at deployment |
| React | React 18+ |
| Axios | REST HTTP client |
| Bootstrap | Frontend component and responsive layout library |
| Maven or Gradle | Java build tool; exact tool and wrapper selected in implementation |

## Structural Seed

### 1. Context Diagram

```mermaid
flowchart LR
    Customer[Customer] -->|HTTPS| Frontend[React SPA]
    Ops[Authorized Operations User] -->|HTTPS| Frontend
    Frontend -->|REST with JWT| Backend[HealthDekho Spring Boot API]
    Backend -->|JDBC/JPA| PostgreSQL[(PostgreSQL)]
    Backend -->|Spring AI| AIModel[Configured AI Chat Model]
```

### 2. Component Diagram

```mermaid
flowchart TD
    subgraph Browser
        React[React Components and Hooks]
        Axios[Axios API Client]
        React --> Axios
    end

    subgraph Spring Boot API
        Filter[JWT Authentication Filter]
        Auth[Auth and User Details Components]
        Controllers[REST Controllers]
        Services[Business Services]
        Repositories[Spring Data JPA Repositories]
        AIAdapter[Spring AI Recommendation Adapter]

        Filter --> Auth
        Axios -->|JWT| Filter
        Filter --> Controllers
        Controllers --> Services
        Services --> Repositories
        Services --> AIAdapter
    end

    Repositories --> JDBC[(PostgreSQL)]
    AIAdapter --> Model[Configured AI Model]
```

### 3. Layered Architecture

```mermaid
flowchart TD
    Frontend[React / Bootstrap / Axios]
    Controller[Controller Layer]
    DTO[Entity and DTO Layer]
    Service[Service Layer]
    AI[AI Integration Layer]
    Repository[Repository Layer]
    Entity[JPA Entity Mapping]
    Database[(PostgreSQL)]

    Frontend -->|DTO JSON| Controller
    Controller --> DTO
    Controller --> Service
    Service --> AI
    Service --> Repository
    Repository --> Entity
    Repository --> Database
```

Dependency constraints:

- Controllers depend on DTOs and services.
- Services depend on repositories, entities where persistence semantics require it, DTO mappers, and AI integration abstractions.
- Repositories depend on JPA entities and Spring Data JPA.
- Controllers do not call repositories or calculate business rules.
- AI integration does not own deterministic validation or financial calculations.

### 4. Package Structure

```text
src/main/java/com/healthdekho/insurance/
  config/
  security/
  controller/
  dto/
    auth/
    customer/
    product/
    policy/
    premium/
    recommendation/
    search/
  service/
    auth/
    customer/
    product/
    policy/
    premium/
    recommendation/
    search/
  repository/
  entity/
  ai/
  exception/
  validation/
  mapper/
  util/

src/main/resources/
  application.properties
  application-dev.properties
  application-test.properties
  application-prod.properties

src/test/java/com/healthdekho/insurance/
  controller/
  service/
  repository/
  security/
  integration/

frontend/
  src/
    api/
    auth/
    components/
    pages/
      dashboard/
      availablePolicies/
      recommendations/
      registration/
      premiumPayment/
      policySearch/
    hooks/
    utils/
```

Package rules:

- `controller` exposes REST endpoints and maps DTOs.
- `service` implements business use cases and transactions.
- `repository` contains Spring Data JPA interfaces and approved custom queries.
- `entity` contains persistence mapping only.
- `dto` contains Records or response/request DTO classes.
- `ai` contains Spring AI prompt/model integration and recommendation parsing.
- `exception` contains domain and global exception handling.
- `mapper` converts entity data to DTOs and DTO inputs to entity/service operations.

## 5. Security Architecture

### Authentication and Access

- Spring Security protects non-public REST endpoints.
- JWT authenticates API requests through `Authorization: Bearer <jwt>`.
- Password values are BCrypt password hashes.
- Login returns a JWT response without exposing password or JPA entities.
- The JWT principal contains customer identity and required roles/authorities.
- Protected services resolve the authenticated customer from the principal and never trust a body-supplied customer ID for ownership.

### Authorization Rules

- Customer dashboard and policy retrieval are restricted to the authenticated customer.
- Policy registration belongs to the authenticated customer.
- AI recommendation requests belong to the authenticated customer.
- Premium lookup/payment must verify that the customer is authorized to access the policy.
- Policy search by customer name or DOB uses the controlled authorization model and must not expose unauthorized customer records.
- Invalid JWT, expired JWT, or missing JWT produces `401 Unauthorized`.
- Valid JWT lacking required authority or data ownership produces `403 Forbidden`.

### Password and Credential Handling

- Store `password_hash` only.
- Replace supplied placeholder password hashes with actual BCrypt hashes.
- Put JWT secret/key material and AI credentials in environment-specific configuration or secrets management.
- Do not log passwords, JWT values, customer secrets, or full payment credentials.

## 6. JWT Authentication Flow

```mermaid
sequenceDiagram
    actor Customer
    participant React
    participant Auth as Auth Controller
    participant Security as Spring Security
    participant CustomerRepo as Customer Repository
    participant JWT as JWT Service

    Customer->>React: Enter credentials
    React->>Auth: POST login with credentials DTO
    Auth->>Security: Authenticate credential
    Security->>CustomerRepo: Verify customer
    CustomerRepo-->>Security: Customer status and password hash
    Security-->>Auth: Authentication success/failure
    alt Valid
        Auth->>JWT: Create signed JWT for customer
        JWT-->>Auth: JWT and expiry
        Auth-->>React: JWT response DTO
        React->>React: Store JWT securely for API use
        React->>React: Navigate to dashboard
    else Invalid
        Auth-->>React: 401 login error DTO
    end
```

Every protected Axios request sends the JWT. Spring Security verifies signature, issuer or audience if configured, expiration, and required authorities. Ownership is checked again in service/repository operations.

JWT configuration parameters, including secret/key source and expiration, belong in environment-specific application properties or deployment secrets.

## 7. AI Recommendation Flow

```mermaid
sequenceDiagram
    actor Customer
    participant React
    participant Controller as Recommendation Controller
    participant Service as Recommendation Service
    participant Repos as Product and Policy Repositories
    participant AI as Spring AI Integration
    participant Model as Configured Chat Model
    participant DB as PostgreSQL

    Customer->>React: Enter DOB, goals, term, and type
    React->>Controller: Recommendation request DTO
    Controller->>Service: Authenticate principal and process
    Service->>Repos: Load customer, active products, registered policies
    Repos-->>Service: Eligibility context
    Service->>Service: Calculate age with LocalDate
    Service->>Service: Exclude registered products
    Service->>AI: Send eligible products and preferences
    AI->>Model: Generate ranked explanation
    Model-->>AI: Model response
    AI-->>Service: Parsed recommendation candidates
    Service->>Service: Validate candidates against eligible active database products
    Service->>DB: Persist recommendation request and items
    DB-->>Service: Persisted audit data
    Service-->>Controller: Recommendation response DTO
    Controller-->>React: Ranked recommendations
```

Flow invariants:

1. Calculate age before invoking AI.
2. Load all active products.
3. Load existing customer policies.
4. Filter registered products out using Stream API.
5. Generate candidates using Spring AI.
6. Reject or filter candidates not in the eligible database set.
7. Persist request and item records only after validation.
8. Keep AI reasons and suitability advisory.

## 8. Premium Payment Flow

```mermaid
sequenceDiagram
    actor Customer
    participant React
    participant PolicyCtrl as Policy Controller
    participant PaymentSvc as Payment Service
    participant PolicyRepo as Policy Repositories
    participant DB as PostgreSQL

    Customer->>React: Enter policy identifier
    React->>PolicyCtrl: GET policy/schedule
    PolicyCtrl->>PaymentSvc: Resolve authenticated customer and policy
    PaymentSvc->>PolicyRepo: Load policy and installments
    PolicyRepo-->>PaymentSvc: Policy and schedule
    PaymentSvc-->>React: Policy and schedule DTO

    Customer->>React: Select installments and enter amount
    React->>PaymentSvc: Payment request DTO
    PaymentSvc->>PaymentSvc: Validate ownership and amount
    PaymentSvc->>PaymentSvc: Verify outstanding and eligible installments
    PaymentSvc->>PaymentSvc: Apply 10% penalty after grace period
    PaymentSvc->>PaymentSvc: Recalculate paid/remain/status

    alt Valid
        PaymentSvc->>DB: @Transactional append payment and update installments/totals
        DB-->>PaymentSvc: Commit
        PaymentSvc-->>React: Payment response DTO
    else Invalid or database failure
        PaymentSvc-->>React: Business/validation/database error
        DB-->>DB: Rollback
    end
```

Payment rules:

- Prevent duplicate or above-outstanding payments.
- Support partial payment.
- Apply exactly 10% of outstanding premium after the one-month grace period.
- Recalculate total paid and remaining premium.
- Update installment statuses as `PAID`, `PARTIALLY_PAID`, `PENDING`, or `OVERDUE`.
- Mark the policy fully paid only when all applicable installments are paid.
- Persist one immutable `premium_payment` transaction record.

## 9. Search Flow

```mermaid
sequenceDiagram
    actor User
    participant React
    participant Controller as Policy Search Controller
    participant SearchSvc as Policy Search Service
    participant Repo as Policy Search Repository
    participant DB as PostgreSQL

    User->>React: Enter ID, name, or ID plus DOB
    React->>Controller: Search request DTO
    Controller->>SearchSvc: Validate and execute
    SearchSvc->>SearchSvc: Bean Validation and combination validation
    SearchSvc->>Repo: Parameterized JPA query/page request
    Repo->>DB: Indexed bounded query
    DB-->>Repo: Matching policy records
    Repo-->>SearchSvc: Page/entity data
    SearchSvc->>SearchSvc: Convert entities to search response Records/DTOs
    SearchSvc-->>Controller: Page or bounded result
    Controller-->>React: Search response
    React-->>User: Result table or no-results message
```

Search supports:

1. Policy Identifier.
2. Customer Name.
3. Policy Identifier plus Date of Birth.

Reject future DOB and invalid/unsupported combinations. Apply pagination or bounded result retrieval. Use Optional for single-result repository lookups and Stream API/Collectors for entity-to-DTO conversion where appropriate.

## 10. Error Handling Design

The application uses a centralized `@RestControllerAdvice` or equivalent global exception handler.

| Failure | HTTP Status | Frontend Behavior |
|---|---:|---|
| Bean/DTO validation failure | 400 Bad Request | Inline fields and general validation summary |
| Invalid credentials | 401 Unauthorized | Appropriate login error |
| Missing/expired/invalid JWT | 401 Unauthorized | Route to Login |
| Insufficient authority or ownership | 403 Forbidden | Safe authorization message; no protected data |
| Policy/product/customer not found | 404 Not Found | No-record or missing-resource message |
| Duplicate policy registration | 409 Conflict | Duplicate-registration business-rule message |
| Duplicate/excess payment or invalid installment state | 409 Conflict | Payment-rule message and refreshed state |
| Database failure | 500/503 as appropriate | Safe database-error message and retry |
| AI provider/model failure | 502/503 or 500 | Recommendation unavailable message; no unvalidated persistence |
| Unexpected server failure | 500 Internal Server Error | Generic error without sensitive details |

The error response shall contain:

- Application error code.
- Safe, user-readable message.
- Optional field-level validation details.
- Request/correlation or trace identifier.

Do not expose stack traces, SQL text, credentials, JWT values, or JPA entity structures.

The frontend uses Axios interceptors for authentication and global HTTP error handling while retaining page-level validation and no-data states.

## 11. Logging Design

Logging uses structured application logs from controllers, services, security components, repositories when explicitly useful, and AI integration.

Minimum logging fields:

- Timestamp.
- Severity.
- Application/environment.
- Correlation or trace identifier.
- Authenticated customer identifier or actor label.
- Operation/feature name.
- HTTP status for API failures.
- Business-rule error code.
- Policy or installment identifier when safe.

Do not log:

- Passwords or password hashes.
- Raw JWT values.
- Full payment credentials.
- Sensitive customer details beyond the operationally required identifier.
- Spring AI provider secrets or credentials.
- Full SQL or stack traces in user-visible responses.

Recommended events:

- Login success/failure.
- Dashboard/policy retrieval.
- Policy registration start, success, and rollback/failure.
- Recommendation request, model call, invalid model output, and persistence.
- Premium payment start, success, penalty, rejection, and rollback.
- Search execution/no-results.
- Unauthorized or ownership-violation attempt.
- Database and AI provider failures.

Use environment-specific log levels. No monitoring platform is prescribed by the assessment; application logs must remain actionable and protect sensitive data.

## 12. Deployment Architecture

```mermaid
flowchart TD
    Browser[Customer or Operations Browser] -->|HTTPS| React[React Static SPA]
    React -->|HTTPS REST + JWT| LB[Reverse Proxy or Load Balancer]
    LB --> API1[Spring Boot API Instance]
    LB --> API2[Spring Boot API Instance Optional]
    API1 --> PG[(PostgreSQL)]
    API2 --> PG
    API1 --> AI[Configured Spring AI Provider]
    API2 --> AI
```

Deployment units:

1. React static application served by a web server or reverse proxy.
2. Spring Boot 3.5.7 API deployment.
3. PostgreSQL database.
4. External Spring AI model/provider.

Environment separation:

- `dev`
- `test`
- `prod`

Each environment owns its:

- Database URL and credentials.
- JWT signing key or secret source.
- Customer authentication configuration.
- Spring AI model/provider settings.
- Log level and logging destination.

Schema migration is applied before application startup or by a controlled migration process. Database migrations create and constrain all seven current-scope tables.

Deployment does not require a container strategy, cloud provider, or orchestration platform from the assessment. Docker and Kubernetes are deferred implementation choices. PostgreSQL, JWT, React assets, and Spring Boot API remain separately replaceable deployment components.

## Capability → Architecture Map

| Capability / Area | Lives in | Governed by |
|---|---|---|
| Customer authentication/dashboard | `security`, `auth`, `customer`, `policy` | AD-1, AD-2, AD-6, AD-11 |
| Available-product discovery | `product`, `policy`, `dashboard` | AD-2, AD-9 |
| AI recommendations | `recommendation`, `ai` | AD-5, AD-8, AD-9 |
| Recommendation audit | `recommendation`, `ai_recommendation` entities | AD-5, AD-9 |
| Policy registration | `policy`, `premium` | AD-2, AD-3, AD-7, AD-8, AD-9 |
| Premium payment | `premium`, `policy` | AD-4, AD-7, AD-10, AD-11 |
| Policy search | `search`, `policy`, `customer` | AD-6, AD-8, AD-11 |
| Database integrity | `entity`, `repository`, PostgreSQL migrations | AD-9 |
| Frontend/API behavior | React pages, Axios, controllers, DTOs | AD-1, AD-11 |

## Entity Relationship Seed

```mermaid
erDiagram
    CUSTOMER ||--o{ CUSTOMER_POLICY : owns
    INSURANCE_PRODUCT ||--o{ CUSTOMER_POLICY : covers
    CUSTOMER ||--o{ AI_RECOMMENDATION_REQUEST : requests
    CUSTOMER_POLICY ||--o{ PREMIUM_INSTALLMENT : schedules
    PREMIUM_INSTALLMENT ||--o{ PREMIUM_PAYMENT : records
    AI_RECOMMENDATION_REQUEST ||--o{ AI_RECOMMENDATION_ITEM : contains
    INSURANCE_PRODUCT ||--o{ AI_RECOMMENDATION_ITEM : recommends
```

Required cardinalities:

- Customer 1-to-many policy.
- Product 1-to-many policy.
- Customer 1-to-many AI request.
- Policy 1-to-many installment.
- Installment 1-to-many payment.
- AI request 1-to-many item.
- Product 1-to-many recommendation item.

## Deferred

- Exact Spring AI provider/deployment and Spring AI dependency version.
- JWT secret/key rotation and refresh-token lifecycle.
- Exact REST URL conventions, endpoint names, and OpenAPI details.
- Cloud provider, container runtime, orchestration platform, and load-balancer implementation.
- External monitoring/APM platform.
- Production secret-management implementation.
- Claim-management tables and claim-processing workflows.
- A missing assessment Section 5.4; no architecture is reconstructed for it.
