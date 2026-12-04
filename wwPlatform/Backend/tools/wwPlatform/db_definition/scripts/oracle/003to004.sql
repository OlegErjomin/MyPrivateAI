DROP TABLE wwAppPermissions
/

DROP TABLE wwLogging
/

DROP TABLE wwLog
/

ALTER TABLE wwGlobalPermissions RENAME TO wwAppPermissions
/

ALTER TABLE wwPermissions RENAME TO wwDirPermissionsDef
/

ALTER TABLE wwNotification RENAME TO wwDBTableCounters
/

update wwVersion set versionStr='0.04'
/
