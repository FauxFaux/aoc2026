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

-- select app('*9', 0);
-- select app('9', 5);
-- select app('/9', 50);
-- select app('5->2', 50);
-- select app('0->5', 50);
-- select app('oct', 173);
-- select app('bksp', 50);

set variable opl to regexp_split_to_array(regexp_replace($inp, '[[\]]', '', 'g'), ' ');
set variable ops to len($opl);

-- select $opl;

select sum(res) from (
select res, array_agg(prog) from (
select app($opl[c], app($opl[b], app($opl[a], 0))) res,
       [$opl[a], $opl[b], $opl[c]] prog
from range($ops+1) a, range($ops+1) b, range($ops+1) c
) group by res order by res
);
