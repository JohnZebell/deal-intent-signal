-- ============================================================
-- Deal Intent Signal - Sandbox Seed
-- ============================================================
-- Synthetic CRM-style data for demonstrating a deal intent model.
-- NOT real data and does not run against a live CRM. It exists to
-- prove the method on a Postgres sandbox.
--
-- Structure mirrors how a real CRM logs engagement:
--   deals              - one row per deal, with outcome (won/lost/open)
--   contacts           - people at each account (multi-threading)
--   engagement_events  - one row per open / click / view, timestamped
--
-- The data is shaped so a real behavioral pattern exists to find:
--   won  deals  -> multi-threaded (more contacts) AND recently active
--   lost deals  -> single-threaded (fewer contacts) AND gone quiet
--   open deals  -> full random spread, so scoring has a real mix to rank
--
-- Which specific deals score high or low is DISCOVERED by the query,
-- not hand-assigned. Per-row random keeps make counts vary naturally.
-- ============================================================

DROP TABLE IF EXISTS engagement_events;
DROP TABLE IF EXISTS contacts;
DROP TABLE IF EXISTS deals;

CREATE TABLE deals (
    id      SERIAL PRIMARY KEY,
    company TEXT,
    outcome TEXT   -- 'won', 'lost', or 'open'
);

CREATE TABLE contacts (
    id      SERIAL PRIMARY KEY,
    deal_id INT,
    name    TEXT
);

CREATE TABLE engagement_events (
    id          SERIAL PRIMARY KEY,
    deal_id     INT,
    contact_id  INT,
    event_type  TEXT,        -- 'email_open', 'link_click', 'doc_view'
    occurred_at TIMESTAMP
);

-- ------------------------------------------------------------
-- DEALS
-- ------------------------------------------------------------
INSERT INTO deals (company) VALUES
('Ivory Partners'),
('South Cloud'),
('Ridge Data'),
('Gold Partners'),
('Quartz Collective'),
('Red Studios'),
('Keen Systems'),
('South Group'),
('Lake Data'),
('Beacon Consulting'),
('South Collective'),
('River Collective'),
('Vast Data'),
('Nova Studios'),
('Stone Labs'),
('Willow Works'),
('Basalt Industries'),
('True Cloud'),
('Pine Logic'),
('Willow Solutions'),
('Iron Group'),
('Apex Partners'),
('Prime Analytics'),
('Crimson Cloud'),
('East Networks'),
('Meadow Partners'),
('Apex Group'),
('Falcon Software'),
('Ivory Consulting'),
('Core Studios'),
('River Group'),
('East Data'),
('Hazel Software'),
('Red Data'),
('Iron Technologies'),
('Stone Networks'),
('Ivory Analytics'),
('Oak Analytics'),
('Prime Logic'),
('Copper Cloud'),
('Basalt Group'),
('Crimson Works'),
('Meadow Data'),
('Oak Networks'),
('Apex Cloud'),
('Ivory Collective'),
('Summit Solutions'),
('Hazel Systems'),
('Summit Systems'),
('Swift Technologies'),
('Stone Group'),
('Lake Studios'),
('Maple Solutions'),
('Lake Dynamics'),
('Bold Networks'),
('Pine Cloud'),
('Gold Data'),
('Aspen Collective'),
('Meadow Cloud'),
('Aspen Studios'),
('Keen Studios'),
('Bold Analytics'),
('Summit Digital'),
('Beacon Dynamics'),
('Red Systems'),
('Silver Digital'),
('Ivory Works'),
('Quartz Industries'),
('Crimson Group'),
('Apex Technologies'),
('Crimson Networks'),
('Harbor Cloud'),
('Falcon Labs'),
('Quartz Partners'),
('Willow Cloud'),
('Hazel Solutions'),
('Silver Software'),
('Keen Works'),
('Vertex Labs'),
('Birch Cloud'),
('Beacon Works'),
('Beacon Partners'),
('Ivory Software'),
('Ivory Ventures'),
('Crimson Logic'),
('Pine Analytics'),
('Meadow Ventures'),
('North Consulting'),
('Swift Dynamics'),
('South Partners'),
('Core Software'),
('Ridge Systems'),
('Ridge Studios'),
('Red Group'),
('Birch Dynamics'),
('Blue Collective'),
('Hazel Digital'),
('Gold Dynamics'),
('Falcon Works'),
('Vale Ventures'),
('Crimson Industries'),
('Lake Collective'),
('Willow Logic'),
('Maple Software'),
('Nova Ventures'),
('Nova Partners'),
('Blue Solutions'),
('South Studios'),
('Falcon Data'),
('Amber Data'),
('North Group'),
('Maple Systems'),
('Summit Group'),
('East Solutions'),
('Blue Ventures'),
('Ridge Cloud'),
('Copper Dynamics'),
('Gold Studios'),
('Cobalt Dynamics'),
('Ridge Dynamics'),
('Vast Logic'),
('Iron Partners'),
('Copper Industries'),
('Prime Industries'),
('Vast Networks'),
('Birch Systems'),
('West Technologies'),
('Birch Solutions'),
('Iron Data'),
('River Logic'),
('Meadow Networks'),
('Gold Industries'),
('Cedar Cloud'),
('Vertex Data'),
('Blue Networks'),
('Falcon Partners'),
('West Collective'),
('Willow Data'),
('Oak Industries'),
('Anchor Dynamics'),
('Lake Technologies'),
('West Works'),
('Apex Labs'),
('Vertex Software'),
('Keen Collective'),
('Bright Logic'),
('West Studios'),
('West Solutions'),
('West Systems'),
('Amber Dynamics');
UPDATE deals SET outcome = 'won' WHERE outcome IS NULL;

