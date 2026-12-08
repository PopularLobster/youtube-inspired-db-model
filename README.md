# youtube-inspired-db-model
Relational database schema (ERD) and SQL queries for a video-sharing platform inspired by YouTube.

> **Academic & Legal Note:** This project was created as part of the Relational Databases course at the **Polish-Japanese Academy of Information Technology (PJAIT)**. It is an educational portfolio project inspired by YouTube's functionality and is not affiliated with Google LLC.

## Entity-Relationship Diagram (ERD)

![ERD Diagram](ERD.png)

## Business Logic & Domain Rules
* **Users vs. Public Channels:** Separates private user accounts (`Google_Account`) from public creator identities (`Channel`). Videos are always published by channels, not directly by user accounts.
* **Role-Based Channel Management:** Supports a many-to-many relationship between accounts and channels (`channel_management`), allowing multiple users to manage a single channel with assigned roles such as Owner or Manager (`Role`).
* **Videos & Categorization:** Each video (`Video`) belongs to a single channel, stores its title, length, and maximum available resolution (`Max_Resolution`), and can be labeled with multiple tags via a many-to-many relationship (`Video_Category`, `Category_tag`).
* **Social Interactions:**
  * **Subscriptions & Video Likes:** Tracked per user account (`Subscribe`, `Liked`) using composite primary keys to prevent duplicate actions.
  * **Threaded Comments:** Authored by channels (`Channel`) rather than raw accounts, linked to specific videos, and supporting nested replies via a self-referencing foreign key (`Comment.parent_comment_id`).
* **Playlists:** Private structures owned by a `Google_Account` (no channel required). The junction table (`Playlist_Video`) tracks not only which videos belong to a playlist, but also which user added them (`added_by`) and when (`adding_time`).

## Repository Structure
| File | Dialect / Scope | Description |
| :--- | :--- | :--- |
| `ERD.png` | Redgate Data Modeler | Visual representation of the relational schema |
| `sql/01_ddl_dml_dql.sql` | Oracle SQL | Schema creation (DDL), sample dataset (DML), and analytical queries (DQL) |
| `sql/02_tsql_mssql.sql` | T-SQL (MS SQL Server) | Stored procedures, triggers, and custom logic |
| `sql/03_plsql_oracle.sql` | PL/SQL (Oracle) | Procedures, triggers, and cursors |

## Design Notes & Potential Improvements
Based on course review feedback, the following refinements would be applied in a production-ready iteration:
* **Email Uniqueness:** Enforce a `UNIQUE` constraint on `Google_Account.email` to prevent duplicate account registrations.
* **Comment Likes:** Add a `likes` attribute (or a dedicated junction table similar to `Liked`) to `Comment`, as the current schema tracks only `dislikes`.

## Tools & Technologies
* **Data Modeling:** Redgate Data Modeler
* **Database Dialects:** MS SQL Server (T-SQL), Oracle Database (PL/SQL)
