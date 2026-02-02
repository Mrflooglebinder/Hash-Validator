<#
.SYNOPSIS
    Calculates SHA-256 hash of files with execution timing (ms) and logging.

.DESCRIPTION
    Verifies file integrity using SHA-256. Records Start/End (w/ ms) and Duration.
    Includes summary for multiple files. Forces GUI dialogs to centre foreground.

.PARAMETER Files
    List of file names to hash.

.PARAMETER Path
    The directory to look in. If omitted, defaults to current directory.

.PARAMETER Log
    Switch to enable logging to a text file.

.PARAMETER LogFolder
    Directory to save the log file. If set to "SELECT", a folder picker opens.

.EXAMPLE
    .\HashValidator.ps1 -Files "video.mp4" -Log

.NOTES
    Copyright (c) 2026 MrFlooglebinder
    Licensed under the MIT License.
    Source: https://github.com/MrFlooglebinder/Hash-Validator
#>

[CmdletBinding()]
param (
    [Parameter(Position=0)]
    [string[]]$Files,

    [Parameter(Position=1)]
    [string]$Path = $PWD,

    [Alias("L")]
    [switch]$Log,

    [Alias("O")]
    [string]$LogFolder,

    [Alias("h")]
    [switch]$Help
)

# Load Windows Forms for GUI Dialogs
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# --- 1. Help Menu ---
if ($Help) {
    Write-Host "---------------------------------------------------------------" -ForegroundColor Cyan
    Write-Host " FILE HASH VALIDATOR - HELP" -ForegroundColor White
    Write-Host "---------------------------------------------------------------" -ForegroundColor Cyan
    Write-Host " Usage:"
    Write-Host "   Run_HashValidator.bat [Files] [Path] [-L] [-O <path>]"
    Write-Host ""
    Write-Host " Parameters:"
    Write-Host "   [Files]      : File name(s) to hash."
    Write-Host "   [Path]       : Folder path containing the files."
    Write-Host "   -L (or -Log) : Create a timestamped log file."
    Write-Host "   -O <path>    : Output folder for log. Use '-O SELECT' to browse."
    Write-Host ""
    Write-Host " Examples:"
    Write-Host "   1. Double-click .bat file -> Opens File Selector."
    Write-Host "   2. Command: script.ps1 myvideo.mp4 -L"
    Write-Host "   3. Command: script.ps1 -L -O SELECT"
    Write-Host "---------------------------------------------------------------"
    exit
}

# --- GUI HELPER: Force Dialog to centre foreground ---
function Get-GuiParent {
    $Form = New-Object System.Windows.Forms.Form
    $Form.StartPosition = "CenterScreen"
    $Form.Size = New-Object System.Drawing.Size(800, 600) 
    $Form.FormBorderStyle = "None"
    $Form.TopMost = $true
    $Form.TopLevel = $true
    $Form.ShowInTaskbar = $false
    $Form.Opacity = 0 # Invisible
    $Form.Show()
    $Form.Activate()
    [System.Windows.Forms.Application]::DoEvents()
    return $Form
}

# --- 2. Input Handling Logic ---

# Resolve full path of the working directory
if (Test-Path $Path) {
    Set-Location $Path
} else {
    Write-Warning "Provided path '$Path' does not exist. Using current directory."
}

$FilesToProcess = @()

# Scenario: No files provided -> Open GUI Picker
if ($null -eq $Files -or $Files.Count -eq 0) {
    Write-Host "No files specified. Opening File Explorer..." -ForegroundColor Cyan
    $OpenFileDialog = New-Object System.Windows.Forms.OpenFileDialog
    $OpenFileDialog.InitialDirectory = $PWD
    $OpenFileDialog.Multiselect = $true
    $OpenFileDialog.Title = "Select File(s) to Hash"
    
    # Create invisible parent to force dialog to centre foreground
    $Parent = Get-GuiParent
    $Result = $OpenFileDialog.ShowDialog($Parent)
    $Parent.Close()

    if ($Result -eq [System.Windows.Forms.DialogResult]::OK) {
        $FilesToProcess = $OpenFileDialog.FileNames
    } else {
        Write-Warning "No files selected. Exiting."
        exit
    }
} 
# Scenario: Files provided -> Validate existence
else {
    foreach ($f in $Files) {
        if (Test-Path $f) {
            $FilesToProcess += (Get-Item $f).FullName
        } else {
            # File missing: Ask user via GUI
            $Parent = Get-GuiParent
            $MsgResult = [System.Windows.Forms.MessageBox]::Show(
                $Parent,
                "File '$f' was not found in '$PWD'.`n`nDo you want to browse for it manually?",
                "File Not Found",
                [System.Windows.Forms.MessageBoxButtons]::YesNo,
                [System.Windows.Forms.MessageBoxIcon]::Warning
            )
            $Parent.Close()

            if ($MsgResult -eq 'Yes') {
                $OpenFileDialog = New-Object System.Windows.Forms.OpenFileDialog
                $OpenFileDialog.Title = "Find '$f'"
                
                $Parent = Get-GuiParent
                $Result = $OpenFileDialog.ShowDialog($Parent)
                $Parent.Close()

                if ($Result -eq [System.Windows.Forms.DialogResult]::OK) {
                    $FilesToProcess += $OpenFileDialog.FileName
                }
            } else {
                Write-Warning "Skipping '$f'."
            }
        }
    }
}

