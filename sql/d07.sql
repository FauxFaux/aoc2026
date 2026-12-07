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
        when map_contains(know, fact[1])
            then map([fact[6]], [[
            -- why is this cast necessary?
            know[fact[1]][1]::int-(fact[3]::int),
            know[fact[1]][2]::int-(fact[4]::int),
            ]])
        else map()
        end
    when fact[3] == 'between' then case
        -- ? between 4 and 6
        when map_contains(know, fact[4]) and map_contains(know, fact[6])
        then map([fact[1]], [[
            (know[fact[4]][1]::int+know[fact[6]][1]::int)//2,
            (know[fact[4]][2]::int+know[fact[6]][2]::int)//2,
            ]])
        -- 1 between ? and 6
        when map_contains(know, fact[1]) and map_contains(know, fact[6])
        then map([fact[4]], [[
            2*(know[fact[1]][1]::int) - know[fact[6]][1]::int,
            2*(know[fact[1]][2]::int) - know[fact[6]][2]::int,
            ]])
        -- 1 between 4 and ?
        when map_contains(know, fact[1]) and map_contains(know, fact[4])
        then map([fact[6]], [[
            2*(know[fact[4]][1]::int) - know[fact[1]][1]::int,
            2*(know[fact[4]][2]::int) - know[fact[1]][2]::int,
            ]])
        else map()
        end
    else map(['error'], [[0, 0]])
end;

select app(['A','is','at','10606','13707'], map());
select app(['B','is','+10','-20','from', 'A'], map(['A'],[[5, 6]]));
select app(['B','is','+10','-20','from', 'A'], map(['B'],[[5, 6]]))['A'];
select app(['C','is','between', 'A', 'and', 'B'], map(['A', 'B'],[[4, 6], [8, 10]]));
select app(['C','is','between', 'A', 'and', 'F'], map(['A', 'B'],[[4, 6], [8, 10]]));
select app(['C','is','between', 'A', 'and', 'F'], map(['C', 'F'],[[4, 6], [4, 10]]))['A'];

-- select map_concat(null, map(['A'],[[5, 6]]))

set variable locs to (with recursive rec(know)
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
select know from rec order by len(map_keys(know)) desc limit 1);
-- select know['SHOVEL'] from rec where know['SHOVEL'] is not null limit 1;
select $locs['X'];

create or replace table coords as
    select p[1] x, p[2] y
   from unnest(map_values($locs)) p;

select min(x), max(x), min(y), max(y)
from coords;

select count(*) from coords;

select * from (
select *,
       (select count(*)
        from coords r
        where sqrt((r.x - l.x) ^ 2 + (r.y - l.y) ^ 2) < 20) neigh
               from coords l) order by neigh desc;

copy
    (select '<svg viewBox="9600 9200 11000 11000" xmlns="http://www.w3.org/2000/svg">'
     union all
     select '<circle cx="' || p[1] || '" cy="' || p[2] || '" r="1" fill="black" stroke="none" />'
     from unnest(map_values($locs)) p
    union all
    select '</svg>'
    ) to 'd07.svg' (header false, quote '', delimiter '');
