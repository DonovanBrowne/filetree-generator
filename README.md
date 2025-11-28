# Filetree Generator

A PowerShell script to generate beautiful file tree visualizations from any directory.

## Features

- 🌳 Clean, visual tree structure output
- 📁 Sorts directories before files
- 🎯 Optional depth limiting
- 👁️ Hidden file support
- 🚫 **Automatically excludes common library folders** (node_modules, .git, vendor, etc.)
- 🚀 Run from anywhere via PATH

## Installation

### Quick Install (Recommended)

Run this command in PowerShell to download and install automatically:

```powershell
iex (irm https://raw.githubusercontent.com/DonovanBrowne/filetree-generator/main/web-install.ps1)
```

### Manual Installation

If you prefer to download the files yourself:

1. **Clone or download** this repository to a permanent location on your computer.

2. Open your PowerShell profile:
   ```powershell
   notepad $PROFILE
   ```
   
   If the file doesn't exist, create it:
   ```powershell
   New-Item -Path $PROFILE -Type File -Force
   notepad $PROFILE
   ```

3. Add this line to your profile (update the path to where you saved the script):
   ```powershell
   Set-Alias -Name filetree -Value "C:\Path\To\filetree.ps1"
   ```

4. Reload your profile:
   ```powershell
   . $PROFILE
   ```

### Alternative: Add Directory to System PATH

1. Press `Win + X` and select "System"
2. Click "Advanced system settings"
3. Click "Environment Variables"
4. Under "User variables", select "Path" and click "Edit"
5. Click "New" and add the directory where you saved `filetree.ps1`
6. Click "OK" to save
7. Restart your terminal

## Usage

### Basic Usage
```powershell
# Generate tree for current directory
filetree

# Generate tree for specific path
filetree -Path "C:\Projects\MyApp"
```

### Advanced Options
```powershell
# Limit depth to 3 levels
filetree -MaxDepth 3

# Include hidden files and folders
filetree -IncludeHidden

# Show ALL directories (including node_modules, .git, etc.)
filetree -NoIgnore

# Also respect .gitignore patterns in the directory
filetree -UseGitignore

# Combine options
filetree -MaxDepth 2 -UseGitignore
```

### Automatically Excluded Directories

`filetree` uses a **smart filtering system** to keep output clean and relevant:

#### Default Ignore List (Always Active)

Common library and build folders are automatically excluded:

- **Node.js**: `node_modules`, `bower_components`, `.next`, `.nuxt`
- **Version Control**: `.git`, `.svn`, `.hg`
- **Python**: `__pycache__`, `.pytest_cache`, `.venv`, `venv`, `env`
- **Java/Gradle**: `target`, `.gradle`, `bin`, `obj`, `lib`
- **Build/Cache**: `build`, `dist`, `coverage`, `.cache`
- **IDEs**: `.idea`, `.vscode`, `.settings`, `.launch`
- **Package Managers**: `vendor`, `packages`

#### Optional .gitignore Support

Use `-UseGitignore` to also respect patterns from your project's `.gitignore` file. This combines the default list with project-specific ignore patterns for maximum relevance.

**Tip**: For the cleanest output on projects with `.gitignore`, use:
```powershell
filetree -UseGitignore -MaxDepth 3
```

Use `-NoIgnore` to disable all filtering and show everything.

## Example Output

```
└── project/
    ├── src/
    │   ├── components/
    │   └── pages/
    │       └── index.js
    └── package.json
```

## Requirements

- Windows PowerShell 5.1 or later
- PowerShell Core 7+ (recommended)

## License

MIT
