select *
from customers;
select *
from revenue;
select*
from subscriptions;
 
 
 with customer_cohort as(
 select cc.customer_id,count(subscription_id) as Number_of_purchase,
 min(signup_date)as First_Purchase_Date,
date_format('%y-%m',min(signup_date)) as Cohort_month 
 from customers cc
 join revenue re
 on cc.customer_id=re.customer_id
 group by customer_id)
 select *
 from customer_cohort;
 

 select *,
 timestampdiff(month,signup_date,churn_date) as Month_of_engagement, 
 cc.monthly_fee*timestampdiff(month,signup_date,churn_date) as revenue
 from customers cc
 join revenue re
 on cc.customer_id=re.customer_id;
 
 
 
 select *,cc.customer_id,
 timestampdiff(month,signup_date,churn_date) as Month_of_engagement,
 cc.monthly_fee*timestampdiff(month,signup_date,churn_date) as revenue
 from customers cc
 join revenue re
 on cc.customer_id=re.customer_id
 where cc.customer_id=1020;
 
 
# to get the customer life time value 
 # firstly we are to get the Average Purchase Value
 
 create temporary table Avg_purchase_value
 with Avg_purchase_value as (
 select cc.customer_id, 
 sum(cc.monthly_fee*timestampdiff(month,signup_date,churn_date))/count(distinct subscription_id) as avg_purchase_value
 from customers cc
 join revenue re 
 on cc.customer_id=re.customer_id
 group by cc.customer_id
 ) select*
 from Avg_purchase_value;
 
 
 # secocdly getting the Average Purchase Frequency
 
 create temporary table Avg_purchase_frequency 
 with Avg_purchase_frequency as (
 select cc.customer_id,
 count(  re.month)  as active_months, 
 count(subscription_id) as total_transactions 
 from customers cc
 join revenue re
 on cc.customer_id=re.customer_id
 group by customer_id)
 select *
 from Avg_purchase_frequency;
 
 
 #thirdly calculating the Average customer value 
 
 create temporary table Avg_customer_value_per_month
 with Avg_customer_value as (
 select 
 apv.customer_id,
 apv.avg_purchase_value*
 (apf.total_transactions/apf.active_months) as Avg_customer_value_per_month
 from 
 Avg_purchase_value apv
 join 
 Avg_purchase_frequency apf
 on apv.customer_id=apf.customer_id)
 select *
 from Avg_customer_value;
 
 
 # Average customer Lifespan
create temporary table Avg_customer_lifespan 
 with avg_customer_lifespan as (
 select avg(customer_id),
 (timestampdiff(month,min(signup_date),max(signup_date)))/30 as avg_months_lifespan
 from customers
)
select*
 from Avg_customer_lifespan;
 
 
 # to get the customer lifetime value
 # i need the GROSS MARGIN
 
 select
 
 ((sum(cc.monthly_fee*timestampdiff(month,signup_date,churn_date)) -sum(acquisition_cost))/
 sum(cc.monthly_fee*timestampdiff(month,signup_date,churn_date)))*100 as Gross_margin
 from customers cc
 join revenue re
 on cc.customer_id=re.customer_id
 ;
 
 
 # gotten the Gross Margin 
  with Avg_customer_value as (
 select 
 apv.customer_id,
 apv.avg_purchase_value*
 (apf.total_transactions/apf.active_months) as Avg_customer_value_per_month
 from 
 Avg_purchase_value apv
 join 
 Avg_purchase_frequency apf
 on apv.customer_id=apf.customer_id),
 
 avg_customer_lifespan as (
 select 
 avg(customer_id),
 (timestampdiff(month,min(signup_date),max(signup_date)))/30 as avg_months_lifespan
 from customers
 
)
select
Avg_customer_value_per_month*avg_months_lifespan*0.943326 as Customer_life_time_value
 from Avg_customer_value
 join avg_customer_lifespan
 on Avg_customer_value.customer_id = avg_customer_lifespan .customer_id
 ;











 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 



