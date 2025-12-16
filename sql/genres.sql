-- ============================================================================
-- GENRES Table - Game genres
-- IBM i Db2 for i
-- ============================================================================

CREATE OR REPLACE TABLE GENRES (
    GENRE_ID     INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY 
                 (START WITH 1 INCREMENT BY 1),
    GENRE_CODE   CHAR(10) NOT NULL,
    GENRE_NAME   VARCHAR(50) NOT NULL,
    DESCRIPTION  VARCHAR(200),
    CREATED_DATE TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT PK_GENRES PRIMARY KEY (GENRE_ID),
    CONSTRAINT UK_GENRE_CODE UNIQUE (GENRE_CODE)
);

-- Add labels
LABEL ON TABLE GENRES IS 'Game Genres';
LABEL ON COLUMN GENRES (
    GENRE_ID IS 'Genre ID',
    GENRE_CODE IS 'Genre Code',
    GENRE_NAME IS 'Genre Name',
    DESCRIPTION IS 'Description'
);

COMMIT;