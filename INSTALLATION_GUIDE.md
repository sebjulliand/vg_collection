# Video Game Collection - Installation Guide

## Quick Start

This guide will help you install and run the Video Game Collection application on IBM i.

## Prerequisites

- IBM i 7.3 or higher
- Authority to create libraries and objects
- SQL access (via ACS Run SQL Scripts or RUNSQLSTM)
- Source file management capability

## Installation Steps

### Step 1: Create Library

```
CRTLIB LIB(VGCOLLECT) TEXT('Video Game Collection System')
```

### Step 2: Create Source Physical Files

```
CRTSRCPF FILE(VGCOLLECT/QRPGLESRC) RCDLEN(112) TEXT('RPG ILE Source')
CRTSRCPF FILE(VGCOLLECT/QRPGLEREF) RCDLEN(112) TEXT('RPG Copybooks')
CRTSRCPF FILE(VGCOLLECT/QDDSSRC) RCDLEN(112) TEXT('DDS Source')
CRTSRCPF FILE(VGCOLLECT/QCLSRC) RCDLEN(112) TEXT('CL Source')
```

### Step 3: Upload Source Members

Upload the source files to the appropriate source physical files:

**QRPGLEREF (Copybooks):**
- VGDBSRV_H.RPGLEINC → VGDBSRV_H
- VGVALSRV_H.RPGLEINC → VGVALSRV_H

**QRPGLESRC (RPG Programs):**
- VGDBSRV.RPGLE → VGDBSRV
- VGVALSRV.RPGLE → VGVALSRV
- VGGAMELST.RPGLE → VGGAMELST
- VGGAMEMNT.RPGLE → VGGAMEMNT

**QDDSSRC (Display Files):**
- VGMENU.DSPF → VGMENU
- VGGAMELST.DSPF → VGGAMELST
- VGGAMED.DSPF → VGGAMED

**QCLSRC (CL Programs):**
- BLDSRVPGM.CLLE → BLDSRVPGM
- BLDVGCOL.CLLE → BLDVGCOL
- VGMENU.CLLE → VGMENU

### Step 4: Create Database Objects

Run the SQL scripts in order using ACS Run SQL Scripts or RUNSQLSTM:

```sql
-- Set the current library
CL: CHGCURLIB CURLIB(VGCOLLECT);

-- Create tables
RUNSQLSTM SRCSTMF('/path/to/sql/platforms.sql');
RUNSQLSTM SRCSTMF('/path/to/sql/genres.sql');
RUNSQLSTM SRCSTMF('/path/to/sql/games.sql');
RUNSQLSTM SRCSTMF('/path/to/sql/views.sql');

-- Load sample data (optional but recommended)
RUNSQLSTM SRCSTMF('/path/to/sql/sample_data.sql');
```

**Alternative: Run SQL directly in ACS Run SQL Scripts**

Open each SQL file in ACS Run SQL Scripts and execute them in order:
1. platforms.sql
2. genres.sql
3. games.sql
4. views.sql
5. sample_data.sql (optional)

### Step 5: Compile Build Programs

First, compile the build CL programs:

```
CRTBNDCL PGM(VGCOLLECT/BLDSRVPGM) +
         SRCFILE(VGCOLLECT/QCLSRC) +
         SRCMBR(BLDSRVPGM)

CRTBNDCL PGM(VGCOLLECT/BLDVGCOL) +
         SRCFILE(VGCOLLECT/QCLSRC) +
         SRCMBR(BLDVGCOL)
```

### Step 6: Build the Application

Run the build program:

```
CALL VGCOLLECT/BLDVGCOL PARM('VGCOLLECT')
```

This will:
1. ✅ Compile service program modules (VGDBSRV, VGVALSRV)
2. ✅ Create service program (VGSRVPGM)
3. ✅ Create binding directory (VGCOLLECT)
4. ✅ Create display files (VGMENU, VGGAMELST, VGGAMED)
5. ✅ Compile RPG programs (VGGAMELST, VGGAMEMNT)
6. ✅ Compile CL programs (VGMENU)

### Step 7: Verify Installation

Check that all objects were created:

```
WRKOBJ OBJ(VGCOLLECT/*) OBJTYPE(*ALL)
```

You should see:
- **Service Program:** VGSRVPGM
- **Modules:** VGDBSRV, VGVALSRV
- **Binding Directory:** VGCOLLECT
- **Display Files:** VGMENU, VGGAMELST, VGGAMED
- **Programs:** VGMENU, VGGAMELST, VGGAMEMNT
- **Tables:** GAMES, PLATFORMS, GENRES
- **Views:** V_GAME_DETAILS, V_COLLECTION_STATS

## Running the Application

### Start the Application

```
CALL VGCOLLECT/VGMENU
```

### Main Menu

You'll see the main menu with these options:

```
                    VIDEO GAME COLLECTION
                         Main Menu

     Select one of the following:

          1. Manage Games
          2. View Collection Statistics
          3. Platform Management
          4. Genre Management

          90. Exit

     Selection  . . . . . :

     F3=Exit
```

### Using the Application

**Option 1: Manage Games**
- Browse your game collection
- Search by title or filter by platform
- Add new games (F6)
- Edit existing games (Option 2)
- Delete games (Option 4)
- Display game details (Option 5)

## Troubleshooting

### Build Errors

**Problem:** "Member not found" errors during build

**Solution:** Verify all source members are uploaded to the correct source files with the correct member names.

---

**Problem:** "Copybook not found" errors

**Solution:** Ensure QRPGLEREF source file exists and contains the copybook members.

---

**Problem:** SQL errors during table creation

**Solution:** Check that you have authority to create tables and that the library exists.

### Runtime Errors

**Problem:** "Program not found" when calling VGGAMEMNT

**Solution:** Ensure VGGAMEMNT was compiled successfully. Check the build log.

---

**Problem:** "File not found" errors

**Solution:** Verify all display files were created successfully.

---

**Problem:** SQL errors when accessing data

**Solution:** Verify tables were created and sample data was loaded.

## Verification Tests

### Test 1: View Sample Data

```sql
SELECT * FROM VGCOLLECT.GAMES;
SELECT * FROM VGCOLLECT.PLATFORMS;
SELECT * FROM VGCOLLECT.GENRES;
```

### Test 2: View Game Details

```sql
SELECT * FROM VGCOLLECT.V_GAME_DETAILS;
```

### Test 3: Check Collection Stats

```sql
SELECT * FROM VGCOLLECT.V_COLLECTION_STATS;
```

### Test 4: Run the Application

```
CALL VGCOLLECT/VGMENU
```

Select option 1 to view the game list. You should see the sample games if you loaded the sample data.

## Uninstallation

To remove the application:

```
DLTLIB LIB(VGCOLLECT)
```

This will delete the library and all objects within it.

## Support

For issues or questions:
1. Check the README.md for detailed documentation
2. Review the PROJECT_SUMMARY.md for architecture details
3. Examine the source code comments for implementation details

## Next Steps

After installation:
1. Explore the sample data
2. Add your own games
3. Customize the application for your needs
4. Review the source code to understand ILE concepts

Enjoy managing your video game collection!