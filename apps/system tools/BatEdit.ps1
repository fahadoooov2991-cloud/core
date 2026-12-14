<#
.SYNOPSIS
    BatEdit - a console (no GUI window) editor for .bat / .cmd files,
    written in PowerShell, with syntax colors, autocomplete,
    New file, Open file (file browser) and Save As.

.EXAMPLE
    .\BatEdit.ps1 myscript.bat
#>
[CmdletBinding()]
param([Parameter(Position = 0)][string]$Path)

if ($Host.Name -match 'ISE') {
    Write-Host 'Run BatEdit in a real console (cmd.exe / Windows Terminal), not the ISE.'
    return
}

# =====================================================================
#  Language data
# =====================================================================
$script:Keywords = @(
    'if', 'else', 'for', 'in', 'do', 'goto', 'call', 'exit', 'not', 'exist', 'defined',
    'errorlevel', 'equ', 'neq', 'lss', 'leq', 'gtr', 'geq', 'setlocal', 'endlocal', 'shift',
    'enabledelayedexpansion', 'disabledelayedexpansion', 'enableextensions',
    'disableextensions', 'nul', 'off'
)
$script:Commands = @(
    'echo', 'set', 'rem', 'cd', 'chdir', 'cls', 'copy', 'xcopy', 'robocopy', 'del', 'erase',
    'dir', 'md', 'mkdir', 'rd', 'rmdir', 'move', 'ren', 'rename', 'type', 'more', 'find',
    'findstr', 'sort', 'title', 'color', 'pause', 'timeout', 'choice', 'start', 'taskkill',
    'tasklist', 'ping', 'ipconfig', 'netsh', 'net', 'reg', 'sc', 'schtasks', 'attrib',
    'assoc', 'ftype', 'mode', 'path', 'pushd', 'popd', 'prompt', 'ver', 'vol', 'date',
    'time', 'where', 'whoami', 'hostname', 'systeminfo', 'powershell', 'pwsh', 'cmd', 'chcp',
    'mklink', 'fsutil', 'diskpart', 'shutdown', 'wmic', 'certutil', 'curl', 'tar', 'clip',
    'setx', 'sfc', 'dism', 'bcdedit', 'cscript', 'wscript', 'msg', 'runas', 'forfiles',
    'subst', 'tree', 'label', 'fc', 'takeown', 'icacls', 'cacls', 'expand', 'makecab'
)
$script:EnvList = @(
    '%~dp0', '%~dpnx0', '%~f0', '%~n0', '%~nx0', '%~d0', '%~1', '%~2',
    '%cd%', '%date%', '%time%', '%errorlevel%', '%random%', '%cmdcmdline%',
    '%USERPROFILE%', '%USERNAME%', '%APPDATA%', '%LOCALAPPDATA%', '%TEMP%', '%TMP%',
    '%PATH%', '%PATHEXT%', '%COMPUTERNAME%', '%SystemRoot%', '%SystemDrive%', '%windir%',
    '%ProgramFiles%', '%ProgramFiles(x86)%', '%ProgramData%', '%HOMEDRIVE%', '%HOMEPATH%',
    '%OS%', '%PROCESSOR_ARCHITECTURE%', '%NUMBER_OF_PROCESSORS%', '%COMSPEC%'
)

# Colors (any [ConsoleColor] name)
$script:Theme = @{
    Default = 'Gray'; Comment = 'DarkGreen'; Label = 'Yellow'; Keyword = 'Magenta'
    Command = 'Cyan'; Variable = 'Green'; String = 'DarkYellow'; Switch = 'DarkCyan'
    Operator = 'Red'; At = 'DarkGray'
}

$ro = [System.Text.RegularExpressions.RegexOptions]::IgnoreCase
$pre = '(?<![\w%!.\\-])(?:'
$script:reKw = [regex]::new($pre + ($script:Keywords -join '|') + ')(?!\w)', $ro)
$script:reCmd = [regex]::new($pre + ($script:Commands -join '|') + ')(?!\w)', $ro)
$script:reSwitch = [regex]::new('(?<=\s)/[A-Za-z?]+', $ro)
$script:reOp = [regex]::new('==|>>|>|<|\|\||\||&&|&|\^', $ro)
$script:reStr = [regex]::new('"[^"]*"?', $ro)
$script:reVar = [regex]::new('%%~?[A-Za-z]|%~[a-zA-Z$:]*[0-9]|%[0-9*]|%[^%\s"]+%|![^!\s"]+!', $ro)
$script:reAt = [regex]::new('(?<=^\s*)@', $ro)
$script:reComment = [regex]::new('^\s*@?\s*(rem(\s|$)|::)', $ro)
$script:reLabelLine = [regex]::new('^\s*:[^:]', $ro)
$script:reSetVar = [regex]::new('\bset\s+(?:/[ap]\s+)*"?([A-Za-z_][A-Za-z0-9_]*)\s*=', $ro)
$script:reLabelDef = [regex]::new('^\s*:([A-Za-z0-9_][A-Za-z0-9_.\-]*)', $ro)
$script:reWord = [regex]::new('[A-Za-z_][A-Za-z0-9_]{2,}')
$script:rePrefix = [regex]::new('(?:%~?|!)?[A-Za-z0-9_]*$')

# =====================================================================
#  State
# =====================================================================
$script:Lines = [System.Collections.Generic.List[string]]::new()
$script:cx = 0; $script:cy = 0; $script:wantX = 0
$script:top = 0; $script:left = 0
$script:file = $null
$script:modified = $false
$script:ver = 0; $script:cacheVer = -1
$script:msg = $null; $script:msgUntil = [DateTime]::Now
$script:running = $true
$script:clip = $null
$script:findText = ''
$script:lastW = 0; $script:lastH = 0
$script:rowKeys = $null
$script:undo = [System.Collections.Generic.List[object]]::new()
$script:redo = [System.Collections.Generic.List[object]]::new()
$script:lastAction = ''
$script:acVisible = $false; $script:acItems = @(); $script:acIndex = 0
$script:acTop = 0; $script:acPrefixLen = 0
$script:docVars = @(); $script:docLabels = @(); $script:docWords = @()
$script:Enc = New-Object System.Text.UTF8Encoding($false)

