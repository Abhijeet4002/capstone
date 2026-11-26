# HealthDekho Complete Project Structure

## 1. Purpose

This document defines the target repository hierarchy for the HealthDekho Java Full-Stack project. It combines the approved architecture, backend build plan, frontend build plan, database design, sprint plan, epics, API contract, and UX specification.

The project uses:

- Java 21
- Spring Boot 3.5.7
- Spring Data JPA
- PostgreSQL
- Spring Security and JWT
- Spring AI
- React
- Axios
- Bootstrap
- Maven or Gradle

Build-tool selection remains an implementation decision. The examples below use Maven wrapper conventions. If Gradle is selected, replace `pom.xml` and `.mvn/` with `build.gradle`, `settings.gradle`, and `gradle/wrapper/`.

## 2. Root Structure

```text
healthdekho/
  .gitignore
  .gitattributes
  README.md
  LICENSE
  pom.xml                              # If Maven is selected
  mvnw
  mvnw.cmd
  .mvn/
  docker-compose.yml                   # Optional local development stack
  .env.example

  backend/
  frontend/
  database/
  docs/

  scripts/
    start-local.ps1
    start-local.sh
    test-backend.ps1
    test-backend.sh
```

The repository root may be named `healthdekho` or the selected workspace name. Do not commit secrets, JWT keys, database passwords, AI provider credentials, or local environment overrides.

## 3. Backend Structure

```text
backend/
  pom.xml
  mvnw
  mvnw.cmd
  .mvn/
    wrapper/
      maven-wrapper.properties

  src/
    main/
      java/
        com/
          healthdekho/
            insurance/
              HealthDekhoApplication.java

              config/
                CorsConfig.java
                JacksonConfig.java
                JpaConfig.java
                OpenApiConfig.java
                PasswordEncoderConfig.java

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

      resources/
        application.properties
        application-dev.properties
        application-test.properties
        application-prod.properties
        logback-spring.xml
        db/
          migration/
            V1__create_healthdekho_schema.sql
            V2__load_assessment_seed_data.sql

    test/
      java/
        com/
          healthdekho/
            insurance/
              controller/
                AuthControllerTest.java
                DashboardControllerTest.java
                AvailablePolicyControllerTest.java
                RecommendationControllerTest.java
                PolicyRegistrationControllerTest.java
                PremiumPaymentControllerTest.java
                PolicySearchControllerTest.java

              service/
                AuthServiceTest.java
                DashboardServiceTest.java
                AvailablePolicyServiceTest.java
                RecommendationServiceTest.java
                PolicyRegistrationServiceTest.java
                PremiumCalculationServiceTest.java
                PremiumScheduleServiceTest.java
                PremiumPaymentServiceTest.java
                PolicySearchServiceTest.java

              repository/
                CustomerRepositoryTest.java
                InsuranceProductRepositoryTest.java
                CustomerPolicyRepositoryTest.java
                PremiumInstallmentRepositoryTest.java
                PremiumPaymentRepositoryTest.java
                AiRecommendationRepositoryTest.java

              security/
                JwtAuthenticationTest.java
                OwnershipAuthorizationTest.java

              ai/
                RecommendationCandidateValidatorTest.java
                RecommendationChatClientTest.java

              integration/
                HealthDekhoApplicationIntegrationTest.java
                RegistrationTransactionIntegrationTest.java
                PaymentTransactionIntegrationTest.java
                PolicySearchIntegrationTest.java

      resources/
        application-test.properties
        testcontainers.properties
        fixtures/
          customers.json
          insurance-products.json
          policies.json
          payments.json
          ai-recommendations.json
```

## 4. Backend Implementation Conventions

- Package root: `com.healthdekho.insurance`.
- Controllers contain no business calculations.
- Services own validation and business behavior.
- Repositories use Spring Data JPA and indexed queries.
- Entities contain persistence mappings only.
- DTO records or classes are used at REST boundaries.
- JPA entities are never exposed through controllers.
- Registration and payment use `@Transactional`.
- Financial values use `BigDecimal` and scale 2.
- Dates use `LocalDate`.
- JWT principal data resolves customer identity.
- AI output is post-validated against active database products.
- Flyway manages PostgreSQL migrations.

## 5. Frontend Structure

