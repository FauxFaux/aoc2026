set variable seed to 'abcde';
set variable pstart to 60;
set variable plen to 8;

set variable seed to 'rhkgtncq';
set variable pstart to 1320;
set variable plen to 16;

with recursive rec(step, agg)
as (
select 1, $seed
union all
select step+1, agg||reverse(substr(agg, step, step))
from rec
where len(agg) <= $pstart + $plen + 5
) select substr(agg, $pstart, $plen) from rec;
