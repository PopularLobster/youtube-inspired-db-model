--Część Pl/SQLowa

									--PROCEDURY
									
--Procedura 1)
--Plan procedury:
--znajduje ile filmów mają kanały i aktualizuje je o prawdziwe dane
--procedura niech zwraca też informację o tym ile kanałów "padło ofiara aktualizacji"
--wyobrażam sobie że podobna procedura na tak ogromnym serwisie jak youtube byłaby okropnie niepraktyczna i lepiej takie rzeczy załatiwać grzecznie triggerem @count +1 czy coś

CREATE OR REPLACE PROCEDURE P1
IS
	--deklaracja kursora do pobrania listy kanałów
	CURSOR cursor IS SELECT id from Channel;
	
	-- Zmienne
	v_channel_id Channel.id%TYPE;
	v_film_count NUMBER;
	v_total_updated NUMBER := 0;
	
	
BEGIN
	dbms_output.put_line('Rozpoczęto proces aktualizacji liczby filmów dla kanałów') ;
	
	OPEN CURSOR;
	
	LOOP
		FETCH CURSOR INTO v_channel_id;
		EXIT WHEN cursor%NOTFOUND;
		
		SELECT COUNT(1) INTO v_film_count FROM Video WHERE Channel_id=v_channel_id;
		
		UPDATE Channel SET num_of_films = v_film_count WHERE id=v_channel_id;
		
		v_total_updated :=v_total_updated+1;
	END LOOP;
	
	CLOSE CURSOR;
	
	COMMIT;
	
	dbms_output.put_line('Zaaktualizowano w sumie kanałów: ' || v_total_updated) ;
END P1;		
	
------------------------------------------------------------------------------------------------------------------------------------	
--Procedura 2)
--Plan procedury
--hmmm coraz trudniej o pomysły xd
--procedura będzie usuwać komentarze starsze niż x dni
--iiii sprawdzić ile kanałów dotknęły "czystki", albo filmów?.. niech będzie kanałów, będzie śmieszneij

CREATE OR REPLACE PROCEDURE P2 (p_days_old IN NUMBER DEFAULT 30)
IS
	v_cutoff_date TIMESTAMP;
	v_deleted_count NUMBER;
	v_affected_channels NUMBER;
	
BEGIN

	v_cutoff_date := SYSTIMESTAMP - INTERVAL p_days_old DAY; --określenie daty x dni wstecz(defaultowo 30)
	
	DELETE FROM "Comment" c WHERE c.time < v_cutoff_date; --usunięcie tych komentarzy z tabeli, które mają datę wcześniejszą niż ta ze zmiennej 
	
	v_deleted_count := SQL%ROWCOUNT; --ROWCOUNT pokazuje liczbę wierszy zmienionych przez ostatnia istrukce SQL

	SELECT COUNT(DISTINCT channel_ID) INTO v_affected_channels FROM "Comment" c WHERE c.time >= v_cutoff_date; --where odfiltrowujący te row-y które które mają taki time że nie muszą być usunięte
	
	COMMIT;
	
END P2;


--przykład użycia
--simply
EXEC P2(12);--usuwa wszystkie komentarze z całego jutuba starsze niż 12 dni xd









--*****************************************************************TRIGGERY***************************************************


--Zasada Jednego Właściciela: Trigger sprawdza, czy kanał, do którego dodawana jest rola, ma już przypisanego właściciela ('Owner').
-- Jeśli tak, blokuje próbę dodania kolejnego właściciela, zapewniając, że każdy kanał może mieć tylko jednego.

--Walidacja Doświadczenia Konta: Trigger sprawdza datę dołączenia  użytkownika.
--Uniemożliwia przyznanie roli zarządczej kontom które są "nowe" (tutaj niech będzie -> młodsze niż 30 dni),

--Sprawdzenie Poprawności Roli: Waliduje, czy Role_ID jest poprawną, istniejącą rolą z tabeli Role.

