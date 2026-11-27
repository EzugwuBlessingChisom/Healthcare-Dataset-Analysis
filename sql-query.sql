select * from [Cleaned Healthcare Dataset]
go

--How many admissions are there per medical condition, and which condition is most common?
select Medical_Condition,
count(*) as AdmissionCounts
from [Cleaned Healthcare Dataset]
where Medical_Condition is not null
group by Medical_Condition
order by AdmissionCounts desc

--What is the average and total billing amount per medical condition?
select Medical_Condition,
cast(avg(Billing_Amount) as decimal(18,2)) as AverageBilling,
cast(sum(Billing_Amount) as decimal(18,2)) as TotalBilling
from [Cleaned Healthcare Dataset]
where Medical_Condition is not null
group by Medical_Condition
order by TotalBilling desc

--What is the average length of stay per admission type (Emergency, Elective, Urgent)?
select Admission_Type,
ROUND(AVG(Length_of_stay),2) as avg_length_of_stay
from [Cleaned Healthcare Dataset]
group by Admission_Type
order by avg_length_of_stay

--Which insurance provider covers the highest total billing?
select Insurance_Provider,
sum(Billing_Amount) as Total_Billing
from [Cleaned Healthcare Dataset]
where Insurance_Provider is not null
group by Insurance_Provider

--Which 10 hospitals have the highest total billing?
select top 10 Hospital,
sum(Billing_Amount) as TotalBilling
from [Cleaned Healthcare Dataset]
where Hospital is not null
group by Hospital
order by TotalBilling desc
select * from [Cleaned Healthcare Dataset]

--How do admissions trend by year and month?
select year(Date_of_Admission) as AdmissionYear, month(Date_of_Admission) as AdmissionMonth, count(*) as AdmissionCount from [Cleaned Healthcare Dataset]
where Date_of_Admission is not null
group by year(Date_of_Admission), month(Date_of_Admission)
order by AdmissionYear, AdmissionMonth asc 

--What share of test results are Normal, Abnormal and Inconclusive per medical condition?
select Medical_Condition,
count(*) as TotalPatients,
cast(sum(case when Test_Results = 'Normal' then 1 else 0 end) *100.0 / count(*) as decimal (10,2)) as AbnormalPercentage,
cast(sum(case when Test_Results = 'Inconclusive' then 1 else 0 end) * 100.0 / 
count(*) as decimal (10,2)) as InconclusivePercentage
from [Cleaned Healthcare Dataset] where Medical_Condition is not null and Test_Results is not null
group by Medical_Condition
order by Medical_Condition

--Which age group has the highest average billing?
select top 1 Age_Group,
cast(avg(Billing_Amount) as decimal (10,2)) as AverageBilling
from [Cleaned Healthcare Dataset]
where Age_Group is not null 
group by Age_Group
order by AverageBilling desc