# =====================================================================
#  Syntax highlighting
# =====================================================================
function Paint($c, [string]$line, $re, [string]$color, [int]$grp = 0) {
    $col = [ConsoleColor]$color
    foreach ($m in $re.Matches($line)) {
        $g = $m.Groups[$grp]
        $e = $g.Index + $g.Length
        for ($i = $g.Index; $i -lt $e; $i++) { $c[$i] = $col }
    }
}

function Get-LineColors([string]$line) {
    $n = $line.Length
    $c = New-Object 'System.ConsoleColor[]' $n
    $def = [ConsoleColor]$script:Theme.Default
    for ($i = 0; $i -lt $n; $i++) { $c[$i] = $def }

    if ($script:reComment.IsMatch($line)) {
        $col = [ConsoleColor]$script:Theme.Comment
        for ($i = 0; $i -lt $n; $i++) { $c[$i] = $col }
        return , $c
    }
    if ($script:reLabelLine.IsMatch($line)) {
        $col = [ConsoleColor]$script:Theme.Label
        for ($i = 0; $i -lt $n; $i++) { $c[$i] = $col }
        return , $c
    }
    Paint $c $line $script:reCmd $script:Theme.Command
    Paint $c $line $script:reKw $script:Theme.Keyword
    Paint $c $line $script:reSwitch $script:Theme.Switch
    Paint $c $line $script:reOp $script:Theme.Operator
    Paint $c $line $script:reStr $script:Theme.String
    Paint $c $line $script:reVar $script:Theme.Variable
    Paint $c $line $script:reAt $script:Theme.At
    return , $c
}

# =====================================================================
#  Helpers
# =====================================================================
function Set-Msg([string]$t, [double]$sec = 3) {
    $script:msg = $t
    $script:msgUntil = [DateTime]::Now.AddSeconds($sec)
}
function Mark-Changed { $script:modified = $true; $script:ver++ }
function Fit([string]$s, [int]$w) {
    if ($s.Length -ge $w) { return $s.Substring(0, $w) }
    return $s.PadRight($w)
}
function Update-Title {
    try {
        $n = if ($script:file) { [System.IO.Path]::GetFileName($script:file) } else { 'untitled' }
        [Console]::Title = "BatEdit - $n"
    }
    catch { }
}

function New-Snap { @{ L = $script:Lines.ToArray(); X = $script:cx; Y = $script:cy } }
function Restore-Snap($s) {
    $script:Lines = [System.Collections.Generic.List[string]]::new([string[]]$s.L)
    if ($script:Lines.Count -eq 0) { $script:Lines.Add('') }
    $script:cy = [Math]::Min($s.Y, $script:Lines.Count - 1)
    $script:cx = [Math]::Min($s.X, $script:Lines[$script:cy].Length)
    $script:wantX = $script:cx
    Mark-Changed
    $script:lastAction = ''
}
function Push-Undo([string]$kind) {
    if ($kind -eq 'type' -and $script:lastAction -eq 'type') { return }
    $script:undo.Add((New-Snap))
    if ($script:undo.Count -gt 300) { $script:undo.RemoveAt(0) }
    $script:redo.Clear()
    $script:lastAction = $kind
}
function Do-Undo {
    if ($script:undo.Count -eq 0) { Set-Msg 'Nothing to undo'; return }
    $script:redo.Add((New-Snap))
    $s = $script:undo[$script:undo.Count - 1]
    $script:undo.RemoveAt($script:undo.Count - 1)
    Restore-Snap $s
}
function Do-Redo {
    if ($script:redo.Count -eq 0) { Set-Msg 'Nothing to redo'; return }
    $script:undo.Add((New-Snap))
    $s = $script:redo[$script:redo.Count - 1]
    $script:redo.RemoveAt($script:redo.Count - 1)
    Restore-Snap $s
}

# =====================================================================
#  Cursor movement
# =====================================================================
function Move-Left {
    if ($script:cx -gt 0) { $script:cx-- }
    elseif ($script:cy -gt 0) { $script:cy--; $script:cx = $script:Lines[$script:cy].Length }
    $script:wantX = $script:cx
}
function Move-Right {
    if ($script:cx -lt $script:Lines[$script:cy].Length) { $script:cx++ }
    elseif ($script:cy -lt $script:Lines.Count - 1) { $script:cy++; $script:cx = 0 }
    $script:wantX = $script:cx
}
function Move-Vert([int]$d) {
    $ny = $script:cy + $d
    if ($ny -lt 0) { $ny = 0 }
    if ($ny -gt $script:Lines.Count - 1) { $ny = $script:Lines.Count - 1 }
    $script:cy = $ny
    $script:cx = [Math]::Min($script:wantX, $script:Lines[$script:cy].Length)
}
function Move-WordLeft {
    if ($script:cx -eq 0) { Move-Left; return }
    $l = $script:Lines[$script:cy]; $i = $script:cx
    while ($i -gt 0 -and $l[$i - 1] -notmatch '\w') { $i-- }
    while ($i -gt 0 -and $l[$i - 1] -match '\w') { $i-- }
    $script:cx = $i; $script:wantX = $i
}
function Move-WordRight {
    $l = $script:Lines[$script:cy]
    if ($script:cx -ge $l.Length) { Move-Right; return }
    $i = $script:cx
    while ($i -lt $l.Length -and $l[$i] -match '\w') { $i++ }
    while ($i -lt $l.Length -and $l[$i] -notmatch '\w') { $i++ }
    $script:cx = $i; $script:wantX = $i
}

