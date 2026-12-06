# Presentation script (10 minutes)
**Slides:** [Group08_PindizPlayerRecords_Presentation.pptx](Group08_PindizPlayerRecords_Presentation.pptx). The speaker notes on every slide repeat this script. Haider's full part is in [HAIDER_SCRIPT.md](HAIDER_SCRIPT.md).

## Timing
| Time | Slide / part | Speaker |
|---|---|---|
| 0:00 – 1:30 | 1 · Introduction and overview | **Haider** (leader) |
| 1:30 – 2:30 | 2 · Objectives and features | Haider |
| 2:30 – 3:30 | 3 · Website overview | Fahad, then Muzammil |
| 3:30 – 4:30 | 4 · Database design | Bilal |
| 4:30 – 5:30 | 5 · Testing and improvement | Haider |
| 5:30 – 8:30 | 6 · **Live demo** (slide stays up while you demo) | all four (below) |
| 8:30 – 9:30 | 7 · Conclusion and teamwork | each member says one line |
| 9:30 – 10:00 | 8 · Thank you and credits, questions | Haider |

## Haider: introduction and overview (slide 1)
> Assalam-o-Alaikum. We are Group 8. I am Haider Imran, the group leader. With me are M. Bilal Ali, Syed Fahad and Muzammil Amin Khan.
>
> Our project is **Pindiz Player Records**, topic BSDS 08, Sports Performance Records.
>
> **The problem:** a cricket team's player records are spread over many online scorecards, so a coach cannot quickly compare players.
>
> **Our solution has two parts.** First, a four-page website in HTML and CSS that shows the records clearly. Second, a Microsoft Access database with three related tables that stores the records and checks them before they are saved.
>
> We used real PSL data for 19 Pindiz players, which gives 29 matches and 129 performance records. The website and the database show the same numbers: for example, Kamran Ghulam's 271 runs.
>
> Fahad built the HTML pages and the Access forms, Muzammil did the CSS and the Access report, Bilal designed the tables and relationships, and I planned the project, made the queries and did the testing.

## Slide 2 (Haider)
> We had three objectives: design four linked pages, organise the data in Access with keys and validation, and present answers with six queries, two forms and a report.

## Slide 3 (Fahad, then Muzammil)
- **Fahad:** "Every page has the same header, menu and footer. We used headings, a list, local images with alt text, tables and a labelled form. All links are relative, so the folder works on any computer."
- **Muzammil:** "We used all three kinds of CSS: external in style.css, internal on the Findings page, and inline on the red demonstration box. Cards are placed with CSS grid. On a phone, the cards stack one per row, and the moon button switches to dark mode."

## Slide 4 (Bilal)
> We have three tables: Players, Matches and Performances. Performances is in the middle and links to both with two one-to-many relationships. Primary keys are AutoNumber and foreign keys are Long Integer. Referential integrity is on and cascade delete is off. PlayerName and MatchDate are Required, and Wickets must be between 0 and 10.

## Slide 5 (Haider)
> We tested navigation, images, a valid entry, a missing required value, an invalid number and an unmatched ID. Our improvement: at first Access accepted 15 wickets, so we added the rule Between 0 And 10. Now Access refuses it.

## Live demonstration (3 minutes)
| Who | Time | Steps |
|---|---|---|
| Fahad | 40 s | Open `website/index.html`. Click Home → Players → Entry Form → Findings. Point at "Demonstration only - data is not saved". |
| Muzammil | 15 s | Click the moon button (dark mode). Make the window narrow to show the phone layout. |
| Bilal | 30 s | In Access, open **Database Tools → Relationships**. Point at the two 1-to-many lines and say referential integrity is on. |
| Fahad | 30 s | Open **frmPerformances** (his form) and add a temporary record: PlayerID 101, MatchID 229, Runs 30. |
| Haider | 50 s | Open **qryTwoPlayers**: 21 rows (was 20). Change Runs to 35 → **Home → Refresh All** → shows 35. Delete only that record → refresh → 20 rows. |
| Muzammil | 15 s | Open **rptPlayerRecords** (his report) in Print Preview and say it comes from qryPlayerMatchRecords, grouped by player. |

**Backup:** if Access will not open, show the screenshots in the report (Figures 5–10).

## Slide 7: one line each
- **Haider:** "I led the planning, made the six queries, did the testing and the wickets improvement, and wrote the documents."
- **Bilal:** "I built the tables, keys, relationships and validation, and imported the data."
- **Fahad:** "I wrote the four HTML pages and made the two Access forms."
- **Muzammil:** "I wrote the CSS, the phone layout and dark mode, and made the Access report."

Haider ends with: "Our outcome is that all records are in one place and checked by Access. The limitation is only 10 matches per player. Next we would add opponent and venue. Thank you. Any questions?"

## Likely questions and short answers
| Question | Answer (who) |
|---|---|
| Why three tables and not one? | So each match date is typed once. One table would repeat the date and allow typos. (Bilal) |
| What is a foreign key? | A field that points to the primary key of another table, e.g. Performances.PlayerID → Players.PlayerID. (Bilal) |
| What does referential integrity do? | Stops a record that points to a player or match that does not exist. (Bilal) |
| Why is cascade delete off? | So deleting a player by mistake cannot delete their match records. (Bilal) |
| AND vs OR? | AND keeps a row only if both rules are true (fewer rows); OR keeps it if either is true (more rows). (Haider) |
| Did you write SQL? | We built the queries in Query Design, as the brief asks. Access writes the SQL; we can show it in SQL View (DDS.md section 5). (Haider) |
| Why empty instead of 0 runs? | A bowler who did not bat did not score 0. Empty keeps totals honest. (Haider) |
| Why does the website not save data? | The brief needs no server. Real entry is done in the Access forms. (Fahad) |
| What do your forms check? | They use the table rules: PlayerName Required, Runs 0 or more, Wickets 0 to 10, and the PlayerID must exist. (Fahad) |
| Where does the report get its data? | From qryPlayerMatchRecords. It groups rows by player, sorts by date and sums runs and wickets. (Muzammil) |
| External vs internal vs inline CSS? | External is a separate file for all pages, internal is a `<style>` in one page, inline is a `style=""` on one element. (Muzammil) |
| How does the phone layout work? | `@media (max-width: 750px)` changes the grid to one column. (Muzammil) |
| How does dark mode work? | A small script adds `class="dark"` to `<body>`; CSS rules starting with `body.dark` give dark colours; the choice is saved in localStorage. (Muzammil) |
| What changed from your proposal? | We moved from MySQL and Flask to Access and a static website, because the final brief asks for that. Revised proposal: Pindiz_Revised_Proposal.pdf. (Haider) |
