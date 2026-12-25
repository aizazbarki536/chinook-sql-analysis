-- IT Hunar Data Analyst Internship - Week 3: Chinook music store analysis
-- Name: __M Aizaz__________________    Date: 25-12-2026__________
-- Database: Chinook SQLite (https://github.com/lerocha/chinook-database -> Releases -> Chinook_Sqlite.sqlite)
-- Open it in https://sqliteonline.com (File > Open DB) or DB Browser for SQLite.
-- Key tables: Customer, Invoice, InvoiceLine, Track, Album, Artist, Genre, Employee, MediaType, Playlist, PlaylistTrack
-- Joins you will need:
--   Invoice.CustomerId = Customer.CustomerId
--   InvoiceLine.InvoiceId = Invoice.InvoiceId
--   InvoiceLine.TrackId = Track.TrackId
--   Track.AlbumId = Album.AlbumId, Album.ArtistId = Artist.ArtistId, Track.GenreId = Genre.GenreId
--   Customer.SupportRepId = Employee.EmployeeId

-- Q1. Top 10 countries by total invoice revenue
-- (hint: GROUP BY Invoice.BillingCountry, SUM(Total))
 Select billingcountry ,sum(total) AS Revenue
FROM Invoice 
GROUP BY Billingcountry 
ORDER BY REVENUE DESC
LIMIT 10;


-- Q2. Top 5 customers by lifetime spend, with their country
select customer.firstname,
customer.lastname, customer.country,
sum(invoice.total)as spend from customer
join invoice on invoice.customerid=customer.customerid
group by customer.customerid
order by spend desc
limit 5;

-- Q3. Revenue by genre, highest first
-- (hint: revenue per line = UnitPrice * Quantity)
select genre.name,
sum(invoiceline.unitprice*invoiceline.quantity)as revenue
from genre
join track on track.genreid=genre.genreid
join invoiceline on invoiceline.trackid=track.trackid
group by genre.genreid
order by revenue desc;

-- Q4. Top 10 artists by number of tracks sold
select artist.name,
sum(invoiceline.quantity)as tracks_sold
from artist
join album on album.artistid=artist.artistid
join track on track.albumid=album.albumid
join invoiceline on invoiceline.trackid=track.trackid
group by artist.artistid
order by tracks_sold desc
limit 10;

-- Q5. Monthly revenue trend (year-month, total)
-- (hint: strftime('%Y-%m', InvoiceDate))
select strftime('%Y-%m',invoice.invoicedate)as month,
sum(invoice.total)as revenue
from invoice
group by month
order by month;

-- Q6. Each sales support agent's total sales from their customers
select employee.firstname,
employee.lastname,
sum(invoice.total)as total_sales
from employee
join customer on customer.supportrepid=employee.employeeid
join invoice on invoice.customerid=customer.customerid
employee.employeeid
order by total-sales desc;

-- Q7. Customers who have never bought a Rock track
-- (hint: NOT EXISTS or NOT IN with a subquery)
select firstname,lastname from customer
where not exists(
select 1 from invoice
join invoiceline on invoiceline
.invoiceid=invoice.invoiceid
join track on track.trackid=invoiceline.trackid
join genre on genre.genreid=track.genreid
where invoice.customerid=customer.customerid
and genre.name='Rock');

-- Q8. For each country, the top genre by revenue (CTE + RANK() OVER (PARTITION BY ...))

with revenue as (
select invoice.billingcountry,genre.name as genre,
sum(invoiceline.unitprice * invoiceline.quantity)as total_sales
from invoice
join invoiceline on invoiceline.invoiceid=invoice.invoiceid
join track on track.trackid=invoiceline.trackid
join genre on genre.genreid=track.genreid
group by invoice.billingcountry,genre.name),
ranked as (select *,rank()over (partition by billingcountry order by total_sales desc)as rnk
from revenue )
select billingcountry, genre,total_sales from ranked where rnk=1 order by billingcountry;