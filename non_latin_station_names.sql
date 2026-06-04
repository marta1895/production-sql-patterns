-- Non-Latin station-name detection (BigQuery)
--
-- Context: I worked with transportation station data from 800+ providers across
-- Europe. Each "node" (a logical station) can have multiple terminals attached
-- to it, stored as a nested array. Station names had to be in Latin characters
-- for downstream systems, so these queries flagged any terminal whose station
-- name contained non-Latin characters, ready for review and correction.
--
-- All table names and provider IDs in this file have been anonymized.


-- Query 1: Initial pass - flag names with non-Latin characters

SELECT
  id AS node_id,
  defaultName AS node_name,
  relTerminals.element.stationIdentifier AS relTerminal_id,
  relTerminals.element.stationName       AS relTerminal_name,
  relTerminals.element.providerId        AS provider_id,
  deleted
FROM
  `dwh_raw.transportation_nodes`,
  UNNEST(relatedTerminals.list) AS relTerminals        -- flatten the nested terminal array
WHERE
  relTerminals.element.providerId IN (1001, 1002)      -- two providers being audited
  AND deleted = FALSE                                  -- exclude soft-deleted records
  AND REGEXP_CONTAINS(relTerminals.element.stationName, r'[^A-Za-z ]');  -- non-Latin pattern


-- Query 2: Same scan, with readable provider labels and a stricter regex
--
-- Improvements over Query 1:
--   - CASE WHEN maps numeric provider IDs to human-readable names, so the
--     output is interpretable without external context.
--   - Stricter regex r'[^\x00-\x7F]' matches anything outside the ASCII range
--     (catches Cyrillic, accented characters, CJK, etc.). The earlier
--     [^A-Za-z ] regex would also flag digits, punctuation, and dashes as
--     "non-Latin," producing false positives.

SELECT
  id AS node_id,
  defaultName AS node_name,
  relTerminals.element.stationIdentifier AS relTerminal_id,
  relTerminals.element.stationName       AS relTerminal_name,
  relTerminals.element.providerId        AS provider,
  CASE
    WHEN relTerminals.element.providerId = 1001 THEN 'provider_a'
    WHEN relTerminals.element.providerId = 1002 THEN 'provider_b'
    ELSE 'unknown'
  END AS provider_name,
  deleted
FROM
  `dwh_raw.transportation_nodes`,
  UNNEST(relatedTerminals.list) AS relTerminals
WHERE
  relTerminals.element.providerId IN (1001, 1002)
  AND deleted = FALSE
  AND REGEXP_CONTAINS(relTerminals.element.stationName, r'[^\x00-\x7F]');  -- non-ASCII