```text
frontend/
  .env.example
  .gitignore
  package.json
  package-lock.json
  vite.config.js
  index.html
  public/
    favicon.svg
    healthdekho-logo.svg

  src/
    main.jsx
    AppProviders.jsx

    app/
      App.jsx
      router.jsx

    api/
      axiosInstance.js
      authApi.js
      dashboardApi.js
      availablePolicyApi.js
      recommendationApi.js
      registrationApi.js
      paymentApi.js
      searchApi.js
      errorMapper.js

    auth/
      AuthContext.jsx
      authStorage.js
      authService.js
      useAuth.js
      ProtectedRoute.jsx
      PublicOnlyRoute.jsx

    assets/
      styles/
        bootstrap-overrides.css
        layout.css
        forms.css
        tables.css
        states.css
      images/
        insurance-placeholder.svg

    components/
      layout/
        AppLayout.jsx
        AppHeader.jsx
        PrimaryNavigation.jsx
      common/
        LoadingIndicator.jsx
        InlineFieldError.jsx
        NotificationAlert.jsx
        EmptyState.jsx
        RetryAction.jsx
        StatusBadge.jsx
        PaginationControls.jsx
        ConfirmDialog.jsx
      tables/
        PolicyTable.jsx
        ProductTable.jsx
        RecommendationTable.jsx
        InstallmentTable.jsx
        SearchResultsTable.jsx
      forms/
        CredentialForm.jsx
        RecommendationForm.jsx
        PolicyRegistrationForm.jsx
        PaymentForm.jsx
        SearchForm.jsx
      payment/
        PolicySummaryCard.jsx
      feedback/
        RegistrationSuccess.jsx
        PaymentConfirmation.jsx

    hooks/
      useAuth.js
      useAsyncResource.js
      useApiError.js
      useNotification.js
      usePagination.js
      useDebouncedValue.js

    pages/
      login/
        LoginPage.jsx
      dashboard/
        DashboardPage.jsx
      available-policies/
        AvailablePoliciesPage.jsx
      recommendations/
        RecommendationsPage.jsx
      registration/
        RegistrationPage.jsx
      payments/
        PaymentsPage.jsx
      search/
        PolicySearchPage.jsx
      errors/
        NotFoundPage.jsx

    services/
      authService.js
      dashboardService.js
      availablePolicyService.js
      recommendationService.js
      registrationService.js
      paymentService.js
      searchService.js

    utils/
      formatters.js
      validators.js
      searchValidation.js
      dateUtils.js
      constants.js

  tests/
    setupTests.js
    api/
      apiModules.test.js
    auth/
      AuthContext.test.jsx
      ProtectedRoute.test.jsx
    components/
      StatusBadge.test.jsx
      PolicyTable.test.jsx
      SearchForm.test.jsx
    pages/
      LoginPage.test.jsx
      DashboardPage.test.jsx
      AvailablePoliciesPage.test.jsx
      RecommendationsPage.test.jsx
      RegistrationPage.test.jsx
      PaymentsPage.test.jsx
      PolicySearchPage.test.jsx
    e2e/
      login-dashboard.cy.js
      discovery-registration.cy.js
      recommendation-registration.cy.js
      payment.cy.js
      policy-search.cy.js
```

## 6. Frontend Routes

| Route | Page |
|---|---|
| `/login` | Login |
| `/dashboard` | Customer Dashboard |
| `/policies/available` | Available Policies |
| `/recommendations` | AI Recommendations |
| `/policies/register/:productCode` | Policy Registration |
| `/payments` | Premium Payment |
| `/payments/:policyIdentifier` | Direct policy payment |
| `/search` | Policy Search |
| `*` | Not Found |

Protected routes require authentication. Public-only login routing redirects authenticated users to the dashboard. Frontend route state may carry a product code or policy identifier, but the backend remains authoritative for customer ownership and insurance decisions.

## 7. Database Structure

```text
database/
  schema.sql
  data.sql
  migrations/
    V1__create_healthdekho_schema.sql
    V2__load_assessment_seed_data.sql
  rollback/
    .gitkeep
  README.md
  verification/
    01_table_counts.sql
    02_constraints.sql
    03_indexes.sql
    04_ownership.sql
    05_transaction_boundaries.sql
```

Existing `database/schema.sql` and `database/data.sql` remain as source scripts or development bootstrap scripts until the Flyway migration set has been verified against them.

## 8. Database Scope

The implementation includes exactly these seven logical tables:

1. `customer`
2. `insurance_product`
3. `customer_policy`
4. `premium_installment`
5. `premium_payment`
6. `ai_recommendation_request`
7. `ai_recommendation_item`

