# Stow Logging Configuration

## Overview

The stow script has been configured to log all operations to `~/.config/dot_files/.logs/stow.log`. This provides a comprehensive audit trail of all package installations, removals, and management operations.

## Log Location

- **Development**: `~/.config/dot_files/.logs/stow.log`
- **Final**: `~/.config/dotfiles/.logs/stow.log` (after migration)

## Features

### Automatic Log Directory Creation
The script automatically creates the `.logs` directory if it doesn't exist.

### Comprehensive Logging
All operations are logged with timestamps and color-coded output:
- **INFO**: General information messages
- **SUCCESS**: Successful operations 
- **WARNING**: Warning messages
- **ERROR**: Error messages

### Log Management Functions

When using the zsh package, you get access to these convenience functions:

```bash
# View live log updates (follow mode)
stow-log

# View complete log file with pagination
stow-log-view  

# Clear the log file
stow-log-clear

# Use the dotfiles stow script from anywhere
stow-df [command] [packages...]
```

## Usage Examples

```bash
# Install packages and see logging in action
./stow install wezterm ghostty

# View recent log entries
tail -20 .logs/stow.log

# Follow live logging during operations
stow-log &
./stow install zsh
```

## Log Format

Each log entry includes:
- Timestamp (YYYY-MM-DD HH:MM:SS)
- Operation type (INFO/SUCCESS/WARNING/ERROR)
- Detailed message
- Actual stow command output when applicable

## Log Rotation

The log file will accumulate over time. Consider periodic cleanup or implement log rotation if the file becomes very large.

## Integration with Final Setup

When the dotfiles are moved to `~/.config/dotfiles`, the logging will continue to work automatically as the paths are relative to the script location.