# Project report (draft)
Copy this into Word, add the screenshots, and save as PDF.
Things to fill in are in (brackets).

**Project title:** Pindiz Player Records
**Group number:** (XX)
**Members:** (name, registration number) × 4
**Course:** CS181L Application of ICT Lab, Fall 2026 · Instructor: Moqadus Batool

---

## 1. Problem, objectives and users
**Problem.** The match records of Pindiz players are spread across many online scorecards. It is slow to find one player's recent runs and wickets, and hard to compare players or spot mistakes.

**Intended users.** The team's coaches and analysts, and fans who follow the team.

**Objectives.**
1. Keep every player's details and recent PSL match records in one organised database.
2. Answer useful questions quickly: who scored fifties, who is strongest, how two players compare.
3. Show the information on a simple, clear website that works on a computer and a phone.

**Features.** Home page with team results, player cards with photos, player totals, a demonstration entry form, a findings page, and a dark mode button that works on phones and computers. In Access: 3 related tables, 6 queries, 2 forms and 1 report.

## 2. Website page plan
```
                 index.html (Home)
          ┌──────────┼──────────┐
   players.html  entry.html  findings.html
```
Every page has the same header, menu (nav) and footer, so any page can be reached from any other.

| Page | Content |
|---|---|
| Home | Welcome box with logo, team results tiles, results table, list of pages |
| Players | 19 photo cards, table of each player's matches, runs and wickets |
| Entry Form | "Demonstration only - data is not saved", Add a match record form, Add a new player form |
| Findings | Number tiles, 3 findings, leaders tables, list of queries, data checks |

## 3. Database design (data dictionary)
| Table | Field | Type | Key / rule |
|---|---|---|---|
| Players | PlayerID | AutoNumber | Primary key |
| | PlayerName | Short Text | Required |
| | Role | Short Text | Must be Batter, Bowler, All-rounder or Wicketkeeper |
| | Country | Short Text | |
| Matches | MatchID | AutoNumber | Primary key |
| | MatchDate | Date/Time | Required |
| | Season | Short Text | PSL 2025 or PSL 2026 |
| Performances | PerformanceID | AutoNumber | Primary key |
| | PlayerID | Number (Long Integer) | Foreign key → Players, Required |
| | MatchID | Number (Long Integer) | Foreign key → Matches, Required |
| | Runs | Number | `>=0 Or Is Null` (empty = did not bat) |
| | Wickets | Number | `Between 0 And 10 Or Is Null` (empty = did not bowl) |

**Relationships:** Players 1 → many Performances, Matches 1 → many Performances. Referential integrity ON, cascade delete OFF.
(Screenshot: Relationships window)

## 4. Queries, forms and report
| Object | Purpose |
|---|---|
| qryFifties | Scenario 1: innings that reached the target of 50 runs (10 rows) |
| qryStrongestToWeakest | Scenario 2: every innings from highest to lowest score (105 rows) |
| qry2026ThirtyPlus | AND: PSL 2026 matches (date on or after **1 January 2026**) **and** 30+ runs (19 rows) |
| qryTwoPlayers | OR: records of player 101 **or** player 105, to compare them (20 rows) |
| qryBowlers | Selected fields and sorting: bowlers' names and countries, A to Z (6 rows) |
| qryPlayerMatchRecords | Related tables: name, role, date, season, runs and wickets from all 3 tables (129 rows) |
| frmPlayers | Enter or edit a player |
| frmPerformances | Enter or edit one match record |
| rptPlayerRecords | Based on qryPlayerMatchRecords: each player's matches with total runs and wickets |

Fixed date used in query criteria: **1 January 2026** (qry2026ThirtyPlus).
(Screenshots: each query result, both forms, report preview)

## 5. Two design decisions
1. **A separate Matches table.** At first the match date was typed into every match record. The same date was then repeated up to 11 times (once per player), and one typo would split one match into two. Moving dates into their own Matches table means each date is typed once and linked by MatchID.
2. **Empty instead of 0 for "did not bat / did not bowl".** A bowler who did not bat did not score 0. Leaving Runs empty keeps averages honest and lets queries like qryStrongestToWeakest skip those rows with `Is Not Null`.

