-- Seed Data for Actuarial Risk and Claims Management System (ARCM-SQL)

-- dim_insured
INSERT INTO dim_insured (first_name, last_name, date_of_birth, gender, address, city, state, zip_code, country, occupation, income_bracket, risk_score)
VALUES
("Juan", "Perez", "1985-03-15", "Male", "Calle Falsa 123", "Mexico City", "CDMX", "01000", "Mexico", "Engineer", "50k-100k", 75.20),
("Maria", "Gomez", "1990-07-22", "Female", "Avenida Siempre Viva 45", "Guadalajara", "Jalisco", "44100", "Mexico", "Doctor", "100k-200k", 60.50),
("Carlos", "Lopez", "1978-11-01", "Male", "Boulevard de los Sueños 789", "Monterrey", "Nuevo Leon", "64000", "Mexico", "Accountant", "50k-100k", 80.10),
("Ana", "Martinez", "1992-01-30", "Female", "Paseo de la Reforma 10", "Mexico City", "CDMX", "06600", "Mexico", "Actuary", "75k-150k", 55.00),
("Pedro", "Ramirez", "1965-05-20", "Male", "Calle del Sol 5", "Puebla", "Puebla", "72000", "Mexico", "Businessman", "200k+", 90.00),
("Laura", "Hernandez", "1988-09-10", "Female", "Avenida Juarez 20", "Mexico City", "CDMX", "06000", "Mexico", "Teacher", "25k-50k", 70.00),
("Ricardo", "Diaz", "1970-02-28", "Male", "Calle 5 de Mayo 30", "Queretaro", "Queretaro", "76000", "Mexico", "Lawyer", "100k-200k", 68.30),
("Sofia", "Torres", "1995-12-05", "Female", "Prolongacion Madero 40", "Leon", "Guanajuato", "37000", "Mexico", "Student", "<25k", 45.00),
("Fernando", "Ruiz", "1980-06-18", "Male", "Calle Hidalgo 50", "Cancun", "Quintana Roo", "77500", "Mexico", "Hotel Manager", "75k-150k", 82.50),
("Gabriela", "Flores", "1973-04-25", "Female", "Avenida Tulum 60", "Cancun", "Quintana Roo", "77500", "Mexico", "Tour Guide", "25k-50k", 78.90);

-- dim_policy_types
INSERT INTO dim_policy_types (policy_type_name, description, coverage_details)
VALUES
("Life Insurance", "Provides financial protection to beneficiaries upon the insured\'s death.", "Death benefit, optional riders."),
("Health Insurance", "Covers medical expenses and provides health benefits.", "Hospitalization, doctor visits, medication."),
("Auto Insurance", "Protects against financial loss in case of a car accident or theft.", "Collision, comprehensive, liability."),
("Home Insurance", "Protects against damages to a property and liabilities.", "Property damage, liability, personal belongings."),
("Disability Insurance", "Provides income replacement if the insured becomes unable to work due to disability.", "Short-term, long-term benefits.");

-- dim_agents
INSERT INTO dim_agents (first_name, last_name, email, phone_number, hire_date, manager_id)
VALUES
("Roberto", "Sanchez", "roberto.sanchez@example.com", "5512345678", "2010-01-01", NULL),
("Diana", "Vargas", "diana.vargas@example.com", "5587654321", "2015-06-15", 1),
("Miguel", "Castro", "miguel.castro@example.com", "5511223344", "2018-03-20", 1),
("Elena", "Reyes", "elena.reyes@example.com", "5544332211", "2020-09-01", 2),
("Sergio", "Mendoza", "sergio.mendoza@example.com", "5599887766", "2021-01-10", 2);

-- dim_loss_events
INSERT INTO dim_loss_events (event_name, event_category, description)
VALUES
("Car Accident", "Auto", "Collision involving a vehicle."),
("Theft", "Property", "Loss of property due to theft."),
("Illness", "Health", "Medical condition requiring treatment."),
("Fire Damage", "Property", "Damage to property caused by fire."),
("Death", "Life", "Death of the insured individual."),
("Disability", "Disability", "Inability to work due to injury or illness.");

