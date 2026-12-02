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

-- 1
select sum(d)
from (select lv, rv, dist(rv - lv) d
      from (select coalesce(l.v, 0) lv, r.v rv
            from puzzle l
                     right join puzzle r on (l.id = r.id - 1)
            order by coalesce(l.id, 0)));

-- 2
create or replace table rpath as
with recursive reo (seq, path)
                   as (
        select 0 as seq, array[]::bigint[] as path
        union all
        select
            r.seq+1,
            [(
            select id
            from puzzle p
            where not array_contains(path, id)
            order by dist(p.v - coalesce((
                select v
                from puzzle
                where id=path[1]
            ),0)) desc
            limit 1)] || path,
        from reo r
        where r.seq < (select count(*) from puzzle)
    )
-- select * from reo;
select path from reo where seq = (select count(*) from puzzle);

create or replace table opted as
    select row_number() over (order by seq desc) id, v
  from (select
            generate_subscripts(path, 1) seq,
            unnest(path) AS id from rpath) t
      inner join puzzle using(id)
  order by seq desc;

select sum(d)
from (select lv, rv, dist(rv - lv) d
      from (select coalesce(l.v, 0) lv, r.v rv
            from opted l
                     right join opted r on (l.id = r.id - 1)
            order by coalesce(l.id, 0)));









-- -----------------

with recursive reo (seq, id, v)
as (
    select 0 as seq, 0 as id, 0 as v
    union all
    select r.seq+1,
           (select id from puzzle p where p.id not in (select r.id from reo r) limit 1),
           v
    from reo r
    where r.seq <= (select count(*) from puzzle)
    )
select * from reo;

with recursive reo (seq, id, v)
                   as (
        select 0 as seq, 0 as id, 0 as v
        union all
        select seq+1, 0, 0 from reo where seq < 10
    )
select * from reo;

select coalesce((select v from puzzle where id=null), 0)
