**FREE
//==============================================================================
// Video Game Collection - Game Maintenance Program (UI Controller)
// This program handles adding, editing, and displaying game records
//==============================================================================

CTL-OPT DFTACTGRP(*NO) ACTGRP('VGCOLLECT');

/COPY QRPGLEREF,VGDBSRV_H
/COPY QRPGLEREF,VGVALSRV_H

//==============================================================================
// File Declarations
//==============================================================================
DCL-F VGGAMED WORKSTN INDDS(Ind);

//==============================================================================
// Indicator Data Structure
//==============================================================================
DCL-DS Ind;
  Exit           IND POS(3);
  Cancel         IND POS(12);
  DisplayMode    IND POS(30);
  TitlePC        IND POS(40);
  TitleErr       IND POS(41);
  PlatPC         IND POS(42);
  PlatErr        IND POS(43);
  GenrePC        IND POS(44);
  GenreErr       IND POS(45);
  CondPC         IND POS(46);
  CondErr        IND POS(47);
  CompPC         IND POS(48);
  CompErr        IND POS(49);
  RatePC         IND POS(50);
  RateErr        IND POS(51);
END-DS;

//==============================================================================
// Parameter List
//==============================================================================
DCL-PI *N;
  pGameId INT(10);
  pMode CHAR(1);
END-PI;

//==============================================================================
// Global Variables
//==============================================================================
DCL-DS game LIKEDS(Game_t);
DCL-DS platform LIKEDS(Platform_t);
DCL-DS genre LIKEDS(Genre_t);
DCL-DS result LIKEDS(Result_t);
DCL-DS valResult LIKEDS(ValidationResult_t);
DCL-S newGameId INT(10);
DCL-S isNewRecord IND;
DCL-S currentPage INT(3);

//==============================================================================
// Main Program Logic
//==============================================================================

// Initialize
isNewRecord = (pMode = 'A');
DisplayMode = (pMode = 'D');
currentPage = 1;

// Set mode description
SELECT;
  WHEN pMode = 'A';
    MODE = 'Add';
  WHEN pMode = 'E';
    MODE = 'Edit';
  WHEN pMode = 'D';
    MODE = 'Display';
  OTHER;
    MODE = 'Unknown';
ENDSELECT;

// Load existing record if editing or displaying
IF NOT isNewRecord;
  result = Game_Read(pGameId: game);
  IF NOT result.Success;
    ERRMSG = 'Error loading game: ' + result.Message;
    EXFMT HEADER;
    *INLR = *ON;
    RETURN;
  ENDIF;
  LoadScreenFromGame();
ELSE;
  InitializeNewGame();
ENDIF;

// Main loop
DOW NOT Exit AND NOT Cancel;
  ClearErrorIndicators();
  
  IF currentPage = 1;
    DisplayPage1();
  ELSE;
    DisplayPage2();
  ENDIF;
  
  IF Exit OR Cancel;
    LEAVE;
  ENDIF;
  
  // Don't validate in display mode
  IF NOT DisplayMode;
    IF ValidateCurrentPage();
      IF currentPage = 1;
        currentPage = 2;
      ELSE;
        // Save the record
        IF SaveGame();
          LEAVE;
        ENDIF;
      ENDIF;
    ENDIF;
  ENDIF;
ENDDO;

*INLR = *ON;
RETURN;

//==============================================================================
// Initialize New Game
//==============================================================================
DCL-PROC InitializeNewGame;
  GAMEID = 0;
  TITLE = '';
  PLATID = 0;
  PLATNAME = '';
  GENREID = 0;
  GENRENAME = '';
  PUBLSHR = '';
  RELDATE = D'0001-01-01';
  PURDATE = D'0001-01-01';
  PURPRICE = 0;
  CONDITN = 'G';
  COMPLETE = 'Y';
  RATING = 0;
  NOTES = '';
END-PROC;

//==============================================================================
// Load Screen Fields from Game Structure
//==============================================================================
DCL-PROC LoadScreenFromGame;
  GAMEID = game.GameId;
  TITLE = game.Title;
  PLATID = game.PlatformId;
  GENREID = game.GenreId;
  PUBLSHR = game.Publisher;
  RELDATE = game.ReleaseDate;
  PURDATE = game.PurchaseDate;
  PURPRICE = game.PurchasePrice;
  CONDITN = game.Condition;
  COMPLETE = game.Complete;
  RATING = game.Rating;
  NOTES = game.Notes;
  
  // Load platform name
  result = Platform_GetById(game.PlatformId: platform);
  IF result.Success;
    PLATNAME = platform.PlatformName;
  ENDIF;
  
  // Load genre name
  result = Genre_GetById(game.GenreId: genre);
  IF result.Success;
    GENRENAME = genre.GenreName;
  ENDIF;
END-PROC;