CREATE OR REPLACE TRIGGER T1
BEFORE INSERT ON channel_management
FOR EACH ROW
DECLARE
    v_owner_count NUMBER;
    v_user_join_date DATE;
    v_role_exists NUMBER;
BEGIN
    -- Sprawdzenie, czy kanał ma już właściciela
    -- Zakładamy, że rola 'Owner' ma ID = 1
    IF :new.Role_ID = 1 THEN
        SELECT COUNT(*) INTO v_owner_count 
        FROM channel_management 
        WHERE Channel_id = :new.Channel_id AND Role_ID = 1;
        
        IF v_owner_count > 0 THEN
            RAISE_APPLICATION_ERROR(-20005, 'Błąd: Ten kanał ma już przypisanego właściciela.');
        END IF;
    END IF;

    -- Walidacja, czy konto nie jest zbyt nowe
    -- Pobieramy datę dołączenia użytkownika
    SELECT join_date INTO v_user_join_date 
    FROM Google_Account 
    WHERE id = :new.Google_Account_id;

    --Blokujemy jeśli konto jest młodsze niż 30 dni
    IF v_user_join_date > (SYSDATE - 30) THEN
        RAISE_APPLICATION_ERROR(-20006, 'Błąd: Nie można przypisać roli zarządczej kontu młodszemu niż 30 dni.');
    END IF;
    
    --Walidacja, czy podana rola istnieje
    SELECT COUNT(*) INTO v_role_exists FROM Role WHERE ID = :new.Role_ID;
    
    IF v_role_exists = 0 THEN
        RAISE_APPLICATION_ERROR(-20007, 'Błąd: Rola o podanym ID nie istnieje.');
    END IF;
    
END T1;


--przykład użycia

--  użytkownik 100 – konto młodsze niż 30 dni 
INSERT INTO Google_Account (id, name, email, join_date)
VALUES (100, 'Alice Maker', 'alice@ex.com', SYSDATE - 10);
--insert poniżej powinien w wyniku wywołania triggera before, wypluć errora
INSERT INTO channel_management (Channel_id, Google_Account_id, Role_ID)
VALUES (10, 100, 1);
-------------------------------------------------------------------------------------------------------



--PO USUNIĘCIU rekordu z VIDEO"
--Aktualizacja licznika w Kanale: Zmniejsza licznik filmów (num_of_films) na kanale, do którego należało usunięte wideo.
--Usunięcie Polubień: Usuwa wszystkie rekordy z tabeli Liked powiązane z usuniętym Video_id.
--Usunięcie Komentarzy: Usuwa wszystkie komentarze z tabeli Comment powiązane z usuniętym Video_id.
--Usunięcie z Playlist: Usuwa wszystkie wpisy z Playlist_Video dotyczące usuniętego wideo

CREATE OR REPLACE TRIGGER T2
AFTER DELETE ON Video
FOR EACH ROW
BEGIN
    --Instrukcja 1: UPDATE - zmniejszenie licznika filmów na kanale
    UPDATE Channel
    SET num_of_films = num_of_films - 1
    WHERE id = :old.Channel_id;

    --Instrukcja 2: DELETE - usunięcie powiązanych polubień
    DELETE FROM Liked
    WHERE Video_id = :old.id;

    --Instrukcja 3: DELETE - usunięcie powiązanych komentarzy
    DELETE FROM Comment
    WHERE Video_id = :old.id;
    
    --Instrukcja 4 : DELETE - usunięcie z wszystkich playlist
    DELETE FROM Playlist_Video
    WHERE Video_id = :old.id;
    
    --Instrukcja 5 : DELETE - usunięcie powiązanych kategorii
    DELETE FROM Video_Category
    WHERE Video_id = :old.id;

END T2;


--przykład użycia

--takie DML powinno wywołać trigger i wszystko co się znim wiąże
DELETE FROM Video WHERE id = 3;