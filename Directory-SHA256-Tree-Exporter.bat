@echo off
for /f "tokens=2 delims=:" %%C in ('chcp') do set "OLD_CP=%%C"
set "OLD_CP=%OLD_CP: =%"
chcp 65001 > nul
:: Paths are captured BEFORE delayed expansion is enabled, so a
:: folder name containing a "!...!" pair stays literal.
set "LOGFILE=%~dp0Directory-SHA256-Audit-Log.txt"
set "TARGET_DIR=%~dp0"
setlocal EnableExtensions EnableDelayedExpansion
title Directory Tree, Metadata ^& SHA-256 Auditor


cls
echo.
echo    ╔════════════════════════════════════════════════════════════════════════╗
echo    ║                DIRECTORY AUDITOR ^& FILE STRUCTURE TREE                 ║
echo    ║               High-Precision File Metadata ^& SHA-256 Report             ║
echo    ╚════════════════════════════════════════════════════════════════════════╝
echo.
echo     Target Path  :  !TARGET_DIR!
echo     Output File  :  !LOGFILE!
echo.
echo    ──────────────────────────────────────────────────────────────────────────
echo     STATUS       :  Scanning directory structure, metadata ^& SHA-256...
echo    ──────────────────────────────────────────────────────────────────────────

powershell -NoProfile -Command ^
    "$ErrorActionPreference='Stop'; try { $OutputEncoding=[Console]::OutputEncoding=[System.Text.Encoding]::UTF8; $t=$env:TARGET_DIR; if($t.Length -gt 3){$t=$t.TrimEnd([char]92)}; $log=$env:LOGFILE; $tmp=$log+'.tmp'; $sw=[System.Diagnostics.Stopwatch]::StartNew(); " ^
    "$global:d=0; $global:f=0; $global:l=0; $global:scanErr=0; $global:hashErr=0; $global:rootErr=0; $global:sz=[long]0; " ^
    "function F-Sz([long]$b){ if($b -ge 1GB){return ('{0:N2} GB' -f ($b/1GB))} if($b -ge 1MB){return ('{0:N2} MB' -f ($b/1MB))} if($b -ge 1KB){return ('{0:N2} KB' -f ($b/1KB))} return ('{0} B' -f $b) }; " ^
    "$records=[System.Collections.Generic.List[PSObject]]::new(); $logItem=Get-Item -LiteralPath $log -Force -ErrorAction SilentlyContinue; if($logItem -and ((($logItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) -or $logItem.LinkType)){throw 'Report path is a link; refusing to overwrite its target - remove the link first'}; $tmpItem=Get-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue; if($tmpItem -and $tmpItem.PSIsContainer){throw 'Temporary report path is a folder; remove or rename it first'}; if($tmpItem -and ((($tmpItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) -or $tmpItem.LinkType)){throw 'Temporary report path is a link; refusing to overwrite its target - remove the link first'}; $root=Get-Item -LiteralPath $t -ErrorAction Stop; if(-not $root.PSIsContainer){throw 'Target is not a folder'}; " ^
    "$rM=if($root){$root.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss')}else{'                   '}; $rC=if($root){$root.CreationTime.ToString('yyyy-MM-dd HH:mm:ss')}else{'                   '}; " ^
    "$records.Add([PSCustomObject]@{T='.'; S='<DIR>'; M=$rM; C=$rC; H='-'}); " ^
    "function Scan-Dir($dir, $pfx, $isRoot){ " ^
    "    $errs=@(); $items=@(Get-ChildItem -LiteralPath $dir -Force -ErrorAction SilentlyContinue -ErrorVariable +errs | Where-Object {$_.FullName -ne $log -and $_.FullName -ne $tmp} | Sort-Object {-not $_.PSIsContainer}, Name); if($errs.Count -gt 0){ $global:scanErr += $errs.Count; if($isRoot){ $global:rootErr=1 } }; $c=$items.Count; " ^
    "    for($i=0; $i -lt $c; $i++){ try{ " ^
    "        $it=$items[$i]; $last=($i -eq ($c - 1)); " ^
    "        $br=if($last){[char]0x2514+[char]0x2500+[char]0x2500+' '}else{[char]0x251C+[char]0x2500+[char]0x2500+' '}; $nxt=if($last){$pfx+'    '}else{$pfx+[char]0x2502+'   '}; " ^
    "        $cDate=$it.CreationTime.ToString('yyyy-MM-dd HH:mm:ss'); $mDate=$it.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss'); " ^
    "        $isLink=(($it.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0); if($isLink){ $global:l++; $records.Add([PSCustomObject]@{T=($pfx+$br+$it.Name+$(if($it.PSIsContainer){'/'}else{''})); S='<LINK>'; M=$mDate; C=$cDate; H='-'}); } elseif($it.PSIsContainer){ $global:d++; $records.Add([PSCustomObject]@{T=($pfx+$br+$it.Name+'/'); S='<DIR>'; M=$mDate; C=$cDate; H='-'}); Scan-Dir $it.FullName $nxt $false; } " ^
    "        else{ $global:f++; $global:sz += $it.Length; $h=try{(Get-FileHash -LiteralPath $it.FullName -Algorithm SHA256 -ErrorAction Stop).Hash}catch{$global:hashErr++; '<HASH FAILED>'}; $records.Add([PSCustomObject]@{T=($pfx+$br+$it.Name); S=(F-Sz $it.Length); M=$mDate; C=$cDate; H=$h}); } " ^
    "    }catch{ $global:scanErr++ } } " ^
    "}; " ^
    "Scan-Dir $t '' $true; " ^
    "$maxT=36; foreach($r in $records){if($r.T.Length -gt $maxT){$maxT=$r.T.Length}}; $colW=$maxT+2; " ^
    "$bLen=[Math]::Max(120, ($colW+124)); $banner=[string]('=' * $bLen); " ^
    "function C-Txt($txt, $w){ $pL=[Math]::Max(0, [int](($w-$txt.Length)/2)); $pR=[Math]::Max(0, $w-$txt.Length-$pL); return ((' ' * $pL) + $txt + (' ' * $pR)) }; " ^
    "$fmt='  {0,-' + $colW + '}  {1,10}   {2,19}  {3,19}   {4,-64}'; " ^
    "$sep='  ' + [string]('-'*$colW) + '  ' + [string]('-'*10) + '   ' + [string]('-'*19) + '  ' + [string]('-'*19) + '   ' + [string]('-'*64); " ^
    "$w=New-Object System.IO.StreamWriter($tmp, $false, (New-Object System.Text.UTF8Encoding($true))); " ^
    "$w.WriteLine($banner); $w.WriteLine((C-Txt 'DIRECTORY TREE & FILE AUDIT REPORT' $bLen)); $w.WriteLine($banner); " ^
    "$w.WriteLine(('  Target Path  :  {0}' -f $t)); $w.WriteLine(('  Generated On :  {0}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))); $w.WriteLine($banner); $w.WriteLine(''); " ^
    "$w.WriteLine(($fmt -f 'PATH / TREE STRUCTURE', '   SIZE   ', '   DATE MODIFIED   ', '   DATE CREATED    ', (C-Txt 'SHA-256 HASH' 64))); $w.WriteLine($sep); " ^
    "foreach($r in $records){ $w.WriteLine(($fmt -f $r.T, $r.S, $r.M, $r.C, $r.H)) }; $w.WriteLine($sep); $w.WriteLine(''); " ^
    "$totSz=F-Sz $global:sz; $w.WriteLine($banner); $w.WriteLine((C-Txt 'STATISTICAL SUMMARY' $bLen)); $w.WriteLine($banner); " ^
    "$w.WriteLine(('  Total Folders   :  {0:N0}' -f $global:d)); $w.WriteLine(('  Total Files     :  {0:N0}' -f $global:f)); $w.WriteLine(('  Links Listed    :  {0:N0} (not followed)' -f $global:l)); $w.WriteLine(('  Scan Errors     :  {0:N0}' -f $global:scanErr)); $w.WriteLine(('  Hash Failures   :  {0:N0}' -f $global:hashErr)); " ^
    "$w.WriteLine(('  Total File Size :  {0} ({1:N0} Bytes)' -f $totSz, $global:sz)); $elapsed=$sw.Elapsed.TotalSeconds; $w.WriteLine(('  Scan Time       :  {0:N2} Seconds (scan + building this report; console shows total)' -f $elapsed)); " ^
    "$w.WriteLine($banner); $w.WriteLine((C-Txt 'END OF REPORT' $bLen)); $w.WriteLine($banner); $w.Close(); if(Test-Path -LiteralPath $log){ [System.IO.File]::Replace($tmp, $log, [System.Management.Automation.Language.NullString]::Value) }else{ [System.IO.File]::Move($tmp, $log) }; $sw.Stop(); " ^
    "Write-Host ''; Write-Host '   ──────────────────────────────────────────────────────────────────────────' -ForegroundColor DarkGray; " ^
    "if($global:scanErr -gt 0 -or $global:hashErr -gt 0){ Write-Host '    ! SCAN COMPLETED WITH WARNINGS - REPORT MAY BE INCOMPLETE' -ForegroundColor Yellow }else{ Write-Host '    ✔ SCAN COMPLETED SUCCESSFULLY' -ForegroundColor Green }; Write-Host '   ──────────────────────────────────────────────────────────────────────────' -ForegroundColor DarkGray; Write-Host ''; " ^
    "Write-Host ('    Folders Scanned :  {0:N0}' -f $global:d) -ForegroundColor Cyan; Write-Host ('    Links Listed    :  {0:N0} (not followed)' -f $global:l) -ForegroundColor Cyan; if($global:scanErr -gt 0){ Write-Host ('    Scan Errors     :  {0:N0}' -f $global:scanErr) -ForegroundColor Yellow }; if($global:hashErr -gt 0){ Write-Host ('    Hash Failures   :  {0:N0}' -f $global:hashErr) -ForegroundColor Yellow }; " ^
    "Write-Host ('    Files Processed :  {0:N0}' -f $global:f) -ForegroundColor Cyan; " ^
    "Write-Host ('    Total Data Size :  {0} ({1:N0} Bytes)' -f $totSz, $global:sz) -ForegroundColor Yellow; " ^
    "Write-Host ('    Execution Time  :  {0:N2} Seconds' -f $sw.Elapsed.TotalSeconds) -ForegroundColor White; Write-Host ''; " ^
    "Write-Host '   ══════════════════════════════════════════════════════════════════════════' -ForegroundColor DarkGray; " ^
    "Write-Host '    ✔ Exported To   : Directory-SHA256-Audit-Log.txt' -ForegroundColor Green; " ^
    "Write-Host '   ══════════════════════════════════════════════════════════════════════════' -ForegroundColor DarkGray; if($global:rootErr -gt 0){ Write-Host '    [ERROR] The target folder itself could not be read; the report is incomplete.' -ForegroundColor Red }; if($global:scanErr -gt 0 -or $global:hashErr -gt 0){ exit 2 } }catch{ try{ if($w){ $w.Close() } }catch{}; try{ if($tmp -and (Test-Path -LiteralPath $tmp -PathType Leaf)){ Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue } }catch{}; Write-Host ''; Write-Host ('    [ERROR] Scan failed: ' + $_.Exception.Message) -ForegroundColor Red; exit 1 }"

set "PS_EXIT=%ERRORLEVEL%"
if "%PS_EXIT%"=="2" (
    echo.
    echo    [WARNING] Scan completed with warnings - the report was written
    echo    [WARNING] but may be incomplete: Directory-SHA256-Audit-Log.txt
    echo    Closing automatically in 5 seconds (or press any key)...
    timeout /t 5 > nul 2>&1
    if defined OLD_CP chcp %OLD_CP% > nul
    exit /b 2
)
if not "%PS_EXIT%"=="0" (
    echo.
    echo    [ERROR] The scan failed ^(PowerShell exit code %PS_EXIT%^).
    echo    [ERROR] No new report was written; any previous report was left unchanged: Directory-SHA256-Audit-Log.txt
    echo    [ERROR] Check that the folder is readable and the report file is not open or locked.
    pause
    if defined OLD_CP chcp %OLD_CP% > nul
    exit /b %PS_EXIT%
)
echo.
echo    Closing automatically in 5 seconds (or press any key)...
timeout /t 5 > nul 2>&1
if defined OLD_CP chcp %OLD_CP% > nul
exit /b 0
