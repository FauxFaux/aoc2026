-- set variable inp to '[9] [*9] [/2] [1->9] [oct] [bksp]';
set variable inp to '[oct] [1->9] [9] [/3] [0->5] [*9] [bksp] [*7] [4]';

create or replace macro app(op, inp) as case
    when op is null then inp
    when len(op) == 1 then (inp*10)+(op::int)
    when op[1] == '*' then (inp)*(op[2]::int)
    when op[1] == '/' then floor((inp)/(op[2]::int))::int
    when op[2] == '-' then replace(inp::text, op[1], op[4])::int
    when op == 'oct' then printf('%o', inp)::int
    when op == 'bksp' then floor(inp/10)::int
    else -69696
end;

create or replace macro appc(op, inp) as case
    when app(op, inp) > 9999 then inp
    else app(op, inp)
end;

-- select app('*9', 0);
-- select app('9', 5);
-- select app('/9', 50);
-- select app('5->2', 50);
-- select app('0->5', 50);
-- select app('oct', 173);
-- select app('bksp', 50);


select appc('*2', 8096);

set variable opl to regexp_split_to_array(regexp_replace($inp, '[[\]]', '', 'g'), ' ');
set variable opc to len($opl);

-- select $opl;

select sum(res) from (
select res, array_agg(prog) from (
select app($opl[c], app($opl[b], app($opl[a], 0))) res,
       [$opl[a], $opl[b], $opl[c]] prog
from range($opc +1) a,range($opc +1) b,range($opc +1) c
) group by res order by res
);

-- code generation solution(?)
-- with recursive rec (v)
-- as
-- (select 0
--  union all
--  select * from (
--     select appc('1', v) next from rec
-- union all
--     select appc('*2', v) next from rec
-- ) where not exists (select 1 from rec where next=v)) select *
-- from rec;

-- how recursive should work, instead of how it actually works
-- with recursive rec (v)
-- as
-- (select 0 v
--  union all
--  select * from (select unnest(list_apply($opl, lambda o: appc(o, v))) next from rec)
--  where not exists (select 1 from rec where next=v)
-- )
-- select *
-- from rec limit 100;

with recursive rec (v)
as
(select [0]::int[] v
 union all
 select
    list_distinct(flatten(list_apply(
      v,
      lambda e: list_apply(
        $opl,
        lambda o: appc(o, e)))))
    next
    from rec
    where len(next) > len(v)
)
select max(list_sum(v))
from rec;
