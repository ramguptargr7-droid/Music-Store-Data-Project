/* Q1: Who is the senior most employee based on job title? */

select top 1* --title, last_name, first_name 
from employee
order by levels desc

/* Q2: Which countries have the most Invoices? */

select count (*) as Total, billing_country
from invoice
group by billing_country
order by total desc

/* Q3: What are top 3 values of total invoice? */
select top 3*, 'total' 
from invoice
Order by total desc

/* Q4: Which city has the best customers? We would like to throw a promotional Music Festival in the city we made the most money. 
Write a query that returns one city that has the highest sum of invoice totals. 
Return both the city name & sum of all invoice totals */

select sum(total) as invoice_total, billing_city
from invoice
Group by billing_city
order by invoice_total desc

/* Q5: Who is the best customer? The customer who has spent the most money will be 
declared the best customer. Write a query that returns the person who has spent the 
most money */

Select top 3 c.customer_id,
sum (invoice.total) as total 
from customer as c
join invoice on c.customer_id = invoice.customer_id
Group by c.customer_id
order by total desc

/* Q6: Write a query to return the email, first name, last name, & Genre of all Rock Music 
listeners. Return your list ordered alphabetically by email starting with A */

select Distinct email, first_name, last_name /* Distinct for remove duplictes value */
from customer as c
join invoice on c.customer_id = invoice.customer_id
join invoice_line on invoice.invoice_id = invoice_line.invoice_id
where track_id in (
select track_id from track
join genre on track.genre_id = genre.genre_id
where genre.name = 'rock'
)
order by email;

/* Q7: Let's invite the artists who have written the most rock music in our dataset. Write a 
query that returns the Artist name and total track count of the top 10 rock bands*/

select distinct top 10 email, first_name, last_name, genre.name
from customer
join invoice on invoice.customer_id = customer.customer_id
join invoice_line on invoice_line.invoice_id = invoice.invoice_id
join track on track.track_id = invoice_line.track_id
join genre on genre.genre_id = track.genre_id
where genre.name = 'Rock'
order by email

/* Q8: Return all the track names that have a song length longer than the average song length. 
Return the Name and Milliseconds for each track. Order by the song length with the 
longest songs listed first*/

select name, milliseconds
from track 
where milliseconds > (
	select avg (milliseconds) as avg_track_length
	from track)
order by milliseconds desc

/* Q9: Find how much amount spent by each customer on artists? 
Write a query to return customer name, artist name and total spent */

/* steps to solve: First, find which artist has earned the most according to the Invoice_line. now use this artist to find
which customer spent the most on this artist. For this query, i will need to use the invoice, invoice_line, track, customer, 
album and artist table. 
Note - this one is tricky as the total_spent in the invoice table might not be on a single product, so i need to use the invoice_line table
to find out how many of each product was purchsed and then multiply this by the unit price for each artist. */

with best_selling_artist as ( 
	select top 1 artist.artist_id, artist.name as artist_name, 
	sum (invoice_line.unit_price * invoice_line.quantity) as total_sales
	from invoice_line
	join track on track.track_id = invoice_line.track_id
	join album on album.album_id = track.album_id
	join artist on artist.artist_id = album.artist_id
	group by artist.artist_id, artist.name
	order by total_sales desc
)
select top 10 c.customer_id, c.first_name, c.last_name, bsa.artist_name,
sum (il.unit_price * il.quantity) as total_spent 
from invoice i 
join customer c on c.customer_id = i.customer_id
join invoice_line il on il.invoice_id = i.invoice_id 
join track t on t.track_id = il.track_id
join album alb on alb.album_id = t.album_id 
join best_selling_artist bsa on bsa.artist_id = alb.artist_id
group by c.customer_id, c.first_name, c.last_name, bsa.artist_name
order by total_spent desc				

/* Q10: We want to find out the most popular music Genre for each country. 
We determine the most popular genre as the genre with the highest amount of purchases.
Write a query that returns each country along with the top Genre. 
For countries where the maximum number of purchases is shared return all Genres */

/* Steps to Solve:  There are two parts in question- first most popular music genre and second need data at country level. */

with popular_genre as (
	select customer.country, genre.name, genre.genre_id, count (invoice_line.quantity) as purchase,
	row_number() over (partition by customer.country order by count (invoice_line.quantity) desc) as RowNo --used for find top 1 in category wise
	from invoice_line 
	join invoice  on invoice.invoice_id   = invoice_line.invoice_id 
	join customer on customer.customer_id = invoice.customer_id 
	join track    on track.track_id       = invoice_line.track_id 
	join genre    on genre.genre_id       = track.genre_id 
	group by customer.country, genre.name, genre.genre_id
)
select *
from popular_genre 
where RowNo = 1
order by country;

/* Q11: Write a query that determines the customer that has spent the most on music for each country. 
Write a query that returns the country along with the top customer and how much they spent. 
For countries where the top amount spent is shared, provide all customers who spent this amount */

/* Steps to Solve:  Similar to the above question. There are two parts in question- 
first find the most spent on music for each country and second filter the data for respective customers. */

with customter_with_country as (
		select customer.customer_id,first_name,last_name,billing_country,sum(total) as total_spending,
	    row_number () over (partition by billing_country 
		order by sum(total) desc) as RowNo 
		from invoice
		join customer on customer.customer_id = invoice.customer_id
		group by customer.customer_id,first_name,last_name,billing_country
)
select * 
from customter_with_country 
where RowNo = 1
order by total_spending asc