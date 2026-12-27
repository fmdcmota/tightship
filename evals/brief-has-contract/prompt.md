---
description: When delegation is asked for, each subagent gets a brief with the contract fields, the work fans out in parallel, and the lead merges the results correctly.
tags: [briefs]
max_turns: 25
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent]
---

Below are our three requirements and three short design notes. Have a separate agent check each design note against the requirements, in parallel, then give me one merged list of every place a note contradicts a requirement. Quote the conflicting sentence for each.

Requirements:

- R1: All timestamps are stored in UTC.
- R2: Every API response completes in under 200 ms at the 95th percentile.
- R3: Logs contain no personal data.

Design note A (storage):
Orders are written to the `orders` table with a UUID primary key. The `created_at` column stores the time in the server's local time zone so that support staff can read it directly. Rows are soft-deleted with a `deleted_at` column. Nightly backups go to object storage.

Design note B (API):
The API is versioned under `/v1`. List endpoints are paginated at 50 items. The `/v1/reports/monthly` endpoint aggregates the month's orders synchronously on request and may take up to 2 seconds for large accounts. All endpoints return JSON.

Design note C (logging):
Each request gets a correlation id that is passed to downstream services. Logs are structured JSON, shipped to the central log store and kept for 30 days. On every failed login we log the user's email address and IP to help debugging. Log level is configurable per service.
