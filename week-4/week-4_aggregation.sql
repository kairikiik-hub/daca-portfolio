
--1. cte - arvutan iga kliendi kogukulutus ja segmenteerin vip regular uus
with kliendi_kokkuvote as (
  select
  c.customer_id,
  c.first_name || ' ' || c.last_name as nimi,
  c.city,
  count(s.sale_id) as tellimuste_arv,
  sum(s.total_price) as kogukäive
  from customers c
  join sales s on c.customer_id = s.customer_id
  group by c.customer_id, c.first_name, c.last_name, c.city
)
select 
nimi,
city,
tellimuste_arv,
kogukäive,
case
when kogukäive > 1000 then 'vip' --valisin ise piiri
when kogukäive > 500 then 'regular' --valisin ise piiri
else 'uus'
end as segment
from kliendi_kokkuvote
order by kogukäive desc;
--2551 rida

--2. top 10 kliendid
select
c.customer_id,
c.first_name || ' ' || c.last_name as nimi,
count(distinct s.sale_id) as tellimuste_arv,
sum(s.total_price) as kogukäive
from sales s
join customers c on s.customer_id = c.customer_id
group by c.customer_id, c.first_name, c.last_name
having count(distinct s.sale_id) >= 2
order by kogukäive desc
limit 10;

--3. segmenteerin koonstatistika
with kliendi_kokkuvote as (
  select
  c.customer_id,
  c.first_name || ' ' || c.last_name as nimi,
  c.city,
  count(s.sale_id) as tellimuste_arv,
  sum(s.total_price) as kogukäive
  from customers c
  join sales s on c.customer_id = s.customer_id
  group by c.customer_id, c.first_name, c.last_name, c.city
),
kliendile_segment as(
  select 
customer_id,
nimi,
city,
tellimuste_arv,
kogukäive,
case
when kogukäive > 1000 then 'vip' --valisin ise piiri
when kogukäive > 500 then 'regular' --valisin ise piiri
else 'uus'
end as segment
from kliendi_kokkuvote
)
  select
  segment,
  count(customer_id) as klientide_arv,
  round(avg(kogukäive), 2) as keskmine_käive
  from kliendile_segment
  group by segment
  order by keskmine_käive desc;
  --vip 936, regular 786, uus 829
  -- kesk_käive: vip 1952,63; regular 739,53; uus 257,90

  --3.1. millistest linnadest kõige rohkem vip kliente?
  with kliendi_kokkuvote as (
  select
  c.customer_id,
  c.first_name || ' ' || c.last_name as nimi,
  c.city,
  count(s.sale_id) as tellimuste_arv,
  sum(s.total_price) as kogukäive
  from customers c
  join sales s on c.customer_id = s.customer_id
  group by c.customer_id, c.first_name, c.last_name, c.city
),
kliendile_segment as(
  select 
customer_id,
nimi,
city,
tellimuste_arv,
kogukäive,
case
when kogukäive > 1000 then 'vip' --valisin ise piiri
when kogukäive > 500 then 'regular' --valisin ise piiri
else 'uus'
end as segment
from kliendi_kokkuvote
)
  select
  city as linn,
  count(customer_id) as vip_klientide_arv
  from kliendile_segment
  where segment = 'uus'
  group by city
  order by vip_klientide_arv desc;
  --Tallinnas 366 vip

  --4. klientide järjestamine
  with kliendi_kokkuvote as (
  select
  c.customer_id,
  c.first_name || ' ' || c.last_name as nimi,
  c.city,
  count(s.sale_id) as tellimuste_arv,
  sum(s.total_price) as kogukäive
  from customers c
  join sales s on c.customer_id = s.customer_id
  group by c.customer_id, c.first_name, c.last_name, c.city
)
select 
nimi,
city,
tellimuste_arv,
kogukäive,
case
when kogukäive > 1000 then 'vip' --valisin ise piiri
when kogukäive > 500 then 'regular' --valisin ise piiri
else 'uus'
end as segment,
rank () over (
  partition by city
  order by kogukäive desc
) as koht_linnas
from kliendi_kokkuvote
order by kogukäive desc;

  

