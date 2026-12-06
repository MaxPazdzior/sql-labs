-- ==============================================================================

-- 1. Welche Gebote wurden abgegeben und wie hoch ist im Vergleich dazu das
-- höchste Gebot aller abgegebenen Gebote?

-- Gebt für alle abgegebenen Gebote die Gebots-ID, die Kunstwerk-ID, den Gebotsbetrag und zusätzlich den
-- höchsten Gebotsbetrag aller Gebote aus. Sortiert die Ergebnisse nach der Gebots-ID aufsteigend.

-- Hinweis: Benutzen Sie eine Unterabfrage im SELECT -Teil.

SELECT
	gebot.gebot_ID,
    gebot.kunstwerk_ID,
    gebot.betrag,
    (
        SELECT MAX(gebot.betrag)
        FROM gebot
	)
    AS hoechstes_gebot
FROM
	gebot
ORDER BY gebot.gebot_ID ASC;

-- ==============================================================================

-- 2. Welche Auktionen besitzen eine unterdurchschnittliche Auktionsgebühr?

-- Gebt Auktions-ID, Startzeitpunkt und Auktionsgebühr aus. Berücksichtigt nur Auktionen, deren
-- Auktionsgebühr unter der durchschnittlichen Auktionsgebühr aller Auktionen liegt. Sortiert die Ergebnisse
-- nach der Auktionsgebühr und anschließend nach der Auktions-ID aufsteigend.

-- Hinweis: Benutzen Sie eine Unterabfrage im WHERE -Teil.

SELECT
	auktion.auktion_ID,
    auktion.startzeitpunkt,
    auktion.auktionsgebuehr
FROM
	auktion
WHERE auktion.auktionsgebuehr <(
    SELECT AVG(auktion.auktionsgebuehr)
    FROM auktion
    )
ORDER BY auktion.auktion_ID ASC;

-- ==============================================================================

-- 3. Wie hoch ist der durchschnittliche Gebotsbetrag der zehn niedrigsten
-- Gebote?

-- Ermittelt zunächst in einer Unterabfrage die zehn Gebote mit dem niedrigsten Gebotsbetrag und berechnet
-- anschließend den durchschnittlichen Gebotsbetrag dieser zehn Gebote. Rundet das Ergebnis auf zwei
-- Nachkommastellen.

-- Hinweis: Benutzen Sie eine Unterabfrage im FROM -Teil.

SELECT
	AVG(durchschnitt.betrag) AS durschnittliches_gebot
FROM (
	SELECT
		gebot.betrag
	FROM
		gebot
	ORDER BY gebot.betrag ASC
	LIMIT 10
) AS durchschnitt;

-- ==============================================================================

-- 4. Welche Kunstwerke gibt es und wie viele Gebote wurden auf diese
-- abgegeben?

-- Gebt Kunstwerk-ID, Titel, Startpreis und die Anzahl der auf das jeweilige Kunstwerk abgegebenen Gebote aus.
-- Auch Kunstwerke, auf die noch kein Gebot abgegeben wurde, sollen im Ergebnis erscheinen. Sortiert die
-- Ergebnisse nach der Kunstwerk-ID aufsteigend.

-- Hinweis: Benutzen Sie eine korrelierte Unterabfrage im SELECT -Teil.

SELECT
	kunstwerk.kunstwerk_ID,
	kunstwerk.titel,
	kunstwerk.startpreis,
	(
	SELECT
		COUNT(gebot.kunstwerk_ID)
	FROM gebot
	WHERE gebot.kunstwerk_ID = kunstwerk.kunstwerk_ID
	) AS anzahl_gebote
FROM
	kunstwerk
ORDER BY 
	kunstwerk.kunstwerk_ID ASC;

-- ==============================================================================

-- 5. Welche Bieter haben besonders hohe Gebote abgegeben?

