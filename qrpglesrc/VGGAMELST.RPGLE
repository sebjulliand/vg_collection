**FREE
//==============================================================================
// Video Game Collection - Game List Program (UI Controller)
// This program displays a list of games and handles user selections
//==============================================================================

CTL-OPT DFTACTGRP(*NO) ACTGRP('VGCOLLECT');

/COPY QRPGLEREF,VGDBSRV_H

//==============================================================================
// File Declarations
//==============================================================================
DCL-F VGGAMELST WORKSTN SFILE(LSTDTL:RRN) INDDS(Ind);

//==============================================================================
// Indicator Data Structure
//==============================================================================
DCL-DS Ind;
  Exit           IND POS(3);
  Refresh        IND POS(5);
  Add            IND POS(6);
  Cancel         IND POS(12);
  SflDsp         IND POS(31);
  SflDspCtl      IND POS(32);
  SflClr         IND POS(33);
  SflEnd         IND POS(34);
  OptError       IND POS(60);
  OptErrorMsg    IND POS(61);
END-DS;

//==============================================================================
// Global Variables
//==============================================================================
DCL-S RRN INT(5);
DCL-S SelectedGameId INT(10);
DCL-DS result LIKEDS(Result_t);
DCL-DS game LIKEDS(Game_t);
DCL-DS platform LIKEDS(Platform_t);

//==============================================================================
// Main Program Logic
//==============================================================================

// Initialize
RRN = 0;
SRCHTITL = '';
SRCHPLAT = 0;
SRCHPNAM = '';

// Main loop
DOW NOT Exit;
  LoadSubfile();
  
  EXFMT LSTHDR;
  
  IF Exit;
    LEAVE;
  ENDIF;
  
  IF Refresh;
    ITER;
  ENDIF;
  
  IF Add;
    CallGameMaint(0: 'A');
    ITER;
  ENDIF;
  
  ProcessOptions();
ENDDO;

*INLR = *ON;
RETURN;

//==============================================================================
// Load Subfile with Games
//==============================================================================
DCL-PROC LoadSubfile;
  DCL-S searchTitle VARCHAR(100);
  DCL-S platformId INT(10);
  
  // Clear subfile
  SflClr = *ON;
  SflDspCtl = *ON;
  SflDsp = *OFF;
  WRITE LSTCTL;
  SflClr = *OFF;
  
  RRN = 0;
  
  // Get platform name if searching by platform
  IF SRCHPLAT > 0;
    result = Platform_GetById(SRCHPLAT: platform);
    IF result.Success;
      SRCHPNAM = platform.PlatformName;
    ELSE;
      SRCHPNAM = '*Invalid*';
    ENDIF;
  ELSE;
    SRCHPNAM = '';
  ENDIF;
  
  // Open cursor with search criteria
  searchTitle = %TRIM(SRCHTITL);
  platformId = SRCHPLAT;
  
  IF %LEN(searchTitle) > 0 AND platformId > 0;
    result = Game_List(searchTitle: platformId);
  ELSEIF %LEN(searchTitle) > 0;
    result = Game_List(searchTitle);
  ELSEIF platformId > 0;
    result = Game_List(*OMIT: platformId);
  ELSE;
    result = Game_List();
  ENDIF;
  
  IF NOT result.Success;
    SFLMSG = result.Message;
    RETURN;
  ENDIF;
  
  // Fetch and load records
  DOW *ON;
    result = Game_FetchNext(game);
    
    IF NOT result.Success;
      LEAVE;
    ENDIF;
    
    RRN += 1;
    
    OPT = '';
    LSTGAMID = game.GameId;
    LSTTITLE = game.Title;
    
    // Get platform name
    result = Platform_GetById(game.PlatformId: platform);
    IF result.Success;
      LSTPLAT = platform.PlatformName;
    ELSE;
      LSTPLAT = '???';
    ENDIF;
    
    // Get genre name (simplified - just read from table)
    EXEC SQL
      SELECT GENRE_NAME INTO :LSTGENRE
      FROM GENRES
      WHERE GENRE_ID = :game.GenreId;
    
    IF SQLCODE <> 0;
      LSTGENRE = '???';
    ENDIF;
    
    LSTRATE = 0;  // Will be populated when we read full record
    
    WRITE LSTDTL;
    
    IF RRN >= 9999;
      LEAVE;
    ENDIF;
  ENDDO;
  
  Game_CloseList();
  
  // Display subfile if records loaded
  IF RRN > 0;
    SflDsp = *ON;
    SflEnd = *ON;
  ELSE;
    SFLMSG = 'No games found';
  ENDIF;
  
  SflDspCtl = *ON;
  WRITE LSTCTL;
END-PROC;

//==============================================================================
// Process User Options
//==============================================================================
DCL-PROC ProcessOptions;
  DCL-S i INT(5);
  DCL-S confirmDelete IND;
  
  OptError = *OFF;
  OptErrorMsg = *OFF;
  SFLMSG = '';
  
  // Read through subfile for selected options
  FOR i = 1 TO RRN;
    CHAIN i LSTDTL;
    
    IF %FOUND(VGGAMELST);
      SELECT;
        // Option 2: Edit
        WHEN OPT = '2';
          CallGameMaint(LSTGAMID: 'E');
          OPT = '';
          UPDATE LSTDTL;
          
        // Option 4: Delete
        WHEN OPT = '4';
          confirmDelete = ConfirmDelete(LSTGAMID);
          IF confirmDelete;
            result = Game_Delete(LSTGAMID);
            IF result.Success;
              SFLMSG = 'Game deleted successfully';
            ELSE;
              SFLMSG = 'Error deleting game: ' + result.Message;
            ENDIF;
          ENDIF;
          OPT = '';
          UPDATE LSTDTL;
          
        // Option 5: Display
        WHEN OPT = '5';
          CallGameMaint(LSTGAMID: 'D');
          OPT = '';
          UPDATE LSTDTL;
          
        // Invalid option
        WHEN OPT <> '';
          OptError = *ON;
          OptErrorMsg = *ON;
          SFLMSG = 'Invalid option';
      ENDSELECT;
    ENDIF;
  ENDFOR;
END-PROC;

//==============================================================================
// Call Game Maintenance Program
//==============================================================================
DCL-PROC CallGameMaint;
  DCL-PI *N;
    pGameId INT(10) CONST;
    pMode CHAR(1) CONST;
  END-PI;
  
  DCL-PR VGGAMEMNT EXTPGM;
    gameId INT(10);
    mode CHAR(1);
  END-PR;
  
  DCL-S gameId INT(10);
  DCL-S mode CHAR(1);
  
  gameId = pGameId;
  mode = pMode;
  
  VGGAMEMNT(gameId: mode);
END-PROC;

//==============================================================================
// Confirm Delete
//==============================================================================
DCL-PROC ConfirmDelete;
  DCL-PI *N IND;
    pGameId INT(10) CONST;
  END-PI;
  
  DCL-S confirmed IND;
  
  // Read game to get title
  result = Game_Read(pGameId: game);
  
  IF NOT result.Success;
    RETURN *OFF;
  ENDIF;
  
  // For now, just return true
  // In a real implementation, you'd display a confirmation window
  RETURN *ON;
END-PROC;