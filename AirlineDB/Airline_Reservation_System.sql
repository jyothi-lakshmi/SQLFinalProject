
-- 1. Create a database for Airline Reservation System.

create database AirlineDataBase;

use AirlineDataBase;

-- 2. Create Tables for AirlineDataBase.

-- Table 1: airports

create table airports
(
AirportCode char(3) primary key,
AirportName varchar(50) not null,
City varchar(100) not null,
country varchar(100) not null
);

desc airports;

-- Table 2: passengers

create table passengers
(
PassengerID int primary key,
FirstName varchar(50) not null,
LastName varchar(50) not null,
DateOfBirth date not null,
Email varchar(50) unique not null,
PhoneNumber varchar(20),
PassportNumber varchar(20) unique not null
);

desc passengers;

-- Table 3: flights

create table flights
(
FlightID int primary key not null,
FlightNumber varchar(20) unique not null,
DepartureAirportCode char(3) not null,
ArrivalAirportCode char(3) not null,
DepartureDateTime Datetime not null,
TotalCapacity int not null,

foreign key(DepartureAirportCode) references airports(AirportCode),
foreign key(ArrivalAirportCode) references airports(AirportCode)
);

desc flights;

-- Table 4: bookings

create table bookings
(
BookingID int primary key auto_increment,
PassengerID int not null,
FlightId int not null,
PaymentStatus varchar(10) not null,
BookingDate datetime default current_timestamp,

foreign key(PassengerID) references passengers(PassengerID),
foreign key(FlightId) references flights(FlightId)
);

desc bookings;

-- Table 5: seats

create table seats
(
SeatID int primary key auto_increment,
BookingID int not null,
PassengerId int not null,
SeatNumber varchar(5) not null,
SeatClass varchar(20) not null,

foreign key(BookingID) references bookings(BookingID),
foreign key(PassengerId) references passengers(PassengerId),
unique (BookingID,SeatNumber)
);

desc seats;


-- Table 6: payment

create table payment (
    PaymentID int primary key auto_increment,
    BookingID int unique not null, 
    PaymentAmount decimal(10, 2) not null,
    PaymentDate datetime default current_timestamp,
    PaymentMethod varchar(50),
    TransactionStatus varchar(20) not null,
    
    foreign key (BookingID) references bookings(BookingID)
);
desc payment;
show tables;

-- 3. Insert data into tables.

-- 1.airports
insert into airports
(AirportCode, AirportName, City, Country)
values
('DEL', 'Indira Gandhi International Airport', 'Delhi', 'India'),
('JFK','John F. Kennedy International Airport','New York','USA'),
('BLR', 'Kempegowda International Airport', 'Banglore', 'India'),
('DXB', 'Dubai Intl', 'Dubai', 'UAE'),
('COK', 'Cochin International Airport', 'Kochi', 'India');

select * from airports;


-- 2.passengers

insert into passengers(PassengerID, FirstName,LastName,DateOfBirth,Email,PhoneNumber, PassportNumber)
values
(1001, 'Alice', 'Smith','1987-11-01', 'alice.smith@example.com','8712345609' ,'A1234567'),
(1002, 'Bob', 'Jones','1985-10-08', 'bob.jones@example.com','9196098765', 'B9876543'),
(1003, 'Charlie', 'Brown','1994-08-024', 'charlie.b@example.com','2134567890', 'C1122334'),
(1004, 'John', 'Peter','2008-01-01', 'john.peter@example.com','7123890785' ,'B1234567'),
(1005, 'Caroline', 'John','1998-05-15', 'caroline.john@example.com','6578431290', 'B8876543');
update passengers set DateOfBirth='1994-08-24' where PassengerID=1003;
select * from passengers;


-- 3.flights

