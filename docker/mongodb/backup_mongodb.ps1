$CONTAINER_NAME = "mongodb"
$MONGO_USER = "admin"
$MONGO_PASS = "123456"
$AUTH_DB = "admin"
$BACKUP_DIR = "D:\MyWork\docker\mongodb\backup"
$DATE = Get-Date -Format "yyyyMMdd_HHmmss"
$BACKUP_NAME = "mongodb_backup_$DATE"
$BACKUP_PATH = "$BACKUP_DIR\$BACKUP_NAME"

if (!(Test-Path $BACKUP_DIR)) {
    New-Item -ItemType Directory -Path $BACKUP_DIR
}

Write-Host "Start MongoDB backup..."

docker exec $CONTAINER_NAME mongodump `
  --username $MONGO_USER `
  --password $MONGO_PASS `
  --authenticationDatabase $AUTH_DB `
  --out /tmp/$BACKUP_NAME

docker cp "${CONTAINER_NAME}:/tmp/$BACKUP_NAME" $BACKUP_PATH

docker exec $CONTAINER_NAME rm -rf /tmp/$BACKUP_NAME

Compress-Archive -Path $BACKUP_PATH -DestinationPath "$BACKUP_PATH.zip"

Remove-Item -Recurse -Force $BACKUP_PATH

Write-Host "Backup completed:"
Write-Host "$BACKUP_PATH.zip"