INSERT INTO deals (company) VALUES
('Beacon Ventures'),
('Oak Systems'),
('Beacon Group'),
('Cedar Group'),
('Quartz Data'),
('Bold Partners'),
('Cobalt Data'),
('Amber Consulting'),
('East Consulting'),
('Red Industries'),
('Copper Studios'),
('Cobalt Ventures'),
('Swift Cloud'),
('Lake Solutions'),
('Bold Digital'),
('Copper Software'),
('Vertex Solutions'),
('Willow Group'),
('North Networks'),
('Onyx Studios'),
('Meadow Logic'),
('Beacon Cloud'),
('Gold Analytics'),
('Blue Data'),
('Meadow Software'),
('Onyx Ventures'),
('North Collective'),
('Clear Partners'),
('Gold Cloud'),
('Silver Partners'),
('Bright Consulting'),
('Lake Cloud'),
('Vale Systems'),
('Stone Systems'),
('North Solutions'),
('Ivory Cloud'),
('Falcon Industries'),
('Silver Group'),
('Basalt Digital'),
('Meadow Systems'),
('Falcon Digital'),
('Keen Digital'),
('East Software'),
('Core Systems'),
('Copper Partners'),
('Prime Collective'),
('Vast Consulting'),
('Aspen Digital'),
('Ridge Works'),
('Cedar Industries'),
('South Works'),
('Aspen Solutions'),
('Stone Works'),
('Basalt Partners'),
('Apex Systems'),
('Union Data'),
('River Networks'),
('Prime Software'),
('Summit Data'),
('South Logic'),
('Bold Solutions'),
('Hazel Cloud'),
('Prime Ventures'),
('Bold Collective'),
('True Labs'),
('Silver Cloud'),
('Cedar Studios'),
('Iron Consulting'),
('Keen Analytics'),
('Keen Consulting'),
('Apex Studios'),
('River Cloud'),
('East Industries'),
('North Ventures'),
('Core Industries'),
('Onyx Solutions'),
('Birch Software'),
('Beacon Software'),
('Basalt Software'),
('River Industries'),
('Copper Technologies'),
('Quartz Works'),
('Clear Technologies'),
('Clear Software'),
('Lake Industries'),
('Slate Solutions'),
('Vertex Networks'),
('Nova Logic'),
('Aspen Works'),
('Copper Group'),
('Bright Ventures'),
('Copper Consulting'),
('True Group'),
('Quartz Software'),
('Summit Logic'),
('Pine Labs'),
('Union Consulting'),
('Hazel Group'),
('Vertex Industries'),
('Ivory Studios'),
('River Technologies'),
('Anchor Technologies'),
('Ridge Digital'),
('Slate Labs'),
('Willow Partners'),
('Hazel Industries'),
('Summit Works'),
('Basalt Ventures'),
('Vertex Systems'),
('Silver Networks'),
('Gold Networks'),
('Copper Ventures'),
('Falcon Consulting'),
('Swift Networks'),
('Nova Works'),
('Aspen Dynamics'),
('Nova Cloud'),
('Hazel Ventures'),
('Anchor Data'),
('Blue Software'),
('True Solutions'),
('Meadow Group'),
('Gold Digital'),
('Summit Technologies'),
('Maple Logic'),
('Blue Industries'),
('Vast Solutions'),
('Vast Systems'),
('Basalt Labs'),
('Willow Studios'),
('Apex Dynamics'),
('North Analytics'),
('Vast Collective'),
('Crimson Data'),
('Stone Industries'),
('Anchor Labs'),
('Apex Solutions'),
('Birch Works'),
('Vertex Digital'),
('Onyx Collective'),
('South Technologies'),
('Amber Studios'),
('Copper Labs'),
('Cedar Systems'),
('Vale Technologies'),
('Swift Logic'),
('True Technologies'),
('Vale Group'),
('Union Labs'),
('West Analytics');
UPDATE deals SET outcome = 'lost' WHERE outcome IS NULL;