-- Gebt Bieter-ID, Vorname und Nachname aus. Berücksichtigt nur Bieter, die mindestens ein Gebot in Höhe von
-- 10.000 Euro oder mehr abgegeben haben. Jeder Bieter soll maximal einmal im Ergebnis erscheinen. Sortiert
-- die Ergebnisse nach der Bieter-ID aufsteigend.

-- Hinweis: Benutzen Sie eine Unterabfrage im WHERE -Teil in Kombination mit dem Operator IN .
-- Seite

SELECT
	bieter.bieter_ID,
	bieter.vorname,
	bieter.nachname
FROM
	bieter
WHERE bieter.bieter_ID IN (
	SELECT gebot.bieter_ID
	FROM gebot
	WHERE gebot.betrag >=10000
	)
ORDER BY bieter.bieter_ID ASC;

-- ==============================================================================


-- 6. Welche Einlieferer haben wie viele Kunstwerke mit welcher
-- Startpreissumme eingeliefert?

-- Ermittelt zunächst für jeden Einlieferer die Anzahl der eingelieferten Kunstwerke und die Summe ihrer
-- Startpreise. Gebt Einlieferer-ID, Vorname, Nachname, Anzahl der Kunstwerke und die Startpreissumme aus.
-- Berücksichtigt nur Einlieferer, die mindestens ein Kunstwerk eingeliefert haben. Sortiert die Ergebnisse nach
-- der Startpreissumme absteigend und anschließend nach der Einlieferer-ID aufsteigend.

-- Hinweis: Benutzen Sie eine Unterabfrage im FROM -Teil in Kombination mit einem einfachen JOIN .

SELECT
    einlieferer.einlieferer_ID,
    einlieferer.vorname,
    einlieferer.nachname,
    unterabfrage.anzahl_kunstwerke,
    unterabfrage.startpreissumme
FROM
    einlieferer
JOIN (
    SELECT
        kunstwerk.einlieferer_ID,
        COUNT(kunstwerk.kunstwerk_ID) AS anzahl_kunstwerke,
        SUM(kunstwerk.startpreis) AS startpreissumme
    FROM
        kunstwerk
    GROUP BY
        kunstwerk.einlieferer_ID
) AS unterabfrage
    ON unterabfrage.einlieferer_ID = einlieferer.einlieferer_ID
ORDER BY
    unterabfrage.startpreissumme DESC,
    einlieferer.einlieferer_ID ASC;

-- ==============================================================================

-- 7. Welche Kunstwerke erzielten welche Preissteigerung gegenüber ihrem
-- Startpreis?

-- Gebt Kunstwerk-ID, Titel, Startpreis, den durchschnittlichen Gebotsbetrag und die Preissteigerung des
-- jeweiligen Kunstwerks aus. Berechnet die Preissteigerung als Differenz zwischen dem höchsten abgegebenen
-- Gebot und dem Startpreis. Rundet den durchschnittlichen Gebotsbetrag auf zwei Nachkommastellen. Auch
-- Kunstwerke ohne Gebote sollen im Ergebnis erscheinen. Sortiert die Ergebnisse nach der Preissteigerung
-- absteigend und anschließend nach der Kunstwerk-ID aufsteigend.

-- Hinweis: Benutzen Sie mehrere korrelierte Unterabfragen im SELECT -Teil.

SELECT
	kunstwerk.kunstwerk_ID,
	kunstwerk.titel,
	kunstwerk.startpreis,
	( 
		SELECT 
		ROUND(AVG(gebot.betrag), 2) 
		FROM gebot
		WHERE gebot.kunstwerk_ID = kunstwerk.kunstwerk_ID
		) 
		AS durschnittliches_gebot,
	( 
		SELECT
		MAX(gebot.betrag)
		FROM gebot
		WHERE gebot.kunstwerk_ID = kunstwerk.kunstwerk_ID
		) - kunstwerk.startpreis 
		AS Preissteigerung
FROM kunstwerk
ORDER BY 
	preissteigerung DESC,
	kunstwerk.kunstwerk_ID ASC;

