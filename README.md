# DIPMS: Drug Interaction & Prescription Management System

A MySQL relational database for managing prescriptions in a clinic: patients, physicians, a drug catalogue, prescriptions, known drug-drug interactions and adverse drug events, with 11 SQL report queries for medication review and safety monitoring.

> **Course project.** Built as a group project for HINF 6220 (Database Design and Security), Northeastern University, Fall 2025. I designed the data model and wrote the SQL (schema and report queries); a teammate prepared the presentation.

## The problem

Clinicians prescribe many drugs to many patients and have to avoid harmful combinations. Tracking that by hand leads to errors, inconsistent records and patchy medication histories. DIPMS keeps all of it in one normalised database so that medication history, interaction risks and adverse events can be pulled with SQL.

## Data model

![DIPMS ER diagram](docs/ER_diagram.png)

**Core tables**

| Table | Holds | Key relationships |
|---|---|---|
| `Patient` | Demographics and contact details | 1 patient → many prescriptions, many adverse events |
| `Physician` | Name and speciality | 1 physician → many prescriptions |
| `Drug` | Name, category (Antibiotic, NSAID, …), dosage form, common side effects | 1 drug → many prescriptions, many adverse events |
| `Prescription` | Links patient, physician and drug, with start and end dates | Foreign keys to all three |
| `Drug_Interaction` | Drug-drug pairs with severity and description | Two foreign keys to `Drug` (resolves the drug ↔ drug many-to-many) |
| `Adverse_Effects` | Adverse events: patient, drug, date, severity, description | Foreign keys to `Patient` and `Drug` |

The schema also contains two lab tables, `BloodTest` and `A1c_Test` (each linked to `Patient` and `Physician`). No report query uses them yet.

**Design decisions**

- **No subtype tables for drug classes.** A `Category` column stores the class (Antibiotic, NSAID, …). Separate tables like `Antibiotics` would add nothing, because no class has attributes of its own.
- **Interactions as a self-referencing junction table.** `Drug_Interaction` holds two foreign keys to `Drug`, so any pair of drugs can be recorded once with a severity level.
- **Every foreign key is indexed** for faster joins.

## Report queries

All in [`sql/DIPMS_Report_Queries.sql`](sql/DIPMS_Report_Queries.sql). The file shows each query's output on [`sql/dipms_sample_data.sql`](sql/dipms_sample_data.sql). All 11 return rows.

| # | Report | Tables | SQL used |
|---|---|---|---|
| 1 | Patient medication history | Patient, Prescription, Drug | 3-way join, ordered timeline |
| 2 | High-risk patients (2 or more moderate or severe adverse events) | Adverse_Effects, Patient | `GROUP BY` … `HAVING` |
| 3 | Prescription volume per physician | Physician, Prescription | `LEFT JOIN` so physicians with none still appear |
| 4 | Drugs prescribed by each physician, by count | Prescription, Physician, Drug | grouped counts |
| 5 | Interaction alerts per physician | Prescription (self-join), Drug_Interaction, Physician | self-join on patient, matches pairs in either order |
| 6 | Adverse events by drug and severity | Adverse_Effects, Drug | grouped counts |
| 7 | Interaction pairs that occur more than once | Drug_Interaction, Drug | double join to `Drug` |
| 8 | Prescriptions per patient | Patient, Prescription | grouped counts |
| 9 | Monthly prescription volume | Prescription | `DATE_FORMAT` grouping |
| 10 | Estimated prescription cost per patient | Prescription | aggregate (flat $25 per prescription) |
| 11 | Interaction check per patient, any prescriber, overlapping dates | Prescription (self-join), Drug_Interaction, Patient, Drug, Physician | date-overlap self-join, `CASE`, severity ordering |

On the sample data, Query 11 finds 10 interacting combinations. Three of them involve two different prescribers, so Query 5 (same physician only) misses them. That gap is the reason Query 11 was added.

## Deployment note

Forward engineering from MySQL Workbench to the university's shared MySQL server failed: student accounts weren't allowed to create foreign key constraints (`REFERENCES command denied to user ...`). The same script ran on a local MySQL install, where every table and foreign key was created and all the report queries ran without errors.

## Repository structure

```
DIPMS/
├── README.md
├── LICENSE
├── .gitignore
├── sql/
│   ├── dipms_schema.sql            # CREATE SCHEMA dipms + 8 tables with keys and indexes
│   ├── dipms_sample_data.sql       # fictional patients, documented drug interactions
│   └── DIPMS_Report_Queries.sql    # 11 report queries with their output
└── docs/
    ├── ER_diagram.png
    └── S_Vemana_Individual_Writeup.pdf
```

## How to run

1. Install MySQL Community Server 8.x (free). MySQL Workbench is optional.
2. Build the database and load the sample data:
   ```bash
   mysql -u root -p < sql/dipms_schema.sql
   mysql -u root -p < sql/dipms_sample_data.sql
   ```
3. Run the reports:
   ```bash
   mysql -u root -p dipms -t < sql/DIPMS_Report_Queries.sql
   ```

The sample data loads with foreign key checks on, so every patient, physician and drug a record points to exists. The scripts were last tested on MariaDB 10.11 with `ONLY_FULL_GROUP_BY` on, which is stricter than MySQL 8's default setting.

## Changes since the course submission

- Renamed the schema from `SVemana.mydb` to `dipms`, and restored the last line of the schema script, which had been cut off.
- Replaced the sample data with fictional patients and physicians, plus interaction pairs that are well documented.
- Query 7 now counts interacting pairs that more than one patient is actually taking. Before, it counted duplicate rows in `Drug_Interaction`, so it could never return a result.
- Added Query 11.
- `GROUP BY` clauses now list every selected column, so the queries run under strict SQL modes.

## Limitations and next steps

- **Small, fictional demo data:** 12 patients, 6 physicians, 16 drugs, 8 interaction pairs, 26 prescriptions and 11 adverse events. The interactions are real, well-documented ones, but their descriptions are simplified. This is not clinical guidance.
- **The interaction list is hand-entered.** A real system would load it from a maintained source.
- **No dose, quantity or price columns** in `Prescription` or `Drug`, so Query 10 uses a flat $25 per prescription as a placeholder.
- **Severity values are free text.** The sample data sticks to Mild, Moderate and Severe, but nothing in the schema enforces that. A lookup table or `ENUM` would.
- **The lab tables (`BloodTest`, `A1c_Test`) have no data** and no queries yet. `Glycated` is an `INT`, but HbA1c values such as 7.2% need a `DECIMAL`.
- **Planned:** load real interaction data from public sources such as RxNorm or openFDA, and add triggers that raise an alert when an interacting prescription is entered.

## Licence

Code is released under the MIT License (see [`LICENSE`](LICENSE)).
