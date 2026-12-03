-- Synthetic rows are rolled back; run as project owner in SQL Editor.
begin;
create temporary table before_counts as select * from public.question_completion_counts;
insert into auth.users(id) values ('00000000-0000-4000-8000-000000001301'), ('00000000-0000-4000-8000-000000001302');
insert into public.quiz_attempts(id, visitor_id, chapter_id, answers, score, total) values
(gen_random_uuid(), '00000000-0000-4000-8000-000000001301', 'thai-preservation', array[0,0,0,0,0,0,0,0], 2, 8),
(gen_random_uuid(), '00000000-0000-4000-8000-000000001301', 'thai-preservation', array[0,0,0,0,0,0,0,0], 2, 8),
(gen_random_uuid(), '00000000-0000-4000-8000-000000001302', 'thai-preservation', array[0,0,0,0,0,0,0,0], 2, 8);
do $$ begin
assert (select count(*) from public.question_completion_counts) = 50, 'All 25 questions in both test types';
assert not exists(select 1 from public.question_completion_counts a join before_counts b using(test_type, chapter_id, question_number) where a.completed_users <> b.completed_users + case when a.test_type = 'test' and a.chapter_id = 'thai-preservation' then 2 else 0 end), 'Unique users, not attempt count';
assert (select attempts from public.learner_completions where user_id = '00000000-0000-4000-8000-000000001301' and test_type = 'test') = 2, 'Attempts retained';
assert not has_table_privilege('anon', 'public.learner_completions', 'select'), 'No anonymous user list access';
assert not has_table_privilege('authenticated', 'public.learner_completions', 'select'), 'No learner user list access';
assert not has_table_privilege('authenticated', 'public.question_completion_counts', 'select'), 'Reports private';
end $$;
rollback;
select 'PASS: unique-user counts, repeat attempts, all questions, private reports' as result;
