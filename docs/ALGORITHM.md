# Algorithms
**Project:** Pindiz Player Records
Step-by-step logic for every part of the project, in plain words, so any member can explain it.

---

## 1. Opening a page (the browser)
```
START
1. The browser reads the HTML file from top to bottom.
2. It loads style.css (the look) and the Google font.
   If there is no internet, it uses Arial instead.
3. It runs dark-mode.js:
       IF the saved mode is "dark" THEN add class "dark" to <body>
4. It draws the header, the cards and the footer.
5. It loads each image from the images/ folder.
   If an image is missing, it shows the alt text instead.
END
```

## 2. Navigation
```
START
1. The user clicks a menu link, e.g. "Players".
2. The link is relative (href="players.html"), so the browser opens
   players.html from the SAME folder. This works wherever the folder is copied.
3. On the new page, the "Players" link has class="current", so it shows as a dark pill.
END
```

## 3. Choosing the layout for the screen size (CSS @media)
```
START
1. Read the screen width.
2. IF width < 750 px  (phone)   THEN 1 card per row, smaller menu, smaller text
   ELSE IF width < 1000 px (tablet) THEN 2 cards per row, 3 player cards per row
   ELSE (laptop)                THEN 3–4 cards per row
END
```

## 4. Dark mode button (dark-mode.js)
```
START (when the moon / sun button is clicked)
1. Toggle the class "dark" on <body>   (add it if missing, remove it if there)
2. IF <body> now has class "dark"
       THEN save "dark" in localStorage
       ELSE save "light" in localStorage
3. CSS rules that start with body.dark now apply (or stop applying),
   so the colours change at once.
END
```

## 5. Demonstration form (entry.html)
```
START
1. The user types into the form and clicks the button.
2. The browser checks simple rules written in the HTML:
       runs must be 0 or more (min="0"), wickets must be 0 to 10 (min="0" max="10")
3. The form's action is "#", so nothing is sent or saved.
   The red box already says "Demonstration only - data is not saved".
END
```

## 6. Entering a record in Access (frmPerformances)
```
START
1. Type PlayerID, MatchID, Runs, Wickets → move to the next record (or Save).
2. IF PlayerID or MatchID is empty            → refuse: "You must enter a value"
3. IF Runs < 0                                 → refuse: "Runs cannot be negative."
4. IF Wickets < 0 OR Wickets > 10              → refuse: "Wickets must be 0 to 10."
5. IF PlayerID is not in Players
   OR MatchID is not in Matches                → refuse: no related record (referential integrity)
6. ELSE save the record; Access gives it the next PerformanceID (AutoNumber).
END
```
frmPlayers works the same way: PlayerName must not be empty, and Role must be one of the 4 roles.

## 7. Deleting a player (cascade delete OFF)
```
START
1. The user deletes a player.
2. IF that player has any rows in Performances
       THEN Access refuses the delete (the match records are protected)
       ELSE the player is deleted
END
```

## 8. The six queries
| Query | Algorithm |
|---|---|
| qryFifties | For each performance: IF Runs ≥ 50 → keep it. Join Players to get the name. Sort by Runs, biggest first. |
| qryStrongestToWeakest | For each performance: IF Runs is not empty → keep it. Sort by Runs, biggest first. |
| qry2026ThirtyPlus | Join the 3 tables. Keep a row only IF MatchDate ≥ 1 Jan 2026 **AND** Runs ≥ 30 (both must be true). |
| qryTwoPlayers | Keep a row IF PlayerID = 101 **OR** PlayerID = 105 (either one is enough). Sort by PlayerID. |
| qryBowlers | From Players: keep IF Role = "Bowler". Show only PlayerName and Country. Sort A to Z. |
| qryPlayerMatchRecords | Join Players → Performances ← Matches on the ID fields. Show name, role, date, season, runs, wickets. Sort by name, then date. |

**AND vs OR, in one line:** AND keeps fewer rows (both rules must pass), and OR keeps more rows (one rule is enough).

## 9. The report (rptPlayerRecords)
```
START
1. Take every row from qryPlayerMatchRecords.
2. Group the rows by PlayerName.
3. Inside each group, sort by MatchDate.
4. At the end of each group: total runs  = SUM(Runs)
                             total wickets = SUM(Wickets)   (empty cells count as 0)
5. Print the groups; export to PDF.
END
```
Check: Kamran Ghulam's total runs = 271, and Mohammad Amir's total wickets = 12. Both match the website.

## 10. Keeping the website and database the same (manual transfer)
```
START
1. Collect each player's 10 most recent PSL matches from ESPNcricinfo.
2. Save them as players.csv, matches.csv and performances.csv.
3. Import the CSV files into the Access tables (append).
4. Run the queries and the report → read the totals.
5. Type the same totals into the website tables by hand.
6. Check one example on both sides: Mohammad Rizwan (101) = 10 matches, 204 runs.
END
```

## 11. Testing a temporary record (live demo)
```
START
1. frmPerformances: add PlayerID 101, MatchID 229, Runs 30  → saved
2. Open qryTwoPlayers                                       → 21 rows (was 20)
3. Change Runs to 35 → refresh the query (Home → Refresh All) → shows 35
4. Delete only that record → refresh                         → 20 rows again
END
```

---

## 12. Publishing a change (Git → GitHub → Vercel)
1. Edit a file in VS Code and check it in Chrome.
2. `git add` the file and `git commit -m "short message"`.
3. `git push` the branch to GitHub and open a pull request.
4. Merge the pull request into `main`.
5. Vercel sees the new commit on `main`, copies the `website` folder and publishes it.
6. After about a minute, https://pindiz-records.vercel.app shows the change.

