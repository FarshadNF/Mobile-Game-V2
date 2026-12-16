@echo off
rem One-step sync: save everything, get the other machine's work, send yours.
git add -A
git commit -m "sync %COMPUTERNAME% %DATE% %TIME%"
git pull --rebase
git push
git log --oneline -3