## 6. One requirement conflict and its resolution
Users wanted to **add records on the website**, but the brief says the website must not save data and must not need server-side programming. Our first version used a Python server so the website could save records. We resolved the conflict by making the website a static demonstration (clearly labelled "Demonstration only - data is not saved") and doing real data entry in the Access forms, which also check the data with validation rules.

## 7. Testing
| # | Test | Input | Expected | Actual |
|---|---|---|---|---|
| 1 | Navigation | Click every menu link on all 4 pages | Each page opens | (Pass) |
| 2 | Images | Open Players | 19 photos and the logo show | (Pass) |
| 3 | Folder moved | Copy the folder to the Desktop and open index.html | Links and images still work | (Pass) |
| 4 | Valid entry | frmPerformances: player 101, match 229, 30 runs | Record saved | (Pass) |
| 5 | Missing required value | frmPlayers: no PlayerName | Access refuses the record | (Pass) |
| 6 | Invalid number | frmPerformances: 15 wickets | "Wickets must be 0 to 10." | (Pass) |
| 7 | Unmatched foreign key | frmPerformances: PlayerID 999 | Access refuses: no matching player | (Pass) |
| 8 | Edit | Change test record to 35 runs | Table shows 35 | (Pass) |
| 9 | Delete | Delete only the test record | Gone; the other 129 records unchanged | (Pass) |

(Screenshot each test.)

## 8. One improvement made after testing
**Problem found:** in testing, Access accepted a match record with **15 wickets**, which is impossible in a T20 match (only 10 batters can be out).
**Fix:** we added the validation rule `Between 0 And 10 Or Is Null` to Wickets.
**Check:** the same test was run again and Access now refuses it with "Wickets must be 0 to 10." (Screenshots: before and after.)

## 9. Matching example across the website and database
Mohammad Rizwan (PlayerID 101) appears on the Players page with **10 matches, 204 runs**.
In Access, frmPlayers shows record 101; qryTwoPlayers shows his 10 records; rptPlayerRecords shows his total of 204 runs.
This transfer is **manual**: the data was entered into Access, and the same numbers were typed into the website.

## 10. Resources
| Resource | Used for |
|---|---|
| 4 group members | see contribution table |
| HTML and CSS | the 4 pages and their design |
| A little JavaScript | the dark mode button only (dark-mode.js, about 10 lines) |
| Visual Studio Code, Google Chrome | writing and testing the pages |
| Microsoft Access (version) | tables, relationships, queries, forms, report |
| ESPNcricinfo Statsguru | the match records |
| thepindiz.com | squad list, logo and photos |
| GitHub and Vercel | sharing our files and a live copy of the website |
| Course lab manuals | HTML, CSS and Access steps |

**Why these tools:** HTML/CSS and Access are the tools the course teaches; a static website opens on any computer with no setup, and Access checks the data (keys, Required, validation rules) before it is saved.

## 11. Member contributions
| Member | Contribution |
|---|---|
| (Member 1) | HTML pages |
| (Member 2) | CSS and design |
| (Member 3) | Access tables, relationships, data import |
| (Member 4) | Access queries, forms, report, testing |

## 12. How our work shows CCA-1 and CCA-5
- **CCA-1 Range of resources:** we combined 4 members, user needs, HTML/CSS, a code editor and browser, Microsoft Access, real data from ESPNcricinfo and photos from the team website (resource list above).
- **CCA-5 Familiarity:** we applied the taught principles (page design, data types, keys, relationships, validation) to a new domain, cricket records. We explained two design decisions (section 5) and showed an improvement backed by testing (section 8).

## 13. Limitation and sources
Ten matches is a small sample: it shows recent form, not true ability. Some players have very few PSL matches (Jalat Khan 1, Amad Butt and Razaullah Khan 2).
Sources: ESPNcricinfo Statsguru (match records), thepindiz.com (squad, logo, photos).
