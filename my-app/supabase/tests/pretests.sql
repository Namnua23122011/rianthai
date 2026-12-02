-- All synthetic users and attempts are rolled back.
begin;
insert into auth.users(id) values ('00000000-0000-4000-8000-000000001201'), ('00000000-0000-4000-8000-000000001202');
select set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000001201', true);
set local role authenticated;
do $$
declare r public.pretest_attempts; q public.quiz_attempts;
begin
  begin
    perform public.submit_quiz_attempt(gen_random_uuid(), 'thai-history', array[1,2,2,1,3,2,1,1,2,1]);
    raise exception 'Quiz was not locked';
  exception when insufficient_privilege then null; end;
  begin
    perform public.submit_pretest_attempt(gen_random_uuid(), 'thai-history', array[1]);
    raise exception 'Invalid answers accepted';
  exception when invalid_parameter_value then null; end;
  r := public.submit_pretest_attempt(gen_random_uuid(), 'thai-preservation', array[0,0,1,0,1,0,0,0]);
  assert r.score = 0 and r.total = 8, 'Zero-score baseline';
  r := public.submit_pretest_attempt(gen_random_uuid(), 'thai-preservation', array[1,2,0,3,0,1,2,3]);
  assert r.score = 0, 'Baseline must not be overwritten';
  assert (select count(*) from public.pretest_attempts) = 1, 'No duplicate baseline';
  r := public.submit_pretest_attempt(gen_random_uuid(), 'thai-consonants', array[1,0,2,1,1,3,1]);
  assert r.score = 7 and r.total = 7, 'Chapter two grading';
  begin
    perform public.submit_quiz_attempt(gen_random_uuid(), 'thai-history', array[1,2,2,1,3,2,1,1,2,1]);
    raise exception 'Two pretests unlocked quiz';
  exception when insufficient_privilege then null; end;
  r := public.submit_pretest_attempt(gen_random_uuid(), 'thai-history', array[1,2,2,1,3,2,1,1,2,1]);
  assert r.score = 10 and r.total = 10, 'Chapter three grading';
  q := public.submit_quiz_attempt(gen_random_uuid(), 'thai-history', array[1,2,2,1,3,2,1,1,2,1]);
  assert q.score = 10, 'Quiz unlock after all pretests';
  begin
    update public.pretest_attempts set score = total;
    raise exception 'Direct update allowed';
  exception when insufficient_privilege then null; end;
end $$;
reset role;
select set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000001202', true);
set local role authenticated;
do $$ begin
  assert (select count(*) from public.pretest_attempts) = 0, 'Visitor privacy';
  begin
    perform public.submit_quiz_attempt(gen_random_uuid(), 'thai-history', array[1,2,2,1,3,2,1,1,2,1]);
    raise exception 'Other visitor completion unlocked quiz';
  exception when insufficient_privilege then null; end;
end $$;
reset role;
rollback;
select 'PASS: pretest grading, first attempt preserved, validation, quiz gate, visitor isolation' as result;
