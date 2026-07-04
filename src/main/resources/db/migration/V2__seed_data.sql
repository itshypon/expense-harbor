-- V2__seed_data.sql

-- Teams
INSERT INTO teams (id, name, description, monthly_budget) VALUES
                  ('a1000000-0000-0000-0000-000000000001', 'Engineering', 'Product development team', 50000.00),
                  ('a1000000-0000-0000-0000-000000000002', 'Marketing', 'Brand and growth team', 30000.00),
                  ('a1000000-0000-0000-0000-000000000003', 'Operations', 'Infrastructure and support', 25000.00);

-- Users (password = "password123" BCrypt-hashed)
INSERT INTO users (id, first_name, last_name, email, password, role, team_id) VALUES
                  ('b1000000-0000-0000-0000-000000000001', 'Arjun', 'Kumar', 'arjun@expenseharbor.com',
                   '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', 'EMPLOYEE',
                   'a1000000-0000-0000-0000-000000000001'),
                  ('b1000000-0000-0000-0000-000000000002', 'Priya', 'Sharma', 'priya@expenseharbor.com',
                   '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', 'MANAGER',
                   'a1000000-0000-0000-0000-000000000001'),
                  ('b1000000-0000-0000-0000-000000000003', 'Ravi', 'Patel', 'ravi@expenseharbor.com',
                   '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', 'FINANCE',
                   'a1000000-0000-0000-0000-000000000003'),
                  ('b1000000-0000-0000-0000-000000000004', 'Neha', 'Gupta', 'neha@expenseharbor.com',
                   '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', 'ADMIN',
                   'a1000000-0000-0000-0000-000000000003'),
                  ('b1000000-0000-0000-0000-000000000005', 'Amit', 'Singh', 'amit@expenseharbor.com',
                   '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', 'EMPLOYEE',
                   'a1000000-0000-0000-0000-000000000002');

-- Categories
INSERT INTO categories (id, name, description, max_amount) VALUES
                       ('c1000000-0000-0000-0000-000000000001', 'Travel', 'Flights, hotels, cabs, trains', 50000.00),
                       ('c1000000-0000-0000-0000-000000000002', 'Meals', 'Team lunches, client dinners', 5000.00),
                       ('c1000000-0000-0000-0000-000000000003', 'Software', 'SaaS subscriptions, licenses', 25000.00),
                       ('c1000000-0000-0000-0000-000000000004', 'Office Supplies', 'Stationery, equipment', 10000.00),
                       ('c1000000-0000-0000-0000-000000000005', 'Training', 'Courses, conferences, books', 15000.00);

-- Budgets for Engineering team (June 2026)
INSERT INTO budgets (id, team_id, category_id, monthly_limit, current_spend, budget_month, budget_year) VALUES
                    (gen_random_uuid(), 'a1000000-0000-0000-0000-000000000001', 'c1000000-0000-0000-0000-000000000001', 20000.00, 0, 6, 2026),
                    (gen_random_uuid(), 'a1000000-0000-0000-0000-000000000001', 'c1000000-0000-0000-0000-000000000002', 8000.00, 0, 6, 2026),
                    (gen_random_uuid(), 'a1000000-0000-0000-0000-000000000001', 'c1000000-0000-0000-0000-000000000003', 15000.00, 0, 6, 2026);

-- Sample expenses in different states
INSERT INTO expenses (id, title, description, amount, expense_date, status, submitter_id, category_id, team_id) VALUES
                    (gen_random_uuid(), 'AWS Summit Bangalore flight', 'Round trip DEL-BLR', 8500.00, '2026-05-20', 'SUBMITTED',
                     'b1000000-0000-0000-0000-000000000001', 'c1000000-0000-0000-0000-000000000001', 'a1000000-0000-0000-0000-000000000001'),
                    (gen_random_uuid(), 'Team lunch at office', 'Monthly team bonding lunch', 3200.00, '2026-05-25', 'DRAFT',
                     'b1000000-0000-0000-0000-000000000001', 'c1000000-0000-0000-0000-000000000002', 'a1000000-0000-0000-0000-000000000001'),
                    (gen_random_uuid(), 'IntelliJ IDEA license', 'Annual subscription renewal', 15000.00, '2026-06-01', 'MANAGER_APPROVED',
                     'b1000000-0000-0000-0000-000000000005', 'c1000000-0000-0000-0000-000000000003', 'a1000000-0000-0000-0000-000000000002');