# HashValidator - File Integrity & Timing Tool

A lightweight, native Windows utility designed to calculate SHA-256 hashes for large files while recording precise execution timing.

Designed for users who need **proof of integrity** combined with **performance benchmarking** (start time, end time, and duration down to the millisecond).

[![Watch the Demo](https://img.youtube.com/vi/iHaQsWqKrHg/0.jpg)](https://www.youtube.com/shorts/iHaQsWqKrHg)
> *Click the image above to watch a quick demo.*

## Features

* **SHA-256 Hashing:** Uses native Windows cryptographic libraries.
* **Precise Timing:** Records Start, Finish, and Duration timestamps with millisecond precision (`.fff`).
* **Batch Processing:** Supports single or multiple files with a final summary report.
* **Hybrid Interface:**
  * **GUI:** Opens a native File Explorer picker if no arguments are provided.
  * **CLI:** Accepts command-line arguments for automation.
* **Automated Logging:** Generates timestamped `.txt` logs (`HashValidator_Log_YYYYMMDD_...`).
* **Zero Dependencies:** No installation required. Runs on standard Windows (`cmd` / `PowerShell`).

## Installation

1. Download the repository (or just the `.bat` and `.ps1` files).
2. Keep `Run_HashValidator.bat` and `HashValidator.ps1` in the same folder.

## Usage

### Method 1: Double-Click (GUI)

Simply double-click **`Run_HashValidator.bat`**.

* A file picker will open.
* Select one or more files.
* The script will hash them and display the results in the terminal.

### Method 2: Command Line

You can run the batch file from a terminal to pass arguments or enable logging.

**Basic Syntax:**

```powershell
Run_HashValidator.bat [File Paths] [-L] [-O OutputFolder]
```

**Examples:**

1. **Hash specific files and save a log:**

    ```powershell
    Run_HashValidator.bat "C:\Videos\MyLargeFile.mp4" -L
    ```

2. **Select files via GUI but save log to a specific folder:**

    ```powershell
    Run_HashValidator.bat -L -O "C:\Logs"
    ```

3. **Select files via GUI and browse for a log folder:**

    ```powershell
    Run_HashValidator.bat -L -O SELECT
    ```

---

## Visuals & Output

The tool features a **colour-coded terminal interface** designed for high readability.

* **Yellow:** File names being processed.
* **Green:** The Algorithm used.
* **Cyan:** The duration (easy to spot for benchmarking).
* **Magenta:** Batch Summary headers.

### Output Example

```powershell
Processing: Video_xyz123.mp4
  Algorithm : SHA-256
  Hash      : 77FF03998DCF4C92B6FA83DF739C8A04C92B6FA4811562862868D385D5EA1
  Start     : 2026-02-02 17:10:31.005
  Finish    : 2026-02-02 17:10:31.453
  Duration  : 00:00:00.448

==================================================================
 BATCH SUMMARY
==================================================================
  Total Files Processed : 5
  Total Hashing Time    : 00:00:12.450
```

---

## Built-in Help

You can access the quick-reference guide directly from the terminal by using the `-h` flag.

```powershell
Run_HashValidator.bat -h
```

**Console Output:**

```powershell
---------------------------------------------------------------
 FILE HASH VALIDATOR - HELP
---------------------------------------------------------------
 Usage:
   Run_HashValidator.bat [Files] [Path] [-L] [-O <path>]

 Parameters:
   [Files]      : File name(s) to hash.
   [Path]       : Folder path containing the files.
   -L (or -Log) : Create a timestamped log file.
   -O <path>    : Output folder for log. Use '-O SELECT' to browse.

---------------------------------------------------------------
```

## Requirements

* Windows 10 / 11 (or Windows 7 with PowerShell 5.1+)
* No Admin rights required.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
