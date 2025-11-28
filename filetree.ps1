#!/usr/bin/env pwsh

<#
.SYNOPSIS
    Generates a visual tree structure of the current directory.
.DESCRIPTION
    Creates a formatted file tree output showing the directory structure
    with proper indentation and tree characters. Automatically excludes
    common library folders like node_modules, .git, vendor, etc.
.PARAMETER Path
    The path to generate the tree for. Defaults to current directory.
.PARAMETER MaxDepth
    Maximum depth to traverse. Defaults to unlimited.
.PARAMETER IncludeHidden
    Include hidden files and directories.
.PARAMETER NoIgnore
    Show all directories including normally ignored ones (node_modules, .git, etc.).
.PARAMETER UseGitignore
    Also respect .gitignore patterns found in the directory tree.
.EXAMPLE
    filetree
    filetree -MaxDepth 3
    filetree -IncludeHidden
    filetree -NoIgnore
    filetree -UseGitignore
#>

param(
    [string]$Path = ".",
    [int]$MaxDepth = -1,
    [switch]$IncludeHidden,
    [switch]$NoIgnore,
    [switch]$UseGitignore
)

# Default directories to ignore (common library/build folders)
$defaultIgnore = @(
    'node_modules',
    '.git',
    '.svn',
    '.hg',
    'vendor',
    'bower_components',
    '__pycache__',
    '.pytest_cache',
    '.venv',
    'venv',
    'env',
    'target',
    'build',
    'dist',
    '.gradle',
    '.idea',
    '.vscode',
    '.settings',
    '.launch',
    'bin',
    'obj',
    'lib',
    'packages',
    '.next',
    '.nuxt',
    'coverage',
    '.cache'
)

function Read-GitignorePatterns {
    param([string]$RootPath)
    
    $gitignorePath = Join-Path $RootPath ".gitignore"
    $patterns = @()
    
    if (Test-Path $gitignorePath) {
        $lines = Get-Content $gitignorePath -ErrorAction SilentlyContinue
        foreach ($line in $lines) {
            $line = $line.Trim()
            # Skip comments and empty lines
            if ($line -and -not $line.StartsWith('#')) {
                # Simple pattern matching - just directory names for now
                $pattern = $line.TrimEnd('/')
                if ($pattern -and -not $pattern.Contains('*') -and -not $pattern.Contains('/')) {
                    $patterns += $pattern
                }
            }
        }
    }
    
    return $patterns
}

function Get-FileTree {
    param(
        [string]$Path,
        [string]$Prefix = "",
        [int]$CurrentDepth = 0,
        [int]$MaxDepth = -1,
        [bool]$IsLast = $true,
        [bool]$IncludeHidden = $false,
        [array]$IgnoreList = @()
    )

    # Check depth limit
    if ($MaxDepth -ge 0 -and $CurrentDepth -gt $MaxDepth) {
        return
    }

    $item = Get-Item -Path $Path -Force

    # Determine the tree characters
    if ($CurrentDepth -eq 0) {
        $connector = [char]0x2514 + [char]0x2500 + [char]0x2500 + " "
        $newPrefix = "    "
    }
    else {
        if ($IsLast) {
            $connector = [char]0x2514 + [char]0x2500 + [char]0x2500 + " "
        }
        else {
            $connector = [char]0x251C + [char]0x2500 + [char]0x2500 + " "
        }
        if ($IsLast) {
            $newPrefix = $Prefix + "    "
        }
        else {
            $newPrefix = $Prefix + [char]0x2502 + "   "
        }
    }

    # Display current item
    $displayName = $item.Name
    if ($item.PSIsContainer) {
        $displayName += "/"
    }
    
    if ($CurrentDepth -eq 0) {
        Write-Host "$connector$displayName"
    }
    else {
        Write-Host "$Prefix$connector$displayName"
    }

    # Process directory contents
    if ($item.PSIsContainer) {
        try {
            $children = Get-ChildItem -Path $Path -Force:$IncludeHidden -ErrorAction Stop | 
            Where-Object { 
                # Filter hidden files if needed
                if (-not $IncludeHidden -and $_.Attributes.HasFlag([System.IO.FileAttributes]::Hidden)) {
                    return $false
                }
                # Filter ignored directories
                if ($_.PSIsContainer -and $IgnoreList -contains $_.Name) {
                    return $false
                }
                return $true
            } |
            Sort-Object { -not $_.PSIsContainer }, Name

            $childCount = $children.Count
            for ($i = 0; $i -lt $childCount; $i++) {
                $child = $children[$i]
                $isLastChild = ($i -eq $childCount - 1)
                
                Get-FileTree -Path $child.FullName `
                    -Prefix $newPrefix `
                    -CurrentDepth ($CurrentDepth + 1) `
                    -MaxDepth $MaxDepth `
                    -IsLast $isLastChild `
                    -IncludeHidden $IncludeHidden `
                    -IgnoreList $IgnoreList
            }
        }
        catch {
            # Silently skip directories we can't access
        }
    }
}

# Resolve the path
$resolvedPath = Resolve-Path -Path $Path -ErrorAction SilentlyContinue
if (-not $resolvedPath) {
    Write-Error "Path not found: $Path"
    exit 1
}

# Determine which directories to ignore
$ignoreList = if ($NoIgnore) { @() } else { $defaultIgnore }

# Add gitignore patterns if requested
if ($UseGitignore -and -not $NoIgnore) {
    $gitignorePatterns = Read-GitignorePatterns -RootPath $resolvedPath
    $ignoreList = $ignoreList + $gitignorePatterns | Select-Object -Unique
}

# Generate the tree
Get-FileTree -Path $resolvedPath -MaxDepth $MaxDepth -IncludeHidden $IncludeHidden -IgnoreList $ignoreList
