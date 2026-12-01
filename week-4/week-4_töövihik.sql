select sale_date,
total_price
from sales;
--10118 rida

-- koos group by (iga rea summa)---aga mul andis 21 rida, sest jättis sisse ka 2025 ja 2026 aasta need kuud, mis seal olid (summeeritult)
select
date_trunc ('month', sale_date) as kuu,
sum(total_price) as kogukäive
from sales
where sale_date >= '2024-01-01'
group by date_trunc ('month', sale_date)
order by kuu;

--Müüd kuude kaupa 2024 aastal - aga muutsin where rea ära, sest minu sales tabelis ka 2025 ja 2026 andmed
select
to_char(sale_date, 'YYYY-MM') as kuu,
count(*) as tellimusi,
sum(total_price) as käive,
round(avg(total_price), 2) as keskmine_tellimus
from sales
WHERE sale_date BETWEEN '2024-01-01' AND '2024-12-31'
group by to_char(sale_date, 'YYYY-MM')
order by kuu;

--müük linnade kaupa
select
c.city,
count(s.sale_id),
sum(s.total_price),
avg(s.total_price)
from sales s
inner join customers c on s.customer_id = c.customer_id
group by c.city
order by sum(total_price) desc;

select * from products;

-- group by äriküsimuse harjutus...toodete arv kategooriate kaupa
select
category as kategooriad,
count(*) as toodete_arv
from products
group by category
order by toodete_arv desc;

select * from products;

--where ainult 2024 tellimused
select
date_trunc('month', sale_date) as kuu,
sum(total_price) as käive
from sales
where sale_date >= '2024-01-01' --filtreerin enne grupeerimist
group by date_trunc('month', sale_date);
--21 rida

--HAVING ainult linnad, kus tellimusi rohkem kui 10
select
c.city as linn,
count(s.sale_id) as tellimusi,
sum(s.total_price) as kogukäive
from customers c
join sales s on c.customer_id = s.customer_id
where s.sale_date >= '2024-01-01' -- where filtreeri read enne grupeerimist
group by c.city
having count(s.sale_id) > 10 --having filtreerib pärast linnadeks grupeerimsit
order by kogukäive desc;
--12 rida

--kasuta having, kliendid kes on ostnud üle 500
select
c.customer_id,
c.first_name || ' ' || c.last_name AS nimi,
count(s.sale_id) as tellimuste_arv,
sum(s.total_price) as kogukäive
from customers c 
join sales s on c.customer_id = s.customer_id
group by c.customer_id, c.first_name, c.last_name
having sum (s.total_price) > 1000
order by kogukäive desc;
--1722 rida kui piir 500€, kui 1000€ siis 936 rida

--päring tartu poe varude erinevusest
select
p.category as kategooria, 
sum(s.quantity) as müüdud_kogus,
round(avg(p.retail_price), 2) as keskm_jaemüük,
count(distinct p.product_id) as tooteid
from sales s
join products p on s.product_id = p.product_id
group by p.category
having sum(quantity) > 10
order by keskm_jaemüük desc;
--kõige rohkem müüb meesteriided, kõrgeim kesmise hinnaga on jalanõud

select * from products;

--where ja having koos: 2024a Q1 tellimused, grupeerituna kuu kaupa, kus käive üle 5000€
select
count (sale_id),
date_trunc ('month', sale_date) as kuu,
sum(total_price)
from sales
where sale_date between '2024-01-01' AND '2024-03-31'
group by date_trunc ('month', sale_date)
having sum(total_price) > 5000
order by kuu;
--igas kuus Q1 oli käive üle 5000€

---CTE NÄIDE kuu käive ja kasv
with kuu_myyk as (
  select
  date_trunc('month', sale_date) as kuu,
  sum(total_price) as käive
  from sales
  where sale_date >= '2024-01-01'
  group by date_trunc ('month', sale_date)
)
select
kuu,
käive,
lag(käive) over (order by kuu) as eelmine_kuu,
käive - lag(käive) over (order by kuu) as kasv
from kuu_myyk
order by kuu;

--mitu cte koos
with kliendiinfo as (
  select customer_id, first_name ||  ' ' || last_name as nimi, city
  from customers 
),
kliendi_tellimused as (
  select
  customer_id,
  count(sale_id) as tellimusi,
  sum(total_price) as kogukäive
  from sales
  group by customer_id
)
select
k.nimi, k.city,
kt.tellimusi, kt.kogukäive,
case
when kt.kogukäive > 1000 then 'vip'
when kt.kogukäive > 500 then 'aktiivne'
else 'tavaline'
end as segment
from kliendiinfo k
join kliendi_tellimused kt on k.customer_id = kt.customer_id
order by kt.kogukäive desc;

--cte päring kuu käive ja kasv
with kuu_myyk as (
  select
  date_trunc('month', sale_date) as kuu,
  sum(total_price) as käive
  from sales
  where sale_date >= '2024-01-01'
  group by date_trunc ('month', sale_date)
)
select
kuu,
käive,
lag(käive) over (order by kuu) as eelmine_kuu,
käive - lag(käive) over (order by kuu) as kasv,
round (
  100.0 * (käive - lag(käive) over (order by kuu))
  /lag(käive) over (order by kuu), 1
) as kasv_protsent
from kuu_myyk
order by kuu;