insert into flights
(FlightID, FlightNumber, DepartureAirportCode, ArrivalAirportCode, DepartureDateTime, TotalCapacity) 
value
(550, 'UA101', 'JFK', 'DXB', '2025-12-20 08:00:00', 200),
(551, 'AI250', 'DEL', 'DXB', '2025-12-21 14:30:00', 150),
(552, 'AA303', 'DXB', 'BLR', '2025-12-20 18:00:00', 200),
(553, 'BA101', 'BLR', 'COK', '2025-12-20 08:00:00', 100),
(554, 'AI123', 'DEL', 'BLR', '2025-12-21 14:30:00', 150);
update flights set ArrivalAirportCode='COK' where FlightID=553;

select * from flights;


-- 4.bookings

insert into bookings(FlightID, PassengerID, PaymentStatus)
values
(550,1001,'pending'),
(551,1002,'pending'),
(552,1003,'pending'),
(553,1004,'pending');
insert into bookings(FlightID, PassengerID, PaymentStatus)
values
(551,1005,'pending');


select * from bookings;

-- 4.seats
insert into seats(BookingID, PassengerID, SeatNumber, SeatClass)
values
(1,1001,'12A','Economy'),
(1,1002,'12B','Economy'),
(3,1004,'12A','Economy'),
(4,1004,'5A','Economy');

insert into seats(BookingID, PassengerID, SeatNumber, SeatClass)
values
(5,1005,'9C','Economy');
insert into seats(BookingID, PassengerID, SeatNumber, SeatClass)
values (2, 1002, '15C', 'Economy');

select * from seats;

-- 4. create a Trigger to update paymentstatus in booking table when a payment is made.

DELIMITER $$
create trigger trg_updateBookingStatus
after insert on payment
for each row
begin
if new.TransactionStatus='Success' then
update bookings set PaymentStatus='Paid' where BookingID=new.BookingID;
elseif new.TransactionStatus='Failed' then
update bookings set PaymentStatus='Failed' where BookingID=new.BookingID;
else
update bookings set PaymentStatus='Pending' where BookingID=new.BookingID;
end if;
end $$
DELIMITER ;


-- Insert Payment details in Payment Table
insert into payment(BookingID, PaymentAmount, PaymentMethod, TransactionStatus) 
values
(1, 60000, 'Credit Card', 'Success'),
(3, 4500, 'Debit Card', 'Success');
insert into payment(BookingID, PaymentAmount, PaymentMethod, TransactionStatus) 
values
(4, 6500, 'Debit Card', 'Failed');
 insert into payment(BookingID, PaymentAmount, PaymentMethod, TransactionStatus) 
values
(5, 65000, 'Debit Card', 'Success');
insert into payment(BookingID, PaymentAmount, PaymentMethod, TransactionStatus) 
values
(2, 65000, 'Debit Card', 'Success');
insert into payment(BookingID, PaymentAmount, PaymentMethod, TransactionStatus) 
values
(5, 65000, 'Debit Card', 'Success');
update payment set TransactionStatus='Success' where PaymentId=4;
select * from payment;


--  5. Write a query for check available seats in all flights?
 select 
 FlightNumber,TotalCapacity,(f.TotalCapacity-(count(s.SeatID))) as AvailableSeats,count(s.SeatID)as BookedSeats
 from 
 flights f left join bookings b on 
 f.flightID=b.flightID 
 left join seats s on 
 b.BookingID=s.BookingID 
 group by FlightNumber,TotalCapacity;

-- 6. check seat availability in flight Number UA101

select 
 FlightNumber,TotalCapacity,(f.TotalCapacity-(count(s.SeatID))) as AvailableSeats,count(s.SeatID)as BookedSeats
 from 
 flights f left join bookings b on 
 f.flightID=b.flightID 
 left join seats s on 
 b.BookingID=s.BookingID 
 group by FlightNumber,TotalCapacity
 having FlightNumber='UA101';
 
 
 