-- ==============================================================================

-- 8. Welche Gebote liegen über dem durchschnittlichen Gebotsbetrag des
-- jeweiligen Kunstwerks?

-- Gebt Gebots-ID, Kunstwerk-ID, Titel, Bieter-ID und Gebotsbetrag aus. Berücksichtigt nur Gebote, deren Betrag
-- über dem durchschnittlichen Gebotsbetrag des jeweiligen Kunstwerks liegt. Sortiert die Ergebnisse nach der
-- Kunstwerk-ID aufsteigend und innerhalb der Kunstwerke nach dem Gebotsbetrag absteigend. Seite:
-- 5 / 8

-- Hinweis: Benutzen Sie einen einfachen JOIN und eine korrelierte Unterabfrage im WHERE -Teil.

SELECT
	g1.gebot_ID,
	g1.kunstwerk_ID,
	kunstwerk.titel,
	g1.bieter_ID,
	g1.betrag
FROM
	gebot AS g1
JOIN 
	kunstwerk ON g1.kunstwerk_ID = kunstwerk.kunstwerk_ID
WHERE g1.betrag > (
	SELECT
		AVG(g2.betrag) AS durchschnitt
	FROM 
		gebot AS g2
	WHERE
		g2.kunstwerk_ID = g1.kunstwerk_ID
	)
ORDER BY 
	kunstwerk.kunstwerk_ID ASC,
	g1.betrag DESC;

-- ==============================================================================

-- 9. Welche Kunstwerkkategorien erzielten durchschnittlich welche
-- Preissteigerung?

-- Ermittelt zunächst für jedes Kunstwerk das höchste abgegebene Gebot. Berechnet anschließend die Differenz
-- zwischen dem Höchstgebot und dem Startpreis des jeweiligen Kunstwerks als Preissteigerung.
-- Gebt die Kunstwerkkategorie, die Anzahl der berücksichtigten Kunstwerke und die durchschnittliche
-- Preissteigerung innerhalb der jeweiligen Kategorie aus. Berücksichtigt nur Kunstwerke, auf die mindestens ein
-- Gebot abgegeben wurde. Rundet die durchschnittliche Preissteigerung auf zwei Nachkommastellen und
-- sortiert die Ergebnisse nach dieser absteigend.

-- Hinweis: Benutzen Sie eine Unterabfrage im FROM -Teil, einen einfachen JOIN und eine weitere Gruppierung
-- in der äußeren Abfrage.

SELECT 
	kunstwerk.kategorie,
	COUNT(*) AS anzahl_kunstwerke,
	ROUND(
	AVG(hoechstgebote.hoechstes_gebot - kunstwerk.startpreis),
	2
	) AS durchschnittliche_preissteigerung
FROM
	kunstwerk
INNER JOIN (
	SELECT
	kunstwerk_ID,
	MAX(betrag) AS hoechstes_gebot
	FROM gebot
	GROUP BY kunstwerk_ID
	) AS hoechstgebote
ON 
	kunstwerk.kunstwerk_ID = hoechstgebote.kunstwerk_ID
GROUP BY 
	kunstwerk.kategorie
ORDER BY 
	durchschnittliche_preissteigerung DESC;

-- ==============================================================================

-- 10. Welche Bieter haben auf wie viele unterschiedliche Kunstwerke geboten
-- und welche Gebotssumme wurde ihnen in Rechnung gestellt?

-- Gebt Bieter-ID, Vorname, Nachname, die Anzahl der unterschiedlichen Kunstwerke, auf die der jeweilige Bieter
-- geboten hat, und die Summe seiner in Rechnung gestellten Gebote aus.
-- Berücksichtigt bei der Berechnung der Gebotssumme nur Gebote, für die eine Rechnung existiert. Die
-- Auktionsgebühren sollen dabei nicht berücksichtigt werden. Auch Bieter ohne Gebote oder Rechnungen
-- sollen im Ergebnis erscheinen. Gebt in diesen Fällen für die jeweilige Anzahl oder Summe den Wert 0 aus.
-- Sortiert die Ergebnisse nach der Gebotssumme absteigend und anschließend nach der Bieter-ID aufsteigend.

