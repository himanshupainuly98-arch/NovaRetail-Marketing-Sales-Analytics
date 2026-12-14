use `novaretail_analytics`;
-- lead-to-customer performance.
select channel, unique_customerss, 
 orders, total_revenue,
 round(total_revenue/orders,2) as avg_order_value
 from
 (with first_lead as (
 select ca.campaign_id,ca.channel,c.customer_id,row_number()
 over (partition by c.customer_id order by l.lead_date ) as rn
 from customers as c
 join leads_staging as l on c.customer_id = l.customer_id
 join campaigns as ca on  l.campaign_id = ca.campaign_id
   ),
 revenue as (
 select c.customer_id,count(distinct o.order_id) as total_orders,
 round(sum(oi.quantity*oi.unit_price_inr *(1-oi.discount_pct)),2) as revenue
 from customers as c
 join orders as o on c.customer_id = o.customer_id
 join order_items as oi on o.order_id = oi.order_id
 where o.order_status in ('Completed')
 group by c.customer_id)
 select  f.channel,count(distinct f.customer_id) as unique_customerss,
 sum(r.total_orders) orders,sum(r.revenue) as total_revenue
 from first_lead as f
 inner join revenue as r on f.customer_id = r.customer_id
 where rn = 1
  group by f.channel
  ) rr
  order by avg_order_value desc
;

-- Which marketing channel is the most cost-efficient for generating leads
  
  select  channel,sum(money_spend) as total_spend,
 sum(total_leads) as total_leads,
 sum(converted_leads)as total_converted_leads,
  round(sum(money_spend)/sum(total_leads),2) as Cost_per_lead, 
 round(sum(converted_leads)/sum(total_leads)*100,2) as Conversion_Rate
from
(with campaign_spending as (
select c.campaign_id,c.campaign_name,c.channel,sum(a.spend_inr) as money_spend
from campaigns as c
left join ad_spend as a on c.campaign_id = a.campaign_id
group by c.campaign_id,c.campaign_name,c.channel),
campaign_leads as 
(select c.campaign_id,c.campaign_name,c.channel,count(lead_id) as total_leads,
sum(
case 
when lead_status in ('Converted') then 1 else 0
end) as converted_leads 
from campaigns as c
left join leads_staging as l on c.campaign_id = l.campaign_id
group by  c.campaign_id,c.campaign_name,c.channel
)
 select cp.campaign_id,cp.campaign_name,cp.channel,cp.money_spend,
 cl.total_leads,cl.converted_leads,
 round(cp.money_spend/nullif(cl.total_leads,0),2) as cost_per_lead,
 round(cl.converted_leads/nullif(cl.total_leads,0)*100,2) as conversion_rate
 from campaign_spending as cp
left join campaign_leads as cl on cp.campaign_id = cl.campaign_id
 ) ctc
 group by channel ;
 
-- Which channel generates the highest return relative to the money we spend

select*from ad_spend;
select*from campaigns;
select*from customers;
select*from leads_staging;
select*from orders;
select*from order_items;

 
with mrkting_spend as (
select c.channel,
sum(a.spend_inr) as marketing_spend
from campaigns as c
join ad_spend as a on c.campaign_id = a.campaign_id
group by c.channel
),
 first_lead as (
 select ca.campaign_id,ca.channel,c.customer_id,row_number()
 over (partition by c.customer_id order by l.lead_date ) as rn
 from customers as c
 join leads_staging as l on c.customer_id = l.customer_id
 join campaigns as ca on  l.campaign_id = ca.campaign_id
   ),
 revenue as (
 select c.customer_id,count(distinct o.order_id) as total_orders,
 sum(oi.quantity*oi.unit_price_inr *(1-oi.discount_pct)) as revenue
 from customers as c
 join orders as o on c.customer_id = o.customer_id
 join order_items as oi on o.order_id = oi.order_id
 where o.order_status in ('Completed')
 group by c.customer_id),
 revenue_by_channel as (
 select  f.channel,count(distinct f.customer_id) as unique_customerss,
 sum(r.total_orders) orders,sum(r.revenue) as total_revenue
 from first_lead as f
 inner join revenue as r on f.customer_id = r.customer_id
 where rn = 1
group by f.channel)

select m.channel, m.marketing_spend, r.unique_customerss, r.orders, r.total_revenue,
round(r.total_revenue/m.marketing_spend,2) as return_on_ad_spend,
round(m.marketing_spend/r.unique_customerss,2) as cost_per_customer,
r.total_revenue - m.marketing_spend as Revenue_minus_spend
from mrkting_spend as m
join  revenue_by_channel as r on m.channel = r.channel
;

