# Finishes Pindiz.accdb using Microsoft Access itself (COM automation).
# Adds: the 6 saved queries, frmPlayers, frmPerformances, rptPlayerRecords,
# and exports rptPlayerRecords.pdf. Nothing is stored in the database as VBA or macros.
$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$dbPath  = Join-Path (Split-Path -Parent $here) "Pindiz.accdb"
$pdfPath = Join-Path $here "rptPlayerRecords.pdf"
if (-not (Test-Path $dbPath)) { throw "Pindiz.accdb not found in the database folder." }

# Access constants
$acForm = 2; $acReport = 3; $acQuery = 1; $acSaveYes = 1
$acLabel = 100; $acTextBox = 109
$acDetail = 0; $acPageHeader = 3; $acGroup1Header = 5; $acGroup1Footer = 6
$TW = 1440   # twips per inch

Write-Host "Opening Access..."
$acc = New-Object -ComObject Access.Application
$acc.Visible = $true
$acc.UserControl = $true   # keep Access open when the script ends
$acc.OpenCurrentDatabase($dbPath)
$db = $acc.CurrentDb()

function Remove-Obj($type, $name) { try { $acc.DoCmd.DeleteObject($type, $name) } catch {} }

# ---------- 1. The 6 saved queries ----------
$queries = [ordered]@{
 "qryFifties" = @'
SELECT Players.PlayerName, Performances.Runs
FROM Players INNER JOIN Performances ON Players.PlayerID = Performances.PlayerID
WHERE Performances.Runs >= 50
ORDER BY Performances.Runs DESC;
'@
 "qryStrongestToWeakest" = @'
SELECT Players.PlayerName, Performances.Runs
FROM Players INNER JOIN Performances ON Players.PlayerID = Performances.PlayerID
WHERE Performances.Runs Is Not Null
ORDER BY Performances.Runs DESC;
'@
 "qry2026ThirtyPlus" = @'
SELECT Players.PlayerName, Matches.MatchDate, Performances.Runs
FROM Matches INNER JOIN (Players INNER JOIN Performances ON Players.PlayerID = Performances.PlayerID) ON Matches.MatchID = Performances.MatchID
WHERE Matches.MatchDate >= #1/1/2026# AND Performances.Runs >= 30
ORDER BY Performances.Runs DESC;
'@
 "qryTwoPlayers" = @'
SELECT Performances.PlayerID, Players.PlayerName, Performances.MatchID, Performances.Runs, Performances.Wickets
FROM Players INNER JOIN Performances ON Players.PlayerID = Performances.PlayerID
WHERE Performances.PlayerID = 101 OR Performances.PlayerID = 105
ORDER BY Performances.PlayerID;
'@
 "qryBowlers" = @'
SELECT Players.PlayerName, Players.Country
FROM Players
WHERE Players.Role = "Bowler"
ORDER BY Players.PlayerName;
'@
 "qryPlayerMatchRecords" = @'
SELECT Players.PlayerName, Players.Role, Matches.MatchDate, Matches.Season, Performances.Runs, Performances.Wickets
FROM Matches INNER JOIN (Players INNER JOIN Performances ON Players.PlayerID = Performances.PlayerID) ON Matches.MatchID = Performances.MatchID
ORDER BY Players.PlayerName, Matches.MatchDate;
'@
}
$expected = @{ qryFifties = 10; qryStrongestToWeakest = 105; qry2026ThirtyPlus = 19; qryTwoPlayers = 20; qryBowlers = 6; qryPlayerMatchRecords = 129 }
foreach ($name in $queries.Keys) {
    try { $db.QueryDefs.Delete($name) } catch {}
    $null = $db.CreateQueryDef($name, $queries[$name])
}
$db.QueryDefs.Refresh()
foreach ($name in $queries.Keys) {
    $rs = $db.OpenRecordset($name)
    if (-not $rs.EOF) { $rs.MoveLast() }
    $n = $rs.RecordCount; $rs.Close()
    $ok = if ($n -eq $expected[$name]) { "OK" } else { "CHECK (expected $($expected[$name]))" }
    Write-Host ("Query {0,-24} {1,4} rows  {2}" -f $name, $n, $ok)
}

