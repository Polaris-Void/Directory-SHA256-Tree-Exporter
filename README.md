<div align="center">

English | [فارسی](README.FA.md)

# Directory-SHA256-Tree-Exporter

**Tree, sizes, dates and a SHA-256 fingerprint for every file.**

The auditing sibling of Directory-Tree-Exporter: drop the batch file into a folder and it writes `Directory-SHA256-Audit-Log.txt` — the full recursive tree with each file's size, modified/creation dates and its **SHA-256 hash**, so you can prove later that nothing changed. Read-only apart from the report itself.

[![offline 100%](https://img.shields.io/badge/offline-100%25-0b7d72)](#safety)
[![zero dependencies](https://img.shields.io/badge/dependencies-0-2ea44f)](#requirements)
[![no telemetry](https://img.shields.io/badge/telemetry-none-0b7d72)](#safety)
[![Persian and English](https://img.shields.io/badge/i18n-fa%20%C2%B7%20en-d4a72c)](#features)
[![Apache 2.0 license](https://img.shields.io/badge/license-Apache--2.0-blue)](#license)

**Direct download (V6):** [Directory-SHA256-Tree-Exporter.bat](https://github.com/Polaris-Void/Directory-SHA256-Tree-Exporter/releases/download/V6/Directory-SHA256-Tree-Exporter.bat)

</div>

---

## Features

- **SHA-256 for every file** via PowerShell `Get-FileHash`
- **Recursive tree** with branch glyphs, folders first, alphabetical; hidden/system items included
- **Metadata columns** — size, date modified, date created, hash
- **`<HASH FAILED>` marker** (with a failure count) instead of crashing on files that cannot be hashed
- **Summary block** — folder/file counts, total size, scan time (the console shows the total time including writing the report)
- **UTF-8 with BOM** report; the report excludes itself and re-runs overwrite it

## Requirements

Windows 10/11 (PowerShell built in). No administrator rights needed unless scanning protected locations. Hashing reads every byte — large folders take real time and disk I/O.

## Usage

1. Copy `Directory-SHA256-Tree-Exporter.bat` into the folder to audit.
2. Double-click it and wait — hashing is only as fast as your disk.
3. Open `Directory-SHA256-Audit-Log.txt` beside the script.
4. To verify later, run it again and compare the two reports (or a single file's hash with `Get-FileHash`).

## What it changes

<table width="100%">
<thead><tr><th align="left">Action</th><th align="left">Effect</th><th align="left">Undo</th></tr></thead>
<tbody>
<tr><td align="left">Scan + hash</td><td align="left">Read-only; every file is read fully to compute its hash</td><td align="left">—</td></tr>
<tr><td align="left">Report</td><td align="left">Creates/overwrites `Directory-SHA256-Audit-Log.txt` beside the script</td><td align="left">Delete the log file</td></tr>
</tbody></table>


## Safety

- The scan is **read-only**; the only file written is the report, overwritten on re-run without asking — rename the old report first if you want to diff against it.
- ⚠️ Hashing a whole drive can take **hours** and keeps the disk busy; there is no pause or depth limit.
- Scan errors (unreadable folders and any other scan error) are counted as **Scan Errors** and files that cannot be hashed are marked `<HASH FAILED>` (locked, deleted mid-scan, path too long, or no permission); either one makes the final banner say **COMPLETED WITH WARNINGS**, so an incomplete audit is never presented as complete. One unreadable item does not drop the rest of its folder. Exit codes: `0` complete, `2` report written but incomplete (including when the target folder itself cannot be read), `1` scan failed.
- If the report path itself is a symlink/junction/hardlink, the scan refuses to overwrite its target and stops with an error — remove the link first.
- ⚠️ **Junctions/symlinks are not followed.** A junction or directory symlink is listed once, marked `<LINK>`, and never entered, so a junction loop cannot make the audit run forever or hash the same tree twice — but the contents behind the link are not audited either.
- The report is written to a temporary file beside it and replaces the previous report only after it is complete, so a failed scan never truncates the previous report. If the PowerShell scan itself fails, the batch file reports the failure with its exit code instead of claiming success, and any previous report is left unchanged.
- ⚠️ Hashing reads a live tree: a file changed while it is being hashed can get a hash of mixed content, and its size/dates are from when it was listed. For a trustworthy audit, scan a quiet, unchanging folder and re-run if anything changed during the scan.
- ⚠️ The report contains every file name and hash — treat it as sensitive before sharing.
- Interrupting with Ctrl+C mid-scan can leave the console code page at 65001; run `chcp` with your usual code page to restore it.

## FAQ

**How do I verify one file against the report?**
Run `Get-FileHash <file> -Algorithm SHA256` in PowerShell and compare with the hash column.

**Why is a hash `<HASH FAILED>`?**
The file could not be hashed — locked, protected, deleted mid-scan, or its path is too long. Close the owning app or run as administrator, then re-run.

**Does the hash include the file name or dates?**
No — SHA-256 of the file content only. Renaming a file does not change its hash; changing one byte does.

**Does it follow junctions/symlinks?**
No. A junction or symlink (folder or file) is listed once, marked
`<LINK>`, counted separately under **Links Listed**, and never entered
or hashed, so a junction loop cannot make the audit run forever.
The files behind the link get no hash rows — audit that folder
separately if you need them.

## License

Released under the [Apache License 2.0](LICENSE). See [SECURITY.md](SECURITY.md) for the security policy and disclaimer.
