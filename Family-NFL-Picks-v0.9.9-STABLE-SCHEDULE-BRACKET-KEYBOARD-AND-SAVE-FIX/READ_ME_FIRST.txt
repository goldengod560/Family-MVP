Family NFL Picks v0.9.9 — combined website + Week 16 predictions patch
=======================================================================
This package REPLACES v0.9.7 and v0.9.8. You only need this newest package.

GITHUB:
1. Extract this ZIP.
2. Open folder GITHUB_UPLOAD_THESE_4_FILES.
3. In https://github.com/goldengod560/Family-MVP on main, use Add file > Upload files.
4. Upload app.js, index.html, service-worker.js, styles.css to the REPOSITORY ROOT
   (beside config.js), replacing existing files; commit changes.
5. DO NOT replace config.js. Its connection to the new Supabase project stays as-is.

SUPABASE (if you have NOT already run the v0.9.8 Week 16 patch):
1. Open SUPABASE_RUN_THIS_ONCE/V098_RUN_ONCE_IN_SUPABASE_WEEK16_PREDICTIONS.sql
2. Copy all into your existing Supabase Family NFL Picks project > SQL Editor > New.
3. Click Run and verify success. It only changes the predictions lock to Week 16
   and the server validation for the prediction brackets; it does NOT reset data.
4. If you already successfully ran this exact file in v0.9.8, do NOT run it again.

TEST AFTER DEPLOY:
- Hard refresh or use a private tab and confirm v0.9.9.
- On Picks press Schedule multiple times. Same kickoff-group games should keep
  the same positions (unless the NFL actually reschedules a kickoff).
- On phone tap a margin field: bottom nav hides during typing, then returns.
- Change a margin quickly, submit, reload, and confirm the latest pick remains.
- Predictions: six bracket dropdowns should save and remain after reload.

WHAT v0.9.9 ADDS OVER v0.9.8:
- Deterministic game order by kickoff, away team, home team, game ID on every
  snapshot load. Database responses with ties on kickoff no longer shuffle.
- Service worker asset versions are also corrected so cached v0.9.7 scripts cannot
  accidentally remain inside the v0.9.8/v0.9.9 cache.
- No SQL changes for the ordering fix.

NOTE: We cannot validate the full live Supabase scoring flow in this package.
Your standings, PINs, picks, and database connection are not edited by the
website files. Please check the next completed week for scoring correctness.
