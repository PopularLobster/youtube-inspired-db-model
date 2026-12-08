																	--PROCEDURY
																	
--procedura aktualizuje liczbę subskrypcji dla każdego kanału w tabeli Channel,
--bazując na faktycznej liczbie rekordów w tabeli Subscribe

CREATE PROCEDURE P1
AS
BEGIN
    SET NOCOUNT ON; -- Zapobiega wyświetlaniu liczby wierszy, na które wpłynęła operacja

    -- Deklaracja zmiennych do przechowywania ID kanału i obliczonej liczby subskrybentów
    DECLARE @ChannelID INT;
    DECLARE @SubscriberCount INT;

    -- Deklaracja kursora, który będzie iterował po wszystkich ID kanałów
    DECLARE ChannelCursor CURSOR FOR SELECT id FROM Channel;

    -- Otworzenie kursora
    OPEN ChannelCursor;

    -- Pobranie pierwszego wiersza z kursora do zmiennej @ChannelID
    FETCH NEXT FROM ChannelCursor INTO @ChannelID;

    -- Pętla, która będzie działać dopóki kursor pomyślnie pobiera wiersze
    WHILE @@FETCH_STATUS = 0
    BEGIN
        -- Obliczenie liczby subskrybentów dla bieżącego kanału
        SELECT @SubscriberCount = COUNT(s.Google_Account_id)
        FROM Subscribe s
        WHERE s.Channel_id = @ChannelID;

        -- Aktualizacja kolumny num_of_subscribtions w tabeli Channel
        UPDATE Channel
        SET num_of_subscribtions = @SubscriberCount
        WHERE id = @ChannelID;

        -- Pobranie następnego wiersza z kursora
        FETCH NEXT FROM ChannelCursor INTO @ChannelID;
    END;

    -- Zamknięcie kursora i zwolnienie zasobów
    CLOSE ChannelCursor;
    DEALLOCATE ChannelCursor;

    PRINT 'Liczba subskrypcji kanałów została pomyślnie zaktualizowana.';
END;

--iiii "przykład użycia"
INSERT INTO Subscribe (Channel_id, Google_Account_id)
VALUES (1, 999);
EXEC P1;

-----------------------------------------
--plan dla drugiej procedury
--1.Pobiera szczegółowe informacje o wszystkich filmach należących do określonej playlisty
--Wyniki to tytuł filmu, długość, nazwę kanału, maksymalną rozdzielczość oraz wszystkie tagi kategorii przypisane do filmu, zgrupowane w jeden ciąg znaków.
--2.Wypisuje ile filmów znaleziono na playliście

CREATE PROCEDURE P2
    @PlaylistID INT
AS
BEGIN
    SET NOCOUNT ON; -- Zapobiega wyświetlaniu liczby wierszy, na które wpłynęła operacja

    DECLARE @VideoCount INT;
    SELECT @VideoCount = COUNT(*) FROM Playlist_Video where Playlist_id = @PlaylistID;


    SELECT V.title AS VideoTitle, V.Length AS VideoLength, C.name AS ChannelName, MR.max_resolution AS MaxResolution,
        -- Agregacja wszystkich kategorii dla danego wideo w jeden ciąg, oddzielony przecinkami
            STRING_AGG(CT.name, ', ') AS Categories
    FROM Playlist_Video PV
    JOIN Video V ON PV.Video_id = V.id
    JOIN Channel C ON V.Channel_id = C.id
    JOIN Max_Resolution MR ON V.Max_Resolution_id = MR.id
    LEFT JOIN -- Użycie LEFT JOIN, aby filmy bez przypisanych kategorii również były widoczne (choć w tym schemacie każda kategoria powinna być przypisana)
        Video_Category VC ON V.id = VC.Video_id
    LEFT JOIN Category_tag CT ON VC.Category_tag_id = CT.id
    WHERE
        PV.Playlist_id = @PlaylistID -- Filtrowanie po podanym ID playlisty
    GROUP BY
        V.id, V.title, V.Length, C.name, MR.max_resolution -- Grupuj po unikalnych detalach wideo, aby STRING_AGG działał poprawnie
    ORDER BY
        V.title; -- Sortowanie wyników po tytule filmu

    PRINT CONCAT('Znaleziono ', @VideoCount, ' filmów w playliście.');