# =====================================================================
#  Editing
# =====================================================================
function Insert-Char([char]$ch) {
    $line = $script:Lines[$script:cy]
    $script:Lines[$script:cy] = $line.Insert($script:cx, [string]$ch)
    $script:cx++; $script:wantX = $script:cx
    Mark-Changed
}
function Insert-Tab {
    Push-Undo 'tab'
    $n = 4 - ($script:cx % 4)
    $line = $script:Lines[$script:cy]
    $script:Lines[$script:cy] = $line.Insert($script:cx, (' ' * $n))
    $script:cx += $n; $script:wantX = $script:cx
    Mark-Changed
}
function Do-Unindent {
    Push-Undo 'unindent'
    $line = $script:Lines[$script:cy]
    $n = 0
    while ($n -lt 4 -and $n -lt $line.Length -and $line[$n] -eq ' ') { $n++ }
    if ($n -gt 0) {
        $script:Lines[$script:cy] = $line.Substring($n)
        $script:cx = [Math]::Max(0, $script:cx - $n); $script:wantX = $script:cx
        Mark-Changed
    }
}
function Insert-Newline {
    Push-Undo 'newline'
    $line = $script:Lines[$script:cy]
    $before = $line.Substring(0, $script:cx)
    $after = $line.Substring($script:cx)
    $indent = ''
    # no auto-indent while pasting (more keys already queued)
    if (-not [Console]::KeyAvailable) {
        $indent = [regex]::Match($before, '^\s*').Value
        if ($before.TrimEnd().EndsWith('(')) { $indent += '    ' }
    }
    $script:Lines[$script:cy] = $before
    $script:Lines.Insert($script:cy + 1, $indent + $after)
    $script:cy++; $script:cx = $indent.Length; $script:wantX = $script:cx
    Mark-Changed
}
function Do-Backspace {
    if ($script:cx -gt 0) {
        Push-Undo 'bksp'
        $line = $script:Lines[$script:cy]
        $script:Lines[$script:cy] = $line.Remove($script:cx - 1, 1)
        $script:cx--
    }
    elseif ($script:cy -gt 0) {
        Push-Undo 'join'
        $prev = $script:Lines[$script:cy - 1]
        $script:cx = $prev.Length
        $script:Lines[$script:cy - 1] = $prev + $script:Lines[$script:cy]
        $script:Lines.RemoveAt($script:cy)
        $script:cy--
    }
    else { return }
    $script:wantX = $script:cx
    Mark-Changed
}
function Do-Delete {
    $line = $script:Lines[$script:cy]
    if ($script:cx -lt $line.Length) {
        Push-Undo 'del'
        $script:Lines[$script:cy] = $line.Remove($script:cx, 1)
    }
    elseif ($script:cy -lt $script:Lines.Count - 1) {
        Push-Undo 'join'
        $script:Lines[$script:cy] = $line + $script:Lines[$script:cy + 1]
        $script:Lines.RemoveAt($script:cy + 1)
    }
    else { return }
    Mark-Changed
}
function Cut-Line {
    Push-Undo 'cut'
    $script:clip = $script:Lines[$script:cy]
    if ($script:Lines.Count -eq 1) { $script:Lines[0] = '' }
    else {
        $script:Lines.RemoveAt($script:cy)
        if ($script:cy -ge $script:Lines.Count) { $script:cy = $script:Lines.Count - 1 }
    }
    $script:cx = 0; $script:wantX = 0
    Mark-Changed
    Set-Msg 'Line cut (Ctrl+U to paste)'
}
function Paste-Line {
    if ($null -eq $script:clip) { Set-Msg 'Nothing to paste (use Ctrl+K to cut a line first)'; return }
    Push-Undo 'paste'
    $script:Lines.Insert($script:cy, $script:clip)
    $script:cy++
    $script:cx = [Math]::Min($script:cx, $script:Lines[$script:cy].Length)
    Mark-Changed
}
function Dup-Line {
    Push-Undo 'dup'
    $script:Lines.Insert($script:cy + 1, $script:Lines[$script:cy])
    $script:cy++
    Mark-Changed
}

# =====================================================================
#  Autocomplete
# =====================================================================
function Refresh-DocCache {
    if ($script:cacheVer -eq $script:ver) { return }
    $script:cacheVer = $script:ver
    $cmp = [StringComparer]::OrdinalIgnoreCase
    $vars = [System.Collections.Generic.HashSet[string]]::new($cmp)
    $labels = [System.Collections.Generic.HashSet[string]]::new($cmp)
    $words = [System.Collections.Generic.HashSet[string]]::new($cmp)
    foreach ($l in $script:Lines) {
        $m = $script:reSetVar.Match($l)
        if ($m.Success) { [void]$vars.Add($m.Groups[1].Value) }
        $m = $script:reLabelDef.Match($l)
        if ($m.Success) { [void]$labels.Add($m.Groups[1].Value) }
        if ($words.Count -lt 3000) {
            foreach ($w in $script:reWord.Matches($l)) { [void]$words.Add($w.Value) }
        }
    }
    $script:docVars = @($vars | Sort-Object)
    $script:docLabels = @($labels | Sort-Object)
    $script:docWords = @($words | Sort-Object)
}

