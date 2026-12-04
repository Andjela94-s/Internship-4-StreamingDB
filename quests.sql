/*1. ISPIS NASLOVA I GODINE IZLASKA ZA SVE NASLOVE KOJI SU HOROR ŽANRA I KOJI SU IZLAZILI 2025. GODINE.*/
SELECT t.*
FROM title t
JOIN title_genre tg ON t.id = tg.id_title
JOIN genre g ON tg.id_genre = g.id
WHERE LOWER(g.genre_watch) = 'horror'
	AND t.release_year = 2025;

/*2. ISPIS SVIH ULOGA(OSOBA, NASLOV,IME LIKA) ZA NASLOVE KOJE SU TIPA FILM*/
SELECT
	p.first_name,
	p.last_name,
	t.name AS naslov,
	tpr.character_name AS ime_lika
FROM title_person_role tpr
JOIN person p ON tpr.id_person = p.id
JOIN title t ON tpr.id_title = t.id
WHERE t.watch_type='movie';

/*3. ISPIS SVIH NASLOVA KOJI SU IZLAZILI 2025. GODINE.*/
SELECT *
FROM title
WHERE release_year=2025;

/*4. ISPIS SVIH NASLOVA S DOBNOM OZNAKOM 18.*/
SELECT *
FROM title
WHERE age='18';

/*5. ISPIS SVIH EPIZODA KOJE TRAJU DUŽE OD 60 MINUTA.*/
SELECT *
FROM episode
WHERE duration > 60;

/*6. ISPIS SVIH NASLOVA KOJI IMAJU NAJAVU.*/
SELECT *
FROM title
WHERE has_trailer=true;

/*7. ISPIS SVIH OSOBA KOJE SU ROĐENE PRIJE 1985. GODINE.*/
SELECT *
FROM person
WHERE birth_date < '1985-01-01';

/*8. ISPIS SVIH OSOBA KOJE SU TRENUTNO AKTIVNE.*/
SELECT *
FROM person
WHERE is_active=TRUE;

/*9. ISPIS SVIH KORISNIKA KOJI ŽIVE U SPLITU.*/
SELECT *
FROM app_users
WHERE LOWER(city)='split';

/*10. ISPIS SVIH KORISNIKA ČIJI EMAIL ZAVRŠAVA NA @GMAIL.COM.*/
SELECT *
FROM app_users
WHERE email ILIKE '%@gmail.com';

/*11. ISPIS SVIH KORISNIKA KOJI SU MLAĐI OD 25 GODINA.*/
SELECT *
FROM app_users
WHERE AGE(CURRENT_DATE, birth_date) < INTERVAL '25 years';

/*12. ISPIS SVIH PLANOVA PRETPLATE SKUPLJIH OD 12 EURA.*/
SELECT *
FROM subscription_plan
WHERE price > 12;

/*13. ISPIS SVIH PRETPLATA TIPA 'PREMIUM'.*/
SELECT s.*,
	sp.name AS naziv_plana
FROM subscription s
JOIN subscription_plan sp ON s.id_plan=sp.id
WHERE LOWER(sp.name)='premium';

/*14. ISPIS SVIH PRETPLATA KOJE SU TRENUTNO AKTIVNE.*/
SELECT *
FROM subscription
WHERE status='Active';

/*15. ISPIS SVIH DJELATNIKA KOJI IMAJU NDA OBUKU.*/
SELECT *
FROM employee
WHERE nda_signed=TRUE;

/*16. ISPIS SVIH NASLOVA IZ ODREĐENE DRŽAVE, POREDANE PO NAZIVU.*/
SELECT *
FROM title
WHERE country='Sweden'
ORDER BY name ASC;

/*17.ISPIS NAZIVA NASLOVA I BROJA EPIZODA ZA SVAKI NASLOV.*/
SELECT
	t.name AS naslov,
	COUNT(e.id) AS broj_epizoda
FROM title t
LEFT JOIN season s ON t.id=s.id_title
LEFT JOIN episode e ON s.id=e.id_season
GROUP BY t.id, t.name
ORDER BY t.name;