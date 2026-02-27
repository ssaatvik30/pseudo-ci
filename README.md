# Pseudo CI

This is a lightweight, local Bash script that simulates a Continuous Integration/Continuous Deployment (CI/CD) pipeline for Python projects. It functions by actively polling a Git repository for new commits, pulling changes, running basic Python checks, and committing a success status back to the repository.



## Features

* **Automated Polling:** Checks the remote repository for changes every 60 seconds.
* **Infinite Loop Prevention:** Detects `[skip ci]` in commit messages to avoid triggering pipelines on its own automated commits.
* **Build Stage (Syntax Check):** Validates Python code syntax across the repository using `compileall`.
* **Test Stage:** Automatically discovers and runs Python unit tests using `unittest`.
* **Automated Reporting:** On success, creates a `.ci_status` file, commits it, and pushes it back to the remote repository.

## Prerequisites

To run this script effectively, your environment must meet the following conditions:
* **OS:** Linux, macOS, or WSL (Windows Subsystem for Linux).
* **Git:** Installed and configured. You must have write access to the remote repository.
* **Authentication:** SSH keys or cached credentials must be set up so the script can `fetch`, `pull`, and `push` without prompting for a password.
* **Python 3:** Installed and accessible via the `python3` command.
* **Project Structure:** Your tests must be written using the standard `unittest` library and named following the `test_*.py` pattern.

## Usage

1. Save the script to a file, for example, `pseudo_ci.sh`.
2. Make the script executable:
   ```bash
   chmod +x pseudo_ci.sh
   ```
3. Run the script (if no path defaults to current directory):
   ```bash
   ./pseudo_ci.sh /path/to/your/python/repo
   ```
