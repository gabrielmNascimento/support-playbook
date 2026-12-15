#!/bin/sh
# Open the Day 1 database with headers and column mode
cd "$(dirname "$0")"
exec sqlite3 -header -column dia1.db
