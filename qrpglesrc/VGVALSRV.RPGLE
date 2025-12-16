**FREE
//==============================================================================
// Video Game Collection - Validation Service Program
// Business logic validation with user-friendly error messages
//==============================================================================

CTL-OPT NOMAIN THREAD(*SERIALIZE);

/COPY QRPGLEREF,VGDBSRV_H
/COPY QRPGLEREF,VGVALSRV_H

//==============================================================================
// Validation Operations Implementation
//==============================================================================

//------------------------------------------------------------------------------
// Validate complete game data
//------------------------------------------------------------------------------
DCL-PROC Game_Validate EXPORT;
  DCL-PI *N LIKEDS(ValidationResult_t);
    pGame LIKEDS(Game_t) CONST;
  END-PI;

  DCL-DS result LIKEDS(ValidationResult_t);

  // Validate title
  result = ValidateTitle(pGame.Title);
  IF NOT result.IsValid;
    RETURN result;
  ENDIF;

  // Validate platform exists
  result = ValidatePlatformExists(pGame.PlatformId);
  IF NOT result.IsValid;
    RETURN result;
  ENDIF;

  // Validate genre exists
  result = ValidateGenreExists(pGame.GenreId);
  IF NOT result.IsValid;
    RETURN result;
  ENDIF;

  // All validations passed
  result.IsValid = *ON;
  result.ErrorMessage = 'Validation successful';
  result.FieldName = '';

  RETURN result;
END-PROC;

//------------------------------------------------------------------------------
// Validate title
//------------------------------------------------------------------------------
DCL-PROC ValidateTitle EXPORT;
  DCL-PI *N LIKEDS(ValidationResult_t);
    pTitle VARCHAR(100) CONST;
  END-PI;

  DCL-DS result LIKEDS(ValidationResult_t);

  result.FieldName = 'TITLE';

  IF %LEN(%TRIM(pTitle)) = 0;
    result.IsValid = *OFF;
    result.ErrorMessage = 'Title is required';
  ELSEIF %LEN(%TRIM(pTitle)) > 100;
    result.IsValid = *OFF;
    result.ErrorMessage = 'Title cannot exceed 100 characters';
  ELSE;
    result.IsValid = *ON;
    result.ErrorMessage = '';
  ENDIF;

  RETURN result;
END-PROC;

//------------------------------------------------------------------------------
// Validate platform exists in database
//------------------------------------------------------------------------------
DCL-PROC ValidatePlatformExists EXPORT;
  DCL-PI *N LIKEDS(ValidationResult_t);
    pPlatformId INT(10) CONST;
  END-PI;

  DCL-DS result LIKEDS(ValidationResult_t);
  DCL-S count INT(10);

  result.FieldName = 'PLATFORM_ID';

  IF pPlatformId <= 0;
    result.IsValid = *OFF;
    result.ErrorMessage = 'Platform must be selected';
    RETURN result;
  ENDIF;

  EXEC SQL
    SELECT COUNT(*)
    INTO :count
    FROM PLATFORMS
    WHERE PLATFORM_ID = :pPlatformId;

  IF SQLCODE <> 0;
    result.IsValid = *OFF;
    result.ErrorMessage = 'Error checking platform: ' + SQLSTATE;
  ELSEIF count = 0;
    result.IsValid = *OFF;
    result.ErrorMessage = 'Selected platform does not exist';
  ELSE;
    result.IsValid = *ON;
    result.ErrorMessage = '';
  ENDIF;

  RETURN result;
END-PROC;

//------------------------------------------------------------------------------
// Validate genre exists in database
//------------------------------------------------------------------------------
DCL-PROC ValidateGenreExists EXPORT;
  DCL-PI *N LIKEDS(ValidationResult_t);
    pGenreId INT(10) CONST;
  END-PI;

  DCL-DS result LIKEDS(ValidationResult_t);
  DCL-S count INT(10);

  result.FieldName = 'GENRE_ID';

  IF pGenreId <= 0;
    result.IsValid = *OFF;
    result.ErrorMessage = 'Genre must be selected';
    RETURN result;
  ENDIF;

  EXEC SQL
    SELECT COUNT(*)
    INTO :count
    FROM GENRES
    WHERE GENRE_ID = :pGenreId;

  IF SQLCODE <> 0;
    result.IsValid = *OFF;
    result.ErrorMessage = 'Error checking genre: ' + SQLSTATE;
  ELSEIF count = 0;
    result.IsValid = *OFF;
    result.ErrorMessage = 'Selected genre does not exist';
  ELSE;
    result.IsValid = *ON;
    result.ErrorMessage = '';
  ENDIF;

  RETURN result;
END-PROC;