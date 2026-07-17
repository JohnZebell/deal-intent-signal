-- ============================================================
-- Step 1: Validate the method (train/test split)
-- ============================================================
-- Before trusting the model, prove it generalizes. If we learn the
-- pattern from the same deals we score, it just memorizes. So we
-- split the CLOSED deals: learn from one half, score the held-out
-- half, and check the score still separates won from lost on deals
-- the model never saw.
--
-- The weights are NOT hand-picked. Each signal's weight is its real
-- separating power: how many standard deviations apart the won and
-- lost averages sit. A signal that separates cleanly counts more.
--
-- Read the min/max, not just the average. If won's MIN score sits
-- above lost's MAX score, the two groups don't overlap at all on
-- unseen data -- the pattern held.
-- ============================================================

WITH deal_signals AS (
    SELECT
        d.id,
        d.outcome,
        CASE WHEN d.id % 2 = 0 THEN 'train' ELSE 'test' END AS split,
        COUNT(DISTINCT e.contact_id) AS contacts_engaged,
        EXTRACT(DAY FROM NOW() - MAX(e.occurred_at)) AS days_quiet
    FROM deals d
    JOIN engagement_events e ON e.deal_id = d.id
    WHERE d.outcome IN ('won','lost')
    GROUP BY d.id, d.outcome
),
-- learn means, spreads, and data-derived weights from TRAIN only
train_stats AS (
    SELECT
        AVG(contacts_engaged) AS mean_contacts, STDDEV(contacts_engaged) AS sd_contacts,
        AVG(days_quiet)       AS mean_days,     STDDEV(days_quiet)       AS sd_days,
        -- weight = separating power = |won_avg - lost_avg| / stddev
        ABS(AVG(contacts_engaged) FILTER (WHERE outcome='won')
          - AVG(contacts_engaged) FILTER (WHERE outcome='lost'))
          / NULLIF(STDDEV(contacts_engaged),0) AS w_contacts,
        ABS(AVG(days_quiet) FILTER (WHERE outcome='won')
          - AVG(days_quiet) FILTER (WHERE outcome='lost'))
          / NULLIF(STDDEV(days_quiet),0) AS w_days
    FROM deal_signals
    WHERE split = 'train'
),
-- score the held-out TEST deals using TRAIN-derived parameters
test_scored AS (
    SELECT
        ds.outcome,
        ( ((ds.contacts_engaged - t.mean_contacts) / NULLIF(t.sd_contacts,0)) * t.w_contacts )
      - ( ((ds.days_quiet       - t.mean_days)     / NULLIF(t.sd_days,0))     * t.w_days )
        AS intent_score
    FROM deal_signals ds CROSS JOIN train_stats t
    WHERE ds.split = 'test'
)
SELECT
    outcome,
    COUNT(*) AS test_deals,
    ROUND(AVG(intent_score), 3) AS avg_score,
    ROUND(MIN(intent_score), 3) AS min_score,
    ROUND(MAX(intent_score), 3) AS max_score
FROM test_scored
GROUP BY outcome;
