**FREE
//==============================================================================
// Video Game Collection - Database Service Program
// This module contains all database operations (business logic layer)
// Provides CRUD operations for games, platforms, and genres
//==============================================================================

CTL-OPT NOMAIN THREAD(*SERIALIZE);

/COPY QRPGLEREF,VGDBSRV_H

//==============================================================================
// Game Operations Implementation
//==============================================================================

//------------------------------------------------------------------------------
// Create a new game record
//------------------------------------------------------------------------------
DCL-PROC Game_Create EXPORT;
  DCL-PI *N LIKEDS(Result_t);
    pGame LIKEDS(Game_t);
    pNewId INT(10);
  END-PI;

  DCL-DS result LIKEDS(Result_t);
  
  EXEC SQL
    SELECT GAME_ID
    INTO :pNewId
    FROM FINAL TABLE (
      INSERT INTO GAMES (
        TITLE, PLATFORM_ID, GENRE_ID, PUBLISHER,
        RELEASE_DATE, PURCHASE_DATE, PURCHASE_PRICE,
        CONDITION, COMPLETE, RATING, NOTES
      ) VALUES (
        :pGame.Title, :pGame.PlatformId, :pGame.GenreId, :pGame.Publisher,
        :pGame.ReleaseDate, :pGame.PurchaseDate, :pGame.PurchasePrice,
        :pGame.Condition, :pGame.Complete, :pGame.Rating, :pGame.Notes
      )
    );

  IF SQLCODE = 0;
    result.Success = *ON;
    result.Message = 'Game created successfully';
  ELSE;
    result.Success = *OFF;
    result.Message = 'Error creating game';
    result.SqlCode = SQLCODE;
    result.SqlState = SQLSTATE;
  ENDIF;

  RETURN result;
END-PROC;

//------------------------------------------------------------------------------
// Read a game record by ID
//------------------------------------------------------------------------------
DCL-PROC Game_Read EXPORT;
  DCL-PI *N LIKEDS(Result_t);
    pGameId INT(10) CONST;
    pGame LIKEDS(Game_t);
  END-PI;

  DCL-DS result LIKEDS(Result_t);

  EXEC SQL
    SELECT GAME_ID, TITLE, PLATFORM_ID, GENRE_ID, PUBLISHER,
           RELEASE_DATE, PURCHASE_DATE, PURCHASE_PRICE,
           CONDITION, COMPLETE, RATING, NOTES
    INTO :pGame.GameId, :pGame.Title, :pGame.PlatformId, :pGame.GenreId,
         :pGame.Publisher, :pGame.ReleaseDate, :pGame.PurchaseDate,
         :pGame.PurchasePrice, :pGame.Condition, :pGame.Complete,
         :pGame.Rating, :pGame.Notes
    FROM GAMES
    WHERE GAME_ID = :pGameId;

  IF SQLCODE = 0;
    result.Success = *ON;
    result.Message = 'Game found';
  ELSEIF SQLCODE = 100;
    result.Success = *OFF;
    result.Message = 'Game not found';
  ELSE;
    result.Success = *OFF;
    result.Message = 'Error reading game';
    result.SqlCode = SQLCODE;
    result.SqlState = SQLSTATE;
  ENDIF;

  RETURN result;
END-PROC;

//------------------------------------------------------------------------------
// Update an existing game record
//------------------------------------------------------------------------------
DCL-PROC Game_Update EXPORT;
  DCL-PI *N LIKEDS(Result_t);
    pGame LIKEDS(Game_t) CONST;
  END-PI;

  DCL-DS result LIKEDS(Result_t);

  EXEC SQL
    UPDATE GAMES SET
      TITLE = :pGame.Title,
      PLATFORM_ID = :pGame.PlatformId,
      GENRE_ID = :pGame.GenreId,
      PUBLISHER = :pGame.Publisher,
      RELEASE_DATE = :pGame.ReleaseDate,
      PURCHASE_DATE = :pGame.PurchaseDate,
      PURCHASE_PRICE = :pGame.PurchasePrice,
      CONDITION = :pGame.Condition,
      COMPLETE = :pGame.Complete,
      RATING = :pGame.Rating,
      NOTES = :pGame.Notes,
      UPDATED_DATE = CURRENT_TIMESTAMP
    WHERE GAME_ID = :pGame.GameId;

  IF SQLCODE = 0;
    result.Success = *ON;
    result.Message = 'Game updated successfully';
  ELSEIF SQLCODE = 100;
    result.Success = *OFF;
    result.Message = 'Game not found';
  ELSE;
    result.Success = *OFF;
    result.Message = 'Error updating game';
    result.SqlCode = SQLCODE;
    result.SqlState = SQLSTATE;
  ENDIF;

  RETURN result;
