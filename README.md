# Sistema de Gestión de Riesgos y Siniestros Actuariales (ARCM-SQL)

## Descripción General
Este proyecto transforma un sistema básico de gestión de biblioteca en una sofisticada base de datos de gestión de riesgos y siniestros actuariales. Diseñado para actuarios y profesionales de seguros, ARCM-SQL demuestra la aplicación de habilidades avanzadas de SQL en un contexto actuarial, cubriendo la gestión de pólizas, siniestros, pagos y análisis de riesgo. El objetivo es proporcionar un portafolio robusto que resalte la capacidad para diseñar, implementar y analizar sistemas de bases de datos complejos, crucial para roles en el campo actuarial.

## Características Clave
- **Modelo de Datos Actuarial**: Un esquema de base de datos relacional optimizado para datos de seguros, incluyendo dimensiones para asegurados, tipos de póliza, agentes y eventos de pérdida, y tablas de hechos para pólizas, siniestros y pagos.
- **Consultas SQL Avanzadas**: Implementación de consultas complejas utilizando funciones de ventana (Window Functions), Common Table Expressions (CTEs), subconsultas correlacionadas y joins avanzados para extraer insights actuariales.
- **Lógica de Negocio Actuarial**: Cálculo de métricas clave como el Ratio de Siniestralidad (Loss Ratio), estimaciones simplificadas de Siniestros Incurridos Pero No Reportados (IBNR) y Valor de Vida del Cliente (CLV).
- **Automatización y Auditoría**: Uso de Stored Procedures para la automatización de procesos (ej. procesamiento de siniestros) y Triggers para asegurar la integridad de los datos y la auditoría.
- **Optimización de Rendimiento**: Diseño de índices estratégicos para mejorar el rendimiento de las consultas y vistas para simplificar el acceso a datos complejos.
- **Análisis de Riesgo**: Integración de puntuaciones de riesgo para asegurados y análisis de la distribución de riesgos por tipo de póliza.

## Estructura del Proyecto
- `actuarial_schema.sql`: Definición del esquema de la base de datos (DDL) con todas las tablas, claves primarias y foráneas, y definiciones de índices.
- `actuarial_seed_data.sql`: Scripts para poblar la base de datos con datos de ejemplo realistas para pruebas y demostraciones.
- `actuarial_advanced_features.sql`: Contiene Stored Procedures, Triggers, Vistas y una colección de consultas SQL complejas con relevancia actuarial.
- `README.md`: Este documento, proporcionando una visión general del proyecto, sus características y cómo configurarlo.
- `data_dictionary.md`: Un diccionario de datos detallado que describe cada tabla y columna en el esquema.
- `ER_diagram.png`: Un diagrama Entidad-Relación visual de la base de datos.

## Configuración y Uso

### Requisitos
- Un sistema de gestión de bases de datos relacionales (RDBMS) compatible con SQL estándar (ej. MySQL, PostgreSQL, SQL Server).
- Se recomienda MySQL 8.0+ para la funcionalidad completa de las consultas recursivas (CTE).

### Pasos para la Configuración
1. **Crear la Base de Datos**: Conéctese a su RDBMS y cree una nueva base de datos (ej. `actuarial_db`).
   ```sql
   CREATE DATABASE actuarial_db;
   USE actuarial_db;
   ```
2. **Crear el Esquema**: Ejecute el script `actuarial_schema.sql` para crear las tablas y los índices.
   ```bash
   mysql -u your_user -p actuarial_db < actuarial_schema.sql
   ```
3. **Cargar Datos de Ejemplo**: Ejecute el script `actuarial_seed_data.sql` para poblar la base de datos con datos de prueba.
   ```bash
   mysql -u your_user -p actuarial_db < actuarial_seed_data.sql
   ```
4. **Implementar Funcionalidades Avanzadas**: Ejecute el script `actuarial_advanced_features.sql` para crear los procedimientos almacenados, triggers, vistas y probar las consultas complejas.
   ```bash
   mysql -u your_user -p actuarial_db < actuarial_advanced_features.sql
   ```

## Consultas Actuariales Destacadas
El archivo `actuarial_advanced_features.sql` incluye ejemplos de consultas que demuestran:
- Cálculo de Loss Ratios por tipo de póliza.
- Identificación de asegurados con mayor siniestralidad.
- Estimación simplificada de IBNR.
- Cálculo de CLV básico.
- Análisis de jerarquía de agentes.
- Pólizas próximas a vencer.
- Puntuación de riesgo promedio por tipo de póliza.

## Contribuciones
Las contribuciones son bienvenidas. Por favor, abra un 'issue' o envíe un 'pull request'.

## Licencia
Este proyecto está bajo la Licencia MIT. Consulte el archivo `LICENSE` para más detalles.

## Contacto
[Tu Nombre] - [Tu Correo Electrónico] - [Tu Perfil de LinkedIn (Opcional)]
