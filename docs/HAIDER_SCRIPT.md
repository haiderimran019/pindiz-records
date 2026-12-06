# Haider's script (group leader)
Everything Haider says in the 10-minute presentation, in order. Speak it in your own words; don't read it word for word.
The full group plan is in [PRESENTATION_SCRIPT.md](PRESENTATION_SCRIPT.md).

**Your time:** slide 1 (1 min) · slide 2 (1 min) · slide 5 (1 min) · your demo part on slide 6 (50 s) · slide 7 (1 min) · slide 8 (thank you).

---

## Slide 1: Introduction and project overview (1 minute)
> Assalam-o-Alaikum, ma'am. We are **Group 8**. I am **Haider Imran**, the group leader. With me are **M. Bilal Ali**, **Syed Fahad** and **Muzammil Amin Khan**.
>
> Our project is **Pindiz Player Records**, for our assigned topic **BSDS 08, Sports Performance Records**.
>
> **The problem:** a cricket team's player records are spread over many online scorecards. A coach who wants to see a player's recent form, or compare two players, has to search match by match.
>
> **Our users** are the team's coaches and analysts, and the fans.
>
> **What we made**, exactly as your brief asked, ma'am:
> - a **four-page website** in HTML and CSS that shows the records clearly, and
> - a **Microsoft Access database** with three related tables that stores the records and checks them before they are saved.
>
> The two parts show the **same data**, but they are separate. The website form is a demonstration only, and real data entry is done in Access. We used real PSL data for **19 Pindiz players**: **29 matches** and **129 performance records**.

## Slide 2: Objectives and features (1 minute)
> We had **three objectives**:
> 1. **Design** four linked web pages with clear navigation.
> 2. **Organise** the player, match and performance data in Access, using keys, relationships and validation.
> 3. **Present** useful answers with saved queries, forms and a report.
>
> **Main features:** on the website, a card for each of the 19 players, the season results, a findings page, and an entry form that clearly says "Demonstration only - data is not saved". It also works on phones and has a dark mode.
> In Access: three tables with 177 records, six saved queries, two forms and one report.
>
> **How we divided the work:** every member has one website part and one Access part, so everyone can explain both. Fahad and Muzammil will now show the website.

*(Fahad and Muzammil present slide 3, then Bilal presents slide 4.)*

## Slide 5: Testing and improvement (1 minute)
> We tested everything the brief lists: links and images, a valid entry, a missing required value, an invalid number, and a match record for a player who does not exist.
>
> Two important results:
> - When we leave **PlayerName empty**, Access refuses the record, because the field is **Required**.
> - When we type **PlayerID 999**, Access refuses it, because there is no player 999. That is **referential integrity**.
>
> **Our improvement:** in our first test, Access accepted a record with **15 wickets**, which is impossible, because only 10 batters can be out. We added the validation rule **Between 0 And 10**, and now Access shows "Wickets must be 0 to 10."
>
> Now we will show it working live.

## Slide 6: Live demo, your part (50 seconds)
*(After Fahad adds the temporary record PlayerID 101, MatchID 229, Runs 30 in frmPerformances.)*
1. Open **qryTwoPlayers**. Say: *"This query uses OR: player 101 or player 105. It had 20 rows; now it shows 21, including our new record."*
2. Change Runs from 30 to **35**, then **Home → Refresh All**. Say: *"After the edit, the query shows 35."*
3. Delete **only** that temporary record, then refresh. Say: *"We deleted only our test record. The query is back to 20 rows, and our original data is unchanged."*

*(Muzammil then opens the report.)*

## Slide 7: Conclusion and teamwork (1 minute)
> **To conclude:** every Pindiz player's recent records are now in one place. Access checks the data, and the queries answer real questions: for example, Kamran Ghulam is our top run scorer with 271 runs, and Mohammad Amir took 12 wickets.
>
> **One limitation:** ten matches per player is a small sample. It shows recent form, not long-term ability. **A future improvement** is to add the opponent and venue of each match.
>
> Each member will now say what they did. I led the planning, made the six queries, did the testing and the wickets improvement, and wrote the report and documents.

*(Bilal, Fahad and Muzammil each say their one line.)*

## Slide 8: Thank you and credits
> **Thank you, ma'am.** Our match records come from ESPNcricinfo, and the squad, logo and player photos from the official Pindiz website. **We are happy to take your questions.**

---

## Questions ma'am may ask you, as leader
| Question | Your answer |
|---|---|
| Explain the whole structure. | Website for showing the data, Access for storing and checking it. Three tables: Players and Matches are linked to Performances by two one-to-many relationships. The queries and report read from those tables. |
| Your proposal said MySQL and Flask. Why Access? | The final brief asks for HTML/CSS and Microsoft Access with no server, so we followed the brief. Our revised proposal lists the changes. |
| Did you write SQL? | The brief says SQL scripts are not required, so we made the queries in Query Design. Access writes the SQL itself, and I can show it in SQL View. |
| What is the difference between AND and OR? | AND keeps a row only when both rules are true, so it gives fewer rows. OR keeps it when either rule is true, so it gives more rows. Our AND query is 2026 and 30+ runs; our OR query is player 101 or 105. |
| Which fixed date did you use? | 1 January 2026, in qry2026ThirtyPlus. |
| How are the website and Access connected? | They are not connected live. The same records were entered into Access, and the same totals were typed into the website by hand. Example: Mohammad Rizwan, 10 matches and 204 runs, on both. |
| What are your two design decisions? | One: a separate Matches table, so each date is typed once. Two: leaving Runs empty instead of 0 when a player did not bat, so the totals stay honest. |
| What difficulty did you face? | Our proposal planned a live server, but the final brief needed a static website, so real data entry moved to the Access forms. |
| What is CCA-1 and CCA-5 in your project? | CCA-1: we combined four members, HTML/CSS, VS Code, Chrome, Access and real data. CCA-5: we applied keys, relationships and validation from class to cricket records, and improved the wickets rule after testing. |
| Change a query now. | Example: in qryFifties, change the criteria `>=50` to `>=30` and run it again. |
