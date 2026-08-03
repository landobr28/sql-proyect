# Diccionario de Datos - Sistema de Gestión de Riesgos y Siniestros Actuariales (ARCM-SQL)

Este diccionario de datos proporciona una descripción detallada de todas las tablas, columnas y sus atributos dentro del esquema de la base de datos ARCM-SQL.

## Tablas de Dimensiones

### `dim_insured`
Almacena información demográfica y de perfil de riesgo para cada individuo asegurado.

| Columna           | Tipo de Dato        | Restricciones         | Descripción                                                                 |
| :---------------- | :------------------ | :-------------------- | :-------------------------------------------------------------------------- |
| `insured_id`      | `INT`               | `PRIMARY KEY`, `AUTO_INCREMENT` | Identificador único del asegurado.                                          |
| `first_name`      | `VARCHAR(100)`      | `NOT NULL`            | Primer nombre del asegurado.                                                |
| `last_name`       | `VARCHAR(100)`      | `NOT NULL`            | Apellido del asegurado.                                                     |
| `date_of_birth`   | `DATE`              | `NOT NULL`            | Fecha de nacimiento del asegurado.                                          |
| `gender`          | `ENUM(\'Male\', \'Female\', \'Other\')` | `NOT NULL`            | Género del asegurado.                                                       |
| `address`         | `VARCHAR(255)`      |                       | Dirección de residencia del asegurado.                                      |
| `city`            | `VARCHAR(100)`      |                       | Ciudad de residencia.                                                       |
| `state`           | `VARCHAR(100)`      |                       | Estado o provincia de residencia.                                           |
| `zip_code`        | `VARCHAR(10)`       |                       | Código postal.                                                              |
| `country`         | `VARCHAR(100)`      |                       | País de residencia.                                                         |
| `occupation`      | `VARCHAR(100)`      |                       | Ocupación del asegurado.                                                    |
| `income_bracket`  | `VARCHAR(50)`       |                       | Rango de ingresos del asegurado.                                            |
| `risk_score`      | `DECIMAL(5, 2)`     | `DEFAULT 0.00`        | Puntuación de riesgo calculada (ej. basada en salud, estilo de vida, historial de siniestros). |
| `creation_date`   | `TIMESTAMP`         | `DEFAULT CURRENT_TIMESTAMP` | Fecha y hora de creación del registro.                                      |

### `dim_policy_types`
Define los diferentes tipos de pólizas de seguro ofrecidas.

