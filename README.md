# Kopshti Im

Kopshti Im is a kindergarten management system designed to help parents check
their child's class, attendance, and monthly fee status. Teachers record
attendance, and administrators manage enrollment, guardian links, and fees.
This repository contains the Phase 1 project document and SQL Server scripts.

## Run the database

Open SQL Server Management Studio (SSMS), connect to SQL Server, and run
these scripts in order:

1. `db/01_schema.sql` — Creates the `KopshtiIm` database and its eight tables.
2. `db/02_seed.sql` — Inserts fictional data for Classes A–D, teachers,
   children, parents, attendance, and fees.
3. `db/03_logic.sql` — Creates views and stored procedures, runs five reports,
   and demonstrates a successful enrollment and a rejected enrollment.

**Note:** Running `01_schema.sql` again recreates the `KopshtiIm` database
and clears its existing data.

## Project document

The Phase 1 Word document is in the `docs/` folder.
