-- Advanced SQL Features for Actuarial Risk and Claims Management System (ARCM-SQL)

-- 1. Stored Procedures

-- Stored Procedure to process a new claim, update policy status if needed, and log the action.
DELIMITER //
CREATE PROCEDURE ProcessNewClaim (
    IN p_policy_id INT,
    IN p_loss_event_id INT,
    IN p_claim_date DATE,
    IN p_reported_date DATE,
    IN p_incident_date DATE,
    IN p_claim_amount_requested DECIMAL(15, 2)
)
BEGIN
    -- Insert the new claim
    INSERT INTO fact_claims (policy_id, loss_event_id, claim_date, reported_date, incident_date, claim_amount_requested, claim_status)
    VALUES (p_policy_id, p_loss_event_id, p_claim_date, p_reported_date, p_incident_date, p_claim_amount_requested, 'Open');

    -- Optionally, update policy status if a claim is filed against an expired policy (e.g., for IBNR)
    -- This is a simplified example; real-world logic would be more complex.
    UPDATE fact_policies
    SET policy_status = 'Claim Filed'
    WHERE policy_id = p_policy_id AND policy_status = 'Expired';

    SELECT 'Claim processed successfully.' AS Message;
END //
DELIMITER ;

-- Stored Procedure to calculate and update the risk score for an insured based on claims history.
DELIMITER //
CREATE PROCEDURE UpdateInsuredRiskScore (IN p_insured_id INT)
BEGIN
    DECLARE total_claims INT;
    DECLARE total_paid DECIMAL(15, 2);
    DECLARE new_risk_score DECIMAL(5, 2);

    -- Calculate total claims and paid amount for the insured
    SELECT COUNT(fc.claim_id), SUM(fc.claim_amount_paid)
    INTO total_claims, total_paid
    FROM fact_claims fc
    JOIN fact_policies fp ON fc.policy_id = fp.policy_id
    WHERE fp.insured_id = p_insured_id;

    -- Simple risk score logic: more claims/higher paid amount increases risk score
    -- This is a placeholder; actual actuarial models are far more sophisticated.
    SET new_risk_score = 50.00 + (total_claims * 5) + (total_paid / 10000);
    IF new_risk_score > 100.00 THEN SET new_risk_score = 100.00; END IF;
    IF new_risk_score < 0.00 THEN SET new_risk_score = 0.00; END IF;

    UPDATE dim_insured
    SET risk_score = new_risk_score
    WHERE insured_id = p_insured_id;

    SELECT CONCAT('Risk score updated for insured_id ', p_insured_id, ' to ', new_risk_score) AS Message;
END //
DELIMITER ;

-- 2. Triggers

-- Trigger to update policy status to 'Lapsed' if a payment is overdue (simplified).
-- This would typically be handled by a scheduled job checking payment dates.
DELIMITER //
CREATE TRIGGER trg_after_policy_update_check_lapsed
AFTER UPDATE ON fact_policies
FOR EACH ROW
BEGIN
    IF NEW.policy_status = 'Active' AND NEW.end_date < CURDATE() AND NOT EXISTS (
        SELECT 1 FROM fact_payments WHERE policy_id = NEW.policy_id AND payment_date >= NEW.start_date
    ) THEN
        UPDATE fact_policies SET policy_status = 'Lapsed' WHERE policy_id = NEW.policy_id;
    END IF;
END //
DELIMITER ;

-- Trigger to ensure claim_amount_paid does not exceed claim_amount_requested
DELIMITER //
CREATE TRIGGER trg_before_claim_update_validate_paid_amount
BEFORE UPDATE ON fact_claims
FOR EACH ROW
BEGIN
    IF NEW.claim_amount_paid > NEW.claim_amount_requested THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Claim amount paid cannot exceed claim amount requested.';
    END IF;
END //
DELIMITER ;

-- 3. Views

