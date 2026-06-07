docker start redis
docker start redisinsight
docker ps

docker exec redis redis-cli -a MyRedis123456 PING
docker exec redis redis-cli --raw PING
auth MyRedis123456 

#.\redis_backup.ps1 -OutputFile .\backup\redis_before.json -ContainerName redis -RedisPassword MyRedis123456
.\redis_backup.ps1 -OutputFile .\backup\redis_before.json -ContainerName redis
.\redis_backup.ps1 -OutputFile .\backup\redis_after.json -ContainerName redis

.\redis_diff.ps1 -BeforeFile .\backup\redis_before.json -AfterFile .\backup\redis_after.json -DiffFile .\backup\redis_diff.txt
notepad .\backup\redis_diff.txt


==
docker exec -it redis redis-cli

Redis 測試資料異動
一、新增 (ADD)
SET user:1003:name "張小美"
HSET account:100003 name "李大仁" balance 880000 risk C
HSET stock:0050 price 182 volume 150000
SET system:version "2.0.0"
LPUSH tradequeue2 '{"orderNo":"A000003","stock":"0050","price":182,"qty":1000}'

二、修改 (CHANGE)
修改 String
SET user:1001:name "Grace Chen"
原本Grace
修改後Grace Chen
修改 Hash

HSET account:100001 name "王大明" balance 1200000
原本
name=王小明
balance=999999
risk=A
修改後
name=王大明
balance=1200000
risk=A
修改股票成交量

HSET stock:2330 volume 50000
原本
35000
修改後
50000
修改系統狀態

SET system:status "RUNNING"
原本MAINTENANCE
修改後RUNNING

修改 Queue
RPUSH tradequeue '{"orderNo":"A000004","stock":"2887","qty":2000}'

三、刪除 (DELETE)
DEL market:status
DEL stock:2887
DEL account:100002
DEL user:1001:name