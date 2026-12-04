CREATE TYPE TYPE_WATCH AS ENUM(
'movie',
'TV show'
);

CREATE TYPE AGE_LIMIT AS ENUM(
'U',
'12',
'15',
'18'
);

CREATE TYPE STATUS AS ENUM(
'Announced',
'Available',
'Downloaded'
);

CREATE TABLE GENRE(
id SERIAL PRIMARY KEY,
genre_watch VARCHAR(100) NOT NULL
);

CREATE TABLE TITLE(
id SERIAL PRIMARY KEY,
name VARCHAR(100) NOT NULL,
watch_type TYPE_WATCH NOT NULL,
release_year INTEGER,
country VARCHAR(100) NOT NULL,
age AGE_LIMIT NOT NULL,
watch_status STATUS NOT NULL,
has_trailer BOOLEAN
);

CREATE TABLE TITLE_GENRE(
id_title INTEGER NOT NULL REFERENCES TITLE(id),
id_genre INTEGER NOT NULL REFERENCES GENRE(id),
PRIMARY KEY(id_title, id_genre)
);

CREATE TYPE ROLE_TYPE AS ENUM(
'Main',
'Supporting',
'Guest'
);

CREATE TYPE SUBSCRIPTION_TYPE AS ENUM(
'Active',
'Cancelled',
'Expired'
);

CREATE TYPE QUALITY AS ENUM(
'SD',
'HD',
'UHD'
);

CREATE TYPE ORDER_TYPE AS ENUM(
'Rent',
'Purchase'
);

CREATE TYPE EMPLOYEE_ROLE AS ENUM(
'Editor',
'Moderator',
'Support',
'Administator'
);

CREATE TYPE BADGE_STATUS AS ENUM(
'Active',
'Expired'
);

CREATE TABLE SEASON(
id SERIAL PRIMARY KEY,
id_title INTEGER NOT NULL REFERENCES TITLE(id),
season_number INTEGER NOT NULL CHECK(season_number > 0),
release_year INTEGER,
UNIQUE(id_title, season_number)
);

CREATE TABLE EPISODE(
id SERIAL PRIMARY KEY,
id_season INTEGER NOT NULL REFERENCES SEASON(id),
name VARCHAR(100) NOT NULL,
episode_number INTEGER NOT NULL CHECK(episode_number > 0),
duration INTEGER NOT NULL CHECK(duration > 0),
UNIQUE(id_season, episode_number)
);

CREATE TABLE PERSON(
id SERIAL PRIMARY KEY,
first_name VARCHAR(100) NOT NULL,
last_name VARCHAR(100) NOT NULL,
country VARCHAR(100) NOT NULL,
birth_date DATE NOT NULL,
is_active BOOLEAN NOT NULL
);

CREATE TABLE TITLE_PERSON_ROLE(
id SERIAL PRIMARY KEY,
id_title INTEGER NOT NULL REFERENCES TITLE(id),
id_person INTEGER NOT NULL REFERENCES PERSON(id),
character_name VARCHAR(100) NOT NULL,
role_type ROLE_TYPE NOT NULL,
UNIQUE(id_title, id_person, character_name, role_type)
);

CREATE TABLE APP_USERS(
id SERIAL PRIMARY KEY,
first_name VARCHAR(100) NOT NULL,
last_name VARCHAR(100) NOT NULL,
birth_date DATE NOT NULL,
city VARCHAR(100) NOT NULL,
email VARCHAR(100) NOT NULL UNIQUE,
country VARCHAR(100) NOT NULL
);

CREATE TABLE SUBSCRIPTION_PLAN(
id SERIAL PRIMARY KEY,
name VARCHAR(100) NOT NULL UNIQUE,
price NUMERIC(10,2) NOT NULL CHECK (price >= 0),
max_screen INTEGER NOT NULL CHECK (max_screen > 0),
quality QUALITY NOT NULL,
description TEXT
);

CREATE TABLE SUBSCRIPTION (
id SERIAL PRIMARY KEY,
id_user INTEGER NOT NULL REFERENCES APP_USERS(id),
id_plan INTEGER NOT NULL REFERENCES SUBSCRIPTION_PLAN(id),
start_date DATE NOT NULL,
end_date DATE,
status SUBSCRIPTION_TYPE NOT NULL,
total_amount NUMERIC(10,2) NOT NULL CHECK (total_amount >= 0),
CHECK (end_date IS NULL OR end_date > start_date)
);