//==============================================================================
// Load Game Structure from Screen Fields
//==============================================================================
DCL-PROC LoadGameFromScreen;
  game.GameId = GAMEID;
  game.Title = TITLE;
  game.PlatformId = PLATID;
  game.GenreId = GENREID;
  game.Publisher = PUBLSHR;
  game.ReleaseDate = RELDATE;
  game.PurchaseDate = PURDATE;
  game.PurchasePrice = PURPRICE;
  game.Condition = CONDITN;
  game.Complete = COMPLETE;
  game.Rating = RATING;
  game.Notes = NOTES;
END-PROC;

//==============================================================================
// Display Page 1
//==============================================================================
DCL-PROC DisplayPage1;
  WRITE HEADER;
  EXFMT GAMEINP;
  WRITE FOOTER;
  
  // Update platform name if changed
  IF PLATID > 0;
    result = Platform_GetById(PLATID: platform);
    IF result.Success;
      PLATNAME = platform.PlatformName;
    ELSE;
      PLATNAME = '';
    ENDIF;
  ENDIF;
  
  // Update genre name if changed
  IF GENREID > 0;
    result = Genre_GetById(GENREID: genre);
    IF result.Success;
      GENRENAME = genre.GenreName;
    ELSE;
      GENRENAME = '';
    ENDIF;
  ENDIF;
END-PROC;

//==============================================================================
// Display Page 2
//==============================================================================
DCL-PROC DisplayPage2;
  WRITE HEADER;
  EXFMT GAMEINP2;
  WRITE FOOTER;
END-PROC;

//==============================================================================
// Validate Current Page
//==============================================================================
DCL-PROC ValidateCurrentPage;
  DCL-PI *N IND END-PI;
  
  DCL-S isValid IND;
  
  isValid = *ON;
  
  IF currentPage = 1;
    // Validate title
    valResult = ValidateTitle(TITLE);
    IF NOT valResult.IsValid;
      TitlePC = *ON;
      TitleErr = *ON;
      TITLEMSG = valResult.ErrorMessage;
      isValid = *OFF;
    ENDIF;
    
    // Validate platform
    valResult = ValidatePlatformExists(PLATID);
    IF NOT valResult.IsValid;
      PlatPC = *ON;
      PlatErr = *ON;
      PLATMSG = valResult.ErrorMessage;
      isValid = *OFF;
    ENDIF;
    
    // Validate genre
    valResult = ValidateGenreExists(GENREID);
    IF NOT valResult.IsValid;
      GenrePC = *ON;
      GenreErr = *ON;
      GENREMSG = valResult.ErrorMessage;
      isValid = *OFF;
    ENDIF;
  ELSE;
    // Page 2 validations (condition, complete, rating)
    // These are mostly handled by DDS VALUES keyword
    // Just validate rating range
    IF RATING < 0 OR RATING > 10;
      RatePC = *ON;
      RateErr = *ON;
      RATEMSG = 'Rating must be between 0 and 10';
      isValid = *OFF;
    ENDIF;
  ENDIF;
  
  IF NOT isValid;
    ERRMSG = 'Please correct the errors and try again';
  ENDIF;
  
  RETURN isValid;
END-PROC;

//==============================================================================
// Save Game
//==============================================================================
DCL-PROC SaveGame;
  DCL-PI *N IND END-PI;
  
  LoadGameFromScreen();
  
  // Final validation
  valResult = Game_Validate(game);
  IF NOT valResult.IsValid;
    ERRMSG = 'Validation error: ' + valResult.ErrorMessage;
    RETURN *OFF;
  ENDIF;
  
  // Save to database
  IF isNewRecord;
    result = Game_Create(game: newGameId);
    IF result.Success;
      ERRMSG = 'Game added successfully (ID: ' + %CHAR(newGameId) + ')';
      RETURN *ON;
    ELSE;
      ERRMSG = 'Error adding game: ' + result.Message;
      RETURN *OFF;
    ENDIF;
  ELSE;
    result = Game_Update(game);
    IF result.Success;
      ERRMSG = 'Game updated successfully';
      RETURN *ON;
    ELSE;
      ERRMSG = 'Error updating game: ' + result.Message;
      RETURN *OFF;
    ENDIF;
  ENDIF;
END-PROC;

//==============================================================================
// Clear Error Indicators
//==============================================================================
DCL-PROC ClearErrorIndicators;
  TitlePC = *OFF;
  TitleErr = *OFF;
  TITLEMSG = '';
  PlatPC = *OFF;
  PlatErr = *OFF;
  PLATMSG = '';
  GenrePC = *OFF;
  GenreErr = *OFF;
  GENREMSG = '';
  CondPC = *OFF;
  CondErr = *OFF;
  CONDMSG = '';
  CompPC = *OFF;
  CompErr = *OFF;
  COMPMSG = '';
  RatePC = *OFF;
  RateErr = *OFF;
  RATEMSG = '';
  ERRMSG = '';
END-PROC;