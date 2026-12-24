# Design Document (DDS)
**Project:** Pindiz Player Records · CS181L Application of ICT Lab, Fall 2026
This document explains **how** the system is built. The requirements are in [SRS.md](SRS.md).

---

## 1. Architecture
Two parts that show the same data, with **no connection** between them:

```
            ESPNcricinfo + thepindiz.com  (real public data)
                          │
            ┌─────────────┴─────────────┐
            ▼                           ▼
   website/ (HTML + CSS)        database/Pindiz.accdb (Access)
   shows the data               stores and checks the data
   4 pages, static              3 tables, 6 queries,
   form = demonstration only    2 forms, 1 report
            ▲                           │
            └──── numbers copied by hand ┘
```
**Why separate?** The brief does not ask for a live connection. A static website opens on any computer with no setup, and Access checks the data before it is saved.

---

## 2. Website design
### 2.1 Page plan (site map)
```
                 index.html (Home)
          ┌──────────┼──────────┐
   players.html  entry.html  findings.html
```
Every page links to every other page through the same `<nav>` menu.

| Page | Main parts |
|---|---|
| Home (index.html) | Hero card with logo, season summary, top run scorer, top wicket taker, squad by role, 10 results, results table, list of pages |
| Players (players.html) | 19 photo cards, totals table |
| Entry Form (entry.html) | Red "Demonstration only - data is not saved" box, form to add a match record, form to add a player |
| Findings (findings.html) | 4 big numbers, 3 findings, leaders tables, the six queries, data checks |

### 2.2 Page layout (every page)
```
┌──────────────────────────────────────────────────┐
│ header:  [logo] Pindiz Records   Home Players … 🌙│
├──────────────────────────────────────────────────┤
│ main:   rows of white rounded cards              │
│         (grid: 2, 3 or 4 cards per row)          │
├──────────────────────────────────────────────────┤
│ footer: data source · GitHub link                │
└──────────────────────────────────────────────────┘
```

### 2.3 CSS design
| Kind | Where | Example |
|---|---|---|
| External | `style.css`, linked by all 4 pages | `.card { background-color: #ffffff; border-radius: 28px; }` |
| Internal | `<style>` in findings.html | `.number` (orange circle), `.highlight` (orange border) |
| Inline | entry.html, index.html | the red warning box; `style="width: 10%"` on the win-rate line |

**Colours:**
| Colour | Use |
|---|---|
| `#e9e9e9` | page background |
| `#ffffff` | cards |
| `#111111` | text and the hero card |
| `#ff4400` | team orange: wins, highlights |
| `#666666` | small labels (`#a3a3a3` in dark mode) |

**Font:** Bricolage Grotesque (Google Fonts), with Arial as the fallback.

**Layout:** CSS `grid` for rows of cards, `flex` for the header, `position: absolute` for the logo and round button in the hero card.

**Screen sizes:**
| Screen | Cards per row |
|---|---|
| Laptop | 3–4 |
| Tablet (under 1000 px) | 2 |
| Phone (under 750 px) | 1 |

**Dark mode:** `dark-mode.js` adds `class="dark"` to `<body>` and saves the choice in `localStorage`. Section 13 of `style.css` gives `body.dark` dark colours.

### 2.4 Design principles (why it is easy to use)
| Principle | How the code does it |
|---|---|
| Clean | White rounded cards on a light grey page; one team colour (`#ff4400`) only for things that matter |
| White space | Content is at most 1100 px wide and centred; 20 px gap between cards; 24 px padding inside each card |
| Readable | 16 px body text with line height 1.6; extra-bold titles and big numbers |
| Easy navigation | The same 4-link menu at the top of every page; the current page is shown in black |
| Works everywhere | Cards go from 4 per row on a laptop to 2 on a tablet and 1 on a phone |
| Simple files | One HTML file per page, one stylesheet, one tiny script, images named by PlayerID |

### 2.5 Folder structure
```
website/
├── index.html  players.html  entry.html  findings.html
├── style.css       one stylesheet, 13 numbered sections
├── dark-mode.js    the moon / sun button
└── images/         logo.png, 101.jpg … 119.jpg (photo number = PlayerID)
```

---

## 3. Database design
### 3.1 Entity relationship diagram
```
┌──────────────┐        ┌──────────────────┐        ┌──────────────┐
│   Players    │        │   Performances   │        │   Matches    │
├──────────────┤        ├──────────────────┤        ├──────────────┤
│ PK PlayerID  │1      ∞│ PK PerformanceID │∞      1│ PK MatchID   │
│ PlayerName * │────────│ FK PlayerID      │────────│ MatchDate *  │
│ Role         │        │ FK MatchID       │        │ Season       │
│ Country      │        │ Runs             │        └──────────────┘
└──────────────┘        │ Wickets          │
                        └──────────────────┘          * = Required
```
- One player has many performances, and one match has many performances.
- Performances is the table in the middle: each row says "this player, in this match, scored this".

