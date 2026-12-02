create macro tonum(v) as
    case (v)
        when 'r' then 0
        when 'o' then 1
        when 'y' then 2
        when 'g' then 3
        when 'b' then 4
        when 'v' then 5
        end;

create or replace macro dist(v) as
    case
        when (v) <= 0 then 6 + (v)
        else v
        end;


create or replace table puzzle as
select row_number() over () id, tonum(v) v
from (select regexp_split_to_table(trim(content), '') v
      from read_text('sql/d02t.csv'));

select *
from puzzle;


select sum(d)
from (select lv, rv, dist(rv - lv) d
      from (select coalesce(l.v, 0) lv, r.v rv
            from puzzle l
                     right join puzzle r on (l.id = r.id - 1)
            order by coalesce(l.id, 0)));
