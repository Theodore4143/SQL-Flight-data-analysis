use [SQL Case Studies]
select * from airlines
--Q1 Find the busiest airport by the number of flight takes off.
select top 1 a.name,count(*) as flighttakeoffcount from flights f
INNER JOIN airports a
on f.origin = a.airportid
group by a.name
order by flighttakeoffcount desc

--Q2 Total number of tickets sold per airline
select a.name,count(*) as ticketsold from flights f
inner join tickets t
on f.flightid = t.flightid
inner join airlines a
on f.airlineid = a.airlineid
group by a.name
order by ticketsold desc

--Q3 Lists all flights operated by 'Indigo' with airport names(Origin and destination)
select fl.FlightID,ar.name,ai.Name as originairport,ai2.Name as destinationairport from Flights fl
inner join Airports ai
on fl.Origin = ai.AirportID
inner join Airports ai2
on fl.Destination = ai2.AirportID
inner join Airlines ar
on fl.AirlineID = ar.AirlineID
where ar.Name='indigo'

--Q4 For each airport, Show the top airline by numbers of flights departing from there.
with cte_flight as
	(select *, RANK() over(partition by origin order by flightcount) as rn
	from
		(select f.Origin,f.AirlineID,count(*) as flightcount 
		from Flights f
		group by f.Origin,f.AirlineID) t)

select a.Name as airportname,ar.Name as airlinename,cf.flightcount 
from cte_flight cf
inner join Airports a
on cf.Origin = a.AirportID
inner join Airlines ar
on ar.AirlineID = cf.AirlineID
where rn = 1

/*Q5 For each flight, Show time taken in hours and categorize it as 
short(<2hrs),Medium(2-5hrs),Long(>5hrs)*/
select FlightID,departuretime,arrivaltime,
DATEDIFF(MINUTE,departuretime,arrivaltime)/60 as timedifference,
CASE 
 when DATEDIFF(MINUTE,departuretime,arrivaltime)<120 then 'Short'
 when DATEDIFF(MINUTE,departuretime,arrivaltime)<=300 then 'medium'
 else 'Long'
END as timecategory
from Flights

--Q6 Show each passenger's first and last flight dates and number of flights
with flight_cte as
	(select PassengerID,MIN(f.departuretime) as first_flight,
	MAX(f.departuretime) as last_flight,
	count(*) as flyingcount from Flights f
	inner join Tickets t
	on f.FlightID = t.FlightID
	group by PassengerID)

select p.Name,cte.first_flight,cte.last_flight,cte.flyingcount
from flight_cte cte
inner join Passengers p
on cte.passengerid = p.PassengerID

--Q7 Find flights with the highest price ticket sold for each route(Origin to Destination)

with cte_ticketroute as
	(select f.FlightID,f.Origin,f.Destination,t.TicketID,t.Price,
	RANK() over(partition by f.origin,f.destination order by t.price desc) rnk
	from Flights f
	join Tickets t 
	on f.FlightID = t.FlightID
	)
select trt.Origin,trt.Destination,trt.Price,trt.TicketID
from cte_ticketroute trt
join Airports a1
on trt.Origin = a1.AirportID
join Airports a2
on trt.Destination = a2.AirportID
where rnk = 1

--Q8 Find the highest spending passenger in each frequent flyer status group
with cte_spending as
(select *,RANK() over(partition by FrequentFlyerStatus order by pricepaid desc) as rn
from
	(select p.Name,p.FrequentFlyerStatus,sum(t.Price) as pricepaid from Passengers p
	inner join Tickets t
	on p.PassengerID = t.PassengerID
	group by p.Name,p.FrequentFlyerStatus
	) t
	)
select name,FrequentFlyerStatus,pricepaid
from cte_spending
where rn=1

/*Q9 Find the total revenue and the number of ticket sold for each airline, 
and rank the airline based on total revenue.*/
with cte_revenue as
	(select ar.AirlineID,ar.Name,count(tk.TicketID) as ticketsold,sum(tk.Price) as totalrevenue from Airlines ar
	inner join Flights fl
	on ar.AirlineID = fl.AirlineID
	inner join Tickets tk
	on fl.FlightID = tk.FlightID
	group by ar.AirlineID,ar.Name
	)
select name as airlineName,ticketsold,totalrevenue,
rank() over(order by totalrevenue desc) as rn 
from cte_revenue

/*Q10 For each passanger, Identify there most frequently used airline. If a passenger has multiple
airlines with the same highest usage, Show all such airlines*/
with cte_flight as
	(select *,rank() over(partition by PassengerID order by flightTaken desc) flightrnk from
		(select ps.PassengerID,ps.Name as passangersName,ar.AirlineID,ar.Name as airlineName,
		count(*) as flightTaken
		from Passengers ps
		inner join Tickets tk
		on ps.PassengerID = tk.PassengerID
		inner join Flights fl
		on tk.FlightID = fl.FlightID
		inner join Airlines ar
		on fl.AirlineID = ar.AirlineID
		group by ps.PassengerID,ps.Name,ar.AirlineID,ar.Name
		) t
		)
select PassengerID,passangersName,airlineName,flightTaken
from cte_flight
where flightrnk = 1 