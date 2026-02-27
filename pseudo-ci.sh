#!/bin/bash

REPO_DIR="${1:-.}" # Use the first argument as the directory, default to current directory
BRANCH="master"
POLL_INTERVAL=60 # Delay (seconds) between checks

build() {
	echo ">> Starting Build Stage (Syntax Check)..."
	python3 -m compileall -q .
	if [ $? -eq 0 ];
	then
		echo "Syntax Check Passed."
		return 0
	else
		echo "Syntax Check Failed."
		return 1
	fi
}

tests() {
	echo ">> Starting Test Stage (unittest)..."
	python3 -m unittest discover -s . -p "test_*.py"
	if [ $? -eq 0 ];
	then
		echo "All tests passed."
		return 0
	else
		echo "Tests Failed."
		return 1
	fi
}

cd "$REPO_DIR" || { echo "Error: Repository directory $REPO_DIR not found."; exit 1; }

echo "Initialization Complete. Monitoring '$BRANCH' in $(pwd)"
echo "Polling every $POLL_INTERVAL seconds..."

while true;
do
	git fetch origin "$BRANCH" >/dev/null 2>&1
	LOCAL=$(git rev-parse HEAD)
	REMOTE=$(git rev-parse "origin/$BRANCH")
	if [ "$LOCAL" != "$REMOTE" ];
	then
		LAST_COMMIT_MESSAGE=$(git log -1 "origin/$BRANCH" --pretty=%B)
		if [[ "$LAST_COMMIT_MESSAGE" == *"[skip ci]"* ]];
		then
			echo "[$(date +'%H:%M:%S')] Syncing automated commit. Pipeline skipped."
			git pull origin "$BRANCH" >/dev/null 2>&1
			sleep "$POLL_INTERVAL"
			continue
		fi
		echo "********************"
		echo "[$(date +'%Y-%m-%d %H:%M:%S')] Changes detected. Pipeline triggered."
		git pull origin "$BRANCH"
		if build;
		then
			echo "SUCCESS Build Stage Complete."
			if tests;
			then
				echo "SUCCESS Test Stage Complete."
				echo "Successful Pipeline Run: $(date)" > .ci_status
				git add .ci_status
				git commit -m "Automated CI: Build and Tests Passed [skip ci]"
				if git push origin "$BRANCH";
				then
					echo "SUCCESS Status pushed to repository."
				else
					echo "ERROR Failed to push."
				fi
			else
				echo "FAILED. Tests failed, pipeline stopped. Not pushed."
			fi
		else
			echo "FAILED, Build failed, pipeline stopped. Not pushed."
		fi
		echo "Waiting for next cycle..."
		echo "********************"
	fi
	sleep "$POLL_INTERVAL"
done































