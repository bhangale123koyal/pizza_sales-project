use pizza_sale;

create table orders(
order_id int Not Null,
order_date date Not Null,
order_time time Not Null,
primary key(order_id));


create table order_details(
order_details_id int Not Null,
order_id int Not Null,
pizza_id text Not Null,
quantity int Not Null,
primary key(order_details_id));


-- Retrieve the total number of order placed.
Select count(order_id) as total_orders from orders;


-- Calculate the total revenue generated from pizza sales.
select 
round(sum(order_details.quantity * pizzas.price),2) as total_sales
from order_details join pizzas
on order_details.pizza_id = pizzas.pizza_id;


-- Identify the hightest priced pizza.
select pizza_types.name, pizzas.price
from pizza_types join pizzas
on pizza_types.pizza_type_id = pizzas.pizza_type_id
order by pizzas.price desc limit 1;


-- identify the most common pizza size ordered.
select pizzas.size, count(order_details.order_details_id) as order_count
from pizzas join order_details
on pizzas.pizza_id = order_details.pizza_id
group by pizzas.size
order by order_count desc;


-- List the top 5 most common ordered pizza types along with their quantities.

select pizzas.pizza_type_id, sum(order_details.quantity) as quantity
from pizzas join order_details
on pizzas.pizza_id = order_details.pizza_id
group by pizzas.pizza_type_id
order by quantity desc limit 5;


-- OR


select pizza_types.name,
sum(order_details.quantity) as quantity
from pizzas join pizza_types
on pizzas.pizza_type_id = pizza_types.pizza_type_id
join order_details
on pizzas.pizza_id = order_details.pizza_id
group by pizza_types.name
order by quantity desc limit 5;



-- Join the necessary tables to find the total quantity of each pizza category ordered.

select pizza_types.category, count(order_details.quantity) as total_quantity
from pizza_types join pizzas
on pizza_types.pizza_type_id = pizzas.pizza_type_id
inner join order_details
on pizzas.pizza_id = order_details.pizza_id
group by pizza_types.category;


-- determine the distribution of orders by hour of the day

select hour(order_time) as hour, count(order_id) as total_orders
from orders
group by hour
order by hour asc;


-- Join relevant tables to find the category-wise distribution of pizzas

select category, count(name) as total_pizzas
from pizza_types
group by category;


-- Group the orders by date and calculate the average number of pizzas ordered per day 

select avg(quantity) as average_number from 
(select orders.order_date, sum(order_details.quantity) as quantity
from orders join order_details
on orders.order_id = order_details.order_id
group by orders.order_date) as order_quantity;


-- Determine the top 3 most ordered pizza types based on revenue.

select pizza_types.name, sum(order_details.quantity * pizzas.price) as revenue
from pizza_types inner join pizzas
on pizzas.pizza_type_id = pizza_types.pizza_type_id
inner join order_details
on order_details.pizza_id = pizzas.pizza_id
group by pizza_types.name order by revenue desc limit 3;


-- Calculate the percentage contribution of each pizza type to total revenue.

select pizza_types.category,(SUM(order_details.quantity *pizzas.price)
/(select SUM(order_details.quantity * pizzas.price) as Total_sales
from order_details inner join pizzas
on pizzas.pizza_id=order_details.pizza_id)) * 100 as revenue_percentage
from pizza_types inner join pizzas
on pizzas.pizza_type_id= pizza_types.pizza_type_id inner join order_details
on order_details.pizza_id = pizzas.pizza_id
group by pizza_types.category order by revenue_percentage desc;


-- analyze the cumulative revenue generated over time

select date, 
sum(revenue) over (order by date) as cum_revenue
from(
select orders.date, sum(order_details.quantity *pizzas.price) as revenue
from order_details
inner join pizzas on order_details.pizza_id = pizzas.pizza_id
inner join orders on orders.order_id = order_details.order_id
group by orders.date
) as sales;



-- Determine the top 3 most ordered pizza types based on revenue for each pizza category.

select name, revenue from
 (select category, name, revenue, rank() over(partition by category order by revenue desc)as rn
 from 
(select pizza_types.category, pizza_types.name, 
sum(order_details.quantity * pizzas.price) as revenue
from pizza_types inner join pizzas
on pizzas.pizza_type_id = pizza_types.pizza_type_id
inner join order_details
on order_details.pizza_id = pizzas.pizza_id
group by pizza_types.category, pizza_types.name) as a) as b
where rn<=3 order by rn desc limit 3;