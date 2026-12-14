ALTER TABLE wwDataPermissionsDef ADD groupID int NOT NULL default 0
/

update wwDataPermissionsDef set groupID=id
/

declare @IDs table (id int)
/

INSERT INTO wwDataPermissionsDef OUTPUT inserted.IdentityCol INTO @IDs select distinct dataSourceId, '', 'ReadAccess', 4, '[]', -1 from wwDataPermissionsDef
/

UPDATE wwDataPermissionsDef SET wwDataPermissionsDef.groupID = B.id FROM wwDataPermissionsDef INNER JOIN @IDS as B ON wwDataPermissionsDef.id = B.id
/

INSERT INTO wwDataPermissions select B.id, null, -1 from @IDS as b
/

update wwVersion set versionStr='0.17'
/

