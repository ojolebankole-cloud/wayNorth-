#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

if ! command -v git >/dev/null 2>&1; then
  pkg install git -y
fi

if [ ! -f pubspec.yaml ] || [ ! -d lib ]; then
  echo "Run this script from the WAYNORTH_Home_Experience_Flutter project root."
  exit 1
fi

if [ ! -d .git ]; then
  git init
fi

git add .
if ! git diff --cached --quiet; then
  git commit -m "Initial WAY/NORTH Flutter app and CI builds"
else
  echo "No staged changes to commit."
fi

git branch -M main
printf '\nProject is prepared locally. Create an empty private GitHub repo, then run:\n'
printf 'git remote add origin https://github.com/YOUR_GITHUB_USERNAME/WAYNORTH.git\n'
printf 'git push -u origin main\n'