END;

--przykład użycia
EXEC P2 @PlaylistID = 2137; --dosłownie wypisze "szczegółowe informacje o wszystkich filmach należących do określonej playlisty"


																--TRIGGERY


--automatycznie po pomyślnym wykonaniu operacji INSERT lub DELETE na tabeli Subscribe, odpowiednio aktualizuje tabelę Channel
--policzenie ile kanałów dotknęły zmiany

CREATE TRIGGER T1 ON Subscribe
FOR INSERT, DELETE
AS
BEGIN
    DECLARE @AffectedChannelsCount INT;

    --Sprawdzenie czy to INSERT
    IF EXISTS (SELECT * FROM inserted) AND NOT EXISTS (SELECT * FROM deleted)
    BEGIN


        SELECT @AffectedChannelsCount = COUNT(DISTINCT Channel_id) FROM inserted;

        -- Zwiększenie liczby subskrybentów, basicly to samo co oferuje P1 ale napisane jako trigger !!!
        UPDATE Channel
        SET num_of_subscribtions = num_of_subscribtions + 1
        WHERE id IN (SELECT Channel_id FROM inserted);

        PRINT 'Dodano subskrypcje. Zaktualizowano statystyki dla ' + CAST(@AffectedChannelsCount AS VARCHAR) + ' kanałów.';
    END;
    END;

    --Sprawdzenie czy to DELETE
    IF EXISTS (SELECT * FROM deleted) AND NOT EXISTS (SELECT * FROM inserted)
    BEGIN

        SELECT @AffectedChannelsCount = COUNT(DISTINCT Channel_id) FROM deleted;

        --Zmniejszenie liczby subskrybentów
        UPDATE Channel
        SET num_of_subscribtions = num_of_subscribtions - 1
        WHERE id IN (SELECT Channel_id FROM deleted) AND num_of_subscribtions > 0;


        PRINT 'Usunięto subskrypcje. Zaktualizowano statystyki dla ' + CAST(@AffectedChannelsCount AS VARCHAR) + ' kanałów.';
    END;
END;

--Przykład użycia
INSERT INTO Subscribe (Channel_id, Google_Account_id)
VALUES (1, 1),(2,2);
--odpali się T1 i odpowiednio zaakualizuje wartośi w tabeli Channel

------------------------



--Plan dla instead of...
--1)sprawdzenie czy nie ma duplikatu w playliście wskazanego wideo
--2)sprawdzenie czy taki film w ogóle jest w bazie danych tj w tabeli Vieo
--3)Jeśli się nie wykrzaczy do tego punktu to wstawiamy taki film do Playlisty
CREATE TRIGGER T2
ON Playlist_Video INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    /* --- WALIDACJA 1: duplikat w tej samej playliście --- */
    IF EXISTS (SELECT 1 FROM inserted i JOIN Playlist_Video pv ON pv.Playlist_id = i.Playlist_id AND pv.Video_id = i.Video_id)
    BEGIN
        RAISERROR ('Ten film jest już w tej playliście.', 16, 1);
        RETURN;
    END;

    /* --- WALIDACJA 2: czy Video_id w ogóle istnieje --- */
    IF EXISTS (SELECT 1 FROM inserted i LEFT JOIN Video v ON v.id = i.Video_id WHERE v.id IS NULL)
    BEGIN
        RAISERROR ('Nie istnieje video o podanym ID.', 16, 1);
        RETURN;
    END;

    /* ---------- 3) WŁAŚCIWE WSTAWIENIE ---------- */
    INSERT INTO Playlist_Video (Playlist_id, Video_id, added_by, adding_time)
    SELECT  Playlist_id,Video_id,added_by,ISNULL(adding_time, GETDATE()) -- gdyby ktoś nie podał daty
    FROM inserted;
END;

--Przykład użycia
INSERT INTO Playlist_Video (Playlist_id, Video_id, added_by)
VALUES (1, 1, 1);



