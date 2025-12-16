# Video Game Collection Management System

A comprehensive IBM i application demonstrating ILE concepts, SQL tables and indexes, menu and display files for managing a video game collection.

## Overview

This application showcases modern IBM i development practices including:
- **ILE (Integrated Language Environment)** architecture with service programs
- **Db2 for i** SQL tables with proper constraints and indexes
- **DDS Display Files** for user interface
- **RPG ILE** for business logic and UI controllers
- **CL Programs** for menu control and build automation
- **Separation of Concerns** - Business logic in service programs, UI in separate programs

## Architecture

### Database Layer (SQL)
- **PLATFORMS** - Gaming platforms/consoles
- **GENRES** - Game genres
- **GAMES** - Main game collection with foreign keys
- **V_GAME_DETAILS** - View with joined data
- **Indexes** - Performance optimization on key fields

### Business Logic Layer (Service Programs)
- **VGDBSRV** - Database operations (CRUD for games, platforms, genres)
- **VGVALSRV** - Validation logic with user-friendly error messages
- **VGSRVPGM** - Combined service program
- **VGCOLLECT** - Binding directory

### Presentation Layer (Display Files & Programs)
- **VGMENU** - Main menu (CL program + display file)
- **VGGAMELST** - Game list with subfile (RPG program + display file)
- **VGGAMEMNT** - Game maintenance (RPG program + display file)

## Directory Structure

```
.
├── sql/                    # SQL DDL files
│   ├── platforms.sql       # Platform table definition
│   ├── genres.sql          # Genre table definition
│   ├── games.sql           # Games table with constraints
│   ├── views.sql           # Database views
│   └── sample_data.sql     # Sample data for testing
├── qrpgleref/              # RPG copybooks
│   ├── VGDBSRV_H.RPGLEINC  # Database service header
│   └── VGVALSRV_H.RPGLEINC # Validation service header
├── qrpglesrc/              # RPG ILE source
│   ├── VGDBSRV.RPGLE       # Database service implementation
│   ├── VGVALSRV.RPGLE      # Validation service implementation
│   ├── VGGAMELST.RPGLE     # Game list program (UI controller)
│   └── VGGAMEMNT.RPGLE     # Game maintenance program (UI controller)
├── qddssrc/                # DDS source
│   ├── VGMENU.DSPF         # Main menu display file
│   ├── VGGAMELST.DSPF      # Game list display file
│   └── VGGAMED.DSPF        # Game maintenance display file
└── qclsrc/                 # CL source
    ├── BLDSRVPGM.CLLE      # Build service program
    ├── BLDVGCOL.CLLE       # Build entire application
    └── VGMENU.CLLE         # Main menu program

```

## Installation

### Prerequisites
- IBM i 7.3 or higher
- Authority to create libraries and objects
- SQL access to create tables

### Step 1: Create Library
```
CRTLIB LIB(VGCOLLECT) TEXT('Video Game Collection')
```

### Step 2: Upload Source Files
Upload all source files to the appropriate source physical files:
- SQL files → Run via RUNSQLSTM or ACS Run SQL Scripts
- QRPGLEREF → Create source file and add members
- QRPGLESRC → Create source file and add members
- QDDSSRC → Create source file and add members
- QCLSRC → Create source file and add members

### Step 3: Create Database Objects
Run the SQL scripts in order:
```sql
-- Run in ACS Run SQL Scripts or via RUNSQLSTM
-- Set current library to VGCOLLECT first

-- Create tables
RUNSQLSTM SRCSTMF('/path/to/sql/platforms.sql')
RUNSQLSTM SRCSTMF('/path/to/sql/genres.sql')
RUNSQLSTM SRCSTMF('/path/to/sql/games.sql')
RUNSQLSTM SRCSTMF('/path/to/sql/views.sql')

-- Load sample data (optional)
RUNSQLSTM SRCSTMF('/path/to/sql/sample_data.sql')
```

### Step 4: Build Application
```
CALL VGCOLLECT/BLDVGCOL PARM('VGCOLLECT')
```

This will:
1. Compile service program modules (VGDBSRV, VGVALSRV)
2. Create service program (VGSRVPGM)
3. Create binding directory (VGCOLLECT)
4. Create display files (VGMENU, VGGAMELST, VGGAMED)
5. Create RPG programs (VGGAMELST, VGGAMEMNT)
6. Create CL programs (VGMENU)

## Usage

### Starting the Application
```
CALL VGCOLLECT/VGMENU
```