function Update-Popup([bool]$force = $false) {
    $script:acVisible = $false
    $line = $script:Lines[$script:cy]
    $before = $line.Substring(0, [Math]::Min($script:cx, $line.Length))
    if ($script:reComment.IsMatch($before)) { return }

    $m = $script:rePrefix.Match($before)
    $prefix = $m.Value
    $min = if ($force) { 1 } else { 2 }
    if ($prefix.Length -lt $min) { return }
    if ($m.Index -gt 0 -and $before[$m.Index - 1] -eq '%') { return }   # %%i loop vars

    Refresh-DocCache
    $pool = [System.Collections.Generic.List[string]]::new()
    $c0 = $prefix[0]
    $jump = [regex]::Match($before, '(?i)\b(goto|call)\s+:?[A-Za-z0-9_]*$')

    if ($c0 -eq '%') {
        foreach ($v in $script:docVars) { $pool.Add("%$v%") }
        foreach ($e in $script:EnvList) { $pool.Add($e) }
    }
    elseif ($c0 -eq '!') {
        foreach ($v in $script:docVars) { $pool.Add("!$v!") }
        foreach ($e in $script:EnvList) { if ($e -notmatch '~') { $pool.Add($e.Replace('%', '!')) } }
    }
    elseif ($jump.Success) {
        if ($jump.Groups[1].Value -ieq 'goto') { $pool.Add('eof') }
        foreach ($l in $script:docLabels) { $pool.Add($l) }
    }
    else {
        $upper = $prefix -cmatch '^[A-Z]{2,}$'
        foreach ($k in $script:Keywords) { $pool.Add($(if ($upper) { $k.ToUpper() } else { $k })) }
        foreach ($k in $script:Commands) { $pool.Add($(if ($upper) { $k.ToUpper() } else { $k })) }
        foreach ($v in $script:docVars) { $pool.Add($v) }
        foreach ($w in $script:docWords) { $pool.Add($w) }
    }

    $seen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    $res = [System.Collections.Generic.List[string]]::new()
    foreach ($cand in $pool) {
        if ($cand.Length -gt $prefix.Length -and
            $cand.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase) -and
            $seen.Add($cand)) {
            $res.Add($cand)
            if ($res.Count -ge 40) { break }
        }
    }
    if ($res.Count -eq 0) { return }
    $script:acItems = $res.ToArray()
    $script:acIndex = 0; $script:acTop = 0
    $script:acPrefixLen = $prefix.Length
    $script:acVisible = $true
}

function Accept-Completion {
    $item = $script:acItems[$script:acIndex]
    Push-Undo 'complete'
    $line = $script:Lines[$script:cy]
    $start = $script:cx - $script:acPrefixLen
    $script:Lines[$script:cy] = $line.Substring(0, $start) + $item + $line.Substring($script:cx)
    $script:cx = $start + $item.Length
    $script:wantX = $script:cx
    $script:acVisible = $false
    Mark-Changed
}

# =====================================================================
#  Rendering
# =====================================================================
function Render {
    $W = [Console]::WindowWidth; $H = [Console]::WindowHeight
    if ($W -lt 40 -or $H -lt 8) { return }
    if ($W -ne $script:lastW -or $H -ne $script:lastH) {
        [Console]::BackgroundColor = 'Black'
        [Console]::Clear()
        $script:rowKeys = New-Object 'string[]' $H
        $script:lastW = $W; $script:lastH = $H
    }

    $gw = ([string]$script:Lines.Count).Length
    if ($gw -lt 3) { $gw = 3 }
    $gw += 1
    $th = $H - 3
    $tw = $W - $gw

    # scroll to keep cursor visible
    if ($script:cy -lt $script:top) { $script:top = $script:cy }
    if ($script:cy -ge $script:top + $th) { $script:top = $script:cy - $th + 1 }
    if ($script:cx -lt $script:left) { $script:left = $script:cx }
    if ($script:cx -ge $script:left + $tw) { $script:left = $script:cx - $tw + 1 }
    if ($script:left -lt 0) { $script:left = 0 }

    # popup layout
    $pop = @{}
    if ($script:acVisible) {
        $n = [Math]::Min(8, $script:acItems.Count)
        if ($script:acIndex -lt $script:acTop) { $script:acTop = $script:acIndex }
        if ($script:acIndex -ge $script:acTop + $n) { $script:acTop = $script:acIndex - $n + 1 }
        $pw = 12
        for ($i = 0; $i -lt $n; $i++) {
            $len = $script:acItems[$script:acTop + $i].Length + 2
            if ($len -gt $pw) { $pw = $len }
        }
        if ($pw -gt 40) { $pw = 40 }
        $curRow = 1 + $script:cy - $script:top
        $px = $gw + ($script:cx - $script:acPrefixLen - $script:left)
        if ($px + $pw -gt $W) { $px = $W - $pw }
        if ($px -lt 0) { $px = 0 }
        $startRow = $curRow + 1
        if ($startRow + $n - 1 -gt $th) { $startRow = $curRow - $n }
        if ($startRow -lt 1) { $startRow = 1 }
        for ($i = 0; $i -lt $n; $i++) {
            $idx = $script:acTop + $i
            $pop[$startRow + $i] = @{
                x = $px
                t = Fit (' ' + $script:acItems[$idx]) $pw
                sel = ($idx -eq $script:acIndex)
            }
        }
    }

    [Console]::CursorVisible = $false
    [Console]::BackgroundColor = 'Black'

    # ---- title bar
    $title = ' BatEdit  |  ' + $(if ($script:file) { $script:file } else { '[untitled]' }) +
    $(if ($script:modified) { '  [modified]' } else { '' })
    $key = "T|$title|$W"
    if ($script:rowKeys[0] -ne $key) {
        [Console]::SetCursorPosition(0, 0)
        [Console]::BackgroundColor = 'Gray'; [Console]::ForegroundColor = 'Black'
        [Console]::Write((Fit $title $W))
        [Console]::BackgroundColor = 'Black'
        $script:rowKeys[0] = $key
    }

    # ---- text rows
    for ($r = 0; $r -lt $th; $r++) {
        $row = $r + 1
        $li = $script:top + $r
        $hasLine = $li -lt $script:Lines.Count
        $line = if ($hasLine) { $script:Lines[$li] } else { '' }
        $key = "$hasLine|$li|$($script:left)|$gw|$($li -eq $script:cy)|$line"
        if ($pop.ContainsKey($row)) {
            $p = $pop[$row]
            $key += "|P|$($p.x)|$($p.t)|$($p.sel)"
        }
        if ($script:rowKeys[$row] -eq $key) { continue }
        $script:rowKeys[$row] = $key

        [Console]::SetCursorPosition(0, $row)
        [Console]::BackgroundColor = 'Black'
        if ($hasLine) {
            [Console]::ForegroundColor = $(if ($li -eq $script:cy) { 'Yellow' } else { 'DarkGray' })
            [Console]::Write(([string]($li + 1)).PadLeft($gw - 1) + ' ')
            $colors = Get-LineColors $line
            $start = $script:left
            $end = [Math]::Min($line.Length, $start + $tw)
            if ($end -lt $start) { $end = $start }
            $i = $start
            while ($i -lt $end) {
                $col = $colors[$i]; $j = $i
                while ($j -lt $end -and $colors[$j] -eq $col) { $j++ }
                [Console]::ForegroundColor = $col
                [Console]::Write($line.Substring($i, $j - $i))
                $i = $j
            }
            $pad = $tw - ($end - $start)
            if ($pad -gt 0) { [Console]::Write(' ' * $pad) }
        }
        else {
            [Console]::ForegroundColor = 'DarkGray'
            [Console]::Write(('~').PadRight($W))
        }
        if ($pop.ContainsKey($row)) {
            $p = $pop[$row]
            [Console]::SetCursorPosition($p.x, $row)
            if ($p.sel) { [Console]::BackgroundColor = 'Cyan'; [Console]::ForegroundColor = 'Black' }
            else { [Console]::BackgroundColor = 'DarkBlue'; [Console]::ForegroundColor = 'White' }
            [Console]::Write($p.t)
            [Console]::BackgroundColor = 'Black'
        }
    }

    # ---- status bar
    $status = if ($script:msg) { " $($script:msg)" }
    else { " Ln $($script:cy + 1), Col $($script:cx + 1)    |    $($script:Lines.Count) lines    |    Batch" }
    $key = "S|$status|$W"
    if ($script:rowKeys[$H - 2] -ne $key) {
        [Console]::SetCursorPosition(0, $H - 2)
        [Console]::BackgroundColor = 'DarkBlue'; [Console]::ForegroundColor = 'White'
        [Console]::Write((Fit $status $W))
        [Console]::BackgroundColor = 'Black'
        $script:rowKeys[$H - 2] = $key
    }

    # ---- help bar
    $help = ' ^N New  ^O Open  ^S Save  F2 SaveAs  ^Q Quit  ^F Find  ^G Goto  ^Z Undo  ^Y Redo  ^K Cut  ^U Paste  F5 Run  ^Space Complete'
    $key = "H|$W"
    if ($script:rowKeys[$H - 1] -ne $key) {
        [Console]::SetCursorPosition(0, $H - 1)
        [Console]::BackgroundColor = 'Gray'; [Console]::ForegroundColor = 'Black'
        [Console]::Write((Fit $help ($W - 1)))
        [Console]::BackgroundColor = 'Black'
        $script:rowKeys[$H - 1] = $key
    }

    # ---- cursor
    $curX = [Math]::Min($W - 1, $gw + $script:cx - $script:left)
    $curY = 1 + $script:cy - $script:top
    [Console]::SetCursorPosition($curX, $curY)
    [Console]::CursorVisible = $true
}

