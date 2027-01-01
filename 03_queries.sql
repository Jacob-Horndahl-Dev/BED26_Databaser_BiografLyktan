-- 03_queries.sql -- Biograf Lyktan -- Denna serie med queries kör frågorna i uppgiften --

USE BiografLyktan;
GO

		-- 01. Vilka visningar finns i morgon, med film, salong och tid, sorterade på tid?

DECLARE @Tomorrow DATE = DATEADD(DAY, 1, CAST(SYSDATETIME() AS DATE)); --Deklarerar ett temporärt datum utan klockslag så får vi enkelt fram morgondagen

SELECT
	m.Title AS [Film],
	sln.Name AS [Salong],
	FORMAT(scn.StartTime, 'yyyy-MM-dd HH:mm') AS [Starttid] -- Tar bort minuter från resultatet
FROM Screening scn
INNER JOIN Movie m ON scn.MovieId = m.Id
INNER JOIN Salon sln ON scn.SalonId = sln.Id
WHERE	scn.StartTime >= @Tomorrow -- Större eller lika med imorgon
		AND scn.StartTime < DATEADD(DAY, 1, @Tomorrow) -- Mindre än övermorgon
ORDER BY scn.StartTime, sln.Id DESC;
GO


		-- 02. Hur många lediga platser finns kvar på en viss visning?

WITH ScreeningAvailableSeats AS (	--Använder CTE:er för att dela upp frågan
SELECT
	(SELECT COUNT(*) FROM Seat st
	WHERE st.SalonId = scn.SalonId)
	AS [Totalt antal platser],

	(SELECT COUNT(*) FROM Ticket t
	WHERE t.ScreeningId = scn.Id
	AND t.Status = N'Active')
	AS [Aktiva biljetter]
	
	FROM Screening scn
	WHERE scn.Id = 69)

SELECT [Totalt antal platser] - [Aktiva biljetter]
	AS [Lediga platser]
FROM ScreeningAvailableSeats;	-- Screening id 69 har två sålda biljetter och en avbokad. 140 - 2 = 138 lediga platser.
GO


		-- 03. Vilka platser har en viss kund bokat, för vilken film och visning?

SELECT c.FirstName AS [Förnamn], c.LastName AS [Efternamn], st.SeatNumber AS [Plats nr], st.Rownumber AS [Rad nr], m.Title AS [Film], scn.StartTime AS [Visning], t.Status
FROM Customer c
INNER JOIN Reservation r ON c.Id = r.CustomerId
INNER JOIN ReservationItemLine ril ON r.Id = ril.ReservationId
INNER JOIN Ticket t ON ril.TicketId = t.Id
	AND t.Status = N'Active'
INNER JOIN Seat st ON t.SeatId = st.Id
INNER JOIN Screening scn ON t.ScreeningId = scn.Id
INNER JOIN Movie m ON scn.MovieId = m.Id
WHERE c.Id = 1 --Ifall kunden inte har några biljetter
ORDER BY scn.StartTime, st.RowNumber, st.SeatNumber; -- I resultatet ska hon och hennes kompisar vid två tilfällen se två filmer samtidigt eftersom testdatan inte är helt realistisk :)
GO


		-- 04. Vilka filmer har sålt flest biljetter totalt?

SELECT
m.Title AS [Film],
COUNT(t.Id) AS [Sålda biljetter]
FROM Movie m
LEFT JOIN Screening scn ON scn.MovieId = m.Id
LEFT JOIN Ticket t ON scn.Id = t.ScreeningId
AND t.status = N'Active' -- AND istället för WHERE, annars kommer inte filmer med noll biljetter med.
GROUP BY m.Id, m.Title
ORDER BY [Sålda biljetter] DESC, m.Title;
GO


		-- 05. Vilka filmer i genren Komedi har åldersgräns 7 år eller lägre?

SELECT m.Title AS [Film], m.ContentRating AS [Åldersgräns]
FROM Movie m
LEFT JOIN MovieGenre mg ON m.Id = mg.MovieId
LEFT JOIN Genre g ON mg.GenreId = g.Id
WHERE g.Name = N'Comedy'
AND m.ContentRating IN (N'Barntillåten', N'7 år')
GROUP BY m.Id, m.Title, m.ContentRating
ORDER BY m.Title;
GO


		-- 06. Vilka filmer har ingen kommande visning?

SELECT m.Title AS [Filmer utan kommande visningar]
FROM Movie m
LEFT JOIN Screening scn ON m.Id = scn.MovieId
	AND scn.StartTime >= SYSDATETIME()
