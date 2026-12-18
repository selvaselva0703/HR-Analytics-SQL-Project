use hr_analytics_db;
select * from attendance;
select* from departments; 
select* from employees;
select * from performance;

-- 1. What is the total number of employees currently registered in the organization?
select count(*) as total_number_of_employees
from employees;

-- 2. How many employees currently have an "Active" employment status?
select count(*) as total_number_of_employees
from employees
where employment_status = 'Active';

-- 3. What percentage of employees have left the company (resigned or terminated)?
select sum(case when employment_status in ('Resigned','Terminated') 
	then 1 else 0 end)*100.0/count(*) as Rate_percentage
from employees;

-- 4. What is the average salary across all employees?
select round(avg(salary),2) as Average_salary
from employees;

-- 5. What is the average salary in each department, and which department pays the most?
select d.department_name,round(avg(e.salary),2) as average_salary
from employees e join departments d on e.department_id = d.department_id
group by d.department_name
order by average_salary desc;

-- 6. What is the average salary across different job designations/roles?
select designation, round(avg(salary),2) as Avg_salary
from employees
group by  designation
order by Avg_salary desc;

-- 7.What is the average performance rating per employees?
select employee_id,round(avg(performance_rating),2) as Avg_performance_rating
from performance
group by employee_id
order by Avg_performance_rating desc; 

-- 8. Who are the employees with the highest performance ratings (top performers)?
select e.employee_id,e.employee_name,p.performance_rating
from employees e 
join performance p on e.employee_id = p.employee_id
order by p.performance_rating desc
limit 10 ;

-- 9. How is bonus amount distributed across employees?
select 
	case 
		when bonus <10000 then '0-10000'
		when bonus <20000 then '10000-20000'
        when bonus < 30000 then '20000-30000'
        when bonus <40000 then '30000-40000'
        else '50000' 
        end as bonus_range,
	count(*) as employee_count
    from performance
    group by bonus_range
    order by bonus_range;
    
    -- 10. How many employees work in each department?
    select d.department_name, count(e.employee_id) as num_employees
    from employees e
    join departments d on e.department_id = d.department_id
    group by d.department_name 
    order by num_employees desc;
    
-- 11. What is the Gender percentage in the company?
select gender , count(*) as Total_employees,
round(count(*)*100/(select count(*) from employees),2) as percentage 
from employees
group by gender;

-- 12. Which age group has the highest concentration of employees?
select 
	case
		when age between 18 and 25 then '18-25'
        when age between 26 and 35 then '26-35'
        when age between 36 and 45 then '36-45'
        when age between 46 and 55 then '46-55'
        else'55+'
        end as age_group,
count(*)as no_emp
from employees
group by age_group
order by  no_emp desc ;

-- 13.  On average, how long have employees been working at the company (based on hire date)
select round(avg(datediff(curdate(),hire_date)),2) as num_days_work
from employees;

-- 14 . How many new employees were hired each month (hiring trend)?
select date_format(hire_date,'%y-%m') as hire_month , count(*) as num_emp
from employees
group by hire_month
order by hire_month ;

-- 15 . What is the overall attendance rate of employees (Present days / Total days)?
select sum(case when status = 'Present' then 1 else 0 end)*100/count(*) as att_rate
from attendance;

-- 16. How much leave have employees taken/utilized?
select status, count(*) as num_of_leavs
from attendance 
where status = 'leave'
group by status ;

-- 17. What is the absenteeism rate relative to total working days?
select round(sum(case when status = 'Absent' then 1 else 0 end)*100/count(*),2) as absent_rate
from attendance;

-- 18.Which department offers the highest average salary?
select d.department_name,round(avg(e.salary),2) as avg_salary
from departments d
join employees e on d.department_id = e.department_id
group by d.department_name
order by avg_salary desc;

-- 19. Which designation/job role earns the highest average salary?
select designation, round(avg(salary),2) as avg_salary
from employees
group by designation
order by avg_salary desc;

-- 20. Which employees are eligible for promotion based on high performance ratings?
select employee_id,performance_rating,
case when performance_rating > 3 then 'Eligible'else 'Not Eligible'
end as performance 
from performance
having performance = 'Eligible';

-- 21. How are performance ratings distributed across the company 
select case when performance_rating < 2 then '1.00-1.99' 
 when performance_rating < 3 then '2.00-2.99' 
 when performance_rating < 4 then '3.00-3.99' 
else '5' end as rat_ran, count(*) as emp_cou
from performance
group by rat_ran
order by rat_ran;