### Main Menu Options
1. **Manage Games** - View, add, edit, delete games
2. **View Collection Statistics** - (Future enhancement)
3. **Platform Management** - (Future enhancement)
4. **Genre Management** - (Future enhancement)
90. **Exit** - Exit application

### Game Management Features
- **List Games** - Browse all games with search/filter
- **Add Game** - Add new game to collection
- **Edit Game** - Modify existing game details
- **Delete Game** - Remove game from collection
- **Display Game** - View game details (read-only)

### Search/Filter Options
- Search by title (partial match)
- Filter by platform
- Combined title and platform search

## Database Schema

### GAMES Table
| Column | Type | Description |
|--------|------|-------------|
| GAME_ID | INTEGER | Primary key (auto-generated) |
| TITLE | VARCHAR(100) | Game title (required) |
| PLATFORM_ID | INTEGER | Foreign key to PLATFORMS |
| GENRE_ID | INTEGER | Foreign key to GENRES |
| PUBLISHER | VARCHAR(50) | Publisher name |
| RELEASE_DATE | DATE | Original release date |
| PURCHASE_DATE | DATE | Date purchased |
| PURCHASE_PRICE | DECIMAL(7,2) | Purchase price |
| CONDITION | CHAR(1) | M/E/G/F/P (Mint to Poor) |
| COMPLETE | CHAR(1) | Y/N (Complete in box) |
| RATING | DECIMAL(3,1) | Personal rating 0.0-10.0 |
| NOTES | VARCHAR(500) | Additional notes |

### PLATFORMS Table
| Column | Type | Description |
|--------|------|-------------|
| PLATFORM_ID | INTEGER | Primary key (auto-generated) |
| PLATFORM_CODE | CHAR(10) | Unique platform code |
| PLATFORM_NAME | VARCHAR(50) | Platform name |
| MANUFACTURER | VARCHAR(50) | Manufacturer |
| RELEASE_YEAR | SMALLINT | Year released |

### GENRES Table
| Column | Type | Description |
|--------|------|-------------|
| GENRE_ID | INTEGER | Primary key (auto-generated) |
| GENRE_CODE | CHAR(10) | Unique genre code |
| GENRE_NAME | VARCHAR(50) | Genre name |
| DESCRIPTION | VARCHAR(200) | Genre description |

## ILE Concepts Demonstrated

### Service Programs
- **Modularity** - Business logic separated into reusable modules
- **Encapsulation** - Data structures and procedures in copybooks
- **Binding** - Static binding via binding directory
- **Activation Groups** - Named activation group (VGCOLLECT) for resource sharing

### Procedure Exports
All service program procedures are exported and callable from any ILE program:
- `Game_Create()` - Create new game
- `Game_Read()` - Read game by ID
- `Game_Update()` - Update existing game
- `Game_Delete()` - Delete game
- `Game_List()` - Open cursor for game list
- `Platform_GetAll()` - Get all platforms
- `Genre_GetAll()` - Get all genres
- `Game_Validate()` - Validate game data

### Data Structures
- **Qualified DS** - All structures use QUALIFIED for namespace management
- **TEMPLATE** - Reusable data structure templates
- **LIKEDS** - Type-safe parameter passing

## Development Notes

### Adding New Features
1. Add business logic to appropriate service program module
2. Update copybook with new prototypes
3. Rebuild service program: `CALL BLDSRVPGM PARM('VGCOLLECT')`
4. Create/modify UI programs as needed
5. Rebuild application: `CALL BLDVGCOL PARM('VGCOLLECT')`

### Debugging
- Programs compiled with `DBGVIEW(*LIST)`
- Use STRDBG to debug RPG programs
- Check joblog for SQL errors (SQLCODE/SQLSTATE in Result_t)

### Best Practices Demonstrated
- ✅ Separation of business logic and UI
- ✅ Consistent error handling with Result_t structure
- ✅ Input validation before database operations
- ✅ Use of SQL constraints for data integrity
- ✅ Proper use of indexes for performance
- ✅ Named activation groups for resource management
- ✅ Copybooks for shared definitions
- ✅ Meaningful variable and procedure names

## Future Enhancements

- [ ] Collection statistics and reporting
- [ ] Platform management (add/edit/delete)
- [ ] Genre management (add/edit/delete)
- [ ] Export collection to CSV/Excel
- [ ] Import games from external sources
- [ ] Wishlist functionality
- [ ] Loan tracking (who borrowed what)
- [ ] Price tracking and value calculations
- [ ] Image support (cover art)
- [ ] Web service API for mobile access

## License

This is a demonstration application for educational purposes.

## Author

Created as a sample IBM i application demonstrating modern development practices.