WHERE scn.MovieId IS NULL
ORDER BY m.Title;
GO


		-- 07. Hur stor är intäkten per salong för bekräftade bokningar?
		-- 07A	Bruttointäkt per salong; biljetter med 'active' status
		--		och inkl. dyrare pris för IMAX, 3D och plus-platser

SELECT
	sln.Name AS [Salong],
	COUNT(t.Id) AS [Sålda biljetter],
	ISNULL(SUM(ril.LineTotal), 0) AS [Biljettintäkt] -- Om en visning eller salong inte sålt biljetter ersätts NULL med 0.
FROM Salon sln
	LEFT JOIN Screening scn ON sln.Id = scn.SalonId
	LEFT JOIN Ticket t ON scn.Id = t.ScreeningId
	AND t.Status = N'Active'
	LEFT JOIN ReservationItemLine ril ON t.Id = ril.TicketId
	LEFT JOIN Reservation r ON ril.ReservationId = r.Id
	AND r.PaymentStatus IN (N'Paid', N'Pending')
GROUP BY sln.Name, sln.Id
ORDER BY [Biljettintäkt] DESC; -- Anledningen till varför salongen med minst antal sålda biljetter har störst intäkt
GO								-- är att den sålt många 3D-biljetter som är dyrare än vanliga biljetter


		-- 07B	Nettointäkt med avdragen summa om kunderna använt bonuspoäng för att
		--		betala hela eller delar av summan, samt att obetalda biljetter med status
		--		pending etc inte räknas

WITH TicketsPerScreening AS (
SELECT
	r.Id AS [ReservationsId],
	scn.SalonId,
	SUM(ril.LineTotal) AS TicketSum,
	r.PointsUsed
FROM Reservation r
	INNER JOIN ReservationItemLine ril ON r.Id = ril.ReservationId
	INNER JOIN Ticket t ON ril.TicketId = t.Id
	AND t.Status = N'Active'
	INNER JOIN Screening scn ON t.ScreeningId = scn.Id
	WHERE r.PaymentStatus = N'Paid'
	GROUP BY r.Id, scn.SalonId, r.PointsUsed
)
SELECT sln.Name AS [Salong],
ISNULL(SUM(tps.TicketSum), 0) AS [Brutto biljettintäkt],
ISNULL(SUM(tps.PointsUsed), 0) AS [Poängrabatt],
ISNULL(SUM(tps.TicketSum - CAST(tps.PointsUsed AS DECIMAL(10,2))), 0) AS [Netto biljettintäkt]
FROM Salon sln
LEFT JOIN TicketsPerScreening tps ON sln.Id = tps.SalonId
GROUP BY sln.Id, sln.Name
ORDER BY [Netto biljettintäkt] DESC;
GO


		-- 08. Vilka kunder har gjort fler än tre bokningar?

SELECT c.FirstName, c.LastName, COUNT(r.Id) AS [Totalt antal bokningar för kund som gjort fler än tre bokningar]
FROM Customer c
LEFT JOIN Reservation r ON c.Id = r.CustomerId
	AND r.PaymentStatus <> N'Cancelled' --Inte lika med Cancelled (Paid och pending räknas)
GROUP BY c.Id, c.FirstName, c.LastName
HAVING COUNT(r.Id) > 3
ORDER BY COUNT(r.Id) DESC;
GO


		-- 09. INSERT - Någon i personalen bokar in en visning. Filmen DUNE Part 2, som inte har några visningar inbokade.

BEGIN TRANSACTION;

INSERT INTO Screening (MovieId, SalonId, Format, StartTime, EndTime, Price, StaffId)
VALUES
	(20, 3, N'IMAX', '2027-03-05 21:00', '2027-03-07 00:30', 189, 1);
			
COMMIT TRANSACTION;
GO

		-- 10. UPDATE - En kund avbokar en reservation.

BEGIN TRANSACTION;

UPDATE Reservation
SET PaymentStatus = N'Cancelled'
WHERE Id = 28;

UPDATE t
SET t.Status = N'Void'
FROM Ticket t
INNER JOIN ReservationItemLine AS ril ON t.Id = ril.TicketId
WHERE ril.ReservationId = 28;

COMMIT TRANSACTION;
GO

		-- 11. DELETE - Filmen Parasite har inga bokade visningar och personalen vill ta bort den ur filmbiblioteket.
		--				ON DELETE CASCADE på MovieGenre gör att filmen enklare kan tas bort.

BEGIN TRANSACTION;

DELETE m
FROM Movie m
WHERE m.Id = 18
  AND NOT EXISTS (	-- Dubbelkoll att vi inte tar bort en film som har visningar inbokade.
      SELECT 1
      FROM Screening AS scn
      WHERE scn.MovieId = m.Id
  );

COMMIT TRANSACTION;
GO