-- fact_policies
INSERT INTO fact_policies (insured_id, policy_type_id, agent_id, policy_number, start_date, end_date, premium_amount, coverage_amount, policy_status)
VALUES
(1, 3, 2, "AUTO-MX-001", "2023-01-01", "2024-01-01", 1200.00, 250000.00, "Active"),
(2, 2, 3, "HEALTH-MX-002", "2023-02-01", "2024-02-01", 3000.00, 500000.00, "Active"),
(3, 1, 2, "LIFE-MX-003", "2022-03-01", "2042-03-01", 1500.00, 1000000.00, "Active"),
(4, 4, 4, "HOME-MX-004", "2023-04-01", "2024-04-01", 2500.00, 750000.00, "Active"),
(5, 3, 2, "AUTO-MX-005", "2022-05-01", "2023-05-01", 1000.00, 200000.00, "Expired"),
(1, 1, 3, "LIFE-MX-006", "2023-06-01", "2053-06-01", 2000.00, 1500000.00, "Active"),
(6, 2, 4, "HEALTH-MX-007", "2023-07-01", "2024-07-01", 2800.00, 400000.00, "Active"),
(7, 5, 5, "DISABILITY-MX-008", "2023-08-01", "2033-08-01", 1800.00, 300000.00, "Active"),
(8, 3, 2, "AUTO-MX-009", "2023-09-01", "2024-09-01", 1100.00, 220000.00, "Active"),
(9, 4, 3, "HOME-MX-010", "2023-10-01", "2024-10-01", 2700.00, 800000.00, "Active"),
(10, 2, 4, "HEALTH-MX-011", "2023-11-01", "2024-11-01", 3200.00, 600000.00, "Active");

-- fact_claims
INSERT INTO fact_claims (policy_id, loss_event_id, claim_date, reported_date, incident_date, claim_amount_requested, claim_amount_paid, claim_status, settlement_date)
VALUES
(1, 1, "2023-03-10", "2023-03-12", "2023-03-09", 15000.00, 12000.00, "Closed", "2023-04-01"),
(2, 3, "2023-04-05", "2023-04-05", "2023-04-03", 25000.00, 20000.00, "Approved", NULL),
(3, 5, "2023-05-01", "2023-05-05", "2023-04-28", 500000.00, 500000.00, "Closed", "2023-06-01"),
(4, 4, "2023-06-15", "2023-06-16", "2023-06-14", 100000.00, 0.00, "Open", NULL),
(5, 1, "2023-07-20", "2023-07-22", "2023-07-19", 10000.00, 8000.00, "Closed", "2023-08-01"),
(6, 5, "2024-01-15", "2024-01-20", "2024-01-10", 750000.00, 0.00, "Open", NULL), -- IBNR candidate
(7, 3, "2023-09-01", "2023-09-01", "2023-08-30", 30000.00, 25000.00, "Closed", "2023-09-15"),
(8, 6, "2023-10-10", "2023-10-12", "2023-10-08", 50000.00, 0.00, "Open", NULL),
(9, 1, "2023-11-05", "2023-11-06", "2023-11-04", 18000.00, 15000.00, "Closed", "2023-11-20"),
(10, 2, "2023-12-01", "2023-12-03", "2023-11-29", 50000.00, 0.00, "Open", NULL);

-- fact_payments
INSERT INTO fact_payments (policy_id, payment_date, payment_amount, payment_method)
VALUES
(1, "2023-01-01", 1200.00, "Credit Card"),
(2, "2023-02-01", 3000.00, "Bank Transfer"),
(3, "2022-03-01", 1500.00, "Credit Card"),
(4, "2023-04-01", 2500.00, "Bank Transfer"),
(5, "2022-05-01", 1000.00, "Credit Card"),
(1, "2024-01-01", 1200.00, "Credit Card"), -- Renewal payment
(6, "2023-06-01", 2000.00, "Bank Transfer"),
(7, "2023-07-01", 2800.00, "Credit Card"),
(8, "2023-08-01", 1800.00, "Bank Transfer"),
(9, "2023-09-01", 1100.00, "Credit Card"),
(10, "2023-10-01", 2700.00, "Bank Transfer"),
(11, "2023-11-01", 3200.00, "Credit Card");
