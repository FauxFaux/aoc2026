set variable seed to 'abcde';
-- 100000000000000+
set variable pstart to 100000000000000+60;
set variable plen to 8;

set variable seed to 'rhkgtncq';
set variable pstart to 100000000000000+1320;
set variable plen to 16;

set variable agg to (with recursive rec(step, agg)
as (
select 1, $seed
union all
select step+1, agg||reverse(substr(agg, step, step))
from rec
where len(agg) <= 200 + $plen + 5
) select agg from rec order by len(agg) desc limit 1);

create or replace macro chunk_float(n, seed) as (sqrt(1+8*(n-1-len(seed)))+1)/2;
create or replace macro chunk_start(n, seed) as floor(chunk_float(n, seed));
create or replace macro chunk_off(n, seed) as n - (len(seed) + (chunk_start(n, seed) - 1) * (chunk_start(n, seed)) / 2);
-- select n,
--        chunk_start(n, $seed) strt,
-- --        len($seed) + (chunk_start(n, $seed) - 1) * (chunk_start(n, $seed)) / 2 s,
-- --        n-s,
--        chunk_off(n, $seed) off
-- from range(3, 200) n;

select chunk_start(60, $seed);
-- 1-indexed position in chunk
select chunk_off(60, $seed);


create or replace macro loggo(start, seed) as 2*chunk_start(start, seed) - chunk_off(start, seed);

select string_agg(c, '') from (
select n, loggo(loggo(loggo(loggo($pstart+n, $seed), $seed), $seed), $seed) p, $agg[p::int] c from range($plen) n order by n
);

