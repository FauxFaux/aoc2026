set variable inp to 'A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B';

set variable inp to (select content from read_text('sql/d07.csv'));

create or replace table facts as
select regexp_split_to_array(line, '[ ,]') fact
from (select regexp_split_to_table($inp, '\n') line);

create or replace macro app(fact, know) as case
    when fact[3] == 'at' then map([fact[1]], [[fact[4]::int, fact[5]::int]])
    when fact[5] == 'from' then case
        when map_contains(know, fact[6])
            then map([fact[1]], [[
                -- why is this cast necessary?
                know[fact[6]][1]::int+(fact[3]::int),
                know[fact[6]][2]::int+(fact[4]::int),
            ]])
            else map()
        end
    when fact[3] == 'between' then case
        when map_contains(know, fact[4]) and map_contains(know, fact[6])
        then map([fact[1]], [[
            (know[fact[4]][1]::int+know[fact[6]][1]::int)//2,
            (know[fact[4]][2]::int+know[fact[6]][2]::int)//2,
            ]])
        else map()
        end
    else map(['error'], [[0, 0]])
end;

select app(['A','is','at','10606','13707'], map());
select app(['B','is','+10','-20','from', 'A'], map(['A'],[[5, 6]]));
select app(['C','is','between','A', 'and', 'B'], map(['A', 'B'],[[4, 6], [8, 10]]));
select app(['C','is','between','A', 'and', 'F'], map(['A', 'B'],[[4, 6], [8, 10]]));

-- select map_concat(null, map(['A'],[[5, 6]]))

with recursive rec(know)
as (
    select map(['typing trick'], [[0,0]])
    union all
    select list_reduce(
       list_distinct(list_apply(
               (select array_agg(fact) from facts),
               lambda fax: app(fax, know))),
    lambda x, y: map_concat(x, y)) as next
    from rec
    where len(map_keys(next)) > len(map_keys(know))
    )
select know['SHOVEL'] from rec where know['SHOVEL'] is not null limit 1;