-- View for Policy Overview: Combines essential policy and insured information.
CREATE VIEW vw_policy_overview AS
SELECT
    fp.policy_id,
    fp.policy_number,
    dpt.policy_type_name,
    di.first_name AS insured_first_name,
    di.last_name AS insured_last_name,
    di.date_of_birth AS insured_dob,
    di.risk_score,
    da.first_name AS agent_first_name,
    da.last_name AS agent_last_name,
    fp.start_date,
    fp.end_date,
    fp.premium_amount,
    fp.coverage_amount,
    fp.policy_status
FROM fact_policies fp
JOIN dim_insured di ON fp.insured_id = di.insured_id
JOIN dim_policy_types dpt ON fp.policy_type_id = dpt.policy_type_id
LEFT JOIN dim_agents da ON fp.agent_id = da.agent_id;

-- View for Claims Analysis: Provides a consolidated view of claims with relevant policy and insured data.
CREATE VIEW vw_claims_analysis AS
SELECT
    fc.claim_id,
    fc.claim_date,
    fc.reported_date,
    fc.incident_date,
    dle.event_name AS loss_event,
    dpt.policy_type_name,
    di.first_name AS insured_first_name,
    di.last_name AS insured_last_name,
    di.risk_score,
    fp.policy_number,
    fc.claim_amount_requested,
    fc.claim_amount_paid,
    fc.claim_status,
    fc.settlement_date
FROM fact_claims fc
JOIN fact_policies fp ON fc.policy_id = fp.policy_id
JOIN dim_insured di ON fp.insured_id = di.insured_id
JOIN dim_loss_events dle ON fc.loss_event_id = dle.loss_event_id
JOIN dim_policy_types dpt ON fp.policy_type_id = dpt.policy_type_id;

-- View for Agent Performance: Summarizes policies and premiums by agent.
CREATE VIEW vw_agent_performance AS
SELECT
    da.agent_id,
    da.first_name AS agent_first_name,
    da.last_name AS agent_last_name,
    COUNT(fp.policy_id) AS total_policies_sold,
    SUM(fp.premium_amount) AS total_premium_amount,
    SUM(CASE WHEN fp.policy_status = 'Active' THEN fp.premium_amount ELSE 0 END) AS active_premium_amount
FROM dim_agents da
LEFT JOIN fact_policies fp ON da.agent_id = fp.agent_id
GROUP BY da.agent_id, da.first_name, da.last_name;

-- 4. Complex Queries (Examples)

-- Query 1: Calculate Loss Ratio by Policy Type (Claims Paid / Premiums Collected)
SELECT
    dpt.policy_type_name,
    SUM(fp.premium_amount) AS total_premiums,
    SUM(fc.claim_amount_paid) AS total_claims_paid,
    (SUM(fc.claim_amount_paid) / SUM(fp.premium_amount)) AS loss_ratio
FROM fact_policies fp
JOIN dim_policy_types dpt ON fp.policy_type_id = dpt.policy_type_id
LEFT JOIN fact_claims fc ON fp.policy_id = fc.policy_id AND fc.claim_status = 'Closed'
GROUP BY dpt.policy_type_name
HAVING SUM(fp.premium_amount) > 0;

-- Query 2: Identify Top 5 Insureds by Total Claim Amount Requested (using CTE and Window Function)
WITH InsuredClaimTotals AS (
    SELECT
        di.insured_id,
        di.first_name,
        di.last_name,
        SUM(fc.claim_amount_requested) AS total_requested
    FROM dim_insured di
    JOIN fact_policies fp ON di.insured_id = fp.insured_id
    JOIN fact_claims fc ON fp.policy_id = fc.policy_id
    GROUP BY di.insured_id, di.first_name, di.last_name
)
SELECT
    ict.first_name,
    ict.last_name,
    ict.total_requested,
    RANK() OVER (ORDER BY ict.total_requested DESC) AS rank_by_claims
FROM InsuredClaimTotals
ORDER BY rank_by_claims
LIMIT 5;

