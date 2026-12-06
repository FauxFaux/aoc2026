set variable inp to '7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3';

set variable inp to (select content from read_text('sql/d06.csv'));

create or replace table lines as
    select regexp_split_to_table($inp, '\n') line;

create or replace table edges as
    select a::int a, b::int b from (
    select
        regexp_split_to_array(line, '-')[1] a,
        unnest(regexp_split_to_array(
                regexp_split_to_array(line, '-')[2], ',')
        ) b from lines);

create or replace table deges as
    select a,b from edges
union
    select b a, a b from edges;

create or replace table nodes as select a node from edges union select b node from edges;

-- create macro smallest(a, b) as case when a < b then a else b end;
-- create macro largest(a, b) as case when a > b then a else b end;
--
-- create or replace table edges as
--     select smallest(a,b) a, largest(a,b) b from raw_edges;

create or replace table connections as
select node,(select count(1) from edges where a=node or b=node) conns
from nodes order by 2 desc;

select node corner from connections where conns = 2;

with recursive rec (step, agg)
 as (select 0, [1650]
     union all
     select step + 1,
            (select array_distinct(array_concat(agg, array_agg(b)))
             from deges
             where list_contains(agg, a))
     from rec
     where step < 20)
select agg
from rec
order by step desc
limit 1;

create or replace table reachers as
select node corner,
(with recursive rec (step, agg)
 as (select 0, [corner]
     union all
     select step + 1,
            (select array_distinct(array_concat(agg, array_agg(b)))
             from deges
             where list_contains(agg, a))
     from rec
     where step < 40)
select agg
from rec
order by step desc
limit 1) reaches
from connections where conns = 2;

select * from reachers;

select list_intersect(list_intersect(list_intersect(fours[1], fours[2]), fours[3]), fours[4])
from (select array_agg(reaches) fours from reachers);

-- 1213 too low