-- 22. How has the employee headcount grown over time (year)?
select year(hire_date) as hire_year, count(*) as employee_hire
from employees
group by hire_year
order by employee_hire ;

-- 23. How many employees are based in each city?
select city , count(*) as num_employees
from employees
group by city
order by num_employees desc; 

-- 24. Which department has the highest attrition rate?
select d.department_name,
round(sum(case when employment_status in('Resigned','Terminated') then 1 else 0 
end)*100/count(*),2) as Attrition_rate
from departments d
join employees e on d.department_id = e.department_id
group by d.department_name
order by Attrition_rate desc;

-- 25.query that shows, for each department,department name,number of active employees,andaverage salary.
select d.department_name, e.employment_status,
count(*) as num_employees,round(avg(e.salary),2) as Avg_salary
from employees e 
join departments d on e.department_id = d.department_id
where e.employment_status = 'Active'
group by  d.department_name, e.employment_status;

-- 26. show only the departments whose average salary is higher than the overall company average salary.
select d.department_id,d.department_name, round(avg(e.salary),2) as dep_avg_salary
from employees e
left join departments d on e.department_id = d.department_id
where e.employment_status = 'Active'
group by d.department_id,d.department_name 
having avg(e.salary)>(select avg(salary)
from employees
where employment_status = 'Active');

-- 27. Find the employees who earn more than the average salary of their own department. Show the employee name, department name and salary.
-- Solution 1: correlated subquery
select d.department_name,e.employee_name,e.salary
from departments d 
left join employees e on d.department_id = e.department_id
where e.salary>(select avg(e2.salary) from employees e2 where e2.department_id = e.department_id);
-- Solution 2: CTE with a join
with dep_avg as (select department_id,avg(salary) as avg_salary
from employees
group by department_id
)
select e.employee_name,d.department_name,e.salary
from employees e
left join dep_avg da on da.department_id=e.department_id
left join departments d on d.department_id=e.department_id
where e.salary >da.avg_salary;

-- 28.Calculate the attendance percentage for each employee, meaning the percentage of days with status 'Present'.Then list the employees whose attendance is below 75%.
select employee_id,sum(case when status = 'Present' then 1 else 0 end)*100/count(*) as atten_per
from attendance
group by employee_id
having  atten_per <= 75;

-- 29. find the top 3 highest-paid employees in each department.
with ranked as (select e.employee_id,e.employee_name,e.department_id,e.salary,
dense_rank () over (partition by e.department_id order by e.salary desc) as rnk
from employees e) 
select d.department_name,r.employee_id,r.employee_name,r.salary,r.rnk
 from ranked r
 join departments d on r.department_id = d.department_id
 where rnk <=3;
 
 -- 30. employees with a performance rating above 4.0 in the latest review year but attendance below 80%. Show the name, department, rating, bonus and attendance percentage.
 with latest_year as (select max(review_year) as yr
 from performance
 ),
 attandance_summary as(select employee_id,
 sum(case when status = 'Present' then 1 else 0 end)*100/count(*) as att_per
 from attendance
 group by employee_id
 )
 select e.employee_id,e.employee_name,d.department_name,p.performance_rating,p.bonus,round(a.att_per,2) as atterdance_percentage 
 from performance p
 join latest_year ly on p.review_year = ly.yr
 join employees e on e.employee_id = p.employee_id 
 join departments d on d.department_id = e.department_id
 join attandance_summary a on a.employee_id = e.employee_id 
 where performance_rating > 4.0 and att_per <80 and employment_status = 'Active';
 
 -- 31. Finding the Nth Highest Value (e.g., 2nd Highest Salary)
-- Solution 1: correlated subquery
select max(salary) as second_highest_salary 
from employees
where salary<(select max(salary) from employees);
-- Solution 2: CTE with Dense_rank 
with rank_salary as (select employee_id,employee_name,salary,
dense_rank() over (order by salary desc) as ranks
from employees
)
select employee_id,employee_name,salary
from rank_salary
where ranks = 2;

-- 32. Department wise present ,absent,leave,workfromhome employees?
select  d.department_id,
		d.department_name,
		sum(case when a.status = 'Present' then 1 else 0 end) as Present_days,
		sum(case when a.status = 'Absent' then 1 else 0 end) as Absent_days,
		sum(case when a.status = 'Leave' then 1 else 0 end) as Leave_days,
		sum(case when a.status = 'Work From Home' then 1 else 0 end) as work_from_home_days
from departments d 
left join employees e 
	 on  d.department_id = e.department_id
left join attendance a 
	 on e.employee_id = a.employee_id
group by d.department_id,d.department_name
order by d.department_id ;
	
            
