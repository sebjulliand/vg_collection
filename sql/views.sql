-- ============================================================================
-- Views for Video Game Collection System
-- IBM i Db2 for i
-- ============================================================================

-- Game details view with joined information
CREATE OR REPLACE VIEW V_GAME_DETAILS AS
SELECT 
    G.GAME_ID,
    G.TITLE,
    P.PLATFORM_NAME,
    P.PLATFORM_CODE,
    GN.GENRE_NAME,
    G.PUBLISHER,
    G.RELEASE_DATE,
    G.PURCHASE_DATE,
    G.PURCHASE_PRICE,
    CASE G.CONDITION
        WHEN 'M' THEN 'Mint'
        WHEN 'E' THEN 'Excellent'
        WHEN 'G' THEN 'Good'
        WHEN 'F' THEN 'Fair'
        WHEN 'P' THEN 'Poor'
    END AS CONDITION_DESC,
    G.CONDITION,
    CASE G.COMPLETE
        WHEN 'Y' THEN 'Yes'
        WHEN 'N' THEN 'No'
    END AS COMPLETE_DESC,
    G.COMPLETE,
    G.RATING,
    G.NOTES
FROM GAMES G
    INNER JOIN PLATFORMS P ON G.PLATFORM_ID = P.PLATFORM_ID
    INNER JOIN GENRES GN ON G.GENRE_ID = GN.GENRE_ID;

LABEL ON TABLE V_GAME_DETAILS IS 'Game Collection Details';

-- Collection statistics view
CREATE OR REPLACE VIEW V_COLLECTION_STATS AS
SELECT 
    P.PLATFORM_NAME,
    COUNT(*) AS GAME_COUNT,
    AVG(G.RATING) AS AVG_RATING,
    SUM(G.PURCHASE_PRICE) AS TOTAL_VALUE,
    AVG(G.PURCHASE_PRICE) AS AVG_PRICE
FROM GAMES G
    INNER JOIN PLATFORMS P ON G.PLATFORM_ID = P.PLATFORM_ID
GROUP BY P.PLATFORM_NAME
ORDER BY GAME_COUNT DESC;

LABEL ON TABLE V_COLLECTION_STATS IS 'Collection Statistics by Platform';

COMMIT;