CREATE TABLE ORDERS (
id SERIAL PRIMARY KEY,
id_user INTEGER NOT NULL REFERENCES APP_USERS(id),
order_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
total_amount NUMERIC(10,2) NOT NULL CHECK (total_amount >= 0)
);

CREATE TABLE ORDER_ITEM(
id SERIAL PRIMARY KEY,
id_order INTEGER NOT NULL REFERENCES ORDERS(id),
id_title INTEGER NOT NULL REFERENCES TITLE(id),
order_type ORDER_TYPE NOT NULL,
price NUMERIC(10,2) NOT NULL CHECK(price >= 0),
quantity INTEGER NOT NULL CHECK(quantity > 0)
);

CREATE TABLE REVIEW(
id SERIAL PRIMARY KEY,
id_user INTEGER NOT NULL REFERENCES APP_USERS(id),
id_title INTEGER NOT NULL REFERENCES TITLE(id),
rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 10),
comment TEXT,
review_date DATE NOT NULL DEFAULT CURRENT_DATE,
UNIQUE(id_user, id_title)
);

CREATE TABLE EMPLOYEE(
id SERIAL PRIMARY KEY,
first_name VARCHAR(100) NOT NULL,
last_name VARCHAR(100) NOT NULL,
birth_date DATE NOT NULL,
role EMPLOYEE_ROLE NOT NULL,
contact VARCHAR(100) NOT NULL,
nda_signed BOOLEAN NOT NULL
);

CREATE TABLE PREMIUM_BADGE(
id SERIAL PRIMARY KEY,
id_user INTEGER NOT NULL REFERENCES APP_USERS(id),
activation_date DATE NOT NULL,
status BADGE_STATUS NOT NULL
);

CREATE OR REPLACE FUNCTION check_user_age()
RETURNS TRIGGER AS $$
BEGIN
	IF NEW.birth_date > CURRENT_DATE - INTERVAL '16 years' THEN
		RAISE EXCEPTION 'User must be at least 16 years old';
	END IF;

	RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_user_age
BEFORE INSERT OR UPDATE OF birth_date
ON APP_USERS
FOR EACH ROW
EXECUTE FUNCTION check_user_age();

CREATE OR REPLACE FUNCTION check_moderator_age()
RETURNS TRIGGER AS $$
BEGIN
	IF NEW.role = 'Moderator'
		AND NEW.birth_date > CURRENT_DATE - INTERVAL '18 years' THEN
		RAISE EXCEPTION 'Moderator must be at least 18 years old';
	END IF;

	RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_moderator_age
BEFORE INSERT OR UPDATE OF birth_date, role
ON EMPLOYEE
FOR EACH ROW
EXECUTE FUNCTION check_moderator_age();

CREATE OR REPLACE FUNCTION check_season_type()
RETURNS TRIGGER AS $$
BEGIN
	IF NOT EXISTS (
		SELECT 1
		FROM TITLE
		WHERE id=NEW.id_title
		AND watch_type='TV show'
	) THEN
		RAISE EXCEPTION 'Only TV shows can have seasons';
	END IF;

	RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_season_type
BEFORE INSERT OR UPDATE OF id_title
ON SEASON
FOR EACH ROW
EXECUTE FUNCTION check_season_type();

CREATE EXTENSION IF NOT EXISTS btree_gist;

ALTER TABLE SUBSCRIPTION
ADD CONSTRAINT no_overlapping_subscription
EXCLUDE USING gist (
	id_user WITH=,
	daterange(
		start_date,
		COALESCE(end_date, 'infinity'::date),'[)'	
	) WITH &&
);

/* Inserted after insertion of GENRE, TITLE, TITLE_GENRE*/
INSERT INTO SEASON (id_title, season_number, release_year)
SELECT t.id,
       s.n,
       t.release_year + (s.n - 1)
FROM TITLE t
CROSS JOIN LATERAL generate_series(1, 1 + floor(random() * 5)::int) AS s(n)
WHERE t.watch_type = 'TV show';

INSERT INTO EPISODE (id_season, name, episode_number, duration)
SELECT s.id,
       t.name || ' - S' || s.season_number || 'E' || e.n,
       e.n,
       20 + floor(random() * 41)::int
FROM SEASON s
JOIN TITLE t ON t.id = s.id_title
CROSS JOIN LATERAL generate_series(1, 6 + floor(random() * 7)::int) AS e(n);

