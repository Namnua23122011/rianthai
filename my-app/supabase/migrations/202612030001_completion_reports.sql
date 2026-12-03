begin;

-- Owner-only reports. Questions count when a full chapter attempt is submitted.
create view public.learner_completions as
select 'pretest'::text as test_type, visitor_id as user_id, chapter_id,
       count(*) as attempts, min(created_at) as first_completed_at,
       max(created_at) as last_completed_at, max(score) as best_score, max(total) as total
from public.pretest_attempts group by visitor_id, chapter_id
union all
select 'test'::text, visitor_id, chapter_id, count(*), min(created_at),
       max(created_at), max(score), max(total)
from public.quiz_attempts group by visitor_id, chapter_id;

create view public.chapter_completion_counts as
with chapters(chapter_id) as (values ('thai-preservation'), ('thai-consonants'), ('thai-history')),
types(test_type) as (values ('pretest'), ('test'))
select t.test_type, c.chapter_id, count(l.user_id) as completed_users
from types t cross join chapters c
left join public.learner_completions l
  on l.test_type = t.test_type and l.chapter_id = c.chapter_id
group by t.test_type, c.chapter_id;

create view public.question_completion_counts as
with chapters(chapter_id, total) as (values ('thai-preservation', 8), ('thai-consonants', 7), ('thai-history', 10)),
types(test_type) as (values ('pretest'), ('test')),
answers as (
  select 'pretest'::text as test_type, visitor_id, chapter_id, answers from public.pretest_attempts
  union all
  select 'test'::text, visitor_id, chapter_id, answers from public.quiz_attempts
)
select t.test_type, c.chapter_id, q.question_number,
       count(distinct a.visitor_id) as completed_users
from types t cross join chapters c
cross join lateral generate_series(1, c.total) q(question_number)
left join answers a on a.test_type = t.test_type and a.chapter_id = c.chapter_id
  and a.answers[q.question_number] is not null
group by t.test_type, c.chapter_id, q.question_number;

-- Aggregates and user IDs are for the project owner, never browser clients.
revoke all on public.learner_completions, public.chapter_completion_counts,
  public.question_completion_counts from public, anon, authenticated;
grant select on public.learner_completions, public.chapter_completion_counts,
  public.question_completion_counts to service_role;

commit;