| Columna           | Tipo de Dato        | Restricciones         | Descripción                                                                 |
| :---------------- | :------------------ | :-------------------- | :-------------------------------------------------------------------------- |
| `policy_type_id`  | `INT`               | `PRIMARY KEY`, `AUTO_INCREMENT` | Identificador único del tipo de póliza.                                     |
| `policy_type_name`| `VARCHAR(100)`      | `UNIQUE`, `NOT NULL`  | Nombre del tipo de póliza (ej. \'Life Insurance\', \'Health Insurance\'). |
| `description`     | `TEXT`              |                       | Descripción detallada del tipo de póliza.                                   |
| `coverage_details`| `TEXT`              |                       | Detalles específicos de la cobertura.                                       |

### `dim_agents`
Almacena información sobre los agentes de seguros, incluyendo su jerarquía.

| Columna           | Tipo de Dato        | Restricciones         | Descripción                                                                 |
| :---------------- | :------------------ | :-------------------- | :-------------------------------------------------------------------------- |
| `agent_id`        | `INT`               | `PRIMARY KEY`, `AUTO_INCREMENT` | Identificador único del agente.                                             |
| `first_name`      | `VARCHAR(100)`      | `NOT NULL`            | Primer nombre del agente.                                                   |
| `last_name`       | `VARCHAR(100)`      | `NOT NULL`            | Apellido del agente.                                                        |
| `email`           | `VARCHAR(255)`      | `UNIQUE`              | Correo electrónico del agente.                                              |
| `phone_number`    | `VARCHAR(20)`       |                       | Número de teléfono del agente.                                              |
| `hire_date`       | `DATE`              |                       | Fecha de contratación del agente.                                           |
| `manager_id`      | `INT`               | `FOREIGN KEY (agent_id)` | Identificador del gerente directo del agente (para jerarquía).              |

### `dim_loss_events`
Categoriza los diferentes tipos de eventos que pueden dar lugar a un siniestro.

| Columna           | Tipo de Dato        | Restricciones         | Descripción                                                                 |
| :---------------- | :------------------ | :-------------------- | :-------------------------------------------------------------------------- |
| `loss_event_id`   | `INT`               | `PRIMARY KEY`, `AUTO_INCREMENT` | Identificador único del evento de pérdida.                                  |
| `event_name`      | `VARCHAR(100)`      | `UNIQUE`, `NOT NULL`  | Nombre del evento (ej. \'Car Accident\', \'Illness\', \'Fire Damage\'). |
| `event_category`  | `VARCHAR(100)`      |                       | Categoría general del evento (ej. \'Auto\', \'Health\', \'Property\'). |
| `description`     | `TEXT`              |                       | Descripción del evento de pérdida.                                          |

## Tablas de Hechos

### `fact_policies`
Registra los detalles de cada póliza de seguro emitida.

| Columna           | Tipo de Dato        | Restricciones         | Descripción                                                                 |
| :---------------- | :------------------ | :-------------------- | :-------------------------------------------------------------------------- |
| `policy_id`       | `INT`               | `PRIMARY KEY`, `AUTO_INCREMENT` | Identificador único de la póliza.                                           |
| `insured_id`      | `INT`               | `NOT NULL`, `FOREIGN KEY` | Referencia al asegurado principal de la póliza.                             |
| `policy_type_id`  | `INT`               | `NOT NULL`, `FOREIGN KEY` | Referencia al tipo de póliza.                                               |
| `agent_id`        | `INT`               | `FOREIGN KEY`         | Referencia al agente que vendió la póliza.                                  |
| `policy_number`   | `VARCHAR(50)`       | `UNIQUE`, `NOT NULL`  | Número único de la póliza.                                                  |
| `start_date`      | `DATE`              | `NOT NULL`            | Fecha de inicio de la vigencia de la póliza.                                |
| `end_date`        | `DATE`              | `NOT NULL`            | Fecha de fin de la vigencia de la póliza.                                   |
| `premium_amount`  | `DECIMAL(15, 2)`    | `NOT NULL`            | Monto de la prima anual de la póliza.                                       |
| `coverage_amount` | `DECIMAL(15, 2)`    | `NOT NULL`            | Monto total de cobertura de la póliza.                                      |
| `policy_status`   | `ENUM(\'Active\', \'Lapsed\', \'Cancelled\', \'Expired\', \'Claim Filed\')` | `NOT NULL`            | Estado actual de la póliza.                                                 |

### `fact_claims`
Registros detallados de cada siniestro presentado.

| Columna                   | Tipo de Dato        | Restricciones         | Descripción                                                                 |
| :------------------------ | :------------------ | :-------------------- | :-------------------------------------------------------------------------- |
| `claim_id`                | `INT`               | `PRIMARY KEY`, `AUTO_INCREMENT` | Identificador único del siniestro.                                          |
| `policy_id`               | `INT`               | `NOT NULL`, `FOREIGN KEY` | Referencia a la póliza asociada al siniestro.                               |
| `loss_event_id`           | `INT`               | `NOT NULL`, `FOREIGN KEY` | Referencia al tipo de evento de pérdida.                                    |
| `claim_date`              | `DATE`              | `NOT NULL`            | Fecha en que se presentó el siniestro.                                      |
| `reported_date`           | `DATE`              | `NOT NULL`            | Fecha en que el siniestro fue reportado a la compañía.                      |
| `incident_date`           | `DATE`              |                       | Fecha en que ocurrió el incidente que causó el siniestro.                   |
| `claim_amount_requested`  | `DECIMAL(15, 2)`    | `NOT NULL`            | Monto solicitado por el asegurado para el siniestro.                        |
| `claim_amount_paid`       | `DECIMAL(15, 2)`    | `DEFAULT 0.00`        | Monto final pagado por la compañía para el siniestro.                       |
| `claim_status`            | `ENUM(\'Open\', \'Approved\', \'Denied\', \'Closed\')` | `NOT NULL`            | Estado actual del siniestro.                                                |
| `settlement_date`         | `DATE`              |                       | Fecha en que el siniestro fue resuelto/pagado.                              |

### `fact_payments`
Registra los pagos de primas realizados por los asegurados.

| Columna           | Tipo de Dato        | Restricciones         | Descripción                                                                 |
| :---------------- | :------------------ | :-------------------- | :-------------------------------------------------------------------------- |
| `payment_id`      | `INT`               | `PRIMARY KEY`, `AUTO_INCREMENT` | Identificador único del pago.                                               |
| `policy_id`       | `INT`               | `NOT NULL`, `FOREIGN KEY` | Referencia a la póliza a la que se aplica el pago.                          |
| `payment_date`    | `DATE`              | `NOT NULL`            | Fecha en que se realizó el pago.                                            |
| `payment_amount`  | `DECIMAL(15, 2)`    | `NOT NULL`            | Monto del pago.                                                             |
| `payment_method`  | `VARCHAR(50)`       |                       | Método de pago utilizado (ej. \'Credit Card\', \'Bank Transfer\').        |
