--Faza 2 projektu:
-- Założenie tabel i wpisanie przykładowych danych 3 pkt 

-- Created by Redgate Data Modeler (https://datamodeler.redgate-platform.com)
-- Last modification date: 2025-11-09 17:05:17.112

-- tables
-- Table: Category_tag
CREATE TABLE Category_tag (
    id int  NOT NULL,
    name varchar(30)  NOT NULL,
    CONSTRAINT Category_tag_pk PRIMARY KEY  (id)
);

-- Table: Channel
CREATE TABLE Channel (
    id int  NOT NULL,
    name varchar(40)  NOT NULL,
    channel_url varchar(100)  NOT NULL,
    num_of_films int  NOT NULL,
    num_of_subscribtions int  NOT NULL,
    CONSTRAINT Channel_pk PRIMARY KEY  (id)
);

-- Table: Comment
CREATE TABLE Comment (
    id int  NOT NULL,
    Channel_id int  NOT NULL,
    time timestamp  NOT NULL,
    content varchar(100)  NOT NULL,
    parent_comment_id int  NULL,
    dislikes int  NOT NULL,
    Video_id int  NOT NULL,
    CONSTRAINT Comment_pk PRIMARY KEY  (id)
);

-- Table: Google_Account
CREATE TABLE Google_Account (
    id int  NOT NULL,
    name varchar(40)  NOT NULL,
    email varchar(40)  NOT NULL,
    join_date date  NOT NULL,
    CONSTRAINT Google_Account_pk PRIMARY KEY  (id)
);

-- Table: Liked
CREATE TABLE Liked (
    Video_id int  NOT NULL,
    Google_Account_id int  NOT NULL,
    CONSTRAINT Liked_pk PRIMARY KEY  (Video_id,Google_Account_id)
);

-- Table: Max_Resolution
CREATE TABLE Max_Resolution (
    id int  NOT NULL,
    max_resolution varchar(10)  NOT NULL,
    CONSTRAINT Max_Resolution_pk PRIMARY KEY  (id)
);

-- Table: Playlist
CREATE TABLE Playlist (
    id int  NOT NULL,
    name varchar(40)  NOT NULL,
    Google_Account_id int  NOT NULL,
    CONSTRAINT Playlist_pk PRIMARY KEY  (id)
);

-- Table: Playlist_Video
CREATE TABLE Playlist_Video (
    Playlist_id int  NOT NULL,
    Video_id int  NOT NULL,
    added_by int  NOT NULL,
    adding_time timestamp  NOT NULL,
    CONSTRAINT Playlist_Video_pk PRIMARY KEY  (Playlist_id,Video_id)
);

-- Table: Role
CREATE TABLE Role (
    ID int  NOT NULL,
    Name varchar(30)  NOT NULL,
    Description varchar(200)  NOT NULL,
    CONSTRAINT Role_pk PRIMARY KEY  (ID)
);

-- Table: Subscribe
CREATE TABLE Subscribe (
    Channel_id int  NOT NULL,
    Google_Account_id int  NOT NULL,
    CONSTRAINT Subscribe_pk PRIMARY KEY  (Channel_id,Google_Account_id)
);

-- Table: Video
CREATE TABLE Video (
    id int  NOT NULL,
    title varchar(50)  NOT NULL,
    Length varchar(10)  NOT NULL,
    Channel_id int  NOT NULL,
    Max_Resolution_id int  NOT NULL,
    CONSTRAINT Video_pk PRIMARY KEY  (id)
);

-- Table: Video_Category
CREATE TABLE Video_Category (
    Video_id int  NOT NULL,
    Category_tag_id int  NOT NULL,
    CONSTRAINT Video_Category_pk PRIMARY KEY  (Video_id,Category_tag_id)
);

-- Table: channel_management
CREATE TABLE channel_management (
    Channel_id int  NOT NULL,
    Google_Account_id int  NOT NULL,
    Role_ID int  NOT NULL,
    CONSTRAINT channel_management_pk PRIMARY KEY  (Channel_id,Google_Account_id)
);

-- foreign keys
-- Reference: Comment_Channel (table: Comment)
ALTER TABLE Comment ADD CONSTRAINT Comment_Channel
    FOREIGN KEY (Channel_id)
    REFERENCES Channel (id);

-- Reference: Comment_Comment (table: Comment)
ALTER TABLE Comment ADD CONSTRAINT Comment_Comment
    FOREIGN KEY (parent_comment_id)
    REFERENCES Comment (id);

-- Reference: Comment_Video (table: Comment)
ALTER TABLE Comment ADD CONSTRAINT Comment_Video
    FOREIGN KEY (Video_id)
    REFERENCES Video (id);

-- Reference: Liked_Google_Account (table: Liked)
ALTER TABLE Liked ADD CONSTRAINT Liked_Google_Account
    FOREIGN KEY (Google_Account_id)
    REFERENCES Google_Account (id);

-- Reference: Liked_Video (table: Liked)
ALTER TABLE Liked ADD CONSTRAINT Liked_Video
    FOREIGN KEY (Video_id)
    REFERENCES Video (id);

-- Reference: Playlist_Google_Account (table: Playlist)
ALTER TABLE Playlist ADD CONSTRAINT Playlist_Google_Account
    FOREIGN KEY (Google_Account_id)
    REFERENCES Google_Account (id);

-- Reference: Playlist_Video_Google_Account (table: Playlist_Video)
ALTER TABLE Playlist_Video ADD CONSTRAINT Playlist_Video_Google_Account
    FOREIGN KEY (added_by)
    REFERENCES Google_Account (id);

-- Reference: Playlist_Video_Playlist (table: Playlist_Video)
ALTER TABLE Playlist_Video ADD CONSTRAINT Playlist_Video_Playlist
    FOREIGN KEY (Playlist_id)
    REFERENCES Playlist (id);

-- Reference: Playlist_Video_Video (table: Playlist_Video)
ALTER TABLE Playlist_Video ADD CONSTRAINT Playlist_Video_Video
    FOREIGN KEY (Video_id)
    REFERENCES Video (id);

-- Reference: Subscribe_Channel (table: Subscribe)
ALTER TABLE Subscribe ADD CONSTRAINT Subscribe_Channel
    FOREIGN KEY (Channel_id)
    REFERENCES Channel (id);

-- Reference: Subscribe_Google_Account (table: Subscribe)
ALTER TABLE Subscribe ADD CONSTRAINT Subscribe_Google_Account
    FOREIGN KEY (Google_Account_id)
    REFERENCES Google_Account (id);

-- Reference: Table_10_Channel (table: channel_management)
ALTER TABLE channel_management ADD CONSTRAINT Table_10_Channel
    FOREIGN KEY (Channel_id)
    REFERENCES Channel (id);

-- Reference: Table_16_Category_tag (table: Video_Category)
ALTER TABLE Video_Category ADD CONSTRAINT Table_16_Category_tag
    FOREIGN KEY (Category_tag_id)
    REFERENCES Category_tag (id);

-- Reference: Table_16_Video (table: Video_Category)
ALTER TABLE Video_Category ADD CONSTRAINT Table_16_Video
    FOREIGN KEY (Video_id)
    REFERENCES Video (id);

-- Reference: User_channel_ownership (table: channel_management)
ALTER TABLE channel_management ADD CONSTRAINT User_channel_ownership
    FOREIGN KEY (Google_Account_id)
    REFERENCES Google_Account (id);

-- Reference: Video_Channel (table: Video)
ALTER TABLE Video ADD CONSTRAINT Video_Channel
    FOREIGN KEY (Channel_id)
    REFERENCES Channel (id);

-- Reference: Video_Resolution (table: Video)
ALTER TABLE Video ADD CONSTRAINT Video_Resolution
    FOREIGN KEY (Max_Resolution_id)
    REFERENCES Max_Resolution (id);

-- Reference: channel_management_Role (table: channel_management)
ALTER TABLE channel_management ADD CONSTRAINT channel_management_Role
    FOREIGN KEY (Role_ID)
    REFERENCES Role (ID);

-- End of file.

--Powyższy skrypt pochodzi z Vertabelo

INSERT INTO Category_tag (id, name) VALUES (1, 'Gaming');
INSERT INTO Category_tag (id, name) VALUES (2, 'Music');
INSERT INTO Category_tag (id, name) VALUES (3, 'Education');
INSERT INTO Category_tag (id, name) VALUES (4, 'Entertainment');
INSERT INTO Category_tag (id, name) VALUES (5, 'Technology');

INSERT INTO Max_Resolution (id, max_resolution) VALUES (1, '480p');
INSERT INTO Max_Resolution (id, max_resolution) VALUES (2, '720p');
INSERT INTO Max_Resolution (id, max_resolution) VALUES (3, '1080p');
INSERT INTO Max_Resolution (id, max_resolution) VALUES (4, '1440p');
INSERT INTO Max_Resolution (id, max_resolution) VALUES (5, '2160p');

INSERT INTO Role (ID, Name, Description) VALUES (1, 'Owner', 'Full control over the channel');
INSERT INTO Role (ID, Name, Description) VALUES (2, 'Editor', 'Can edit videos and channel details');
INSERT INTO Role (ID, Name, Description) VALUES (3, 'Viewer', 'Can view analytics');

INSERT INTO Google_Account (id, name, email, join_date) VALUES (1, 'John Doe', 'john.doe@onet.pl', TO_DATE('2023-01-15', 'YYYY-MM-DD'));
INSERT INTO Google_Account (id, name, email, join_date) VALUES (2, 'Jane Smith', 'jane.smith@wp.pl', TO_DATE('2019-03-22', 'YYYY-MM-DD'));
INSERT INTO Google_Account (id, name, email, join_date) VALUES (3, 'Bob Johnson', 'bob.johnson@gmail.com', TO_DATE('2021-07-10', 'YYYY-MM-DD'));
INSERT INTO Google_Account (id, name, email, join_date) VALUES (4, 'Alice Brown', 'alice.brown@yahoo.com', TO_DATE('2013-11-05', 'YYYY-MM-DD'));
INSERT INTO Google_Account (id, name, email, join_date) VALUES (5, 'Charlie Wilson', 'charlie.wilson@protonmail.com', TO_DATE('2025-02-28', 'YYYY-MM-DD'));
INSERT INTO Google_Account (id, name, email, join_date) VALUES (6, 'Eve Clone', 'eve.clone@gmail.com', TO_DATE('2023-06-15', 'YYYY-MM-DD'));

INSERT INTO Channel (id, name, channel_url, num_of_films, num_of_subscribtions) VALUES (1, 'Gaming Central', 'https://youtube.com/c/GamingCentral', 150, 21370);
INSERT INTO Channel (id, name, channel_url, num_of_films, num_of_subscribtions) VALUES (2, 'Music Vibes', 'https://youtube.com/c/MusicVibes', 200, 50000);
INSERT INTO Channel (id, name, channel_url, num_of_films, num_of_subscribtions) VALUES (3, 'Tech Today', 'https://youtube.com/c/TechToday', 80, 20000);
INSERT INTO Channel (id, name, channel_url, num_of_films, num_of_subscribtions) VALUES (4, 'Learn Fast', 'https://youtube.com/c/LearnFast', 120, 30000);
INSERT INTO Channel (id, name, channel_url, num_of_films, num_of_subscribtions) VALUES (5, 'Funny Clips', 'https://youtube.com/c/FunnyClips', 300, 150000);
INSERT INTO Channel (id, name, channel_url, num_of_films, num_of_subscribtions) VALUES (6, 'Travel World', 'https://youtube.com/c/TravelWorld', 45, 12000);

INSERT INTO Video (id, title, "Length", Channel_id, Max_Resolution_id) VALUES (1, 'iPhone 15 Pro Review', '00:18:32', 1, 5);
INSERT INTO Video (id, title, "Length", Channel_id, Max_Resolution_id) VALUES (2, 'Minecraft Ultimate Guide', '00:45:15', 2, 4);
INSERT INTO Video (id, title, "Length", Channel_id, Max_Resolution_id) VALUES (3, 'Perfect Pizza Recipe', '00:25:47', 3, 4);
INSERT INTO Video (id, title, "Length", Channel_id, Max_Resolution_id) VALUES (4, 'Quantum Physics Explained', '00:32:10', 4, 5);
INSERT INTO Video (id, title, "Length", Channel_id, Max_Resolution_id) VALUES (5, 'Top 100 Songs 2023', '01:58:22', 5, 4);
INSERT INTO Video (id, title, "Length", Channel_id, Max_Resolution_id) VALUES (6, 'Japan Travel Guide', '00:38:45', 6, 5);
INSERT INTO Video (id, title, "Length", Channel_id, Max_Resolution_id) VALUES (7, 'Home Workout Routine', '00:22:30', 7, 3);
INSERT INTO Video (id, title, "Length", Channel_id, Max_Resolution_id) VALUES (8, 'Funny Animal Compilation', '00:15:18', 8, 4);
INSERT INTO Video (id, title, "Length", Channel_id, Max_Resolution_id) VALUES (9, 'Laptop Buying Guide 2023', '00:29:55', 1, 4);
INSERT INTO Video (id, title, "Length", Channel_id, Max_Resolution_id) VALUES (10, 'Fortnite New Season', '00:36:42', 2, 5);
INSERT INTO Video (id, title, "Length", Channel_id, Max_Resolution_id) VALUES (11, 'Chocolate Cake Recipe', '00:19:23', 3, 4);
INSERT INTO Video (id, title, "Length", Channel_id, Max_Resolution_id) VALUES (12, 'Black Holes Explained', '00:28:17', 4, 5);
INSERT INTO Video (id, title, "Length", Channel_id, Max_Resolution_id) VALUES (13, '80s Music Hits', '01:24:38', 5, 3);
INSERT INTO Video (id, title, "Length", Channel_id, Max_Resolution_id) VALUES (14, 'Italy Travel Vlog', '00:41:29', 6, 4);
INSERT INTO Video (id, title, "Length", Channel_id, Max_Resolution_id) VALUES (15, 'Yoga for Beginners', '00:27:10', 7, 3);
INSERT INTO Video (id, title, "Length", Channel_id, Max_Resolution_id) VALUES (16, 'Try Not To Laugh Challenge', '00:12:45', 8, 4);
INSERT INTO Video (id, title, "Length", Channel_id, Max_Resolution_id) VALUES (17, 'Funny Office Moments', '00:09:33', 8, 3);
INSERT INTO Video (id, title, "Length", Channel_id, Max_Resolution_id) VALUES (18, 'Prank Compilation 2023', '00:18:20', 8, 4);
INSERT INTO Video (id, title, "Length", Channel_id, Max_Resolution_id) VALUES (19, 'Evolution Theory Explained', '00:35:42', 4, 5);
INSERT INTO Video (id, title, "Length", Channel_id, Max_Resolution_id) VALUES (20, 'Space Exploration History', '00:42:18', 4, 5);

INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (1, 1);
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (2, 2);
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (3, 5);
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (4, 3);
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (5, 4);
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (6, 3);
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (7, 1);
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (1, 3); 
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (2, 3);  
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (2, 10);
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (3, 10); 
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (4, 3); 
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (5, 10);
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (6, 7);
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (6, 10);
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (7, 9); 
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (8, 10);
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (9, 10); 
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (10, 3); 
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (10, 10);
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (11, 10); 
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (12, 3);
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (13, 10); 
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (14, 7); 
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (14, 10); 
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (15, 9);
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (15, 10);
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (16, 4); 
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (16, 8);
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (16, 10);
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (17, 4); 
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (17, 8);
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (18, 4); 
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (18, 8); 
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (18, 10); 
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (19, 3); 
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (19, 9);
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (20, 3);
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (20, 9); 
INSERT INTO Video_Category (Video_id, Category_tag_id) VALUES (20, 10); 

INSERT INTO "Comment" (id, Channel_id, "time", content, parent_comment_id, dislikes, Video_id) VALUES (1, 1, TIMESTAMP '2023-01-15 10:30:00', 'Great video!', NULL, 2, 1);
INSERT INTO "Comment" (id, Channel_id, "time", content, parent_comment_id, dislikes, Video_id) VALUES (2, 2, TIMESTAMP '2023-01-16 11:00:00', 'Nice music!', NULL, 0, 2);
INSERT INTO "Comment" (id, Channel_id, "time", content, parent_comment_id, dislikes, Video_id) VALUES (3, 3, TIMESTAMP '2023-01-17 12:00:00', 'Very informative', NULL, 1, 3);
INSERT INTO "Comment" (id, Channel_id, "time", content, parent_comment_id, dislikes, Video_id) VALUES (4, 4, TIMESTAMP '2023-01-18 13:30:00', 'Helped me a lot', NULL, 0, 4);
INSERT INTO "Comment" (id, Channel_id, "time", content, parent_comment_id, dislikes, Video_id) VALUES (5, 5, TIMESTAMP '2023-01-19 14:00:00', 'So funny!', NULL, 5, 5);
INSERT INTO "Comment" (id, Channel_id, "time", content, parent_comment_id, dislikes, Video_id) VALUES (6, 1, TIMESTAMP '2023-01-20 15:00:00', 'Thanks for the tutorial', 1, 0, 1);
INSERT INTO "Comment" (id, Channel_id, "time", content, parent_comment_id, dislikes, Video_id) VALUES (7, 4, TIMESTAMP '2023-01-21 16:00:00', 'Can you make more SQL videos?', 4, 0, 4);
INSERT INTO "Comment" (id, Channel_id, "time", content, parent_comment_id, dislikes, Video_id) VALUES (11, 2, TIMESTAMP '2023-10-13 14:20:00', 'This challenge was impossible! I laughed so hard!', NULL, 0, 16);
INSERT INTO "Comment" (id, Channel_id, "time", content, parent_comment_id, dislikes, Video_id) VALUES (12, 3, TIMESTAMP '2023-10-13 15:45:00', 'Office life in a nutshell!', NULL, 2, 17);
INSERT INTO "Comment" (id, Channel_id, "time", content, parent_comment_id, dislikes, Video_id) VALUES (13, 4, TIMESTAMP '2023-10-14 10:30:00', 'Great explanation of evolution theory!', NULL, 0, 19);
INSERT INTO "Comment" (id, Channel_id, "time", content, parent_comment_id, dislikes, Video_id) VALUES (14, 5, TIMESTAMP '2023-10-14 11:15:00', 'Fascinating history of space exploration!', 13, 0, 20);
INSERT INTO "Comment" (id, Channel_id, "time", content, parent_comment_id, dislikes, Video_id) VALUES (15, 6, TIMESTAMP '2023-10-15 16:40:00', 'Some of these pranks are too much!', NULL, 1, 18);

INSERT INTO Playlist (id, name, Google_Account_id) VALUES (1, 'My Favorite Videos', 1);
INSERT INTO Playlist (id, name, Google_Account_id) VALUES (2, 'Learning Playlist', 2);
INSERT INTO Playlist (id, name, Google_Account_id) VALUES (3, 'Music Videos', 3);
INSERT INTO Playlist (id, name, Google_Account_id) VALUES (4, 'Tech Reviews', 4);
INSERT INTO Playlist (id, name, Google_Account_id) VALUES (5, 'Funny Moments', 5);

INSERT INTO Playlist_Video (Playlist_id, Video_id, added_by, adding_time) VALUES (1, 1, 1, TIMESTAMP '2023-01-15 11:00:00');
INSERT INTO Playlist_Video (Playlist_id, Video_id, added_by, adding_time) VALUES (1, 2, 1, TIMESTAMP '2023-01-16 12:00:00');
INSERT INTO Playlist_Video (Playlist_id, Video_id, added_by, adding_time) VALUES (2, 4, 2, TIMESTAMP '2023-01-17 13:00:00');
INSERT INTO Playlist_Video (Playlist_id, Video_id, added_by, adding_time) VALUES (2, 3, 2, TIMESTAMP '2023-01-18 14:00:00');
INSERT INTO Playlist_Video (Playlist_id, Video_id, added_by, adding_time) VALUES (3, 2, 3, TIMESTAMP '2023-01-19 15:00:00');
INSERT INTO Playlist_Video (Playlist_id, Video_id, added_by, adding_time) VALUES (4, 3, 4, TIMESTAMP '2023-01-20 16:00:00');
INSERT INTO Playlist_Video (Playlist_id, Video_id, added_by, adding_time) VALUES (5, 1, 5, TIMESTAMP '2023-01-21 17:00:00');
INSERT INTO Playlist_Video (Playlist_id, Video_id, added_by, adding_time) VALUES (3, 2, 2, TIMESTAMP '2023-10-13 17:30:00');
INSERT INTO Playlist_Video (Playlist_id, Video_id, added_by, adding_time) VALUES (2, 3, 3, TIMESTAMP '2023-10-13 18:15:00');
INSERT INTO Playlist_Video (Playlist_id, Video_id, added_by, adding_time) VALUES (4, 4, 4, TIMESTAMP '2023-10-14 12:45:00');
INSERT INTO Playlist_Video (Playlist_id, Video_id, added_by, adding_time) VALUES (4, 5, 4, TIMESTAMP '2023-10-14 13:20:00');
INSERT INTO Playlist_Video (Playlist_id, Video_id, added_by, adding_time) VALUES (1, 3, 5, TIMESTAMP '2023-10-15 19:05:00');

INSERT INTO Liked (Video_id, Google_Account_id) VALUES (1, 1);
INSERT INTO Liked (Video_id, Google_Account_id) VALUES (1, 2);
INSERT INTO Liked (Video_id, Google_Account_id) VALUES (2, 3);
INSERT INTO Liked (Video_id, Google_Account_id) VALUES (3, 4);
INSERT INTO Liked (Video_id, Google_Account_id) VALUES (4, 5);
INSERT INTO Liked (Video_id, Google_Account_id) VALUES (5, 1);
INSERT INTO Liked (Video_id, Google_Account_id) VALUES (6, 2);
INSERT INTO Liked (Video_id, Google_Account_id) VALUES (16, 1);
INSERT INTO Liked (Video_id, Google_Account_id) VALUES (16, 3);
INSERT INTO Liked (Video_id, Google_Account_id) VALUES (16, 5);
INSERT INTO Liked (Video_id, Google_Account_id) VALUES (17, 2);
INSERT INTO Liked (Video_id, Google_Account_id) VALUES (17, 4);
INSERT INTO Liked (Video_id, Google_Account_id) VALUES (18, 3);
INSERT INTO Liked (Video_id, Google_Account_id) VALUES (18, 4);
INSERT INTO Liked (Video_id, Google_Account_id) VALUES (19, 1);
INSERT INTO Liked (Video_id, Google_Account_id) VALUES (19, 3);
INSERT INTO Liked (Video_id, Google_Account_id) VALUES (19, 2);
INSERT INTO Liked (Video_id, Google_Account_id) VALUES (20, 2);
INSERT INTO Liked (Video_id, Google_Account_id) VALUES (20, 4);
INSERT INTO Liked (Video_id, Google_Account_id) VALUES (20, 5);

INSERT INTO Subscribe (Channel_id, Google_Account_id) VALUES (1, 1);
INSERT INTO Subscribe (Channel_id, Google_Account_id) VALUES (1, 2);
INSERT INTO Subscribe (Channel_id, Google_Account_id) VALUES (2, 3);
INSERT INTO Subscribe (Channel_id, Google_Account_id) VALUES (3, 4);
INSERT INTO Subscribe (Channel_id, Google_Account_id) VALUES (4, 5);
INSERT INTO Subscribe (Channel_id, Google_Account_id) VALUES (5, 1);
INSERT INTO Subscribe (Channel_id, Google_Account_id) VALUES (2, 2);
INSERT INTO Subscribe (Channel_id, Google_Account_id) VALUES (3, 6);
INSERT INTO Subscribe (Channel_id, Google_Account_id) VALUES (4, 6);

INSERT INTO channel_management (Channel_id, Google_Account_id, Role_ID) VALUES (1, 1, 1);
INSERT INTO channel_management (Channel_id, Google_Account_id, Role_ID) VALUES (2, 2, 1);
INSERT INTO channel_management (Channel_id, Google_Account_id, Role_ID) VALUES (3, 3, 1);
INSERT INTO channel_management (Channel_id, Google_Account_id, Role_ID) VALUES (4, 4, 1);
INSERT INTO channel_management (Channel_id, Google_Account_id, Role_ID) VALUES (5, 5, 1);
INSERT INTO channel_management (Channel_id, Google_Account_id, Role_ID) VALUES (1, 2, 2);
INSERT INTO channel_management (Channel_id, Google_Account_id, Role_ID) VALUES (3, 5, 3);









-- 3 zapytania wybierające dane z jednej tabeli, 

--a)wszystkie kanały zaczynające się na 'G/g'
SELECT name FROM Channel where UPPER(name) LIKE 'G%';

