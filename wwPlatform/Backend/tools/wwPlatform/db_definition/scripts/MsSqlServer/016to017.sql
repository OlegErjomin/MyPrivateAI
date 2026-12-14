alter table wwDataPermissionsDef add groupID int not null default(1);
update wwDataPermissionsDef set groupID=id;

declare @IDs table (id int)
INSERT INTO wwDataPermissionsDef(dataSourceId,entity,title,dataPermissions,dataFilter,groupId) OUTPUT inserted.IdentityCol INTO @IDs select Id, '', 'ReadAccess', 4, '[]',  -1 from wwDataSources
UPDATE wwDataPermissionsDef SET wwDataPermissionsDef.groupID = B.id FROM wwDataPermissionsDef INNER JOIN @IDS as B ON wwDataPermissionsDef.id = B.id
INSERT INTO wwDataPermissions select B.id, null, -1 from @IDS as b;

UPDATE [dbo].[wwVersion] SET VersionStr='0.17';