--cte päring, mis segmenteerib kliendid vip/aktiivne/tavaline
with kliendi_kokkuvote as (
  select
  c.customer_id,
  c.first_name || ' ' || c.last_name as nimi,
  c.city,
  count(s.sale_id) as tellimuste_arv,
  sum(s.total_price) as kogukaive
  from customers c
  join sales s on c.customer_id = s.customer_id
  group by c.customer_id, c.first_name, c.last_name, c.city
)
select
nimi,
city,
tellimuste_arv,
kogukaive,
case
when kogukaive > 1000 then 'vip'
when kogukaive > 500 then 'aktiivne'
else 'tavaline'
end as segment
from kliendi_kokkuvote
order by kogukaive desc;

--lisaks sorteerin nüüd kliendid segmentide kaupa
WITH kliendi_kokkuvote AS (
    -- 1. CTE: arvutab iga kliendi kogukäibe
    SELECT
        c.customer_id,
        c.first_name || ' ' || c.last_name AS nimi,
        c.city,
        COUNT(s.sale_id) AS tellimuste_arv,
        SUM(s.total_price) AS kogukaive
    FROM customers c
    JOIN sales s ON c.customer_id = s.customer_id
    GROUP BY c.customer_id, c.first_name, c.last_name, c.city
),  -- <--- pane tähele koma siin!

kliendi_segmendid AS (
    -- 2. CTE: annab igale kliendile segmendi (sinu eelmine SELECT)
    SELECT
        nimi,
        city,
        tellimuste_arv,
        kogukaive,
        CASE
            WHEN kogukaive > 1000 THEN 'VIP'       
            WHEN kogukaive > 500 THEN 'Aktiivne'   
            ELSE 'Tavaline'
        END AS segment
    FROM kliendi_kokkuvote
)

-- Lõpp-päring: loeb kliendid segmendi kaupa kokku
SELECT
    segment,
    COUNT(*) AS klientide_arv
FROM kliendi_segmendid
GROUP BY segment
ORDER BY klientide_arv DESC;

--Leian iga kategooria TOP3 toodet müüdud koguse järgi
WITH myydud_tooted AS (
    SELECT
        p.category,
        p.product_name,
        SUM(s.quantity) AS myydud_kogus,
        ROW_NUMBER() OVER (
            PARTITION BY p.category
            ORDER BY SUM(s.quantity) DESC
        ) AS koht
    FROM products p
    JOIN sales s ON p.product_id = s.product_id
    GROUP BY p.category, p.product_name
)
SELECT
    category,
    product_name,
    myydud_kogus,
    koht
FROM myydud_tooted
WHERE koht <= 3
ORDER BY category, koht;

select * from products;

--top5 linna koos igakuise trendiga
with linna_myyk as (
  --cte 1 iga linna kogumüük
  select
  c.city as linn,
  count(distinct s.sale_id) as tellimusi,
  sum(s.total_price) as kogukaive,
  round(avg(s.total_price), 2) as keskmine_tellimus
  from customers c
  join sales s on c.customer_id = s.customer_id
  where sale_date >= '2024-01-01'
  group by c.city
  having count(distinct s.sale_id) > 5 --filtreerin välja väikesed linnad
),
linna_jarjestus as (
  --cte 2: lisan järjestuse
  select
  linn,
  tellimusi,
  kogukaive,
  keskmine_tellimus,
  round(kogukaive * 100/sum(kogukaive) over (), 2) as osakaal_protsentides,
  row_number() over (order by kogukaive desc) as koht
  from linna_myyk
),
--cte 3 kuu müük + andmestiku viimane kuu
kuu_myyk as (
select
c.city as linn,
date_trunc('month', s.sale_date) as kuu,
sum(s.total_price) as kuu_kaive,
max(date_trunc('month', s.sale_date)) over () as viimane_kuu
from customers c
join sales s on c.customer_id = s.customer_id
where s.sale_date >= '2024-01-01'
group by c.city, date_trunc('month', s.sale_date)
),
--cte 4: viimane kuu vs varasemate kuude keskmine
trendi_vordlus as (
select
linn,
coalesce(sum(case when kuu = viimane_kuu then kuu_kaive end), 0) as viimase_kuu_kaive,
round(avg(case when kuu < viimane_kuu then kuu_kaive end), 2) as varasemate_kuude_keskmine
from kuu_myyk
group by linn
)
select
j.koht,
j.linn,
j.tellimusi,
j.kogukaive,
j.keskmine_tellimus,
j.osakaal_protsentides,
t.viimase_kuu_kaive,
t.varasemate_kuude_keskmine,
round(t.viimase_kuu_kaive - t.varasemate_kuude_keskmine, 2) as muutus_eur
from linna_jarjestus j
left join trendi_vordlus t on j.linn = t.linn
where j.koht <=5
order by j.koht;

