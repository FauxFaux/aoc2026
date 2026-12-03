create or replace table lines as
select row_number() over () y, regexp_split_to_array(v, '') line
from (select regexp_split_to_table(trim(content), '\n') v
      from read_text('sql/d03.csv'));

create or replace table trees as
select x, y
from (select y, t.x x, t.u t
      from lines
               inner join (select generate_subscripts(line, 1) x, unnest(line) u) t on (y)) o
where t = '#'
order by x, y;

with recursive reo (n, c)
as (select 1, 0
    union all
    select n + 1 n,
           (select count(1)
            from trees o
            where exists (select 1 from trees i where i.x = o.x + n and i.y = o.y)
              and exists (select 1 from trees i where i.x = o.x + n and i.y = o.y + n)
              and exists (select 1 from trees i where i.x = o.x and i.y = o.y + n)) c
    from reo
    where n < 145
)
select sum(c)
from reo;

-- p2, much more sensible cross join
select sum(c) from (
select dx,dy,
       (select count(1)
        from trees o
        where exists (select 1 from trees i where i.x=o.x+dx and i.y=o.y+dy)
          and exists (select 1 from trees i where i.x=o.x+dx-dy and i.y=o.y+dy+dx)
          and exists (select 1 from trees i where i.x=o.x-dy and i.y=o.y+dx)) c
from range(0,145) dx
cross join range(1,145) dy
where c > 0
);


-- set variable dx=0;
-- set variable dy=4;
-- select x,y,
--        (exists (select 1 from trees i where i.x=o.x+$dx and i.y=o.y+$dy)
--            and exists (select 1 from trees i where i.x=o.x+$dx-$dy and i.y=o.y+$dy+$dx)
--            and exists (select 1 from trees i where i.x=o.x-$dy and i.y=o.y+$dx)
--            ) from trees o;
--
-- select count(1)
-- from trees o
-- where exists (select 1 from trees i where i.x = o.x + 4 and i.y = o.y)
--   and exists (select 1 from trees i where i.x = o.x + 4 and i.y = o.y + 4)
--   and exists (select 1 from trees i where i.x = o.x and i.y = o.y + 4);