-- Query 3: Policies with no claims filed yet (demonstrates LEFT JOIN and NULL check)
SELECT
    fp.policy_number,
    di.first_name,
    di.last_name,
    dpt.policy_type_name
FROM fact_policies fp
JOIN dim_insured di ON fp.insured_id = di.insured_id
JOIN dim_policy_types dpt ON fp.policy_type_id = dpt.policy_type_id
LEFT JOIN fact_claims fc ON fp.policy_id = fc.policy_id
WHERE fc.claim_id IS NULL;

-- Query 4: Calculate IBNR (Incurred But Not Reported) - Simplified example
-- This query identifies claims that have an incident_date but have not yet been reported (reported_date is significantly later or NULL).
-- In a real actuarial system, IBNR would involve complex statistical modeling.
SELECT
    fp.policy_number,
    di.first_name,
    di.last_name,
    dpt.policy_type_name,
    fc.incident_date,
    fc.reported_date,
    fc.claim_amount_requested
FROM fact_claims fc
JOIN fact_policies fp ON fc.policy_id = fp.policy_id
JOIN dim_insured di ON fp.insured_id = di.insured_id
JOIN dim_policy_types dpt ON fp.policy_type_id = dpt.policy_type_id
WHERE fc.incident_date IS NOT NULL
  AND (fc.reported_date IS NULL OR DATEDIFF(fc.reported_date, fc.incident_date) > 30) -- Reported more than 30 days after incident or not reported
  AND fc.claim_status = 'Open'; -- Still open claims

-- Query 5: Customer Lifetime Value (CLV) - Simplified example
-- This query calculates a basic CLV based on total premiums paid per insured.
-- Real CLV models incorporate retention rates, discount rates, and future expected profits.
WITH InsuredPremiumTotals AS (
    SELECT
        fp.insured_id,
        SUM(fp.premium_amount) AS total_premiums_paid
    FROM fact_policies fp
    GROUP BY fp.insured_id
)
SELECT
    di.first_name,
    di.last_name,
    ipt.total_premiums_paid AS estimated_clv
FROM dim_insured di
JOIN InsuredPremiumTotals ipt ON di.insured_id = ipt.insured_id
ORDER BY estimated_clv DESC;

-- Query 6: Agent Hierarchy with LEVEL (using CTE and recursive query - MySQL 8.0+)
WITH RECURSIVE AgentHierarchy AS (
    SELECT
        agent_id,
        first_name,
        last_name,
        manager_id,
        0 AS level
    FROM dim_agents
    WHERE manager_id IS NULL -- Top-level managers

    UNION ALL

    SELECT
        da.agent_id,
        da.first_name,
        da.last_name,
        da.manager_id,
        ah.level + 1
    FROM dim_agents da
    JOIN AgentHierarchy ah ON da.manager_id = ah.agent_id
)
SELECT
    CONCAT(REPEAT('  ', level), first_name, ' ', last_name) AS agent_name_hierarchy,
    level
FROM AgentHierarchy
ORDER BY level, agent_id;

-- Query 7: Policies expiring in the next 30 days
SELECT
    fp.policy_number,
    di.first_name,
    di.last_name,
    dpt.policy_type_name,
    fp.end_date
FROM fact_policies fp
JOIN dim_insured di ON fp.insured_id = di.insured_id
JOIN dim_policy_types dpt ON fp.policy_type_id = dpt.policy_type_id
WHERE fp.end_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 30 DAY)
ORDER BY fp.end_date;

-- Query 8: Average Risk Score by Policy Type
SELECT
    dpt.policy_type_name,
    AVG(di.risk_score) AS average_risk_score
FROM fact_policies fp
JOIN dim_insured di ON fp.insured_id = di.insured_id
JOIN dim_policy_types dpt ON fp.policy_type_id = dpt.policy_type_id
GROUP BY dpt.policy_type_name
ORDER BY average_risk_score DESC;