--b)konta Google założone przed 2020 rokiem
SELECT * FROM Google_Account WHERE EXTRACT(YEAR FROM join_date) < 2020;

--c)wszystkie filmy dłuższe niż 30 minut 

--Znak		0 1 : 			3 0 : 			0 0
--Indeks	1 2 3 			4 5 6 			7 8
--Opis		H H Dwukropek	M M Dwukropek	S S
--SUBSTR( string, start_position [, length ] ) 
--SELECT * from Video WHERE (TO_NUMBER(SUBSTR("Length",1,2))*60+TO_NUMBER(SUBSTR("Length",4,2)) > 30;
SELECT *FROM Video WHERE "Length" > '00:30:00';

--1. 3 zapytania ze złączeniami,
--a) nazwa kanału i tytuły jego filmów (złączenie Channel z Video)
SELECT ch.name, v.title from Channel ch JOIN Video v on ch.id=v.Channel_id;
--b)komentarze wraz z nazwą kanału który je napisał i tytułem filmu (Comment, Channel, Video)
SELECT c.id,c.content, ch.name, v.title from "Comment" c join Channel ch on ch.id=c.Channel_id join Video v on v.id=c.Video_id;
--c)playlisty wraz z nazwą właściciela (Playlist, Google_Account)
SELECT p.id,p.name, ga.name from Playlist p Join Google_Account ga on ga.id=p.Google_Account_id;

