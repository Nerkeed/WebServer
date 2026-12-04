#!/bin/bash

# Author: Illia Svyrydenko (Nerkeed)
# Date: November 24, 2026
# Desc: - archives /home directory into a timestamped tar.gz file inside /srv/backups folder
#       - keeps the last 24 backups and deletes older ones     

function backup_homes() {
    # Define directories for backups
    BACKUP_DIR="/srv/backups/" # directory to where backups would be stored
    SOURCE_DIR="/tmp/backups/home" # Temporary, for testing purposes only
    #SOURCE_DIR="/home" # User's actual home directory

    # Extract directory name from SOURCE_DIR (/home becomes home)
    SOURCE_NAME=$(basename "$SOURCE_DIR")
    # Max number of existing backups to keep
    BACKUP_CAP=24

    # Create complete backup filename
    TIMESTAMP=$(date +%Y-%m-%d_%H-%M-%S) # timestamp for the backups
    FILE="$BACKUP_DIR""$SOURCE_NAME""_$TIMESTAMP.tar.gz" #filename of a backup

    
    #Create backups
    mkdir -p "$BACKUP_DIR" # -p specifier removes any complaining if the directory already exists
    tar -czf "$FILE" "$SOURCE_DIR" # 'c' - create; 'z' - zip; 'f' - file; Create a zip file named FILE from SOURCE_DIR


    #Catch errors
    TAR_STATUS=$? # get exit status of tar (0 : ok, 1 : warning (somewhat ok), >=2 : error)
    if [ $TAR_STATUS -gt 1 ]; then # if error
        echo "$TIMESTAMP""---Error involving \"tar\"" # tell timestamp and error message
        echo "Code: $TAR_STATUS" # tell error code
        rm -f "$FILE" # delete incomplete backup file
        exit 1
    fi

    #Remove backup copies older than last 24
    BACKUP_NUM=$(ls "$BACKUP_DIR" | grep -E "\.tar\.gz$" | wc -l) # count how many files of backup extension exist
    ALL_NUM=$(ls "$BACKUP_DIR" | wc -l) # count how many total files exist
    if [ $BACKUP_NUM -gt $BACKUP_CAP ]; then # if number of backups > max allowed number
        (cd "$BACKUP_DIR" && ls -r | grep -E "\.tar\.gz$" | tail -n +$((BACKUP_CAP + 1)) | xargs rm -f) # delete the oldest
    fi
    
    # Check if directory with backups has not only backups
    if [ $ALL_NUM -ne $BACKUP_NUM ]; then # if total number of files > number of backups
        echo "Backup directory has file(s) that might have not been intended to be there:"
        ls "$BACKUP_DIR" | grep -E -v "\.tar\.gz$" # list all files that are not of backup extension
    fi
}

backup_homes