END-PROC;

//------------------------------------------------------------------------------
// Delete a game record
//------------------------------------------------------------------------------
DCL-PROC Game_Delete EXPORT;
  DCL-PI *N LIKEDS(Result_t);
    pGameId INT(10) CONST;
  END-PI;

  DCL-DS result LIKEDS(Result_t);

  EXEC SQL
    DELETE FROM GAMES
    WHERE GAME_ID = :pGameId;

  IF SQLCODE = 0;
    result.Success = *ON;
    result.Message = 'Game deleted successfully';
  ELSEIF SQLCODE = 100;
    result.Success = *OFF;
    result.Message = 'Game not found';
  ELSE;
    result.Success = *OFF;
    result.Message = 'Error deleting game';
    result.SqlCode = SQLCODE;
    result.SqlState = SQLSTATE;
  ENDIF;

  RETURN result;
END-PROC;

//------------------------------------------------------------------------------
// List games with optional filters
//------------------------------------------------------------------------------
DCL-PROC Game_List EXPORT;
  DCL-PI *N LIKEDS(Result_t);
    pSearchTitle VARCHAR(100) CONST OPTIONS(*NOPASS);
    pPlatformId INT(10) CONST OPTIONS(*NOPASS);
  END-PI;

  DCL-DS result LIKEDS(Result_t);
  DCL-S searchPattern VARCHAR(102);

  // Build dynamic WHERE clause based on parameters
  IF %PARMS() >= 1 AND %LEN(pSearchTitle) > 0;
    searchPattern = '%' + %TRIM(pSearchTitle) + '%';
    
    IF %PARMS() >= 2 AND pPlatformId > 0;
      EXEC SQL DECLARE C1 CURSOR FOR
        SELECT GAME_ID, TITLE, PLATFORM_ID, GENRE_ID
        FROM GAMES
        WHERE TITLE LIKE :searchPattern
          AND PLATFORM_ID = :pPlatformId
        ORDER BY TITLE;
    ELSE;
      EXEC SQL DECLARE C1 CURSOR FOR
        SELECT GAME_ID, TITLE, PLATFORM_ID, GENRE_ID
        FROM GAMES
        WHERE TITLE LIKE :searchPattern
        ORDER BY TITLE;
    ENDIF;
  ELSEIF %PARMS() >= 2 AND pPlatformId > 0;
    EXEC SQL DECLARE C1 CURSOR FOR
      SELECT GAME_ID, TITLE, PLATFORM_ID, GENRE_ID
      FROM GAMES
      WHERE PLATFORM_ID = :pPlatformId
      ORDER BY TITLE;
  ELSE;
    EXEC SQL DECLARE C1 CURSOR FOR
      SELECT GAME_ID, TITLE, PLATFORM_ID, GENRE_ID
      FROM GAMES
      ORDER BY TITLE;
  ENDIF;

  EXEC SQL OPEN C1;

  IF SQLCODE = 0;
    result.Success = *ON;
    result.Message = 'Cursor opened successfully';
  ELSE;
    result.Success = *OFF;
    result.Message = 'Error opening cursor';
    result.SqlCode = SQLCODE;
    result.SqlState = SQLSTATE;
  ENDIF;

  RETURN result;
END-PROC;