if ($FilesToProcess.Count -eq 0) {
    Write-Error "No valid files to process."
    exit
}

# --- 3. Log Folder Logic ---
$FinalLogDir = $PWD
if ($Log) {
    if (-not [string]::IsNullOrWhiteSpace($LogFolder)) {
        if ($LogFolder -eq "SELECT") {
            # Open Folder Browser
            $FolderBrowser = New-Object System.Windows.Forms.FolderBrowserDialog
            $FolderBrowser.Description = "Select Folder for Log Files"
            $FolderBrowser.ShowNewFolderButton = $true
            $Parent = Get-GuiParent
            $Result = $FolderBrowser.ShowDialog($Parent)
            $Parent.Close()

            if ($Result -eq [System.Windows.Forms.DialogResult]::OK) {
                $FinalLogDir = $FolderBrowser.SelectedPath
            }
        } elseif (Test-Path $LogFolder) {
            $FinalLogDir = $LogFolder
        } else {
            Write-Warning "Log path '$LogFolder' invalid. Defaulting to current dir."
        }
    }
}

# --- 4. Processing Loop ---

# Prepare Log Content Buffer
$LogContent = @()
$LogContent += "=================================================================="
$LogContent += " FILE INTEGRITY REPORT"
$LogContent += " Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff')"
$LogContent += " System: $env:COMPUTERNAME | User: $env:USERNAME"
$LogContent += "=================================================================="
$LogContent += ""

# Initialize Summary Counters
$TotalDuration = [TimeSpan]::Zero
$ProcessedCount = 0

foreach ($FilePath in $FilesToProcess) {
    $FileName = [System.IO.Path]::GetFileName($FilePath)
    
    Write-Host "`nProcessing: " -NoNewline
    Write-Host $FileName -ForegroundColor Yellow
    
    # Capture Start Time
    $StartTime = Get-Date
    
    # --- HASHING OPERATION ---
    try {
        $HashObj = Get-FileHash -Path $FilePath -Algorithm SHA256 -ErrorAction Stop
        $HashValue = $HashObj.Hash
    } catch {
        Write-Error "Failed to hash $FileName. Reason: $_"
        continue
    }
    
    # Capture End Time & Duration
    $EndTime = Get-Date
    $Duration = $EndTime - $StartTime
    
    # Add to totals
    $TotalDuration += $Duration
    $ProcessedCount++
    
    # Format Strings (Now with Milliseconds .fff)
    $DurationStr = "{0:hh\:mm\:ss\.fff}" -f $Duration
    $StartStr    = $StartTime.ToString("yyyy-MM-dd HH:mm:ss.fff")
    $EndStr      = $EndTime.ToString("yyyy-MM-dd HH:mm:ss.fff")

    # --- Output to Terminal ---
    Write-Host "  Algorithm : " -NoNewline; Write-Host "SHA-256" -ForegroundColor Green
    Write-Host "  Hash      : " -NoNewline; Write-Host $HashValue -ForegroundColor White
    Write-Host "  Start     : " -NoNewline; Write-Host $StartStr -ForegroundColor Gray
    Write-Host "  Finish    : " -NoNewline; Write-Host $EndStr -ForegroundColor Gray
    Write-Host "  Duration  : " -NoNewline; Write-Host $DurationStr -ForegroundColor Cyan
    
    # --- Add to Log Buffer ---
    $LogContent += "File Name : $FileName"
    $LogContent += "Full Path : $FilePath"
    $LogContent += "Algorithm : SHA-256"
    $LogContent += "Hash Value: $HashValue"
    $LogContent += "Start Time: $StartStr"
    $LogContent += "End Time  : $EndStr"
    $LogContent += "Duration  : $DurationStr"
    $LogContent += "------------------------------------------------------------------"
}

# --- 5. Summary Section (Only if multiple files) ---
if ($ProcessedCount -gt 1) {
    $TotalDurationStr = "{0:hh\:mm\:ss\.fff}" -f $TotalDuration
    
    # Terminal Output
    Write-Host "`n==================================================================" -ForegroundColor Magenta
    Write-Host " BATCH SUMMARY" -ForegroundColor White
    Write-Host "==================================================================" -ForegroundColor Magenta
    Write-Host "  Total Files Processed : $ProcessedCount"
    Write-Host "  Total Hashing Time    : $TotalDurationStr"
    
    # Log Output
    $LogContent += ""
    $LogContent += "BATCH SUMMARY"
    $LogContent += "Total Files Processed : $ProcessedCount"
    $LogContent += "Total Hashing Time    : $TotalDurationStr"
    $LogContent += "=================================================================="
}

# --- 6. Write Log File ---
if ($Log) {
    $Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $LogFileName = "HashValidator_Log_$Timestamp.txt"
    $FullLogPath = Join-Path -Path $FinalLogDir -ChildPath $LogFileName
    
    try {
        $LogContent | Out-File -FilePath $FullLogPath -Encoding UTF8 -Force
        Write-Host "`n[SUCCESS] Log file created at:" -ForegroundColor Green
        Write-Host "$FullLogPath" -ForegroundColor White
    } catch {
        Write-Error "Failed to write log file. $_"
    }
}