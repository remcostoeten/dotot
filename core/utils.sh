#!/usr/bin/env bash

# Color functions for terminal output
red() {
    echo -e "\033[31m$*\033[0m"
}

green() {
    echo -e "\033[32m$*\033[0m"
}

yellow() {
    echo -e "\033[33m$*\033[0m"
}

blue() {
    echo -e "\033[34m$*\033[0m"
}

cyan() {
    echo -e "\033[36m$*\033[0m"
}

bold() {
    echo -e "\033[1m$*\033[0m"
}

# Logging functions
log_info() {
    echo "$(blue "[INFO]") $*"
}

log_warn() {
    echo "$(yellow "[WARN]") $*"
}

log_error() {
    echo "$(red "[ERROR]") $*"
}

log_success() {
    echo "$(green "[SUCCESS]") $*"
}