-- TEAMS --
CREATE TABLE teams (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            VARCHAR(100)    NOT NULL UNIQUE,
    description     VARCHAR(500),
    monthly_budget  NUMERIC(12, 2)  NOT NULL DEFAULT 0,
    active          BOOLEAN         NOT NULL DEFAULT true,
    created_at      TIMESTAMP       NOT NULL DEFAULT now(),
    updated_at      TIMESTAMP       NOT NULL DEFAULT now()
);

-- USERS --
CREATE TABLE users (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    first_name      VARCHAR(50)     NOT NULL,
    last_name       VARCHAR(50)     NOT NULL,
    email           VARCHAR(100)    NOT NULL,
    password        VARCHAR(100)    NOT NULL,
    role            VARCHAR(20)     NOT NULL,
    active          BOOLEAN         NOT NULL DEFAULT true,
    team_id         UUID            NOT NULL,
    created_at      TIMESTAMP       NOT NULL DEFAULT now(),
    updated_at      TIMESTAMP       NOT NULL DEFAULT now(),

    CONSTRAINT fk_user_team FOREIGN KEY (team_id) REFERENCES teams(id),
    CONSTRAINT chk_user_role CHECK (role IN ('EMPLOYEE', 'MANAGER', 'FINANCE', 'ADMIN'))
);

CREATE UNIQUE INDEX idx_user_email ON users(email);
CREATE INDEX idx_user_role ON users(role);
CREATE INDEX idx_user_team ON users(team_id);

-- CATEGORIES --
CREATE TABLE categories (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            VARCHAR(50)     NOT NULL UNIQUE,
    description     VARCHAR(255),
    active          BOOLEAN         NOT NULL DEFAULT true,
    max_amount      NUMERIC(10, 2),
    created_at      TIMESTAMP       NOT NULL DEFAULT now(),
    updated_at      TIMESTAMP       NOT NULL DEFAULT now()
);

-- EXPENSES --
CREATE TABLE expenses (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title           VARCHAR(150)    NOT NULL,
    description     VARCHAR(1000),
    amount          NUMERIC(12, 2)  NOT NULL DEFAULT 0,
    currency        VARCHAR(3)      NOT NULL DEFAULT 'INR',
    expense_date    DATE            NOT NULL,
    receipt_url     VARCHAR(500),
    status          VARCHAR(30)     NOT NULL DEFAULT 'DRAFT',
    rejected_reason VARCHAR(500),
    submitted_at    TIMESTAMP,
    submitter_id    UUID            NOT NULL,
    category_id     UUID            NOT NULL,
    team_id         UUID            NOT NULL,
    created_at      TIMESTAMP       NOT NULL DEFAULT now(),
    updated_at      TIMESTAMP       NOT NULL DEFAULT now(),

    CONSTRAINT fk_expense_submitter FOREIGN KEY (submitter_id) REFERENCES users(id),
    CONSTRAINT fk_expense_category FOREIGN KEY (category_id) REFERENCES categories(id),
    CONSTRAINT fk_expense_team FOREIGN KEY (team_id) REFERENCES teams(id),

    CONSTRAINT chk_expense_status CHECK (
            status IN ('DRAFT', 'SUBMITTED', 'MANAGER_APPROVED', 'FINANCE_APPROVED', 'PAID', 'REJECTED')
        ),
    CONSTRAINT chk_expense_amount CHECK (amount > 0)
);

CREATE INDEX idx_expense_submitter  ON expenses(submitter_id);
CREATE INDEX idx_expense_team       ON expenses(team_id);
CREATE INDEX idx_expense_status     ON expenses(status);
CREATE INDEX idx_expense_date       ON expenses(expense_date);
CREATE INDEX idx_expense_team_status ON expenses(team_id, status);

-- APPROVALS --
CREATE TABLE approvals (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    expense_id      UUID            NOT NULL,
    approver_id     UUID            NOT NULL,
    status          VARCHAR(20)     NOT NULL DEFAULT 'PENDING',
    comment         VARCHAR(500),
    active          BOOLEAN         NOT NULL DEFAULT true,
    approval_level  INTEGER         NOT NULL,
    decided_at      TIMESTAMP,
    created_at      TIMESTAMP       NOT NULL DEFAULT now(),
    updated_at      TIMESTAMP       NOT NULL DEFAULT now(),

    CONSTRAINT fk_approval_expense FOREIGN KEY (expense_id) REFERENCES expenses(id),
    CONSTRAINT fk_approval_approver FOREIGN KEY (approver_id) REFERENCES users(id),
    CONSTRAINT chk_approval_status CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED')),
    CONSTRAINT chk_approval_level CHECK (approval_level > 0)
);

CREATE INDEX idx_approval_expense ON approvals(expense_id);
CREATE INDEX idx_approval_approver ON approvals(approver_id);

-- BUDGET --
CREATE TABLE budgets (
     id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
     team_id         UUID           NOT NULL,
     category_id     UUID           NOT NULL,
     monthly_limit   NUMERIC(12,2)  NOT NULL,
     current_spend   NUMERIC(12,2)  NOT NULL DEFAULT 0,
     budget_month    INTEGER        NOT NULL,
     budget_year     INTEGER        NOT NULL,
     created_at      TIMESTAMP      NOT NULL DEFAULT now(),
     updated_at      TIMESTAMP      NOT NULL DEFAULT now(),

     CONSTRAINT fk_budget_team     FOREIGN KEY (team_id)     REFERENCES teams(id),
     CONSTRAINT fk_budget_category FOREIGN KEY (category_id) REFERENCES categories(id),

    -- One budget per team + category + month + year
     CONSTRAINT uk_budget_team_category_period UNIQUE (team_id, category_id, budget_month, budget_year),

     CONSTRAINT chk_budget_month CHECK (budget_month BETWEEN 1 AND 12),
     CONSTRAINT chk_budget_year  CHECK (budget_year >= 2020),
     CONSTRAINT chk_budget_limit CHECK (monthly_limit >= 0)
);

-- AUDIT LOGS (no foreign keys — survives entity deletion)
CREATE TABLE audit_logs (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    performed_by    UUID           NOT NULL,
    action          VARCHAR(50)    NOT NULL,
    entity_type     VARCHAR(50)    NOT NULL,
    entity_id       UUID           NOT NULL,
    old_value       TEXT,
    new_value       TEXT,
    ip_address      VARCHAR(45),
    description     VARCHAR(500),
    created_at      TIMESTAMP      NOT NULL DEFAULT now(),
    updated_at      TIMESTAMP      NOT NULL DEFAULT now()
);

CREATE INDEX idx_audit_entity  ON audit_logs(entity_type, entity_id);
CREATE INDEX idx_audit_user    ON audit_logs(performed_by);
CREATE INDEX idx_audit_action  ON audit_logs(action);
CREATE INDEX idx_audit_created ON audit_logs(created_at);

-- NOTIFICATIONS
CREATE TABLE notifications (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID           NOT NULL,
    title           VARCHAR(150)   NOT NULL,
    message         VARCHAR(1000)  NOT NULL,
    is_read         BOOLEAN        NOT NULL DEFAULT false,
    reference_type  VARCHAR(50),
    reference_id    UUID,
    created_at      TIMESTAMP      NOT NULL DEFAULT now(),
    updated_at      TIMESTAMP      NOT NULL DEFAULT now(),

    CONSTRAINT fk_notification_user FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE INDEX idx_notification_user ON notifications(user_id);
CREATE INDEX idx_notification_read ON notifications(user_id, is_read);