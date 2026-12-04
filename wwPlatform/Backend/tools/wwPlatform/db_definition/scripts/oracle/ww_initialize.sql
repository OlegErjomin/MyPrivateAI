INSERT INTO wwDirPermissionsDef (ID, Description) VALUES ( 1, 'View')
/
INSERT INTO wwDirPermissionsDef (ID, Description) VALUES ( 2, 'Edit Own')
/
INSERT INTO wwDirPermissionsDef (ID, Description) VALUES ( 4, 'Edit All')
/
INSERT INTO wwDirPermissionsDef (ID, Description) VALUES ( 8, 'Manage Folders')
/

INSERT INTO wwRoles (ID, Name, Permissions) VALUES ( 1, 'Super User', 15)
/
INSERT INTO wwRoles (ID, Name, Permissions) VALUES ( 2, 'Power User', 3)
/
INSERT INTO wwRoles (ID, Name, Permissions) VALUES ( 3, 'Normal User', 1)
/

ALTER TRIGGER trg_id_wwUsers DISABLE
/
INSERT INTO wwUsers (UserID,LoweredLogin,DisplayName,LoweredEmail,Password,IsActive,IsLockedOut,CreateDate,algorithm)
VALUES ( 1, 'administrator', 'Administrator', 'administrator@pdc.dk', 't2NMvBNKu31qINdcESzViSb58yrmFAO/v+o0QA==', 1, 0, sysdate, 0 )
/
INSERT INTO wwUsers (UserID,LoweredLogin,DisplayName,LoweredEmail,Password,IsActive,IsLockedOut,CreateDate,algorithm)
VALUES ( 3, 'anonymous', 'Anonymous', 'anonymous@pdc.dk', ' ', 1, 0, sysdate, 0 );
/
ALTER TRIGGER trg_id_wwUsers ENABLE
/

INSERT INTO wwEntityModel (dataSourceId, Data, DateSaved, updatedBy) VALUES ( 1, '{"EntityList":[]}', sysdate, 1 )
/

ALTER TRIGGER trg_id_wwUserGroups DISABLE
/
INSERT INTO wwUserGroups (ID, Owner, Name, Description) VALUES ( 1, 1, 'Everyone', ' ')
/
INSERT INTO wwUserGroups (ID, Owner, Name, Description) VALUES ( 2, 1, 'Administrators', ' ')
/
ALTER TRIGGER trg_id_wwUserGroups ENABLE
/

INSERT INTO wwUserGroupMembers (GroupID, GroupOrUserID) VALUES ( 1, 1)
/
INSERT INTO wwUserGroupMembers (GroupID, GroupOrUserID) VALUES ( 2, 1)
/

INSERT INTO wwAppPermissions (groupOrUserID,permissionId) VALUES (-2,1)
/
INSERT INTO wwAppPermissions (groupOrUserID,permissionId) VALUES (-2,2)
/
INSERT INTO wwAppPermissions (groupOrUserID,permissionId) VALUES (-2,3)
/
INSERT INTO wwAppPermissions (groupOrUserID,permissionId) VALUES (-2,4)
/
INSERT INTO wwAppPermissions (groupOrUserID,permissionId) VALUES (-2,5)
/
INSERT INTO wwAppPermissions (groupOrUserID,permissionId) VALUES (-2,6)
/
INSERT INTO wwAppPermissions (groupOrUserID,permissionId) VALUES (-2,7)
/
INSERT INTO wwAppPermissions (groupOrUserID,permissionId) VALUES (-2,8)
/
INSERT INTO wwAppPermissions (groupOrUserID,permissionId) VALUES (-2,9)
/
INSERT INTO wwAppPermissions (groupOrUserID,permissionId) VALUES (-1,9)
/
INSERT INTO wwAppPermissions (groupOrUserID,permissionId) VALUES (-2,10)
/
INSERT INTO wwAppPermissions (groupOrUserID,permissionId) VALUES (-2,11)
/
INSERT INTO wwAppPermissions (groupOrUserID,permissionId) VALUES (-2,12)
/
INSERT INTO wwAppPermissions (groupOrUserID,permissionId) VALUES (-2,13)
/
INSERT INTO wwAppPermissions (groupOrUserID,permissionId) VALUES (-1,14)
/
INSERT INTO wwAppPermissions (groupOrUserID,permissionId) VALUES (-2,15)
/
INSERT INTO wwAppPermissions (groupOrUserID,permissionId) VALUES (-2,16)
/
INSERT INTO wwAppPermissions (groupOrUserID,permissionId) VALUES (-2,17)
/
INSERT INTO wwAppPermissions (groupOrUserID,permissionId) VALUES (-2,18)
/
INSERT INTO wwAppPermissions (groupOrUserID,permissionId) VALUES (-2,19)
/

INSERT INTO wwDirPermissions (UserID, DirID, PermissionsAdded, PermissionsDenied ) VALUES ( -1, 1, 1, 0)
/
INSERT INTO wwDirPermissions (UserID, DirID, PermissionsAdded, PermissionsDenied ) VALUES ( -1, 2, 1, 0)
/
INSERT INTO wwDirPermissions (UserID, DirID, PermissionsAdded, PermissionsDenied ) VALUES ( -2, 1, 15, 0)
/
INSERT INTO wwDirPermissions (UserID, DirID, PermissionsAdded, PermissionsDenied ) VALUES ( -2, 2, 15, 0)
/
INSERT INTO wwDirPermissions (UserID, DirID, PermissionsAdded, PermissionsDenied ) VALUES ( -1, 5, 15, 0)
/
INSERT INTO wwDirPermissions (UserID, DirID, PermissionsAdded, PermissionsDenied ) VALUES ( -2, 5, 15, 0)
/

ALTER TRIGGER trg_id_wwDirTree DISABLE
/
INSERT INTO wwDirTree (DirID,Name,Parent,Owner) VALUES (0,'Dummy',0,1)
/
INSERT INTO wwDirTree (DirID,Name,Parent,Owner) VALUES (1,'WorkSpaces',0,1)
/
INSERT INTO wwDirTree (DirID,Name,Parent,Owner) VALUES (2,'WidgetTemplates',0,1)
/
INSERT INTO wwDirTree (DirID,Name,Parent,Owner) VALUES (4,'Users',1,1)
/
INSERT INTO wwDirTree (DirID,Name,Parent,Owner) VALUES (5,'Resources',0,1)
/
ALTER TRIGGER trg_id_wwDirTree ENABLE
/

ALTER TRIGGER trg_id_wwDataSources DISABLE
/
INSERT INTO wwDataSources(Id, Name, ConnectionString, TimeZone, analyzeOnStartup, serverType) VALUES (1,'Default', ' ', 'UTC#Etc/GMT', 0, 1)
/
ALTER TRIGGER trg_id_wwDataSources ENABLE
/

alter table wwDirTree add constraint wwDirTree_2_ref foreign key(parent) references wwDirTree(dirId)
/