//------------------------------------------------------------------------------
// Fetch next game from list cursor
//------------------------------------------------------------------------------
DCL-PROC Game_FetchNext EXPORT;
  DCL-PI *N LIKEDS(Result_t);
    pGame LIKEDS(Game_t);
  END-PI;

  DCL-DS result LIKEDS(Result_t);

  EXEC SQL
    FETCH NEXT FROM C1
    INTO :pGame.GameId, :pGame.Title, :pGame.PlatformId, :pGame.GenreId;

  IF SQLCODE = 0;
    result.Success = *ON;
    result.Message = 'Record fetched';
  ELSEIF SQLCODE = 100;
    result.Success = *OFF;
    result.Message = 'End of data';
  ELSE;
    result.Success = *OFF;
    result.Message = 'Error fetching record';
    result.SqlCode = SQLCODE;
    result.SqlState = SQLSTATE;
  ENDIF;

  RETURN result;
END-PROC;

//------------------------------------------------------------------------------
// Close game list cursor
//------------------------------------------------------------------------------
DCL-PROC Game_CloseList EXPORT;
  EXEC SQL CLOSE C1;
END-PROC;

//==============================================================================
// Platform Operations Implementation
//==============================================================================

//------------------------------------------------------------------------------
// Get all platforms
//------------------------------------------------------------------------------
DCL-PROC Platform_GetAll EXPORT;
  DCL-PI *N LIKEDS(Result_t);
  END-PI;

  DCL-DS result LIKEDS(Result_t);

  EXEC SQL DECLARE C_PLATFORMS CURSOR FOR
    SELECT PLATFORM_ID, PLATFORM_CODE, PLATFORM_NAME, 
           MANUFACTURER, RELEASE_YEAR
    FROM PLATFORMS
    ORDER BY PLATFORM_NAME;

  EXEC SQL OPEN C_PLATFORMS;

  IF SQLCODE = 0;
    result.Success = *ON;
    result.Message = 'Platforms cursor opened';
  ELSE;
    result.Success = *OFF;
    result.Message = 'Error opening platforms cursor';
    result.SqlCode = SQLCODE;
    result.SqlState = SQLSTATE;
  ENDIF;

  RETURN result;
END-PROC;

//------------------------------------------------------------------------------
// Fetch next platform from cursor
//------------------------------------------------------------------------------
DCL-PROC Platform_FetchNext EXPORT;
  DCL-PI *N LIKEDS(Result_t);
    pPlatform LIKEDS(Platform_t);
  END-PI;

  DCL-DS result LIKEDS(Result_t);

  EXEC SQL
    FETCH NEXT FROM C_PLATFORMS
    INTO :pPlatform.PlatformId, :pPlatform.PlatformCode,
         :pPlatform.PlatformName, :pPlatform.Manufacturer,
         :pPlatform.ReleaseYear;

  IF SQLCODE = 0;
    result.Success = *ON;
    result.Message = 'Platform fetched';
  ELSEIF SQLCODE = 100;
    result.Success = *OFF;
    result.Message = 'End of data';
  ELSE;
    result.Success = *OFF;
    result.Message = 'Error fetching platform';
    result.SqlCode = SQLCODE;
    result.SqlState = SQLSTATE;
  ENDIF;

  RETURN result;
END-PROC;

//------------------------------------------------------------------------------
// Close platform cursor
//------------------------------------------------------------------------------
DCL-PROC Platform_CloseList EXPORT;
  EXEC SQL CLOSE C_PLATFORMS;
END-PROC;

