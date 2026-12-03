# limit-buddy

limit-buddy is a small desk screen that shows how full your Claude Code and Codex usage limits are, tells you which one to use next, and lights up when Claude Code is waiting on you.

This repo holds the installers and the downloadable programs. Pick your computer below, paste one line into a terminal, and follow along. Setup walks you through everything.

## Windows

Open PowerShell and paste:

```
irm https://github.com/bsitkoff/limit-buddy-install/releases/latest/download/install.ps1 | iex
```

No admin rights needed.

## Mac

Open Terminal and paste:

```
curl -fsSL https://github.com/bsitkoff/limit-buddy-install/releases/latest/download/install.sh | sh
```

## What setup does

Setup shows you every change before it makes it, and asks first. Nothing happens until you say yes. It copies limit-buddy into a folder just for your user (nothing is installed system-wide), and (if you agree) adds small hooks to Claude Code's settings so the screen can see your limits. Your existing Claude Code status line keeps looking exactly the same, and Claude Code's normal permission prompts are never changed or delayed.

The installer checks the download against a published SHA-256 checksum before it runs anything.

## Handy commands

limit-buddy isn't added to your PATH (setup never changes system settings), so use the full path. Setup also prints these when it finishes. Running the install line again re-runs setup any time.

Windows (PowerShell):

```
& "$env:APPDATA\limit-buddy\bin\limit-buddy.exe" doctor
& "$env:APPDATA\limit-buddy\bin\limit-buddy.exe" uninstall
& "$env:APPDATA\limit-buddy\bin\limit-buddy.exe" status
```

Mac (Terminal):

```
"$HOME/Library/Application Support/limit-buddy/bin/limit-buddy" doctor
"$HOME/Library/Application Support/limit-buddy/bin/limit-buddy" uninstall
"$HOME/Library/Application Support/limit-buddy/bin/limit-buddy" status
```

doctor checks that everything is working and says what to fix. uninstall undoes setup and restores your Claude Code settings exactly. status shows what would be sent to the screen right now.

## Privacy

No logins, passwords, or tokens ever leave your computer. limit-buddy only reads the usage numbers Claude Code already provides and Codex's local logs (read only), and sends the numbers to the screen on your own network.