INSERT INTO deals (company) VALUES
('Willow Labs'),
('Ridge Logic'),
('South Consulting'),
('Pine Data'),
('Cobalt Logic'),
('Vertex Cloud'),
('Hazel Analytics'),
('Oak Consulting'),
('Crimson Partners'),
('Hazel Works'),
('Amber Labs'),
('Clear Studios'),
('Quartz Technologies'),
('Bold Logic'),
('Blue Studios'),
('Basalt Data'),
('Iron Software'),
('Quartz Consulting'),
('Silver Studios'),
('East Analytics'),
('Meadow Industries'),
('Copper Analytics'),
('North Industries'),
('Anchor Partners'),
('Ivory Networks'),
('Maple Digital'),
('Birch Ventures'),
('Slate Cloud'),
('Hazel Dynamics'),
('Birch Studios'),
('Stone Solutions'),
('Ridge Group'),
('Ridge Networks'),
('Cobalt Consulting'),
('Anchor Solutions'),
('Cedar Dynamics'),
('Lake Analytics'),
('Vale Solutions'),
('Stone Consulting'),
('Basalt Cloud');
UPDATE deals SET outcome = 'open' WHERE outcome IS NULL;

-- ------------------------------------------------------------
-- CONTACTS  (multi-threading signal)
--   won:  up to 6 candidates, keep ~75%  -> more contacts
--   lost: up to 4 candidates, keep ~45%  -> fewer contacts
--   open: up to 6 candidates, keep ~55%  -> full spread
-- ------------------------------------------------------------
INSERT INTO contacts (deal_id, name)
SELECT d.id, 'Contact ' || d.id || '-' || c
FROM deals d CROSS JOIN generate_series(1, 6) c
WHERE d.outcome = 'won' AND random() < 0.75;

INSERT INTO contacts (deal_id, name)
SELECT d.id, 'Contact ' || d.id || '-' || c
FROM deals d CROSS JOIN generate_series(1, 4) c
WHERE d.outcome = 'lost' AND random() < 0.45;

INSERT INTO contacts (deal_id, name)
SELECT d.id, 'Contact ' || d.id || '-' || c
FROM deals d CROSS JOIN generate_series(1, 6) c
WHERE d.outcome = 'open' AND random() < 0.55;

-- Guarantee every deal has at least one contact
INSERT INTO contacts (deal_id, name)
SELECT d.id, 'Contact ' || d.id || '-anchor'
FROM deals d
WHERE NOT EXISTS (SELECT 1 FROM contacts c WHERE c.deal_id = d.id);

-- ------------------------------------------------------------
-- ENGAGEMENT EVENTS  (recency signal)
--   won:  activity in the last 10 days   -> recent / active
--   lost: activity 20-45 days ago        -> gone quiet
--   open: activity spread across 0-40    -> full spread
-- ------------------------------------------------------------
INSERT INTO engagement_events (deal_id, contact_id, event_type, occurred_at)
SELECT c.deal_id, c.id,
    (ARRAY['email_open','link_click','doc_view'])[1 + floor(random()*3)],
    NOW() - ((random() * 10) || ' days')::interval
FROM contacts c JOIN deals d ON d.id = c.deal_id
CROSS JOIN generate_series(1, 4) e
WHERE d.outcome = 'won' AND random() < 0.7;

INSERT INTO engagement_events (deal_id, contact_id, event_type, occurred_at)
SELECT c.deal_id, c.id,
    (ARRAY['email_open','link_click','doc_view'])[1 + floor(random()*3)],
    NOW() - ((20 + random() * 25) || ' days')::interval
FROM contacts c JOIN deals d ON d.id = c.deal_id
CROSS JOIN generate_series(1, 4) e
WHERE d.outcome = 'lost' AND random() < 0.7;

INSERT INTO engagement_events (deal_id, contact_id, event_type, occurred_at)
SELECT c.deal_id, c.id,
    (ARRAY['email_open','link_click','doc_view'])[1 + floor(random()*3)],
    NOW() - ((random() * 40) || ' days')::interval
FROM contacts c JOIN deals d ON d.id = c.deal_id
CROSS JOIN generate_series(1, 4) e
WHERE d.outcome = 'open' AND random() < 0.7;
