# Production SQL Patterns — Travel-Industry Data Work

Anonymized BigQuery queries from my 5-year role as a Data Operations Analyst working on the Omio platform (Intellias), where I handled station data quality across 800+ transportation providers in Europe. The queries here demonstrate specific BigQuery patterns I used in production — array unnesting, nested struct access, regex-based data-quality checks.

**All table names, provider IDs, and proprietary identifiers in these files have been anonymized.** The data structures and analytical patterns are preserved.

## Files in this repo

- **`non_latin_station_names.sql`** — two related queries that detect station names containing non-Latin characters by unnesting a nested terminal array and applying regex matching.

## Patterns demonstrated

- **`UNNEST(array.list)` with comma-join syntax** — BigQuery's idiom for flattening a nested array column alongside the parent row
- **`array.element.fieldName`** — accessing fields inside a STRUCT inside an ARRAY
- **`REGEXP_CONTAINS`** — character-class regex for data-quality filtering, with two regex versions compared (`[^A-Za-z ]` vs. the more accurate `[^\x00-\x7F]` for true non-ASCII detection)
- **`CASE WHEN` ID → name mapping** — turning opaque numeric codes into readable labels in query output

## Context

Station data came from 800+ transportation providers (rail, bus, ferry). One quality requirement was that all station names render in Latin characters across downstream booking systems. Queries like the ones in this repo were part of a workflow that:

1. Detected station names containing non-Latin characters
2. Flagged them for review with the relevant provider
3. Confirmed corrections after the provider pushed updates

This data-quality work contributed to improving the Station Data Quality (SDQ) metric from 75% to 90% over the course of the project.
