create table d01 (id int); copy d01 from 'd01.csv';
select product(id) from (
  select id from (
    select distinct id, (select count(*) from d01 i where i.id=o.id) c
  from d01 o) t order by c asc limit 3
);