function Safe-Render {
    try { Render } catch { $script:lastW = 0 }
}

# =====================================================================
#  Prompt
# =====================================================================
function Read-Prompt([string]$label, [string]$default = '') {
    $buf = $default
    $result = $null
    while ($true) {
        $W = [Console]::WindowWidth; $H = [Console]::WindowHeight
        [Console]::CursorVisible = $false
        [Console]::SetCursorPosition(0, $H - 2)
        [Console]::BackgroundColor = 'DarkCyan'; [Console]::ForegroundColor = 'White'
        [Console]::Write((Fit (" $label$buf") $W))
        [Console]::BackgroundColor = 'Black'
        [Console]::SetCursorPosition([Math]::Min($W - 1, $label.Length + 1 + $buf.Length), $H - 2)
        [Console]::CursorVisible = $true
        $k = [Console]::ReadKey($true)
        if ($k.Key -eq 'Enter') { $result = $buf; break }
        elseif ($k.Key -eq 'Escape') { $result = $null; break }
        elseif ($k.Key -eq 'Backspace') { if ($buf.Length -gt 0) { $buf = $buf.Substring(0, $buf.Length - 1) } }
        elseif ([int]$k.KeyChar -ge 32 -and [int]$k.KeyChar -ne 127) { $buf += $k.KeyChar }
    }
    if ($script:rowKeys) { $script:rowKeys[$H - 2] = '' }
    return $result
}

# =====================================================================
#  Files: new / open / save
# =====================================================================
function Resolve-UserPath([string]$p) {
    return $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($p)
}

function Normalize-NewName([string]$n) {
    $n = $n.Trim().Trim('"')
    if ($n -and -not [System.IO.Path]::HasExtension($n)) { $n += '.bat' }
    return $n
}

# Resets cursor / undo / scroll after switching documents
function Reset-Editor {
    $script:cx = 0; $script:cy = 0; $script:wantX = 0; $script:top = 0; $script:left = 0
    $script:undo.Clear(); $script:redo.Clear(); $script:lastAction = ''
    $script:modified = $false; $script:ver++
    $script:acVisible = $false
    $script:lastW = 0          # forces a full repaint
    Update-Title
}

function New-Untitled {
    $script:Lines = [System.Collections.Generic.List[string]]::new()
    $script:Lines.Add('@echo off')
    $script:Lines.Add('')
    $script:file = $null
    Reset-Editor
    Set-Msg 'New untitled file - Ctrl+S to save'
}

