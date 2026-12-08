# Pindiz Player Records

A 4-page website and a Microsoft Access database that keep the records of every **Pindiz** (Rawalpindi) player in the PSL: who they are, which matches they played, and how many runs and wickets they got.

**Live website:** https://pindiz-records.vercel.app

CS181L Application of ICT Lab · Complex Computing Activity · BSDS 08 Sports Performance Records
Air University, Aerospace and Aviation Campus Kamra · Instructor: Moqadus Batool

**On this page:** [How to open it](#how-to-open-it) · [Project structure](#project-structure) · [Documents](#documents) · [Finish the submission](#how-to-finish-the-submission) · [The website](#the-website) · [The database](#the-database) · [Checklist](#checklist-every-requirement-and-where-it-is) · [Who explains what](#who-explains-what) · [Team](#team) · [Sources](#sources)

---

## How to open it
- **Website:** open the `website` folder and double-click `index.html`. No installation needed.
- **Online:** https://pindiz-records.vercel.app. This is the same website, published by Vercel from this GitHub repo.
- **Database:** double-click `database/Pindiz.accdb` (Microsoft Access 2016 or newer, Windows).
  To build it from scratch, follow [database/ACCESS_GUIDE.md](database/ACCESS_GUIDE.md).
  Access has no Mac version. On a Mac, use a university lab PC, a Windows laptop, or Windows in a virtual machine (UTM, VMware Fusion or Parallels).

The website and the database show the **same data**, but they are separate: records are typed into Access by hand.
The Entry Form on the website says *Demonstration only - data is not saved*.

## Project structure
Two folders: `website` for the website, and `database` for Access.
```
pak-cricket/
├── README.md            this file: start here
├── vercel.json          tells Vercel the website is in the "website" folder
│
├── website/             THE WEBSITE (open index.html)
│   ├── index.html       Home: welcome card, season summary, results
│   ├── players.html     Players: photo cards and a totals table
│   ├── entry.html       Entry Form: the demonstration forms
│   ├── findings.html    Findings: what our Access queries found
│   ├── style.css        the one stylesheet for all 4 pages
│   ├── dark-mode.js     the moon / sun button (the only JavaScript)
│   └── images/          logo.png + one photo per player (101.jpg ... 119.jpg)
│
└── database/            THE ACCESS DATABASE
    ├── Pindiz.accdb     the Access database (built with ACCESS_GUIDE.md)
    ├── ACCESS_GUIDE.md  how to build the database, step by step
    ├── players.csv      19 players        ─┐
    ├── matches.csv      29 matches         ├─ the data, ready to import into Access
    └── performances.csv 129 match records ─┘

docs/                    DESIGN DOCUMENTS
├── SRS.md               requirements (what the system must do)
├── DDS.md               design (how it is built) + the SQL of the 6 queries
└── ALGORITHM.md         step-by-step logic of every part
```
Player photos have the same number as the PlayerID in the database: `107.jpg` is player 107, Kamran Ghulam.

## Documents
| Document | What it is |
|---|---|
| [docs/SRS.md](docs/SRS.md) | Software requirements specification |
| [docs/DDS.md](docs/DDS.md) | Design document: design principles, the SQL View text of all 6 queries, and Git/GitHub/Vercel deployment |
| [docs/ALGORITHM.md](docs/ALGORITHM.md) | Algorithms for every part, in plain words |

## How to finish the submission
1. On Windows, build `database/Pindiz.accdb` with [ACCESS_GUIDE.md](database/ACCESS_GUIDE.md) and export `rptPlayerRecords.pdf` into `database/`.
2. Run the 5 Access tests in Step 7 of the guide and send the results to Haider, who updates the report and prints the final PDF.
3. ZIP the whole folder as `BSCS_Group08_PindizPlayerRecords.zip`.

## The website
- **4 pages** with the same header, menu and footer on each.
- **One stylesheet, `style.css`**, split into 13 numbered sections: 1 page, 2 header, 3 cards, 4 small pieces, 5 hero card, 6 stars and results, 7 player cards, 8 tables, 9 forms, 10 footer, 11 tablets, 12 phones, 13 dark mode.
- **Works on every screen:** a laptop shows 3–4 cards per row, a tablet 2, a phone 1 (sections 11 and 12, `@media`).
- **Dark mode:** the moon button in the top right switches to dark colours, and the sun button switches back.
  - `dark-mode.js` adds `class="dark"` to `<body>`, and section 13 of `style.css` gives `body.dark` its dark colours.
  - The choice is saved in the browser (`localStorage`), so it stays when you open another page.
  - Without JavaScript the website still works, just without the button.
- **Font:** Bricolage Grotesque from Google Fonts. Without internet the pages use Arial.
- **Clean and easy to use:** white rounded cards on a light grey page, content at most 1100 px wide with 20 px gaps, 16 px text, and the same menu on every page with the current page shown in black.
- **Published online:** Vercel is linked to this GitHub repo. Every merge into `main` updates https://pindiz-records.vercel.app within a minute. `vercel.json` tells Vercel the site is in the `website` folder.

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
| A list | Home: "On this website" (`<ul>`) |
| A local image with alt text | logo and all player photos (`images/`) |
| A data table | Home (results), Players (totals), Findings (queries, data checks) |
| A labelled demonstration form | Entry Form: every `<input>` has a `<label for="...">` |
| "Demonstration only - data is not saved" | Entry Form, red box at the top |
| External CSS | `style.css`, linked by all 4 pages |
| Internal CSS | `<style>` in findings.html (`.number`, `.highlight`) |
| Inline CSS | `style="..."` on the red box in entry.html, and the win-rate line on Home (`style="width: 10%"`) |
| Relative links that work when the folder moves | all links are like `players.html`, `images/101.jpg` |
| No JavaScript or server code required | the pages work without JavaScript; `dark-mode.js` is an optional extra for the button |
| 3 related tables, 2 one-to-many relationships | Access: Players, Matches, Performances |
| AutoNumber primary keys, Long Integer foreign keys | Access table design |
| Referential integrity on, cascade delete off | Access Relationships window |
| One Required field, one numeric validation rule | PlayerName Required; Wickets `Between 0 And 10` |
| At least 8 + 8 + 16 records | 19 + 29 + 129 |
| 6 saved select queries (2 scenario, AND, OR, sort, related tables) | see list above |
| 2 data-entry forms, 1 query-based report as PDF | frmPlayers, frmPerformances, rptPlayerRecords |
| Testing: navigation, valid entry, missing value, invalid number, unmatched foreign key | Project report, section 6 (submitted separately) |
| Enter, edit and delete one temporary record | ACCESS_GUIDE.md, step 7 |
| Report, presentation, README, ZIP | Report and slides (submitted separately); this file; `BSCS_Group08_PindizPlayerRecords.zip` |

---

## Who explains what
| Member | Part | Must be able to explain |
|---|---|---|
| Haider Imran (leader) | HTML pages (with Fahad), documentation, Vercel, Git and GitHub | the overall structure; header / nav / main / footer, relative links; the SRS, DDS and ALGORITHM documents; how a commit goes from Git to GitHub to the live Vercel site |
| Syed Fahad | HTML pages (with Haider) | `<table>`, `<ul>`, `<img alt>`, `<form>` and `<label for>`, the "Demonstration only" box, how the 4 pages link to each other |
| Muzammil Amin Khan | CSS | external vs internal vs inline CSS, `.card`, `grid` rows of cards, `flex` header, `position: absolute` in the hero card, `:hover`, the Google font, the tablet and phone `@media` rules, the `body.dark` colours |
| M. Bilal Ali | Database (Access, SQL) and CSV data | the CSV files, data types, primary and foreign keys, Required, validation rules, referential integrity, the 6 queries and their SQL, the 2 forms and the report |

### Small changes the teacher may ask for (practise these)
| Ask | Change | File |
|---|---|---|
| Change the main colour | replace `#ff4400` | website/style.css |
| 3 cards in a row instead of 4 | `grid-template-columns: 1fr 1fr 1fr;` in `.row-4` | website/style.css |
| Rounder or squarer cards | `border-radius: 24px` in `.card` | website/style.css |
| Change the dark mode colours | the colours in section 13 | website/style.css |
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
| Haider Imran (group leader) | 2620660 | HTML pages (with Fahad), documentation, Vercel deployment, Git and GitHub |
| Syed Fahad | 2620590 | HTML pages (with Haider) |
| Muzammil Amin Khan | 2620565 | CSS |
| M. Bilal Ali | 2620570 | Database: Access tables, queries (SQL), forms, report, CSV data |

## Sources
- Match records: ESPNcricinfo Statsguru, https://stats.espncricinfo.com (November 2026). Each player's 10 most recent PSL matches from the last 2 years.
- Team results: ESPNcricinfo, Rawalpindiz results in PSL 2026.
- Squad, logo and player photos: the official Pindiz website, https://thepindiz.com (November 2026).
- Font: Bricolage Grotesque, Google Fonts (free to use), https://fonts.google.com/specimen/Bricolage+Grotesque.