--2. 3 zapytania grupujące,
--a)ile filmów ma każdy kanał (group by Channel_id z tabeli Video) - jest kolumna num of films w Channel ale żeby było grupujące, udaję na chwile że nie ma tej kolumny (tak wiem, redundancja, gdy kleiłem ERD, nie pomyślałem o tym)
SELECT ch.id,COUNT(v.Channel_id) as film_count from channel ch join Video v on v.Channel_id=ch.id group by ch.id;
--b) średnia liczba subskrypcji dla kanałów z różną liczbą filmów (group by już normalnie przez zakresy num_of_films) - gdyby liczyć to bez num_of films oraz num_of_subscribtions to byłoby trochę gimnastyki
SELECT num_of_films, avg(num_of_subscribtions) from Channel group by num_of_films;
--c)ile kont Google założono w każdym roku (group by extract year z join_date)
--select EXTRACT(YEAR FROM join_date) as yr, count(1) from Google_Account group by yr; 
select EXTRACT(YEAR FROM join_date), count(1) from Google_Account group by EXTRACT(YEAR FROM join_date);

--3. 3 zapytania z podzapytaniami zwykłymi,
--a) filmy, które mają maksymalną dostępną rozdzielczość równą 2160p (podzapytanie do Max_Resolution)
SELECT * from Video where Max_resolution_id = (Select id from Max_resolution where max_resolution='2160p');
--b)komentarze, które mają więcej niż średnią liczbę dislikes
Select * from "Comment" where dislikes > (Select AVG(dislikes) from "Comment");
--c)kanały, które mają więcej filmów niż średnia wszystkich kanałów
SELECT * from channel where num_of_films > (Select AVG(num_of_films) from Channel);

