# Building the Access database, step by step

Microsoft Access only runs on **Windows**. One member with a Windows PC follows these steps.
The 3 CSV files in this folder hold all the data, so nothing has to be typed by hand.

**Database file name:** `Pindiz.accdb` (save it in this `database` folder)

---

## The design (3 tables, 2 one-to-many relationships)

```
Players (1) ────< (many) Performances (many) >──── (1) Matches
```
- One player has many match records.
- One match has many match records (one for each player who played).

### Players  (19 records, from players.csv)
| Field | Data type | Rules |
|---|---|---|
| PlayerID | AutoNumber | Primary key |
| PlayerName | Short Text (50) | **Required = Yes** |
| Role | Short Text (20) | Validation rule: `In ("Batter","Bowler","All-rounder","Wicketkeeper")` |
| Country | Short Text (30) | |

### Matches  (29 records, from matches.csv)
| Field | Data type | Rules |
|---|---|---|
| MatchID | AutoNumber | Primary key |
| MatchDate | Date/Time (Short Date) | **Required = Yes** |
| Season | Short Text (10) | PSL 2025 or PSL 2026 |

### Performances  (129 records, from performances.csv)
| Field | Data type | Rules |
|---|---|---|
| PerformanceID | AutoNumber | Primary key |
| PlayerID | Number (Long Integer) | Foreign key to Players. Required = Yes |
| MatchID | Number (Long Integer) | Foreign key to Matches. Required = Yes |
| Runs | Number (Integer) | Validation rule: `>=0 Or Is Null`. Validation text: `Runs cannot be negative.` |
| Wickets | Number (Integer) | Validation rule: `Between 0 And 10 Or Is Null`. Validation text: `Wickets must be 0 to 10.` |

An empty Runs cell means the player did not bat. An empty Wickets cell means they did not bowl.
For PlayerID and MatchID, set **Default Value** to empty (delete the 0 Access puts there).

---

## Step 1: Make the 3 tables
1. Open Access → **Blank database** → name it `Pindiz.accdb` → Create.
2. **Create → Table Design**. Type the fields and types from the tables above.
3. Right-click the ID field → **Primary Key**.
4. Click each field and set **Required**, **Validation Rule** and **Validation Text** at the bottom.
5. Save as `Players`, `Matches`, `Performances`. Close all tables.

## Step 2: Bring in the data (in this order: Players, Matches, Performances)
1. **External Data → New Data Source → From File → Text File**.
2. Pick the CSV file. Choose **Append a copy of the records to the table** and pick the matching table.
3. Choose **Delimited** → **Comma** → tick **First Row Contains Field Names**.
4. For matches.csv only: click **Advanced…** and set **Date Order = YMD**, **Date Delimiter = -**, tick **Four Digit Years**.
5. Finish. Open the table and check: first PlayerID is **101**, first MatchID is **201**, first PerformanceID is **301**.

## Step 3: Relationships
1. **Database Tools → Relationships**. Add all 3 tables.
2. Drag **Players.PlayerID** onto **Performances.PlayerID**.
   Tick **Enforce Referential Integrity**. Leave **Cascade Delete** OFF. Click Create.
3. Drag **Matches.MatchID** onto **Performances.MatchID**. Same settings.
4. You should see `1` and `∞` on each line. Save. **Screenshot this window** for the report.

## Step 4: The 6 saved queries (Create → Query Design)
| Save as | Tables | Fields | Criteria / Sort |
|---|---|---|---|
| qryFifties | Players, Performances | PlayerName, Runs | Runs: `>=50`. Sort Runs Descending |
| qryStrongestToWeakest | Players, Performances | PlayerName, Runs | Runs: `Is Not Null`. Sort Runs Descending |
| qry2026ThirtyPlus (AND) | all 3 tables | PlayerName, MatchDate, Runs | MatchDate: `>=#01/01/2026#` **and** Runs: `>=30` (same Criteria row). Sort Runs Descending |
| qryTwoPlayers (OR) | Players, Performances | PlayerID, PlayerName, MatchID, Runs, Wickets | PlayerID: `101` on the Criteria row, `105` on the **or** row. Sort PlayerID Ascending |
| qryBowlers (selected fields + sort) | Players | PlayerName, Country, Role | Role: `"Bowler"` (untick Show). Sort PlayerName Ascending |
| qryPlayerMatchRecords (related tables) | all 3 tables | PlayerName, Role, MatchDate, Season, Runs, Wickets | Sort PlayerName Ascending, then MatchDate Ascending |

Adding the Players table shows each player's **name** instead of only a number. Access joins the tables by itself because of the relationships from Step 3.
The SQL that Access writes for each query (Home → View → **SQL View**) is in [docs/DDS.md](../docs/DDS.md), section 5, in case the teacher asks.

Expected rows: 10, 105, 19, 20, 6, 129. The fixed date used in a query is **1 January 2026** (qry2026ThirtyPlus).

## Step 5: The 2 forms (Create → Form Wizard)
1. **frmPlayers**: table Players, all fields → Columnar → name it `frmPlayers`.
2. **frmPerformances**: table Performances, all fields → Columnar → name it `frmPerformances`.
   (Optional, looks better: in Design View right-click the PlayerID box → **Change To → Combo Box**,
   then set Row Source to `SELECT PlayerID, PlayerName FROM Players;`, Column Count 2, Column Widths `0cm;4cm`.)

## Step 6: The report (Create → Report Wizard)
1. Source: **qryPlayerMatchRecords**. Fields: PlayerName, MatchDate, Season, Runs, Wickets.
2. Group by **PlayerName**. Sort by MatchDate.
3. **Summary Options** → tick **Sum** for Runs and Wickets.
4. Name it `rptPlayerRecords`. Check: Mohammad Amir's wickets total is 12, Kamran Ghulam's runs total is 271.
5. **External Data → PDF or XPS** → save as `rptPlayerRecords.pdf` in this folder.

## Step 7: Tests (screenshot each one for the report)
| Test | Do this | Expected result |
|---|---|---|
| Valid entry | frmPerformances: player 101, match 229, runs 30 | Saved |
| Missing required value | frmPlayers: leave PlayerName empty, save | Access refuses: field is required |
| Invalid number | frmPerformances: wickets 15 | Access shows "Wickets must be 0 to 10." |
| Unmatched foreign key | frmPerformances: PlayerID 999 | Access refuses: no related record in Players |
| Edit | Change the valid test record's runs to 35 | Table shows 35 |
| Delete | Delete only that test record | Record is gone, other 129 rows unchanged |

Close Access before copying `Pindiz.accdb` into the submission ZIP.
