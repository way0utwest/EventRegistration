---
name: sql-naming-standards
description: Naming standards for SQL Server objects in this project. Use whenever creating, changing, renaming or reviewing tables, columns, primary keys, foreign keys, views, stored procedures or functions.
---

# SQL naming standards

The entity name is the table name without `tbl`. For `tblEvent`, the entity is `Event`.

Apply these to new objects. Don't rename existing objects unless asked.

## Tables, columns and keys

| Object | Rule | Example |
| --- | --- | --- |
| Table | `tbl` + singular name | `tblEvent` |
| ID column | Every table has one, named entity + `ID` | `EventID` |
| Primary key | Entity + `PK`, on the ID column by default | `EventPK` |
| Foreign key | `FK_<Parent>_<Child>_<Column>`, using entity names. Parent is the referenced table. | `FK_Brand_Event_BrandID` |

## Views

- Name starts with `vw`, such as `vwUpcomingEvent`.
- Every view uses `SELECT TOP 100 PERCENT`.
- `TOP 100 PERCENT ... ORDER BY` in a view does not guarantee row order. Put `ORDER BY` in the query that reads the view.

## Stored procedures

- Name starts with `sp`, then a description. Never `sp_`, which SQL Server reserves for system procedures.
- Every table gets these four, named `sp<ACTION>_<Entity>`:

| Procedure | Parameters | Does |
| --- | --- | --- |
| `spGET_Event` | `@EventID` (optional) | Returns that row, or all rows if no ID is given |
| `spINS_Event` | Column values, no ID | Inserts a row |
| `spUPD_Event` | `@EventID` and column values | Updates columns |
| `spDEL_Event` | `@EventID` | Deletes a row |

## Functions

- Name starts with `udf`, then a descriptive name, such as `udfEventIsPast`.
