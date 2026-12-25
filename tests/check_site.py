"""Checks that the website shows the same numbers as the CSV files.

The numbers on the website are typed in by hand, so a typing mistake is easy to make.
This script loads the CSV files into a small temporary database, runs our six Access
queries on them, and compares the answers with the four pages.

Run it from the project folder (needs only Python 3):
    python3 tests/check_site.py
"""
import csv
import re
import sqlite3
import unittest
from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SITE = ROOT / "website"
PAGES = ["index.html", "players.html", "entry.html", "findings.html"]
ROLES = {"Batters": "Batter", "Bowlers": "Bowler", "All-rounders": "All-rounder", "Wicketkeepers": "Wicketkeeper"}


def read_csv(name):
    with open(ROOT / "database" / name, encoding="utf-8-sig", newline="") as file:
        return [{key: value or None for key, value in row.items()} for row in csv.DictReader(file)]


def make_database():
    """Puts the three CSV files into tables with the same rules as Pindiz.accdb."""
    db = sqlite3.connect(":memory:")
    db.execute("PRAGMA foreign_keys = ON")
    db.executescript("""
        CREATE TABLE Players (PlayerID INTEGER PRIMARY KEY, PlayerName TEXT NOT NULL,
            Role TEXT CHECK (Role IN ('Batter', 'Bowler', 'All-rounder', 'Wicketkeeper')), Country TEXT);
        CREATE TABLE Matches (MatchID INTEGER PRIMARY KEY, MatchDate TEXT NOT NULL, Season TEXT);
        CREATE TABLE Performances (PerformanceID INTEGER PRIMARY KEY,
            PlayerID INTEGER NOT NULL REFERENCES Players, MatchID INTEGER NOT NULL REFERENCES Matches,
            Runs INTEGER CHECK (Runs >= 0), Wickets INTEGER CHECK (Wickets BETWEEN 0 AND 10),
            UNIQUE (PlayerID, MatchID));
    """)
    for table in ["Players", "Matches", "Performances"]:
        rows = read_csv(table.lower() + ".csv")
        columns = list(rows[0])
        marks = ", ".join(":" + column for column in columns)
        db.executemany(f"INSERT INTO {table} ({', '.join(columns)}) VALUES ({marks})", rows)
    return db


def access_queries():
    """Reads the six queries from build_access.ps1, changed from Access SQL to SQLite SQL."""
    script = (ROOT / "database/access_setup/build_access.ps1").read_text(encoding="utf-8")
    queries = {}
    for name, sql in re.findall(r"\"(qry\w+)\" = @'\r?\n(.*?)'@", script, re.S):
        queries[name] = sql.replace("#1/1/2026#", "'2026-01-01'").replace('"', "'")
    return queries


class Page(HTMLParser):
    """Collects the tables, links and images of one page."""

    def __init__(self, name):
        super().__init__()
        self.tables, self.links, self.images = [], [], []
        self.cell = None
        self.html = (SITE / name).read_text(encoding="utf-8")
        self.feed(self.html)

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == "table":
            self.tables.append([])
        elif tag == "tr":
            self.tables[-1].append([])
        elif tag in ("td", "th"):
            self.cell = ""
        elif tag == "img":
            self.images.append(attrs)
        if tag in ("a", "link"):
            self.links.append(attrs["href"])
        if tag == "script" and "src" in attrs:
            self.links.append(attrs["src"])

    def handle_data(self, data):
        if self.cell is not None:
            self.cell += data

    def handle_endtag(self, tag):
        if tag in ("td", "th"):
            self.tables[-1][-1].append(self.cell)
            self.cell = None