//------------------------------------------------------------------------------
// Get platform by ID
//------------------------------------------------------------------------------
DCL-PROC Platform_GetById EXPORT;
  DCL-PI *N LIKEDS(Result_t);
    pPlatformId INT(10) CONST;
    pPlatform LIKEDS(Platform_t);
  END-PI;

  DCL-DS result LIKEDS(Result_t);

  EXEC SQL
    SELECT PLATFORM_ID, PLATFORM_CODE, PLATFORM_NAME,
           MANUFACTURER, RELEASE_YEAR
    INTO :pPlatform.PlatformId, :pPlatform.PlatformCode,
         :pPlatform.PlatformName, :pPlatform.Manufacturer,
         :pPlatform.ReleaseYear
    FROM PLATFORMS
    WHERE PLATFORM_ID = :pPlatformId;

  IF SQLCODE = 0;
    result.Success = *ON;
    result.Message = 'Platform found';
  ELSEIF SQLCODE = 100;
    result.Success = *OFF;
    result.Message = 'Platform not found';
  ELSE;
    result.Success = *OFF;
    result.Message = 'Error reading platform';
    result.SqlCode = SQLCODE;
    result.SqlState = SQLSTATE;
  ENDIF;

  RETURN result;
END-PROC;

//==============================================================================
// Genre Operations Implementation
//==============================================================================

//------------------------------------------------------------------------------
// Get all genres
//------------------------------------------------------------------------------
DCL-PROC Genre_GetAll EXPORT;
  DCL-PI *N LIKEDS(Result_t);
  END-PI;

  DCL-DS result LIKEDS(Result_t);

  EXEC SQL DECLARE C_GENRES CURSOR FOR
    SELECT GENRE_ID, GENRE_CODE, GENRE_NAME, DESCRIPTION
    FROM GENRES
    ORDER BY GENRE_NAME;

  EXEC SQL OPEN C_GENRES;

  IF SQLCODE = 0;
    result.Success = *ON;
    result.Message = 'Genres cursor opened';
  ELSE;
    result.Success = *OFF;
    result.Message = 'Error opening genres cursor';
    result.SqlCode = SQLCODE;
    result.SqlState = SQLSTATE;
  ENDIF;

  RETURN result;
END-PROC;

//------------------------------------------------------------------------------
// Fetch next genre from cursor
//------------------------------------------------------------------------------
DCL-PROC Genre_FetchNext EXPORT;
  DCL-PI *N LIKEDS(Result_t);
    pGenre LIKEDS(Genre_t);
  END-PI;

  DCL-DS result LIKEDS(Result_t);

  EXEC SQL
    FETCH NEXT FROM C_GENRES
    INTO :pGenre.GenreId, :pGenre.GenreCode,
         :pGenre.GenreName, :pGenre.Description;

  IF SQLCODE = 0;
    result.Success = *ON;
    result.Message = 'Genre fetched';
  ELSEIF SQLCODE = 100;
    result.Success = *OFF;
    result.Message = 'End of data';
  ELSE;
    result.Success = *OFF;
    result.Message = 'Error fetching genre';
    result.SqlCode = SQLCODE;
    result.SqlState = SQLSTATE;
  ENDIF;

  RETURN result;
END-PROC;

//------------------------------------------------------------------------------
// Close genre cursor
//------------------------------------------------------------------------------
DCL-PROC Genre_CloseList EXPORT;
  EXEC SQL CLOSE C_GENRES;
END-PROC;

//------------------------------------------------------------------------------
// Get genre by ID
//------------------------------------------------------------------------------
DCL-PROC Genre_GetById EXPORT;
  DCL-PI *N LIKEDS(Result_t);
    pGenreId INT(10) CONST;
    pGenre LIKEDS(Genre_t);
  END-PI;

  DCL-DS result LIKEDS(Result_t);

  EXEC SQL
    SELECT GENRE_ID, GENRE_CODE, GENRE_NAME, DESCRIPTION
    INTO :pGenre.GenreId, :pGenre.GenreCode,
         :pGenre.GenreName, :pGenre.Description
    FROM GENRES
    WHERE GENRE_ID = :pGenreId;

  IF SQLCODE = 0;
    result.Success = *ON;
    result.Message = 'Genre found';
  ELSEIF SQLCODE = 100;
    result.Success = *OFF;
    result.Message = 'Genre not found';
  ELSE;
    result.Success = *OFF;
    result.Message = 'Error reading genre';
    result.SqlCode = SQLCODE;
    result.SqlState = SQLSTATE;
  ENDIF;

  RETURN result;
END-PROC;