# Deal Intent Signal
 
Learn what your winning deals actually *did*, then score your open pipeline against that pattern and hand reps a ranked call list. It answers one question for a sales team: of the deals in flight right now, which ones are behaving like past winners, and which are quietly dying.
 
Built and tested on a Postgres sandbox. This is a method demonstrated on synthetic data, not a deployment against a live CRM. The value is the approach and the honesty of the validation, not the dataset size.
 
## The idea
 
Most lead and deal scoring runs on stated intent (someone filled a form) or rep activity (how many emails the rep sent). Neither is the strongest signal. The strongest signal is what the *customer* does: how many people at the account engage, and whether they're still engaging or have gone quiet.
 
So instead of guessing which behaviors matter, this learns them from outcomes. Take every closed deal, won and lost, measure the behavior that preceded each, and let the data say which behaviors separate winners from losers. Then point that learned pattern at the open pipeline.
 
## The signals
 
Two customer-side behavioral signals, both read straight from standard CRM engagement data (email opens, link clicks, doc views logged against contacts and deals):
 
- **Multi-threading** — how many distinct contacts at the account actually engaged. Winners tend to have several stakeholders involved; losers are single-threaded.
- **Recency** — days since the last engagement. Live deals keep engaging; dying deals go quiet.
These two are illustrative of the method. A real build would test more signals (customer reply speed, email open speed, which content got engaged with) and keep the ones that actually separate outcomes. The point is the method for choosing signals, not this specific pair.
 
## What's in here
 
- `sql/01_seed.sql` — builds three CRM-style tables (deals, contacts, engagement_events, one row per event) and seeds synthetic won / lost / open deals. Won deals are shaped to multi-thread and stay active, lost to go quiet, open to vary across the full range. Which open deals score high is discovered by the query, not hand-assigned.
- `sql/02_validate_model.sql` — the honesty check. A train/test split: learn the pattern from half the closed deals, score the held-out half, and confirm it still separates won from lost on deals it never saw.
- `sql/03_score_pipeline.sql` — the rep-facing output. Learns from all closed deals, scores the open pipeline, and returns a ranked list with a plain-English action per deal.
Run the seed once, then either query.
 
## The method (why this is more than a scoring formula)
 
The weights are not hand-picked. That's the whole point. Each signal's weight is its **real separating power** — how many standard deviations apart the won and lost averages sit for that signal. A signal that cleanly splits winners from losers counts more; a weak one counts less. In this data, recency separates more strongly than multi-threading, so it carries more weight — and that ratio comes from the data, not from a guess.
 
And the model is validated honestly. Learning the pattern from the same deals you score just memorizes them, and looks perfect for the wrong reason. So `02_validate_model.sql` trains on one set of closed deals and tests on a held-out set. If the score still ranks won above lost on deals it never saw, the pattern is real rather than overfit.
 
## Example output (score the pipeline)
 
| company | contacts_engaged | days_quiet | intent_score | rep_action |
|---|---|---|---|---|
| Willow Labs | 6 | 1 | 4.65 | HOT - engage now |
| Ridge Logic | 4 | 3 | 2.32 | HOT - engage now |
| Cobalt Systems | 4 | 12 | 0.92 | Warm - keep working |
| Pine Data | 2 | 13 | -1.25 | Cooling - needs attention |
| South Consulting | 2 | 17 | -1.88 | Cold - deprioritize |
 
Each row shows the two signals, so a rep sees *why* a deal is hot: several stakeholders engaged, recent activity. A deal with strong multi-threading but stale activity lands in the middle — the score balances the two rather than letting one override.
 
## Honest scope
 
The synthetic data models a clean pattern on purpose, so the separation here is crisp. Real pipeline is messier: some won deals will look like losers and vice versa, and the buckets will have a real gray zone. The score thresholds (1.5 for HOT, etc.) are tuned to bucket this sandbox sensibly and would be re-tuned on real outcomes. None of that changes the method — it just makes a real deployment noisier than a demo.
 
Capturing the engagement events is standard CRM functionality (HubSpot, Salesforce), so the data this needs already exists in most B2B instances — the open question in practice is whether it's clean enough to trust, which is its own audit before any of this runs.

