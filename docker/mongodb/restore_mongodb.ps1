$CONTAINER_NAME = "mongodb"
$MONGO_USER = "admin"
$MONGO_PASS = "123456"
$AUTH_DB = "admin"

$ZIP_FILE = "C:\mongodb_backup\mongodb_backup_20260607_143000.zip"
$RESTORE_DIR = "C:\mongodb_backup\restore_tmp"

if (Test-Path $RESTORE_DIR) {
    Remove-Item -Recurse -Force $RESTORE_DIR
}

Expand-Archive -Path $ZIP_FILE -DestinationPath $RESTORE_DIR

$FOLDER = Get-ChildItem $RESTORE_DIR | Select-Object -First 1

docker cp $FOLDER.FullName "${CONTAINER_NAME}:/tmp/restore_data"

docker exec $CONTAINER_NAME mongorestore `
  --username $MONGO_USER `
  --password $MONGO_PASS `
  --authenticationDatabase $AUTH_DB `
  --drop `
  /tmp/restore_data

docker exec $CONTAINER_NAME rm -rf /tmp/restore_data

Write-Host "Restore completed."