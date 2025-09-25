#!/usr/bin/env bash

# System aliases with docstrings

# DOCSTRING: List files with long format and colors
alias ll='ls -la --color=auto'

# DOCSTRING: List files with human-readable sizes
alias lh='ls -lah --color=auto'

# DOCSTRING: List only directories
alias ld='ls -d */ --color=auto'

# DOCSTRING: Clear terminal screen
alias c='clear'

# DOCSTRING: Show disk usage in human-readable format
alias du='du -h'

# DOCSTRING: Show disk free space
alias df='df -h'

# DOCSTRING: Show running processes
alias ps='ps aux'

# DOCSTRING: Grep with color
alias grep='grep --color=auto'

# DOCSTRING: rm + folder removeal
alias rm='rm -rf'

# DOCSTRING: Create parent directories as needed
alias mkdir='mkdir -p'

# DOCSTRING: Go back one directory
alias ..='cd ..'

# DOCSTRING: Go back two directories
alias ...='cd ../..'

# DOCSTRING: Go back three directories
alias ....='cd ../../..'