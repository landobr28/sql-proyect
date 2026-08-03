-- SQL Schema Definition for Actuarial Risk and Claims Management System (ARCM-SQL)

-- 1. Dimension Tables

-- dim_insured: Stores demographic and risk profile information for each insured individual.
CREATE TABLE dim_insured (
    insured_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender ENUM('Male', 'Female', 'Other') NOT NULL,
    address VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(100),
    zip_code VARCHAR(10),
    country VARCHAR(100),
    occupation VARCHAR(100),
    income_bracket VARCHAR(50),
    risk_score DECIMAL(5, 2) DEFAULT 0.00, -- Calculated risk score (e.g., based on health, lifestyle)
    creation_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- dim_policy_types: Defines different types of insurance policies.
CREATE TABLE dim_policy_types (
    policy_type_id INT PRIMARY KEY AUTO_INCREMENT,
    policy_type_name VARCHAR(100) UNIQUE NOT NULL, -- e.g., 'Life Insurance', 'Health Insurance', 'Auto Insurance'
    description TEXT,
    coverage_details TEXT
);

-- dim_agents: Stores information about insurance agents, including their hierarchy.
CREATE TABLE dim_agents (
    agent_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE,
    phone_number VARCHAR(20),
    hire_date DATE,
    manager_id INT, -- Self-referencing for agent hierarchy
    FOREIGN KEY (manager_id) REFERENCES dim_agents(agent_id)
);

-- dim_loss_events: Categorizes different types of events that lead to claims.
CREATE TABLE dim_loss_events (
    loss_event_id INT PRIMARY KEY AUTO_INCREMENT,
    event_name VARCHAR(100) UNIQUE NOT NULL, -- e.g., 'Accident', 'Theft', 'Natural Disaster', 'Illness'
    event_category VARCHAR(100),
    description TEXT
);

-- 2. Fact Tables

-- fact_policies: Records details of each insurance policy issued.
CREATE TABLE fact_policies (
    policy_id INT PRIMARY KEY AUTO_INCREMENT,
    insured_id INT NOT NULL,
    policy_type_id INT NOT NULL,
    agent_id INT,
    policy_number VARCHAR(50) UNIQUE NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    premium_amount DECIMAL(15, 2) NOT NULL,
    coverage_amount DECIMAL(15, 2) NOT NULL,
    policy_status ENUM('Active', 'Lapsed', 'Cancelled', 'Expired') NOT NULL,
    FOREIGN KEY (insured_id) REFERENCES dim_insured(insured_id),
    FOREIGN KEY (policy_type_id) REFERENCES dim_policy_types(policy_type_id),
    FOREIGN KEY (agent_id) REFERENCES dim_agents(agent_id)
);

-- fact_claims: Detailed records of each claim filed.
CREATE TABLE fact_claims (
    claim_id INT PRIMARY KEY AUTO_INCREMENT,
    policy_id INT NOT NULL,
    loss_event_id INT NOT NULL,
    claim_date DATE NOT NULL,
    reported_date DATE NOT NULL,
    incident_date DATE, -- Date when the incident occurred
    claim_amount_requested DECIMAL(15, 2) NOT NULL,
    claim_amount_paid DECIMAL(15, 2) DEFAULT 0.00,
    claim_status ENUM('Open', 'Approved', 'Denied', 'Closed') NOT NULL,
    settlement_date DATE,
    FOREIGN KEY (policy_id) REFERENCES fact_policies(policy_id),
    FOREIGN KEY (loss_event_id) REFERENCES dim_loss_events(loss_event_id)
);

-- fact_payments: Tracks premium payments made by insured individuals.
CREATE TABLE fact_payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    policy_id INT NOT NULL,
    payment_date DATE NOT NULL,
    payment_amount DECIMAL(15, 2) NOT NULL,
    payment_method VARCHAR(50),
    FOREIGN KEY (policy_id) REFERENCES fact_policies(policy_id)
);

-- 3. Indexes for Performance Optimization

-- Indexes for dim_insured
CREATE INDEX idx_insured_name ON dim_insured (last_name, first_name);
CREATE INDEX idx_insured_risk_score ON dim_insured (risk_score);

-- Index for dim_policy_types
CREATE INDEX idx_policy_type_name ON dim_policy_types (policy_type_name);

-- Indexes for dim_agents
CREATE INDEX idx_agent_name ON dim_agents (last_name, first_name);
CREATE INDEX idx_agent_manager ON dim_agents (manager_id);

-- Index for dim_loss_events
CREATE INDEX idx_loss_event_name ON dim_loss_events (event_name);

-- Indexes for fact_policies
CREATE INDEX idx_policies_insured_id ON fact_policies (insured_id);
CREATE INDEX idx_policies_policy_type_id ON fact_policies (policy_type_id);
CREATE INDEX idx_policies_agent_id ON fact_policies (agent_id);
CREATE INDEX idx_policies_start_date ON fact_policies (start_date);
CREATE INDEX idx_policies_status ON fact_policies (policy_status);

-- Indexes for fact_claims
CREATE INDEX idx_claims_policy_id ON fact_claims (policy_id);
CREATE INDEX idx_claims_loss_event_id ON fact_claims (loss_event_id);
CREATE INDEX idx_claims_claim_date ON fact_claims (claim_date);
CREATE INDEX idx_claims_status ON fact_claims (claim_status);

-- Indexes for fact_payments
CREATE INDEX idx_payments_policy_id ON fact_payments (policy_id);
CREATE INDEX idx_payments_date ON fact_payments (payment_date);
