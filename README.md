# Pindiz Player Records

A 4-page website and a Microsoft Access database that keep the records of every **Pindiz** (Rawalpindi) player in the PSL: who they are, which matches they played, and how many runs and wickets they got.

**Live website:** https://pindiz-records.vercel.app

CS181L Application of ICT Lab · Complex Computing Activity · BSDS 08 Sports Performance Records
Air University, Aerospace and Aviation Campus Kamra · Instructor: Moqadus Batool

---

## How to open it
- **Website:** open the `website` folder and double-click `index.html`. No internet or installation needed.
- **Database:** double-click `database/Pindiz.accdb` (Microsoft Access 2016 or newer, Windows).
  To build it from scratch, follow [database/ACCESS_GUIDE.md](database/ACCESS_GUIDE.md).

The website and the database show the **same data**, but they are separate: records are typed into Access by hand.
The Entry Form on the website says *Demonstration only - data is not saved*.

## Project structure
```
pak-cricket/
├── README.md            this file
├── REPORT.md            draft text for the PDF report
├── vercel.json          tells Vercel the website is in the "website" folder
├── website/
│   ├── index.html       Home: welcome, team results, list of pages
│   ├── players.html     Players: photo cards and a totals table
│   ├── entry.html       Entry Form: the demonstration forms
│   ├── findings.html    Findings: what our Access queries found
│   ├── style.css        the one shared stylesheet
│   └── images/          team logo + one photo per player (101.jpg ... 119.jpg)
└── database/
    ├── Pindiz.accdb     the Access database (built with ACCESS_GUIDE.md)
    ├── players.csv      19 players      ─┐
    ├── matches.csv      29 matches       ├─ the data, ready to import into Access
    ├── performances.csv 129 match records┘
    └── ACCESS_GUIDE.md  how to build the database, step by step
```

## The database
```
Players (1) ────< (many) Performances (many) >──── (1) Matches
```
| Table | Fields | Records |
|---|---|---|
| Players | **PlayerID** (AutoNumber), PlayerName (Required), Role, Country | 19 |
| Matches | **MatchID** (AutoNumber), MatchDate (Required), Season | 29 |
| Performances | **PerformanceID** (AutoNumber), PlayerID, MatchID, Runs (≥ 0), Wickets (0 to 10) | 129 |

- **Queries:** qryFifties, qryStrongestToWeakest, qry2026ThirtyPlus (AND), qryTwoPlayers (OR), qryBowlers (selected fields + sort), qryPlayerMatchRecords (all 3 tables)
- **Forms:** frmPlayers, frmPerformances
- **Report:** rptPlayerRecords (exported as rptPlayerRecords.pdf)

---

## Checklist: every requirement and where it is
| Requirement (from the brief) | Where |
|---|---|
| 4 linked pages with clear navigation | `<nav>` at the top of all 4 pages |
| Headings and paragraphs | every page |
| A list | Home: "What is on this website" (`<ul>`) |
| A local image with alt text | logo and all player photos (`images/`) |
| A data table | Home (results), Players (totals), Findings (queries, data checks) |
| A labelled demonstration form | Entry Form: every `<input>` has a `<label for="...">` |
| "Demonstration only - data is not saved" | Entry Form, red box at the top |
| External CSS | `style.css`, linked by all 4 pages |
| Internal CSS | `<style>` in findings.html (`.number`, `.highlight`) |
| Inline CSS | `style="..."` on the red box in entry.html, and the win-rate line on Home (`style="width: 10%"`) |
| Relative links that work when the folder moves | all links are like `players.html`, `images/101.jpg` |
| 3 related tables, 2 one-to-many relationships | Access: Players, Matches, Performances |
| AutoNumber primary keys, Long Integer foreign keys | Access table design |
| Referential integrity on, cascade delete off | Access Relationships window |
| One Required field, one numeric validation rule | PlayerName Required; Wickets `Between 0 And 10` |
| At least 8 + 8 + 16 records | 19 + 29 + 129 |
| 6 saved select queries (2 scenario, AND, OR, sort, related tables) | see list above |
| 2 data-entry forms, 1 query-based report as PDF | frmPlayers, frmPerformances, rptPlayerRecords |
| Testing: navigation, valid entry, missing value, invalid number, unmatched foreign key | REPORT.md, section 7 |
| Enter, edit and delete one temporary record | ACCESS_GUIDE.md, step 7 |
| Report, README, ZIP | REPORT.md → PDF; this file; `BSCS_GroupXX_PindizPlayerRecords.zip` |

---

## Who explains what
| Member | Part | Must be able to explain |
|---|---|---|
| (Member 1) | HTML pages | header / nav / main / footer, `<table>`, `<ul>`, `<img alt>`, `<form>` and `<label for>`, relative links |
| (Member 2) | CSS and design | external vs internal vs inline CSS, `.card` (white box with big rounded corners), `grid` rows of cards, `flex` header, `position: absolute` in the hero card, `:hover`, `opacity`, the Google font, the tablet and phone `@media` rules |
| (Member 3) | Access tables and relationships | data types, AutoNumber vs Long Integer, primary and foreign keys, Required, validation rules, referential integrity |
| (Member 4) | Access queries, forms, report, testing | each query's criteria, AND vs OR, the join in qryPlayerMatchRecords, the forms, the report, the tests |

### Small changes the teacher may ask for (practise these)
| Ask | Change | File |
|---|---|---|
| Change the main colour | replace `#ff4400` | website/style.css |
| 3 cards in a row instead of 4 | `grid-template-columns: 1fr 1fr 1fr;` in `.row-4` | website/style.css |
| Rounder or squarer cards | `border-radius: 24px` in `.card` | website/style.css |
| Rename a menu link | the text inside `<nav>` | all 4 HTML pages |
| Add a row to a table | copy a `<tr>...</tr>` line | any HTML page |
| Target 30 runs instead of 50 | Criteria `>=50` → `>=30` | Access: qryFifties |
| Weakest score first | Sort Descending → Ascending | Access: qryStrongestToWeakest |
| Compare two other players | change `101` and `105` | Access: qryTwoPlayers |
| Allow up to 12 wickets | validation rule `Between 0 And 12` | Access: Performances table |

---

## Team
| Name | Registration no. | Part |
|---|---|---|
| (Member 1) | (reg no.) | HTML pages |
| (Member 2) | (reg no.) | CSS and design |
| (Member 3) | (reg no.) | Access tables and relationships |
| (Member 4) | (reg no.) | Access queries, forms, report, testing |

## Sources
- Match records: ESPNcricinfo Statsguru, https://stats.espncricinfo.com (November 2026). Each player's 10 most recent PSL matches from the last 2 years.
- Team results: ESPNcricinfo, Rawalpindiz results in PSL 2026.
- Squad, logo and player photos: the official Pindiz website, https://thepindiz.com (November 2026).
- Font: Bricolage Grotesque, Google Fonts (free to use), https://fonts.google.com/specimen/Bricolage+Grotesque. Without internet the pages use Arial.