# ---------- 2. Forms (one labelled box per field) ----------
function New-SimpleForm($formName, $table, $caption, $fields) {
    Remove-Obj $acForm $formName
    $f = $acc.CreateForm()
    $f.RecordSource = $table
    $f.Caption = $caption
    $f.Section($acDetail).Height = [int]((0.5 + $fields.Count * 0.45) * $TW)
    $top = [int](0.25 * $TW)
    foreach ($fld in $fields) {
        $lbl = $acc.CreateControl($f.Name, $acLabel, $acDetail, "", "", [int](0.25*$TW), $top, [int](1.6*$TW), [int](0.3*$TW))
        $lbl.Caption = $fld
        $null = $acc.CreateControl($f.Name, $acTextBox, $acDetail, "", $fld, [int](2.0*$TW), $top, [int](2.6*$TW), [int](0.3*$TW))
        $top += [int](0.45 * $TW)
    }
    $tmp = $f.Name
    $acc.DoCmd.Close($acForm, $tmp, $acSaveYes)
    $acc.DoCmd.Rename($formName, $acForm, $tmp)
    Write-Host "Form  $formName created"
}
New-SimpleForm "frmPlayers" "Players" "Players" @("PlayerID", "PlayerName", "Role", "Country")
New-SimpleForm "frmPerformances" "Performances" "Match records" @("PerformanceID", "PlayerID", "MatchID", "Runs", "Wickets")

# ---------- 3. Report: grouped by player, sorted by date, with totals ----------
Remove-Obj $acReport "rptPlayerRecords"
$r = $acc.CreateReport()
$r.RecordSource = "qryPlayerMatchRecords"
$r.Caption = "Pindiz Player Records"
$null = $acc.CreateGroupLevel($r.Name, "PlayerName", $true, $true)   # group 1: header + footer
$null = $acc.CreateGroupLevel($r.Name, "MatchDate", $false, $false)  # sort inside each player
$rn = $r.Name
function Ctl($type, $section, $source, $x, $w, $y = 0.05) {
    return $acc.CreateReportControl($rn, $type, $section, "", $source, [int]($x*$TW), [int]($y*$TW), [int]($w*$TW), [int](0.28*$TW))
}
# title and column headings go in the page header (always present in a new report)
$r.Section($acPageHeader).Height = [int](0.8*$TW)
$t = Ctl $acLabel $acPageHeader "" 0.2 5 0.05; $t.Caption = "Pindiz Player Records"; $t.FontSize = 16; $t.FontBold = $true; $t.Height = [int](0.4*$TW)
$cols = @(@("Match date", 0.6), @("Season", 2.0), @("Runs", 3.4), @("Wickets", 4.4))
foreach ($c in $cols) { $l = Ctl $acLabel $acPageHeader "" $c[1] 1.2 0.5; $l.Caption = $c[0]; $l.FontBold = $true }
$r.Section($acGroup1Header).Height = [int](0.38*$TW)
$p = Ctl $acTextBox $acGroup1Header "PlayerName" 0.2 3.5; $p.FontBold = $true; $p.FontSize = 11
$r.Section($acDetail).Height = [int](0.3*$TW)
$null = Ctl $acTextBox $acDetail "MatchDate" 0.6 1.2
$null = Ctl $acTextBox $acDetail "Season" 2.0 1.2
$null = Ctl $acTextBox $acDetail "Runs" 3.4 0.8
$null = Ctl $acTextBox $acDetail "Wickets" 4.4 0.8
$r.Section($acGroup1Footer).Height = [int](0.4*$TW)
$l = Ctl $acLabel $acGroup1Footer "" 2.0 1.2; $l.Caption = "Total"; $l.FontBold = $true
$s1 = Ctl $acTextBox $acGroup1Footer "=Sum([Runs])" 3.4 0.8; $s1.FontBold = $true
$s2 = Ctl $acTextBox $acGroup1Footer "=Sum([Wickets])" 4.4 0.8; $s2.FontBold = $true
$acc.DoCmd.Close($acReport, $rn, $acSaveYes)
$acc.DoCmd.Rename("rptPlayerRecords", $acReport, $rn)
Write-Host "Report rptPlayerRecords created"

# ---------- 4. Export the report to PDF ----------
if (Test-Path $pdfPath) { Remove-Item $pdfPath }
$acc.DoCmd.OutputTo($acReport, "rptPlayerRecords", "PDF Format (*.pdf)", $pdfPath)
Write-Host "Exported $pdfPath"

# Check the two numbers the report must show
$k = $db.OpenRecordset("SELECT Sum(Runs) AS t FROM Performances WHERE PlayerID = 107"); Write-Host ("Kamran Ghulam runs  = {0} (should be 271)" -f $k.Fields.Item("t").Value); $k.Close()
$m = $db.OpenRecordset("SELECT Sum(Wickets) AS t FROM Performances WHERE PlayerID = 103"); Write-Host ("Mohammad Amir wickets = {0} (should be 12)" -f $m.Fields.Item("t").Value); $m.Close()

$acc.DoCmd.OpenReport("rptPlayerRecords", 2)   # Print Preview so you can look at it
Write-Host ""
Write-Host "DONE. Access stays open with the report preview. Close Access before copying Pindiz.accdb."