--4. 3 zapytania z podzapytaniami skorelowanymi. Za każde zapytanie 1 pkt. Łącznie 15 pkt.
--a)filmy, które są dłuższe niż średnia długość filmów na różnych kanałach (skorelowane przez Channel_id)
SELECT * from Video v  where (TO_NUMBER(SUBSTR(v."Length",1,2))*60+TO_NUMBER(SUBSTR(v."Length",4,2)) > (SELECT AVG(TO_NUMBER(SUBSTR(v2."Length",1,2))*60+TO_NUMBER(SUBSTR(v2."Length",4,2))) from Video v2 WHERE v2.Channel_id=v.Channel_id);
--b) użytkownicy, którzy subskrybują więcej kanałów niż średnia użytkowników którzy założyli konto w tym samym roku
SELECT * from Google_Account ga1 where 
			(Select COUNT(*) FROM Subscribe s WHERE s.Google_Account_id=ga1.id) >
						(SELECT AVG(subs) FROM (SELECT COUNT(*) as subs FROM Subscribe s2 JOIN Google_Account ga2 on s2.Google_Account_id=ga2.id
									WHERE EXTRACT(YEAR FROM ga2.join_date)=EXTRACT(YEAR FROM ga1.join_date)
											GROUP BY ga2.id));
																																																
--c) komentarze, które mają więcej dislikes niż średnia w ich filmie (skorelowane przez Video_id)
SELECT * from "Comment" c1 where c1.dislikes > (SELECT avg(c2.dislikes) from "comment" c2 where c1.Video_id=c2.Video_id);