### 3.2 Data dictionary
| Table | Field | Type | Key | Rule |
|---|---|---|---|---|
| Players | PlayerID | AutoNumber | Primary key | |
| | PlayerName | Short Text (50) | | Required |
| | Role | Short Text (20) | | `In ("Batter","Bowler","All-rounder","Wicketkeeper")` |
| | Country | Short Text (30) | | |
| Matches | MatchID | AutoNumber | Primary key | |
| | MatchDate | Date/Time | | Required |
| | Season | Short Text (10) | | PSL 2025 or PSL 2026 |
| Performances | PerformanceID | AutoNumber | Primary key | |
| | PlayerID | Number (Long Integer) | Foreign key → Players | Required |
| | MatchID | Number (Long Integer) | Foreign key → Matches | Required |
| | Runs | Number (Integer) | | `>=0 Or Is Null`, text "Runs cannot be negative." |
| | Wickets | Number (Integer) | | `Between 0 And 10 Or Is Null`, text "Wickets must be 0 to 10." |

**Records:**
| Table | Records | ID range |
|---|---|---|
| Players | 19 | 101–119 |
| Matches | 29 | 201–229 |
| Performances | 129 | 301–429 |

### 3.3 Relationships
| From (1) | To (many) | Referential integrity | Cascade delete |
|---|---|---|---|
| Players.PlayerID | Performances.PlayerID | On | Off |
| Matches.MatchID | Performances.MatchID | On | Off |

Cascade delete is **off**, so deleting a player by mistake can never wipe out their match records. Access refuses the delete instead.

---

## 4. Forms and report
| Object | Source | Purpose |
|---|---|---|
| frmPlayers | Players table | Enter or edit a player |
| frmPerformances | Performances table | Enter or edit one match record |
| rptPlayerRecords | qryPlayerMatchRecords | Grouped by PlayerName, sorted by date, with Sum of Runs and Wickets. Exported as rptPlayerRecords.pdf |

---

## 5. Queries and their SQL
All six are made in **Query Design**; the brief does not require SQL scripts. Access writes the SQL by itself (Home → View → **SQL View**). It is listed here in case the teacher asks.

**1. qryFifties: scenario, runs target (10 rows)**
```sql
SELECT Players.PlayerName, Performances.Runs
FROM Players INNER JOIN Performances ON Players.PlayerID = Performances.PlayerID
WHERE Performances.Runs >= 50
ORDER BY Performances.Runs DESC;
```
**2. qryStrongestToWeakest: scenario, highest score first (105 rows)**
```sql
SELECT Players.PlayerName, Performances.Runs
FROM Players INNER JOIN Performances ON Players.PlayerID = Performances.PlayerID
WHERE Performances.Runs Is Not Null
ORDER BY Performances.Runs DESC;
```
**3. qry2026ThirtyPlus: AND (19 rows)**
```sql
SELECT Players.PlayerName, Matches.MatchDate, Performances.Runs
FROM Matches INNER JOIN (Players INNER JOIN Performances
     ON Players.PlayerID = Performances.PlayerID) ON Matches.MatchID = Performances.MatchID
WHERE Matches.MatchDate >= #1/1/2026# AND Performances.Runs >= 30
ORDER BY Performances.Runs DESC;
```
**4. qryTwoPlayers: OR (20 rows)**
```sql
SELECT Performances.PlayerID, Players.PlayerName, Performances.MatchID, Performances.Runs, Performances.Wickets
FROM Players INNER JOIN Performances ON Players.PlayerID = Performances.PlayerID
WHERE Performances.PlayerID = 101 OR Performances.PlayerID = 105
ORDER BY Performances.PlayerID;
```
**5. qryBowlers: selected fields and sorting (6 rows)**
```sql
SELECT Players.PlayerName, Players.Country
FROM Players
WHERE Players.Role = "Bowler"
ORDER BY Players.PlayerName;
```
**6. qryPlayerMatchRecords: related tables (129 rows)**
```sql
SELECT Players.PlayerName, Players.Role, Matches.MatchDate, Matches.Season, Performances.Runs, Performances.Wickets
FROM Matches INNER JOIN (Players INNER JOIN Performances
     ON Players.PlayerID = Performances.PlayerID) ON Matches.MatchID = Performances.MatchID
ORDER BY Players.PlayerName, Matches.MatchDate;
```
**Fixed date used in a query:** 1 January 2026 (qry2026ThirtyPlus).

---

## 6. Design decisions
1. **A separate Matches table.** If the date were typed into every performance, the same date would repeat up to 11 times, and one typo would split one match into two. With a Matches table, each date is typed once and linked by MatchID.
2. **Empty, not 0, for "did not bat / did not bowl".** A bowler who did not bat did not score 0. Leaving Runs empty keeps the totals honest, and `Is Not Null` lets queries skip those rows.
3. **Static website instead of a server.** Our proposal planned Python (Flask) and MySQL. The final brief asks for HTML/CSS and Access with no server, so the website became static and real data entry moved to the Access forms.

---

## 7. Version control and deployment
| Step | Tool | What happens |
|---|---|---|
| 1. Save work | Git | Each change is saved as a commit with a short message |
| 2. Share | GitHub | Commits are pushed to https://github.com/haiderimran019/pindiz-records. Changes go on a branch and are merged into `main` through a pull request |
| 3. Publish | Vercel | Vercel is linked to the GitHub repo. Every merge into `main` rebuilds the site automatically at https://pindiz-records.vercel.app |

**Checking the numbers:** the website numbers are typed by hand, so `tests/check_site.py` loads the CSV files, runs the six queries from section 5 and compares the answers with the four pages. GitHub runs it on every pull request.

`vercel.json` has one setting, `"outputDirectory": "website"`, which tells Vercel that the website files are in the `website` folder. There is no build step: Vercel serves the same HTML, CSS and images that open from the folder.