Database artifacts shall include:

- Primary keys and alternate keys.
- Foreign keys.
- Duplicate-registration constraints.
- Positive financial and term checks.
- Date and age checks.
- Required indexes.
- Customer update-audit trigger.
- Immutable premium-payment trigger.
- Seven-table assessment seed data.

Claim-management tables and claim-processing structures are excluded.

## 9. Documentation Structure

```text
docs/
  ASSESSMENT-REQUIREMENTS.md
  BUSINESS-ANALYSIS.md
  PRD.md
  SPEC.md
  ARCHITECTURE-SPINE.md
  ENTITY-DESIGN.md
  DATABASE-DESIGN.md
  API-CONTRACT.md
  UX-SPEC.md
  EPICS.md
  SPRINT-PLAN.md
  FRONTEND-BUILD-PLAN.md
  BACKEND-BUILD-PLAN.md
  PROJECT-STRUCTURE.md
```

Additional implementation documentation may be added only as derived artifacts:

```text
docs/
  DEPLOYMENT.md
  TESTING.md
  API-EXAMPLES.md
  TROUBLESHOOTING.md
```

Do not add or reconstruct assessment Section 5.4.

## 10. BMAD and Sprint Artifacts

Keep planning and implementation metadata outside source folders:

```text
_bmad/
  config.toml
  config.user.toml
  _config/
  core/
  bmm/
  custom/
  scripts/

_bmad-output/
  planning-artifacts/
    epics.md
  implementation-artifacts/
    sprint-status.yaml
```

The epic and sprint-status files are planning artifacts, not runtime source directories.

## 11. Complete Logical Hierarchy

```text
healthdekho/
  backend/
    src/main/java/com/healthdekho/insurance/
    src/main/resources/
    src/test/java/com/healthdekho/insurance/
    src/test/resources/
    pom.xml

  frontend/
    public/
    src/
      app/
      api/
      auth/
      assets/
      components/
      hooks/
      pages/
      services/
      utils/
    tests/
    package.json

  database/
    schema.sql
    data.sql
    migrations/
    verification/

  docs/
    requirements/
    architecture/
    api/
    design/
    planning/
```

The consolidated `docs/` folder may organize files by topic while preserving the existing document names. If subfolders are introduced, links in source documents and sprint artifacts shall be updated.

## 12. Configuration Hierarchy

Backend environment files:

```text
application.properties
application-dev.properties
application-test.properties
application-prod.properties
```

Frontend environment files:

```text
.env.example
.env.development
.env.test
.env.production
```

Only environment variable names or examples belong in source control. The following values require secret or environment injection:

- PostgreSQL credentials.
- JWT signing key or secret.
- JWT issuer/audience/expiry settings.
- Spring AI provider credential.
- Spring AI model name/version.
- Frontend API base URL.

## 13. Build and Test Outputs

Generated outputs shall not be committed:

```text
backend/target/
backend/build/
frontend/node_modules/
frontend/dist/
frontend/coverage/
frontend/test-results/
```

## 14. Sprint-Aligned Implementation

| Sprint | Primary hierarchy additions |
|---|---|
| Sprint 1 | Backend skeleton, security package, auth controller/service, JWT configuration, React shell/login |
| Sprint 2 | Dashboard and product packages/pages, customer-policy repository methods |
| Sprint 3 | Recommendation AI, audit entities/repositories/services, recommendations page |
| Sprint 4 | Registration service/controller/DTO, policy/installment entities, registration page |
| Sprint 5 | Payment calculation/service/controller, payment history and schedule UI |
| Sprint 6 | Search repository/service/controller/page, bounded search indexes |
| Sprint 7 | Shared frontend components, accessibility, responsiveness, integration tests, hardening |

## 15. Structure Acceptance Checklist

- Backend uses Java 21 and Spring Boot 3.5.7.
- Frontend uses React and the defined page hierarchy.
- Database has exactly seven current-scope logical tables.
- Package structure follows controller, service, repository, entity, DTO, security, AI, exception, validation, mapper, and utility boundaries.
- REST DTOs never expose JPA entities.
- JWT authentication and ownership boundaries are represented.
- AI integration is isolated in `ai/` and called only through recommendation services.
- Registration and payment transaction packages are included.
- Search, pagination, and test packages are included.
- Database migration and verification folders exist.
- Documentation files match the approved project artifacts.
- Generated build and coverage outputs are ignored.