# Loads a file into the editor. A path that does not exist becomes an
# unsaved new buffer with that name.
function Load-File([string]$p) {
    $full = Resolve-UserPath $p
    $new = [System.Collections.Generic.List[string]]::new()
    $info = ''
    if (Test-Path -LiteralPath $full -PathType Leaf) {
        try {
            foreach ($l in [System.IO.File]::ReadAllLines($full)) {
                $new.Add(($l.Replace("`t", '    ') -replace '[\x00-\x1f\x7f]', '?'))
            }
        }
        catch { Set-Msg "Cannot open file: $($_.Exception.Message)" 6; return $false }
        $info = "Opened $full"
    }
    else {
        $new.Add('@echo off')
        $new.Add('')
        $info = "New file: $full  (Ctrl+S to save)"
    }
    if ($new.Count -eq 0) { $new.Add('') }
    $script:Lines = $new
    $script:file = $full
    Reset-Editor
    Set-Msg $info
    return $true
}

# Opens a file; if it does not exist it is CREATED on disk first.
function Open-Path([string]$p) {
    $full = Resolve-UserPath $p
    if (Test-Path -LiteralPath $full -PathType Container) {
        Set-Msg 'That path is a folder, not a file' 5
        return $false
    }
    $created = $false
    if (-not (Test-Path -LiteralPath $full -PathType Leaf)) {
        try {
            [System.IO.File]::WriteAllLines($full, [string[]]@('@echo off', ''), $script:Enc)
            $created = $true
        }
        catch { Set-Msg "Cannot create file: $($_.Exception.Message)" 6; return $false }
    }
    if (Load-File $full) {
        if ($created) { Set-Msg "Created new file: $full" }
        return $true
    }
    return $false
}

function Save-File([bool]$saveAs = $false) {
    if ($saveAs -or -not $script:file) {
        $n = Read-Prompt 'Save as: ' $(if ($script:file) { $script:file } else { '' })
        if (-not $n) { Set-Msg 'Save cancelled'; return $false }
        $n = Normalize-NewName $n
        if (-not $n) { Set-Msg 'Save cancelled'; return $false }
        $script:file = Resolve-UserPath $n
    }
    try {
        [System.IO.File]::WriteAllLines($script:file, $script:Lines.ToArray(), $script:Enc)
        $script:modified = $false
        $script:rowKeys[0] = ''
        Update-Title
        Set-Msg "Saved $($script:Lines.Count) lines to $($script:file)"
        return $true
    }
    catch {
        Set-Msg "Save failed: $($_.Exception.Message)" 6
        return $false
    }
}

# Asks what to do with unsaved changes. Returns $true if it is OK to continue.
function Confirm-Discard {
    if (-not $script:modified) { return $true }
    Set-Msg 'Unsaved changes!  Save first?   (Y)es  /  (N)o, discard  /  Esc = cancel' 3600
    Safe-Render
    $kk = [Console]::ReadKey($true)
    $script:msg = $null
    $c = $kk.KeyChar.ToString().ToLower()
    if ($c -eq 'y') { return (Save-File) }
    if ($c -eq 'n') { return $true }
    return $false
}

function Do-New {
    $n = Read-Prompt 'New file name (Enter = untitled, Esc = cancel): '
    if ($null -eq $n) { Set-Msg 'Cancelled'; return }
    $n = Normalize-NewName $n
    if (-not (Confirm-Discard)) { Set-Msg 'Cancelled'; return }
    if ([string]::IsNullOrWhiteSpace($n)) { New-Untitled; return }
    [void](Open-Path $n)
}

function Do-Open {
    $p = Show-FileBrowser
    $script:lastW = 0
    if (-not $p) { Set-Msg 'Open cancelled'; return }
    Safe-Render
    if (-not (Confirm-Discard)) { Set-Msg 'Open cancelled'; return }
    [void](Open-Path $p)
}

# ---------------------------------------------------------------------
#  Full-screen file browser. Returns a full path or $null.
# ---------------------------------------------------------------------
function Get-BrowserEntries([string]$dir, [bool]$all) {
    $list = [System.Collections.Generic.List[object]]::new()
    if (-not $dir) {
        foreach ($d in [System.IO.DriveInfo]::GetDrives()) {
            if ($d.IsReady) { $list.Add(@{ Name = $d.Name; Path = $d.RootDirectory.FullName; Dir = $true }) }
        }
        return , $list
    }
    $parent = [System.IO.Directory]::GetParent($dir)
    $list.Add(@{ Name = '..'; Path = $(if ($parent) { $parent.FullName } else { '' }); Dir = $true })
    try {
        $di = [System.IO.DirectoryInfo]::new($dir)
        foreach ($d in ($di.GetDirectories() | Sort-Object Name)) {
            if (-not ($d.Attributes -band [System.IO.FileAttributes]::Hidden)) {
                $list.Add(@{ Name = $d.Name; Path = $d.FullName; Dir = $true })
            }
        }
        foreach ($f in ($di.GetFiles() | Sort-Object Name)) {
            if ($f.Attributes -band [System.IO.FileAttributes]::Hidden) { continue }
            if ($all -or $f.Extension -in '.bat', '.cmd') {
                $list.Add(@{ Name = $f.Name; Path = $f.FullName; Dir = $false })
            }
        }
    }
    catch { }
    return , $list
}

