-- ============================================================
-- Step 2: Score the live pipeline (the rep-facing output)
-- ============================================================
-- The actual job. Learn the winning-behavior pattern from ALL closed
-- deals (won + lost), then score every OPEN deal against it and hand
-- reps a ranked call list with a plain-English action.
--
-- Each open deal is scored on how much its behavior looks like past
-- winners vs past losers. Signals shown alongside the score so the
-- rep sees WHY, not just a number.
--
-- Output is sorted hottest to coldest. A rep reads this Monday morning
-- and knows where to spend the week -- and where not to.
-- ============================================================

WITH deal_signals AS (
    SELECT
        d.id,
        d.company,
        d.outcome,
        COUNT(DISTINCT e.contact_id) AS contacts_engaged,
        EXTRACT(DAY FROM NOW() - MAX(e.occurred_at)) AS days_quiet
    FROM deals d
    JOIN engagement_events e ON e.deal_id = d.id
    GROUP BY d.id, d.company, d.outcome
),
-- learn the pattern from CLOSED deals only
model AS (
    SELECT
        AVG(contacts_engaged) AS mean_contacts, STDDEV(contacts_engaged) AS sd_contacts,
        AVG(days_quiet)       AS mean_days,     STDDEV(days_quiet)       AS sd_days,
        ABS(AVG(contacts_engaged) FILTER (WHERE outcome='won')
          - AVG(contacts_engaged) FILTER (WHERE outcome='lost'))
          / NULLIF(STDDEV(contacts_engaged),0) AS w_contacts,
        ABS(AVG(days_quiet) FILTER (WHERE outcome='won')
          - AVG(days_quiet) FILTER (WHERE outcome='lost'))
          / NULLIF(STDDEV(days_quiet),0) AS w_days
    FROM deal_signals
    WHERE outcome IN ('won','lost')
),
-- score the OPEN pipeline against the learned pattern
scored_open AS (
    SELECT
        ds.company,
        ds.contacts_engaged,
        ds.days_quiet,
        ROUND(
            ( ((ds.contacts_engaged - m.mean_contacts) / NULLIF(m.sd_contacts,0)) * m.w_contacts )
          - ( ((ds.days_quiet       - m.mean_days)     / NULLIF(m.sd_days,0))     * m.w_days )
        , 2) AS intent_score
    FROM deal_signals ds CROSS JOIN model m
    WHERE ds.outcome = 'open'
)
SELECT
    company,
    contacts_engaged,
    days_quiet,
    intent_score,
    CASE
        WHEN intent_score >=  1.5 THEN 'HOT - engage now'
        WHEN intent_score >=  0   THEN 'Warm - keep working'
        WHEN intent_score >= -1.5 THEN 'Cooling - needs attention'
        ELSE 'Cold - deprioritize'
    END AS rep_action
FROM scored_open
ORDER BY intent_score DESC;
