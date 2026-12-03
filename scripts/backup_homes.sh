#!/bin/bash

# Author: Illia Svyrydenko (Nerkeed)
# Date: November 24, 2026
# Desc: - archives /home directory into a timestamped tar.gz file inside /srv/backups folder
#       - keeps the last 24 backups and deletes older ones     

function backup_homes() {
    BACKUP_DIR="/srv/backups/" # directory to backups
    #SOURCE_DIR="/tmp/backups/home" # exists for testing purposes only
    SOURCE_DIR="/home" # user's home directory
    SOURCE_NAME=$(basename "$SOURCE_DIR") #extracts the last part from the SOURCE_DIR after the last slash (excludes trailing ones)
    BACKUP_CAP=24 # max number of existing backups at once
    TIMESTAMP=$(date +%Y-%m-%d_%H-%M-%S) # timestamp for the backups
    FILE="$BACKUP_DIR""$SOURCE_NAME""_$TIMESTAMP.tar.gz" #filename of a backup

    

    #Create backups
    mkdir -p "$BACKUP_DIR" # -p specifier removes any complaining if the directory already exists
    tar -czf "$FILE" "$SOURCE_DIR" # 'c' - create; 'z' - zip; 'f' - file; Create a zip file named FILE from SOURCE_DIR

    #Catch errors
    #ALARM ADD COMMENTS HERE ------------------------------------------------------------------------
    TAR_STATUS=$?
    if [ $TAR_STATUS -gt 1 ]; then
        echo "$TIMESTAMP""---Error involving \"tar\""
        echo "Code: $TAR_STATUS"
        rm -f "$FILE"
        exit 1
    fi

    #Remove backup copies older than last 24
    BACKUP_NUM=$(ls "$BACKUP_DIR" | egrep "\.tar\.gz$" | wc -l)
    ALL_NUM=$(ls "$BACKUP_DIR" | wc -l)
    if [ $BACKUP_NUM -gt $BACKUP_CAP ]; then
        (cd "$BACKUP_DIR" && ls -r | grep -E "\.tar\.gz$" | tail -n +$((BACKUP_CAP + 1)) | xargs rm -f)
    fi
    
    if [ $ALL_NUM -ne $BACKUP_NUM ]; then
        echo "Backup directory has file(s) that might have not been intended to be there:"
        ls "$BACKUP_DIR" | grep -E -v "\.tar\.gz$"
    fi
}

backup_homes
