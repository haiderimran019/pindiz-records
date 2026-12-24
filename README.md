# Pindiz Player Records

A website and a Microsoft Access database with the recent match records of every Pindiz (Rawalpindi) player in the Pakistan Super League (PSL), for coaches and fans.

**Live website:** https://pindiz-records.vercel.app

![Home page with the season summary, top run scorer and top wicket taker](docs/screenshot.png)

## What you can do

- **Home**: see the 2026 season at a glance.
- **Players**: browse photo cards for all 19 players and compare their matches, runs and wickets.
- **Findings**: read what the numbers say, and which database question gave each answer.
- **Entry Form**: see how a record is typed in. It is a demonstration, so nothing is saved.
- Use it on a phone, tablet or laptop, in light or dark mode.

## What we found

The records cover 19 players, 29 matches and 129 player performances.

- Kamran Ghulam scored the most runs: 271 in his last 10 matches.
- Mohammad Amir and Rishad Hossain took the most wickets: 12 each.
- Fifties are rare: only 10 of 105 innings reached 50 runs.

## How it works

The website is plain HTML and CSS, with a few lines of JavaScript for dark mode. The database has three linked tables: players, matches and performances. The two are not connected: the website numbers are typed in by hand, and a small Python script checks them against the data files.

## Run it

Open `website/index.html` in a browser. There is nothing to install.

To check the numbers (needs Python 3):

```bash
python3 tests/check_site.py
```

To use the database you need Windows and Microsoft Access. `database/Pindiz.accdb` holds the tables. Run `database/access_setup/RUN_ME.bat` to add the six queries, two forms and the report.

## Limits

- Each player has their 10 most recent PSL matches, or fewer if they played less. These are not career totals.
- The data stops at 26 April 2026 and does not update by itself.
- The match results on the Home page are not in the data files, so the script cannot fully check them.

## Team

CS181L Application of ICT Lab, Group 8, topic BSDS 08 (Sports Performance Records). Air University, Aerospace and Aviation Campus Kamra. Instructor: Ma'am Moqadus Batool.

| Name | Registration no. | Role |
|---|---|---|
| Haider Imran (group leader) | 2620660 | HTML pages (with Fahad), documentation, Vercel, Git and GitHub |
| Syed Fahad | 2620590 | HTML pages (with Haider) |
| Muzammil Amin Khan | 2620565 | CSS |
| M. Bilal Ali | 2620570 | Database, SQL and CSV data |

More detail: [requirements](docs/SRS.md), [design](docs/DDS.md) and [step-by-step logic](docs/ALGORITHM.md).

## Sources and licence

Match records: [ESPNcricinfo Statsguru](https://stats.espncricinfo.com). Squad, logo and photos: [thepindiz.com](https://thepindiz.com). Font: Bricolage Grotesque from Google Fonts. The logo and photos belong to their owners. There is no licence file yet.