class CheckSite(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.db = make_database()   # fails here if a CSV breaks a rule, e.g. 15 wickets or player 999
        cls.pages = {name: Page(name) for name in PAGES}

    def rows(self, sql):
        return self.db.execute(sql).fetchall()

    def test_season_matches_the_year(self):
        for date, season in self.rows("SELECT MatchDate, Season FROM Matches"):
            self.assertEqual(season, "PSL " + date[:4])

    def test_six_queries(self):
        table = self.pages["findings.html"].tables[2][1:]
        shown = {name: int(rows) for name, _, rows in table}
        found = {name: len(self.rows(sql)) for name, sql in access_queries().items()}
        self.assertEqual(len(found), 6)
        self.assertEqual(shown, found)

    def test_player_cards(self):
        cards = re.findall(r'<img src="images/(\d+)\.jpg" alt="Photo of (.*?)">\s*<h3>(.*?)</h3>\s*<span class="pill">(.*?)</span>',
                           self.pages["players.html"].html)
        expected = self.rows("SELECT CAST(PlayerID AS TEXT), PlayerName, PlayerName, Role FROM Players ORDER BY PlayerID")
        self.assertEqual(cards, expected)

    def test_player_totals(self):
        expected = self.rows("""SELECT PlayerID, PlayerName, Role, Country, COUNT(*), TOTAL(Runs), TOTAL(Wickets)
            FROM Players JOIN Performances USING (PlayerID) GROUP BY PlayerID ORDER BY PlayerID""")
        expected = [[str(int(v)) if isinstance(v, float) else str(v) for v in row] for row in expected]
        self.assertEqual(self.pages["players.html"].tables[0][1:], expected)

    def test_home_page(self):
        html = self.pages["index.html"].html
        name, runs = self.rows("""SELECT PlayerName, SUM(Runs) FROM Players JOIN Performances USING (PlayerID)
            GROUP BY PlayerID ORDER BY 2 DESC LIMIT 1""")[0]
        self.assertIn(f'<p class="big">{runs} <span class="unit">runs</span></p>\n                <p class="label">{name}', html)
        counts = dict(re.findall(r'<div class="role-line"><span>(.*?)</span><b>(\d+)</b>', html))
        for label, role in ROLES.items():
            self.assertEqual(int(counts[label]), self.rows(f"SELECT COUNT(*) FROM Players WHERE Role = '{role}'")[0][0])

    def test_season_results_agree(self):
        """The results are not in the CSV files, so this checks the page against itself and the match dates."""
        page = self.pages["index.html"]
        results = re.findall(r'<span class="result(?: win)?">([WL])</span>', page.html)
        totals = [sum(int(row[i]) for row in page.tables[0][1:]) for i in (1, 2, 3)]
        self.assertEqual(totals, [len(results), results.count("W"), results.count("L")])
        dates = self.rows("SELECT MatchDate FROM Matches WHERE Season = 'PSL 2026' ORDER BY MatchDate")
        self.assertEqual(len(dates), len(results))
        self.assertEqual(dates[results.index("W")][0], "2026-04-23")
        self.assertIn("23 April 2026", page.html)

    def test_findings(self):
        page = self.pages["findings.html"]
        big = [int(n) for n in re.findall(r'<p class="big">(\d+)', page.html)]
        most_wickets = "SELECT MAX(w) FROM (SELECT SUM(Wickets) AS w FROM Performances GROUP BY PlayerID)"
        expected = [self.rows(sql)[0][0] for sql in (
            "SELECT COUNT(*) FROM Performances WHERE Runs >= 50", "SELECT MAX(Runs) FROM Performances",
            "SELECT COUNT(*) FROM Performances WHERE Runs = 0", most_wickets)]
        self.assertEqual(big, expected)
        for table, field in ((page.tables[0], "Runs"), (page.tables[1], "Wickets")):
            for names, total in table[1:]:
                for name in names.split(" and "):
                    found = self.rows(f"""SELECT SUM({field}) FROM Players JOIN Performances USING (PlayerID)
                        WHERE PlayerName = '{name}'""")[0][0]
                    self.assertEqual(int(total), found, name)

    def test_entry_form_lists_every_player(self):
        options = re.findall(r"<option>(.*?)</option>", self.pages["entry.html"].html.split("</select>")[0])
        self.assertEqual(options, [row[0] for row in self.rows("SELECT PlayerName FROM Players ORDER BY PlayerID")])
        self.assertIn("Demonstration only - data is not saved", self.pages["entry.html"].html)

    def test_links_and_images(self):
        for name, page in self.pages.items():
            for link in page.links + [image["src"] for image in page.images]:
                if not link.startswith("https://"):
                    self.assertTrue((SITE / link).is_file(), f"{name} points to a missing file: {link}")
            for image in page.images:
                self.assertTrue(image.get("alt"), f"{name}: {image['src']} has no alt text")


if __name__ == "__main__":
    unittest.main()
