-- 03_queries.sql -- Biograf Lyktan -- Denna query kör frågorna i uppgiften --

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
LEFT JOIN Reservation r ON c.Id = r.CustomerId
LEFT JOIN ReservationItemLine ril ON r.Id = ril.ReservationId
LEFT JOIN Ticket t ON ril.TicketId = t.Id
LEFT JOIN Seat st ON t.SeatId = st.Id
LEFT JOIN Screening scn ON t.ScreeningId = scn.Id
LEFT JOIN Movie m ON scn.MovieId = m.Id
WHERE c.Id = 1
OR t.Id IS NULL --Ifall kunden inte har några biljetter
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

		--Vilka filmer i genren Komedi har åldersgräns 7 år eller lägre?
		--Vilka filmer har ingen kommande visning?
		--Hur stor är intäkten per salong för bekräftade bokningar?
		--Vilka kunder har gjort fler än tre bokningar?