function Show-FileBrowser {
    $dir = $null
    try { $dir = (Get-Location -PSProvider FileSystem).ProviderPath } catch { }
    if ($script:file) {
        $fd = [System.IO.Path]::GetDirectoryName($script:file)
        if ($fd -and (Test-Path -LiteralPath $fd -PathType Container)) { $dir = $fd }
    }
    $all = $false; $sel = 0; $topI = 0; $result = $null
    $reload = $true; $entries = $null

    while ($true) {
        if ($reload) { $entries = Get-BrowserEntries $dir $all; $reload = $false }
        $W = [Console]::WindowWidth; $H = [Console]::WindowHeight
        $rows = $H - 3
        if ($sel -ge $entries.Count) { $sel = $entries.Count - 1 }
        if ($sel -lt 0) { $sel = 0 }
        if ($sel -lt $topI) { $topI = $sel }
        if ($sel -ge $topI + $rows) { $topI = $sel - $rows + 1 }

        [Console]::CursorVisible = $false
        # title
        [Console]::SetCursorPosition(0, 0)
        [Console]::BackgroundColor = 'Gray'; [Console]::ForegroundColor = 'Black'
        $where = if ($dir) { $dir } else { 'Drives' }
        [Console]::Write((Fit " Open file  |  $where" $W))
        # list
        for ($r = 0; $r -lt $rows; $r++) {
            $i = $topI + $r
            [Console]::SetCursorPosition(0, $r + 1)
            $text = ''
            if ($i -lt $entries.Count) {
                $e = $entries[$i]
                $label = if ($e.Name -eq '..') { '..   (up one level)' } else { $e.Name }
                $text = ' ' + $(if ($e.Dir) { '<DIR>  ' } else { '       ' }) + $label
                if ($i -eq $sel) { [Console]::BackgroundColor = 'Cyan'; [Console]::ForegroundColor = 'Black' }
                else {
                    [Console]::BackgroundColor = 'Black'
                    [Console]::ForegroundColor = $(if ($e.Dir) { 'Yellow' } else { 'Gray' })
                }
            }
            else { [Console]::BackgroundColor = 'Black'; [Console]::ForegroundColor = 'Gray' }
            [Console]::Write((Fit $text $W))
        }
        # status
        [Console]::SetCursorPosition(0, $H - 2)
        [Console]::BackgroundColor = 'DarkBlue'; [Console]::ForegroundColor = 'White'
        $filter = if ($all) { 'all files' } else { 'batch files only (.bat / .cmd)' }
        [Console]::Write((Fit " $($entries.Count) items    |    showing: $filter" $W))
        # help
        [Console]::SetCursorPosition(0, $H - 1)
        [Console]::BackgroundColor = 'Gray'; [Console]::ForegroundColor = 'Black'
        [Console]::Write((Fit ' Enter Open  Backspace Up  Tab Filter  F2 New file here  F4 Type a path  Esc Cancel' ($W - 1)))
        [Console]::BackgroundColor = 'Black'

        $k = [Console]::ReadKey($true)
        $kn = $k.Key.ToString()

        if ($kn -eq 'Escape') { break }
        elseif ($kn -eq 'UpArrow') { $sel = [Math]::Max(0, $sel - 1) }
        elseif ($kn -eq 'DownArrow') { $sel = [Math]::Min($entries.Count - 1, $sel + 1) }
        elseif ($kn -eq 'PageUp') { $sel = [Math]::Max(0, $sel - $rows) }
        elseif ($kn -eq 'PageDown') { $sel = [Math]::Min($entries.Count - 1, $sel + $rows) }
        elseif ($kn -eq 'Home') { $sel = 0 }
        elseif ($kn -eq 'End') { $sel = [Math]::Max(0, $entries.Count - 1) }
        elseif ($kn -eq 'Tab') { $all = -not $all; $sel = 0; $topI = 0; $reload = $true }
        elseif ($kn -eq 'Backspace') {
            if ($dir) {
                $par = [System.IO.Directory]::GetParent($dir)
                $dir = if ($par) { $par.FullName } else { $null }
                $sel = 0; $topI = 0; $reload = $true
            }
        }
        elseif ($kn -eq 'Enter') {
            if ($entries.Count -gt 0) {
                $e = $entries[$sel]
                if ($e.Dir) {
                    $dir = if ($e.Path) { $e.Path } else { $null }
                    $sel = 0; $topI = 0; $reload = $true
                }
                else { $result = $e.Path; break }
            }
        }
        elseif ($kn -eq 'F2') {
            if ($dir) {
                $n = Read-Prompt 'New file name: '
                if ($n) {
                    $n = Normalize-NewName $n
                    if ($n) { $result = [System.IO.Path]::Combine($dir, $n); break }
                }
            }
        }
        elseif ($kn -eq 'F4') {
            $t = Read-Prompt 'Path: ' $(if ($dir) { $dir } else { '' })
            if ($t) {
                $full = Resolve-UserPath $t.Trim().Trim('"')
                if (Test-Path -LiteralPath $full -PathType Container) {
                    $dir = $full; $sel = 0; $topI = 0; $reload = $true
                }
                else { $result = $full; break }
            }
        }
    }
    [Console]::BackgroundColor = 'Black'
    return $result
}

# =====================================================================
#  Find / goto / run / quit
# =====================================================================
function Do-Find([bool]$again) {
    if (-not $again -or -not $script:findText) {
        $t = Read-Prompt 'Find: ' $script:findText
        if ([string]::IsNullOrEmpty($t)) { return }
        $script:findText = $t
    }
    $n = $script:Lines.Count
    for ($i = 0; $i -le $n; $i++) {
        $y = ($script:cy + $i) % $n
        $startAt = if ($i -eq 0) { $script:cx + 1 } else { 0 }
        $line = $script:Lines[$y]
        if ($startAt -gt $line.Length) { continue }
        $idx = $line.IndexOf($script:findText, $startAt, [StringComparison]::OrdinalIgnoreCase)
        if ($idx -ge 0) {
            $script:cy = $y; $script:cx = $idx; $script:wantX = $idx
            Set-Msg "Found '$($script:findText)' (F3 = next)"
            return
        }
    }
    Set-Msg "Not found: $($script:findText)"
}

function Do-Goto {
    $t = Read-Prompt 'Go to line: '
    $n = 0
    if ($t -and [int]::TryParse($t, [ref]$n)) {
        $script:cy = [Math]::Max(0, [Math]::Min($n - 1, $script:Lines.Count - 1))
        $script:cx = 0; $script:wantX = 0
    }
}

