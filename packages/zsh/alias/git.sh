#!/usr/bin/env bash

# Git aliases with docstrings

# DOCSTRING: Show git status
alias gs='git status'

# DOCSTRING: Add all changes to staging
alias add='git add .'

# DOCSTRING: Commit with message
alias gc='git commit -m'

# DOCSTRING: Push to origin
alias push='git push origin'

# DOCSTRING: Pull from origin
alias pull='git pull origin'

# DOCSTRING: Show git log with graph
alias log='git log --oneline --graph --decorate'

# DOCSTRING: Show git branches
alias branch='git branch'

# DOCSTRING: Checkout branch
alias checkout='git checkout'

# DOCSTRING: Create and checkout new branch
alias newbranch='git checkout -b'

# DOCSTRING: Git alias
alias g='git'