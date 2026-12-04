create or replace table lines as
select row_number() over () ln, regexp_split_to_array(v, '') line
from (select regexp_split_to_table(trim(content), '\n') v
      from read_text('sql/d04.csv'));

-- p2
create or replace table lines as
select 1 ln, regexp_split_to_array(regexp_replace((select content from read_text('sql/d04.csv')), '\n', '', 'g'), '') line;

set variable p to regexp_split_to_array('rgbrgbrgbr', '');
-- set variable p to ['?','r','v'];
set variable p to ['o','?','?','v','?','?','?','y'];
set variable o to 3;
select array_agg(array_filter(a, lambda x: x != '?')) from (
select (i-1)%$o g,array_agg(distinct v) a
from (
select generate_subscripts($p, 1) i, unnest($p) v
)
  group by 1
  order by g
);


create or replace table cands as
select ln,md,
(
select array_agg(array_filter(a, lambda x: x != '?')) from (
select (i-1)%md g,array_agg(distinct v) a
from (
select generate_subscripts(line, 1) i, unnest(line) v
)
  group by 1
  order by g
)
) cand
from lines, range(1,2000) md;

select sum(mins) from (
select ln,min(md) mins
from cands
where list_bool_and(array_apply(cand,lambda x: array_length(x) <= 1))
group by ln);

