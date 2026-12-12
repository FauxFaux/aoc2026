set variable inp to 'acc = acc + 48 if acc < 460
acc = 1538 - acc
acc = 2109 - acc if acc > 1055
acc = acc + 513
acc = acc + -8 if acc > 1554
acc = 3937 - acc
acc = 4773 - acc if acc > 2385
acc = acc + 1 if acc > 2380
acc = 4765 - acc if acc < 2382
acc = acc + -1 if acc < 2384
acc = 4769 - acc if acc < 2385
acc = acc + -359';

set variable inp to (select content from read_text('sql/d11.txt'));

create or replace table lines as select row_number() over () ln, line from (select regexp_split_to_table($inp, '\n') line);

create or replace table ops as select ln, line,
       regexp_split_to_array(line, ' ') arr,
       arr[4] op,
       (case op when '+' then arr[5] else arr[3] end)::long val,
       arr[8] as conop,
       arr[9]::long as conval,
from lines order by ln;

create or replace macro app(opr, acc)
    as if(case opr.conop
       when null then true
       when '<' then acc < opr.conval
       when '>' then acc > opr.conval
       else -696969696 end,
       case opr.op
       when '+' then opr.val + acc
       when '-' then opr.val - acc
       else -696969696 end,
       acc
       );

with recursive rec (rn, acc)
as (
select 0, 2026::long
union all
select rn+1,
       app(
        (select d from
              (select op, val, conop, conval
               from ops where ln=rn+1) d),
        acc)
from rec
where exists (select 1 from ops where ln=rn+1)
) select * from rec;