-- Hinweis: Benutzen Sie mehrere korrelierte Unterabfragen im SELECT -Teil und eine Unterabfrage innerhalb Seite:
-- 6 / 8
-- einer dieser Unterabfragen. Benutzen Sie zusätzlich die Funktion COALESCE() .

SELECT
    bieter.bieter_ID,
    bieter.vorname,
    bieter.nachname,
    (
        SELECT COUNT(DISTINCT gebot.kunstwerk_ID)
        FROM gebot
        WHERE gebot.bieter_ID = bieter.bieter_ID
    ) AS anzahl_kunstwerke,
    (
        SELECT COALESCE(SUM(gebot.betrag), 0)
        FROM gebot
        WHERE
            gebot.bieter_ID = bieter.bieter_ID
            AND gebot.gebot_ID IN (
                SELECT rechnung.gebot_ID
                FROM rechnung
            )
    ) AS gesamtsumme
FROM 
    bieter
ORDER BY
    gesamtsumme DESC,
    bieter.bieter_ID ASC;

-- ==============================================================================

-- 11. Welche Kunstwerke erzielten ein überdurchschnittliches Höchstgebot
-- innerhalb ihrer Kunstwerkkategorie?

-- Ermittelt zunächst für jedes Kunstwerk das höchste abgegebene Gebot. Berechnet anschließend den
-- Durchschnitt der Höchstgebote innerhalb der jeweiligen Kunstwerkkategorie.
-- Gebt Kunstwerk-ID, Titel, Kategorie und das höchste Gebot aus. Berücksichtigt nur Kunstwerke, deren
-- Höchstgebot über dem durchschnittlichen Höchstgebot ihrer eigenen Kategorie liegt. Kunstwerke, auf die
-- kein Gebot abgegeben wurde, sollen bei der Berechnung nicht berücksichtigt werden.
-- Sortiert die Ergebnisse nach der Kategorie aufsteigend, innerhalb der Kategorien nach dem höchsten Gebot
-- absteigend und bei gleichen Höchstgeboten nach der Kunstwerk-ID aufsteigend.

-- Hinweis: Benutzen Sie Unterabfragen im FROM -Teil und eine korrelierte Unterabfrage im WHERE -Teil mit
-- einer weiteren Unterabfrage innerhalb dieser Unterabfrage.

SELECT
    kunstwerk.kunstwerk_ID,
    kunstwerk.titel,
    kunstwerk.kategorie,
    hoechstgebote.hoechstes_gebot
FROM
    kunstwerk
INNER JOIN (
    SELECT 
        kunstwerk_ID,
        MAX(betrag) AS hoechstes_gebot
    FROM 
        gebot
    GROUP BY 
        kunstwerk_ID
) AS hoechstgebote
    ON kunstwerk.kunstwerk_ID = hoechstgebote.kunstwerk_ID
WHERE
    hoechstgebote.hoechstes_gebot > (
        SELECT
            AVG(kategoriegebote.hoechstes_gebot)
        FROM (
            SELECT
                kunstwerk.kunstwerk_ID,
                kunstwerk.kategorie,
                MAX(gebot.betrag) AS hoechstes_gebot
            FROM
                kunstwerk
            INNER JOIN gebot
                ON kunstwerk.kunstwerk_ID = gebot.kunstwerk_ID
            GROUP BY
                kunstwerk.kunstwerk_ID,
                kunstwerk.kategorie
        ) AS kategoriegebote
        WHERE
            kategoriegebote.kategorie = kunstwerk.kategorie
    )
ORDER BY
    kunstwerk.kategorie ASC,
    hoechstgebote.hoechstes_gebot DESC,
    kunstwerk.kunstwerk_ID ASC;

-- ==============================================================================