function Run-File {
    if ($script:modified -or -not $script:file) {
        if (-not (Save-File)) { return }
    }
    try {
        $dir = [System.IO.Path]::GetDirectoryName($script:file)
        Start-Process -FilePath 'cmd.exe' -ArgumentList ('/k ""' + $script:file + '""') -WorkingDirectory $dir
        Set-Msg 'Running in a new cmd window...'
    }
    catch { Set-Msg "Run failed: $($_.Exception.Message)" 6 }
}

function Quit-Editor {
    if (Confirm-Discard) { $script:running = $false }
}

# =====================================================================
#  Key handling
# =====================================================================
function Handle-Key($k) {
    $kn = $k.Key.ToString()
    $ctrl = ($k.Modifiers -band [ConsoleModifiers]::Control) -ne 0
    $alt = ($k.Modifiers -band [ConsoleModifiers]::Alt) -ne 0
    $shift = ($k.Modifiers -band [ConsoleModifiers]::Shift) -ne 0
    $acV = $script:acVisible
    $edit = $false; $nav = $false; $hide = $false

    if ($ctrl -and -not $alt) {
        switch ($kn) {
            'N' { Do-New; $nav = $true }
            'O' { Do-Open; $nav = $true }
            'S' { [void](Save-File); $nav = $true }
            'Q' { Quit-Editor; $nav = $true }
            'F' { Do-Find $false; $nav = $true }
            'G' { Do-Goto; $nav = $true }
            'Z' { Do-Undo; $hide = $true }
            'Y' { Do-Redo; $hide = $true }
            'K' { Cut-Line; $hide = $true }
            'U' { Paste-Line; $hide = $true }
            'D' { Dup-Line; $hide = $true }
            'Spacebar' { Update-Popup $true; return }
            'LeftArrow' { Move-WordLeft; $nav = $true }
            'RightArrow' { Move-WordRight; $nav = $true }
            'Home' { $script:cy = 0; $script:cx = 0; $script:wantX = 0; $nav = $true }
            'End' {
                $script:cy = $script:Lines.Count - 1
                $script:cx = $script:Lines[$script:cy].Length; $script:wantX = $script:cx; $nav = $true
            }
            default { }
        }
    }
    else {
        switch ($kn) {
            'UpArrow' {
                if ($acV) { $script:acIndex = ($script:acIndex - 1 + $script:acItems.Count) % $script:acItems.Count }
                else { Move-Vert -1; $nav = $true }
            }
            'DownArrow' {
                if ($acV) { $script:acIndex = ($script:acIndex + 1) % $script:acItems.Count }
                else { Move-Vert 1; $nav = $true }
            }
            'LeftArrow' { Move-Left; $nav = $true }
            'RightArrow' { Move-Right; $nav = $true }
            'Home' {
                $l = $script:Lines[$script:cy]
                $ind = $l.Length - $l.TrimStart().Length
                $script:cx = $(if ($script:cx -ne $ind) { $ind } else { 0 })
                $script:wantX = $script:cx; $nav = $true
            }
            'End' { $script:cx = $script:Lines[$script:cy].Length; $script:wantX = $script:cx; $nav = $true }
            'PageUp' { Move-Vert (-([Console]::WindowHeight - 3)); $nav = $true }
            'PageDown' { Move-Vert ([Console]::WindowHeight - 3); $nav = $true }
            'Enter' { if ($acV) { Accept-Completion } else { Insert-Newline; $edit = $true } }
            'Tab' {
                if ($acV) { Accept-Completion }
                elseif ($shift) { Do-Unindent; $hide = $true }
                else { Insert-Tab; $hide = $true }
            }
            'Backspace' { Do-Backspace; $edit = $true }
            'Delete' { Do-Delete; $edit = $true }
            'Escape' { $hide = $true }
            'F2' { [void](Save-File $true); $nav = $true }
            'F3' { Do-Find $true; $nav = $true }
            'F5' { Run-File; $nav = $true }
            default {
                $ch = $k.KeyChar
                if ([int]$ch -ge 32 -and [int]$ch -ne 127) {
                    Push-Undo 'type'
                    Insert-Char $ch
                    $edit = $true
                }
            }
        }
    }

    if ($nav) { $script:lastAction = ''; $script:acVisible = $false }
    if ($hide) { $script:acVisible = $false }
    if ($edit) {
        if ([Console]::KeyAvailable) { $script:acVisible = $false }   # still typing / pasting fast
        else { Update-Popup $false }
    }
}

# =====================================================================
#  Main
# =====================================================================
if ($Path) {
    if (-not (Load-File $Path)) {
        $err = $script:msg
        New-Untitled
        Set-Msg $err 6
    }
}
else { New-Untitled }

$origFg = [Console]::ForegroundColor
$origBg = [Console]::BackgroundColor
$origTitle = $null
try { $origTitle = [Console]::Title } catch { }

try {
    [Console]::TreatControlCAsInput = $true
    Update-Title
    [Console]::BackgroundColor = 'Black'
    [Console]::Clear()

    while ($script:running) {
        if (-not [Console]::KeyAvailable) { Safe-Render }
        while (-not [Console]::KeyAvailable) {
            Start-Sleep -Milliseconds 20
            if ([Console]::WindowWidth -ne $script:lastW -or [Console]::WindowHeight -ne $script:lastH) { Safe-Render }
            if ($script:msg -and [DateTime]::Now -gt $script:msgUntil) { $script:msg = $null; Safe-Render }
        }
        $key = [Console]::ReadKey($true)
        Handle-Key $key
    }
}
finally {
    [Console]::TreatControlCAsInput = $false
    [Console]::CursorVisible = $true
    [Console]::ForegroundColor = $origFg
    [Console]::BackgroundColor = $origBg
    [Console]::Clear()
    if ($origTitle) { try { [Console]::Title = $origTitle } catch { } }
}