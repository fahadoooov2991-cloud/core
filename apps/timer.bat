@echo off
mode con: cols=46 lines=10
set /a timerleft=%~1



:countdown
powershell -NoProfile -Command "Add-Type -AssemblyName System.Windows.Forms; $f=New-Object Windows.Forms.Form; $f.Text='Timer'; $f.Width=300; $f.Height=150; $l=New-Object Windows.Forms.Label; $l.Dock='Fill'; $l.TextAlign='MiddleCenter'; $l.Font=New-Object System.Drawing.Font('Arial',24); $f.Controls.Add($l); $script:n=%timerleft%; $l.Text='30'; $t=New-Object Windows.Forms.Timer; $t.Interval=1000; $t.Add_Tick({$script:n--; $l.Text=[string]$script:n; if($script:n -le 0){$t.Stop(); $l.Text='Time is up!'}}); $t.Start(); [void]$f.ShowDialog(); $t.Dispose()"
exit


rem you cant open this without core.bat command timer