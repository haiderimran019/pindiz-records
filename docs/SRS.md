# Software Requirements Specification (SRS)
**Project:** Pindiz Player Records (BSDS 08 Sports Performance Records)
**Course:** CS181L Application of ICT Lab, Fall 2026 · Instructor: Moqadus Batool
**Group 8** · **Live website:** https://pindiz-records.vercel.app

| Member | Reg. no. | Responsibility |
|---|---|---|
| Haider Imran (group leader) | 2620660 | HTML pages (with Fahad), documentation, Vercel deployment, Git and GitHub |
| Syed Fahad | 2620590 | HTML pages (with Haider) |
| Muzammil Amin Khan | 2620565 | CSS (`style.css`) |
| M. Bilal Ali | 2620570 | Database: Access tables, queries (SQL), forms, report and the CSV data |

---

## 1. Introduction
### 1.1 Purpose
This document says **what** the system must do. The design document ([DDS.md](DDS.md)) explains **how** it is built.

### 1.2 Problem
The Pindiz cricket team plays in the Pakistan Super League (PSL). Each player's runs and wickets are spread over many online scorecards. That makes it slow to see a player's recent form, compare two players, or spot a wrong number.

### 1.3 Scope
The system has two separate parts that show the **same data**:

| Part | Tool | What it does |
|---|---|---|
| Website | HTML + CSS | Shows the team, the players, a demonstration entry form and the findings |
| Database | Microsoft Access | Stores and checks the records, answers questions with queries, and prints a report |

The two parts are **not connected**. Records are entered in Access by hand, and the same numbers are typed into the website.

### 1.4 Users
| User | Needs |
|---|---|
| Coach / analyst | See each player's recent runs and wickets, compare players, find top performers |
| Fan | Browse the squad and the season results on a phone or computer |
| Data entry person (a group member) | Add, edit and delete match records safely, without typing impossible values |

### 1.5 Definitions
| Word | Meaning |
|---|---|
| Innings | One time a player bats in a match |
| Fifty | 50 or more runs in one innings |
| Duck | Out for 0 runs |
| Performance | One player's runs and wickets in one match |
| Static website | Plain HTML/CSS files with no server and no saved data |

---

## 2. Overall description
- **Product:** a 4-page website and one Access file, `Pindiz.accdb`.
- **Data:** 19 players, 29 match dates, 129 performance records. These are real public PSL records from ESPNcricinfo, used with the instructor's permission.
- **Operating environment:**
  - Website: any modern browser (Chrome, Edge, Safari, Firefox), on a computer or a phone, without internet. It is also published online at https://pindiz-records.vercel.app, so anyone with the link can open it.
  - Database: Microsoft Access 2016 or newer on Windows. Access has no Mac version; on a Mac it runs inside a Windows virtual machine, or on a lab PC.
- **Constraints (from the CCA brief):**
  - No server-side code, no live connection between the website and the database, and no VBA or macros.
  - The HTML form must state "Demonstration only - data is not saved".
  - Links and images must be relative, so they work when the folder moves.

---

## 3. Functional requirements

### 3.1 Website
| ID | Requirement |
|---|---|
| FR-1 | The website has 4 linked pages: Home, Players, Entry Form, Findings. |
| FR-2 | Every page has the same header with the logo and a menu that links to all 4 pages. The current page is highlighted. |
| FR-3 | Home shows the season summary (10 played, 1 won, 9 lost), the top run scorer, the top wicket taker, the squad by role, the 10 results in order, and a results table against each team. |
| FR-4 | Players shows a photo card for each of the 19 players (photo, name, role) and a table of totals (matches, runs, wickets). |
| FR-5 | Entry Form shows two labelled forms (add a match record, add a player). It states "Demonstration only - data is not saved". |
| FR-6 | Findings shows the key numbers, three findings, the leaders tables, the six queries, and the data checks. |
| FR-7 | Every image has alt text. |
| FR-8 | The website has a list (`<ul>`) and at least one data table (`<table>`). |
| FR-9 | The website uses external CSS (`style.css`), one internal CSS example (`<style>` in findings.html) and one inline CSS example (`style="..."`). |
| FR-10 | Optional extra: a moon / sun button switches between light and dark colours and remembers the choice. |

### 3.2 Database
| ID | Requirement |
|---|---|
| FR-11 | The database has 3 related tables: Players, Matches, Performances. |
| FR-12 | Each table has an AutoNumber primary key. The foreign keys are Number (Long Integer). |
| FR-13 | Two one-to-many relationships (Players → Performances, Matches → Performances), with referential integrity on and cascade delete off. |
| FR-14 | PlayerName and MatchDate are Required. |
| FR-15 | Wickets must be `Between 0 And 10 Or Is Null`, and Runs must be `>=0 Or Is Null`. Role must be one of the 4 roles. |
| FR-16 | At least 8 players, 8 matches and 16 performances (we have 19, 29 and 129). |
| FR-17 | Six saved select queries: 2 scenario queries (runs target, strongest to weakest), 1 AND, 1 OR, 1 with selected fields and sorting, 1 using related tables. |
| FR-18 | Two data-entry forms: frmPlayers and frmPerformances. |
| FR-19 | One query-based report, rptPlayerRecords, grouped by player with total runs and wickets, exported to PDF. |
| FR-20 | A user can enter, edit and delete one temporary record without changing the other records. |

---

## 4. Non-functional requirements
| ID | Requirement |
|---|---|
| NFR-1 Usability | Text is readable (16 px body text, strong contrast), and navigation is the same on every page. |
| NFR-2 Responsive | Pages work on a laptop, a tablet and a 320 px phone without scrolling sideways. |
| NFR-3 Portability | The folder can be copied anywhere and still works: relative links only, local images. |
| NFR-4 Simplicity | Code is beginner level and commented, so every member can explain it. |
| NFR-5 Data quality | Access rejects missing required values, impossible numbers and unmatched foreign keys. |
| NFR-6 Honesty | The website never claims to save data. |
| NFR-7 Sources | All borrowed data, photos and the font are acknowledged. |

---

## 5. Use cases
| # | Actor | Steps | Result |
|---|---|---|---|
| UC-1 Browse | Fan | Open index.html → click Players | Sees all 19 players with photos |
| UC-2 Find top players | Coach | Open Findings, or run qryStrongestToWeakest in Access | Sees the highest scores first |
| UC-3 Compare two players | Coach | Run qryTwoPlayers | Sees Rizwan's and Billings' 20 records together |
| UC-4 Add a record | Data entry | Open frmPerformances → type player, match, runs, wickets → save | Record saved if valid, refused if not |
| UC-5 Print totals | Coach | Open rptPlayerRecords → export PDF | One page per group of players, with sums |

---

## 6. Acceptance tests
These are the tests from the brief. The full table is in the report.

| Test | Expected result |
|---|---|
| Click every menu link and check every image | All pages open and all images show |
| Copy the folder to the Desktop and open index.html | Links and images still work |
| Valid entry in frmPerformances | Record saved |
| PlayerName left empty | Access refuses: field is required |
| Wickets = 15 | Access shows "Wickets must be 0 to 10." |
| PlayerID = 999 | Access refuses: no related record in Players |
| Edit, then delete the temporary record | Change shows; record removed; other 129 rows unchanged |
