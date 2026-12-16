#!/usr/bin/env bash
# Starts the two desktop widgets. Safe to run again to restart them.

pkill -u "$(id -u)" -x conky 2>/dev/null || true
sleep 0.5

conky -d -c ~/nathan_dotfiles/config/conky/summary-bar.conf
conky -d -c ~/nathan_dotfiles/config/conky/cal.conf
