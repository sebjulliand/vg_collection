-- ============================================================================
-- Sample Data for Video Game Collection System
-- IBM i Db2 for i
-- ============================================================================

-- ============================================================================
-- Sample Data - Platforms
-- ============================================================================
INSERT INTO PLATFORMS (PLATFORM_CODE, PLATFORM_NAME, MANUFACTURER, RELEASE_YEAR)
VALUES 
    ('NES',       'Nintendo Entertainment System', 'Nintendo', 1985),
    ('SNES',      'Super Nintendo Entertainment System', 'Nintendo', 1991),
    ('N64',       'Nintendo 64', 'Nintendo', 1996),
    ('GC',        'GameCube', 'Nintendo', 2001),
    ('WII',       'Wii', 'Nintendo', 2006),
    ('SWITCH',    'Nintendo Switch', 'Nintendo', 2017),
    ('GB',        'Game Boy', 'Nintendo', 1989),
    ('GBA',       'Game Boy Advance', 'Nintendo', 2001),
    ('DS',        'Nintendo DS', 'Nintendo', 2004),
    ('3DS',       '3DS', 'Nintendo', 2011),
    ('PS1',       'PlayStation', 'Sony', 1995),
    ('PS2',       'PlayStation 2', 'Sony', 2000),
    ('PS3',       'PlayStation 3', 'Sony', 2006),
    ('PS4',       'PlayStation 4', 'Sony', 2013),
    ('PS5',       'PlayStation 5', 'Sony', 2020),
    ('XBOX',      'Xbox', 'Microsoft', 2001),
    ('X360',      'Xbox 360', 'Microsoft', 2005),
    ('XONE',      'Xbox One', 'Microsoft', 2013),
    ('XSERIES',   'Xbox Series X/S', 'Microsoft', 2020),
    ('GENESIS',   'Sega Genesis', 'Sega', 1989),
    ('SATURN',    'Sega Saturn', 'Sega', 1995),
    ('DC',        'Dreamcast', 'Sega', 1999),
    ('PC',        'PC', 'Various', 1980);

-- ============================================================================
-- Sample Data - Genres
-- ============================================================================
INSERT INTO GENRES (GENRE_CODE, GENRE_NAME, DESCRIPTION)
VALUES 
    ('ACTION',    'Action', 'Fast-paced games requiring quick reflexes'),
    ('ADVENTURE', 'Adventure', 'Story-driven exploration games'),
    ('RPG',       'Role-Playing Game', 'Character development and story'),
    ('STRATEGY',  'Strategy', 'Planning and tactical gameplay'),
    ('SPORTS',    'Sports', 'Athletic and competitive games'),
    ('RACING',    'Racing', 'Vehicle racing games'),
    ('FIGHTING',  'Fighting', 'One-on-one combat games'),
    ('PLATFORM',  'Platformer', 'Jump and run games'),
    ('PUZZLE',    'Puzzle', 'Logic and problem-solving games'),
    ('SHOOTER',   'Shooter', 'First or third-person shooting games'),
    ('SIMULATION','Simulation', 'Real-world simulation games'),
    ('HORROR',    'Horror', 'Scary and suspenseful games');

-- ============================================================================
-- Sample Data - Games
-- ============================================================================
INSERT INTO GAMES (TITLE, PLATFORM_ID, GENRE_ID, PUBLISHER, RELEASE_DATE, 
                   PURCHASE_DATE, PURCHASE_PRICE, CONDITION, COMPLETE, RATING)
VALUES 
    ('Super Mario Bros.', 1, 8, 'Nintendo', '1985-09-13', '2020-01-15', 25.00, 'G', 'Y', 9.5),
    ('The Legend of Zelda', 1, 2, 'Nintendo', '1986-02-21', '2020-01-15', 30.00, 'G', 'Y', 9.8),
    ('Super Mario World', 2, 8, 'Nintendo', '1990-11-21', '2019-06-10', 20.00, 'E', 'Y', 9.7),
    ('The Legend of Zelda: Ocarina of Time', 3, 2, 'Nintendo', '1998-11-21', '2021-03-20', 45.00, 'E', 'Y', 10.0),
    ('Super Mario 64', 3, 8, 'Nintendo', '1996-06-23', '2021-03-20', 35.00, 'G', 'Y', 9.6),
    ('Metroid Prime', 4, 2, 'Nintendo', '2002-11-17', '2022-05-12', 15.00, 'G', 'Y', 9.4),
    ('The Legend of Zelda: Breath of the Wild', 6, 2, 'Nintendo', '2017-03-03', '2023-01-05', 59.99, 'M', 'Y', 10.0),
    ('Final Fantasy VII', 11, 3, 'Square', '1997-01-31', '2020-08-22', 40.00, 'G', 'Y', 9.5),
    ('Halo: Combat Evolved', 16, 10, 'Microsoft', '2001-11-15', '2021-11-30', 20.00, 'G', 'Y', 9.3),
    ('Sonic the Hedgehog', 20, 8, 'Sega', '1991-06-23', '2020-04-18', 18.00, 'F', 'N', 8.8),
    ('Pokemon Red', 7, 3, 'Nintendo', '1996-02-27', '2019-12-01', 35.00, 'G', 'Y', 9.2),
    ('Mario Kart 8 Deluxe', 6, 6, 'Nintendo', '2017-04-28', '2023-01-05', 59.99, 'M', 'Y', 9.3),
    ('God of War', 14, 1, 'Sony', '2018-04-20', '2022-08-15', 19.99, 'E', 'Y', 9.8),
    ('The Last of Us', 13, 1, 'Sony', '2013-06-14', '2021-05-20', 15.00, 'G', 'Y', 9.9),
    ('Resident Evil 4', 4, 12, 'Capcom', '2005-01-11', '2020-10-31', 12.00, 'G', 'Y', 9.6);

COMMIT;