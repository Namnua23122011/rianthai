# Score database without a login screen

Configured in your existing Supabase project on 2026-11-25. The migration and anonymous-session setting are already applied. Database tests passed for all three answer keys, duplicate retries, answer validation, direct-write protection, and visitor isolation. An anonymous Auth session and its table access were also checked successfully. The steps below document how to reproduce the setup; start at step 5 to use it locally.

The app opens directly. When a learner finishes an exercise and clicks ดูผลคะแนน, it starts or reuses a Supabase anonymous session and submits their answers. No name, email, password, or login form is required. Supabase calculates the score and stores the attempt. Retrying a failed save uses the same attempt ID, so it cannot duplicate a result.

## Setup steps

1. Open your Supabase project: https://supabase.com/dashboard/project/thycwxsposoblcrdugcr
2. Under **SQL Editor → New query**, paste `supabase/migrations/202611250001_quiz_scores.sql` and click **Run** once. Do not rerun after the table is created. The old learning_accounts migration is not needed for scores.
3. Under **Authentication → Sign In / Providers**, enable **Allow anonymous sign-ins** and save. Leave row-level security enabled.
4. In `.env.local`, set `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY`. Your existing local values already point to this project. Never use a service-role/secret key in browser code.
5. In VS Code's terminal, run `npm install`, then `npm run dev`. Restart Vite after environment changes.
6. Complete and save all three chapters under **แบบทดสอบก่อนเรียน** first. Then open **แบบฝึกหัด**, finish a chapter, and click **ดูผลคะแนน**. Wait for **บันทึกคะแนนแล้ว**. If saving fails, click **ลองบันทึกอีกครั้ง** before leaving or restarting. Pending attempts are held in memory, not an offline queue.

## View scores

### User IDs and completion counts (added 2026-12-03)

Migration `202612030001_completion_reports.sql` is applied. Existing and future saved attempts automatically appear in three owner-only views. Open Supabase **Table Editor**, select schema **public**, then choose:

- `learner_completions`: anonymous `user_id`, chapter, test type, attempt count, first/latest completion, and best score.
- `chapter_completion_counts`: unique completed users per chapter and test type.
- `question_completion_counts`: unique completed users for each question number and test type, including zero counts.

`pretest` means before learning; `test` means regular exercises. Repeating the same chapter never increases its unique-user count. A question counts when the learner submits the full chapter successfully, regardless of correctness. Unfinished chapters are not counted. Existing submissions are included, including any previous QA submissions.

These reports use the existing `visitor_id` as `user_id`; no login or new personal information is collected. IDs represent browser identities, not verified people: shared browsers share an ID, and clearing browser data or using another browser creates another ID. Reports are accessible to project owners/service role only, not other learners.

For a report with Thai column labels, run in **SQL Editor**:

```sql
select test_type as "ประเภท", chapter_id as "บทเรียน",
       question_number as "ข้อ", completed_users as "จำนวนผู้ทำสำเร็จ"
from public.question_completion_counts
order by test_type, chapter_id, question_number;
```

Run `supabase/tests/completion_reports.sql` to verify unique counts, repeated attempts, question coverage, and report privacy. Test data is rolled back.

### Pretests (added 2026-12-02)

`202612020001_pretests.sql` is applied to the existing project. For a fresh project, apply the quiz-score migration first, then this pretest migration. Students complete the same three question sets (8, 7, and 10 questions) through **แบบทดสอบก่อนเรียน**. No correct-answer feedback is shown during pretests. Each chapter keeps its first submitted score only; retries cannot replace the baseline.

All three pretests must be successfully stored before the app opens slideshows, the matching game, or regular exercises. Any score, including zero, qualifies. Failed/loading status keeps activities locked and offers retry. Refreshing retrieves completion from Supabase for the same anonymous visitor. Lesson slides also require all three saved pretests. Old quiz scores do not exempt a visitor from pretests.

Open **Table Editor → pretest_attempts** for baseline scores; **quiz_attempts** stores regular exercise scores. The quiz submission function also enforces the pretest prerequisite on the server. The matching game runs entirely in the browser, so its gate is a UI learning sequence, not an anti-tampering security boundary.

Unsubmitted answers are in memory; changing chapters or leaving the page restarts that unfinished chapter. Clearing browser data creates a different anonymous visitor and requires pretests again. No names or logins are collected.

For per-chapter before/after comparison, run:

```sql
select p.visitor_id, p.chapter_id, p.score as pretest_score, p.total,
       max(q.score) as best_test_score, count(q.id) as test_attempts
from public.pretest_attempts p
left join public.quiz_attempts q
  on q.visitor_id = p.visitor_id and q.chapter_id = p.chapter_id
  and q.created_at >= p.created_at
group by p.visitor_id, p.chapter_id, p.score, p.total;
```

Run `supabase/tests/pretests.sql` for rollback-only checks of scoring, first-attempt preservation, invalid answers, server-side prerequisites, and visitor privacy.

In Supabase, open **Table Editor → quiz_attempts**. Each row contains `visitor_id`, `chapter_id`, `answers`, `score`, `total`, and `created_at`. IDs identify browser sessions, not named students. Chapter IDs: `thai-preservation` = chapter 1 (8 questions), `thai-consonants` = chapter 2 (7), `thai-history` = chapter 3 (10).

Run this in SQL Editor to see each visitor's best result per chapter:

```sql
select visitor_id, chapter_id, max(score) as best_score,
       max(total) as total, count(*) as attempts
from public.quiz_attempts
group by visitor_id, chapter_id
order by visitor_id, chapter_id;
```

Run this for completion counts and average percentages:

```sql
select chapter_id, count(*) as attempts,
       count(distinct visitor_id) as visitors,
       round(avg(100.0 * score / total), 1) as average_percent
from public.quiz_attempts
group by chapter_id;
```

## Limits and verification

Clearing browser data or using another browser creates a new visitor. The old scores remain in the database but cannot be linked back automatically. Multiple people using the same browser share one visitor ID. The app is for practice: learners can see answer keys and repeat attempts.

The database permits visitors to read only their own attempts. Clients cannot directly insert, update, or delete scores; the submission function calculates them. Supabase project owners can view all scores through the dashboard.

For public deployment, use HTTPS and configure Supabase CAPTCHA protection with a matching frontend challenge before enabling it. Supabase recommends CAPTCHA to reduce anonymous-account abuse; this local version does not include a CAPTCHA widget.

Run `supabase/tests/quiz_scores.sql` in SQL Editor to verify grading, retries, invalid answers, and visitor isolation. Test rows are rolled back. Run `npm run build` and the existing Node tests for the frontend.

Reference: https://supabase.com/docs/guides/auth/auth-anonymous