-- 7. create a VIEW to view the details of airport and flights
create view V_AirportFlightDetails
 as
 select f.FlightNumber,f.DepartureDateTime,f.TotalCapacity,f.DepartureAirportCode,A_Dep.AirportName
 as 
 DepartureAirportName,
 A_Dep.City as DepartureCity,
 A_Dep.Country as DepartureCountry,
 f.ArrivalAirportCode,
 A_Arr.AirportName as ArrivalAirportName,
 A_Arr.City as ArrivalCity,
 A_Arr.Country as ArrivalCountry
 from flights f 
 join 
 airports A_Dep 
 on
 F.DepartureAirportCode = A_Dep.AirportCode
 join
airports A_Arr 
on 
f.ArrivalAirportCode = A_Arr.AirportCode;
    
select * from V_AirportFlightDetails;

-- check the flight from DepartureAirportCode = 'DEL'

select
    FlightNumber,
    DepartureDateTime,
    ArrivalCity
from
    V_AirportFlightDetails
where
    DepartureAirportCode = 'DEL';
    
    
    
    -- 8.  write a query to generate Booking summary Report

    select
    B.BookingID,
    B.BookingDate,
    B.PaymentStatus,
    PB.FirstName as BookerFirstName,
    PB.LastName as BookerLastName,
    PB.Email as BookerEmail,
    F.FlightNumber,
    A_Dep.AirportCode as DepartureCode,
    A_Dep.City as DepartureCity,
    A_Arr.AirportCode as ArrivalCode,
    A_Arr.City as ArrivalCity,
    F.DepartureDateTime,
	PM.PaymentAmount,
    PM.PaymentMethod,
  
    coalesce(COUNT(S.SeatID), 0) as TotalTravelers,
    GROUP_CONCAT(S.SeatNumber order by S.SeatNumber) as AssignedSeats
from
    bookings B
join
    passengers PB on B.PassengerID = PB.PassengerID 
join
    flights F on B.FlightID = F.FlightID
join
    airports A_Dep on F.DepartureAirportCode = A_Dep.AirportCode
join
    airports A_Arr on F.ArrivalAirportCode = A_Arr.AirportCode
left join
    payment PM on B.BookingID = PM.BookingID 
  left join
    seats S on B.BookingID = S.BookingID
group by 
    B.BookingID, PB.PassengerID, F.FlightID, PM.PaymentID;
    



    
--  9.Rank all successfully paid bookings by their PaymentAmount.

with SuccessfulPayments as (
    select
        P.PaymentID,
        P.BookingID,
        P.PaymentAmount,
        P.PaymentDate,
        B.FlightId,
        B.PassengerID as BookerID  
    from
        payment P
    left join
        bookings B on P.BookingID = B.BookingID
    where
        P.TransactionStatus = 'Success'
)
select
    SP.BookingID,
    T.FlightNumber,
    BP.FirstName as BookerFirstName,
    BP.LastName as BookerLastName,
    SP.PaymentAmount,
    dense_rank() over (order by SP.PaymentAmount desc) as PaymentRank
from
    SuccessfulPayments SP
join
    passengers BP on SP.BookerID = BP.PassengerID 
join
    flights T on SP.FlightId = T.FlightID order by PaymentRank;
    
select * from bookings;
select * from payment;
select * from flights;
select * from seats;
update seats set SeatClass='Business' where BookingID=1;
                                

 -- Find the average age of all passengers who have successfully booked a flight.
select
    avg(timestampdiff(year, P.DateOfBirth, CURDATE())) as AverageBookerAgeInYears
from
    bookings B
join
    passengers P on B.PassengerID = P.PassengerID;
    

-- Find high paid passenger
select
    B.BookingID,
    PM.PaymentAmount,
    concat(PB.FirstName,' ',PB.LastName) AS BookerName,
    F.FlightNumber,
    dense_rank() over (
        order by PM.PaymentAmount desc
    ) as PaymentAmountRank
    
from
    bookings B
join
    payment PM on B.BookingID = PM.BookingID
join
    passengers PB on B.PassengerID = PB.PassengerID
join
    flights F on B.FlightID = F.FlightID
    where
    PM.TransactionStatus = 'Success'
    order by
    PaymentAmountRank, PM.PaymentAmount desc;


    



    
    
    
    
    
    
    




