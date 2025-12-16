-- ============================================================================
-- PLATFORMS Table - Gaming platforms/consoles
-- IBM i Db2 for i
-- ============================================================================

CREATE OR REPLACE TABLE PLATFORMS (
    PLATFORM_ID   INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY 
                  (START WITH 1 INCREMENT BY 1),
    PLATFORM_CODE CHAR(10) NOT NULL,
    PLATFORM_NAME VARCHAR(50) NOT NULL,
    MANUFACTURER  VARCHAR(50),
    RELEASE_YEAR  SMALLINT,
    CREATED_DATE  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UPDATED_DATE  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT PK_PLATFORMS PRIMARY KEY (PLATFORM_ID),
    CONSTRAINT UK_PLATFORM_CODE UNIQUE (PLATFORM_CODE)
);

-- Add labels
LABEL ON TABLE PLATFORMS IS 'Gaming Platforms';
LABEL ON COLUMN PLATFORMS (
    PLATFORM_ID IS 'Platform ID',
    PLATFORM_CODE IS 'Platform Code',
    PLATFORM_NAME IS 'Platform Name',
    MANUFACTURER IS 'Manufacturer',
    RELEASE_YEAR IS 'Release Year'
);

COMMIT;