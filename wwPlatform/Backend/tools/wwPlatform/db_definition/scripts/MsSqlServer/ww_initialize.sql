INSERT INTO wwDirPermissionsDef (id, description) VALUES ( 1, 'View');
INSERT INTO wwDirPermissionsDef (id, description) VALUES ( 2, 'Edit Own');
INSERT INTO wwDirPermissionsDef (id, description) VALUES ( 4, 'Edit All');
INSERT INTO wwDirPermissionsDef (id, description) VALUES ( 8, 'Manage Folders');

INSERT INTO wwRoles (id, name, permissions) VALUES ( 1, 'Super User', 15);
INSERT INTO wwRoles (id, name, permissions) VALUES ( 2, 'Power User', 3);
INSERT INTO wwRoles (id, name, permissions) VALUES ( 3, 'Normal User', 1);

SET IDENTITY_INSERT wwUsers ON;
INSERT INTO wwUsers (userId,loweredLogin,displayName,loweredEmail,password,isActive,isLockedOut,createDate,algorithm)
VALUES ( 1, 'administrator', 'Administrator', 'administrator@pdc.dk', 't2NMvBNKu31qINdcESzViSb58yrmFAO/v+o0QA==', 1, 0, getdate(),0);
INSERT INTO wwUsers (userId,loweredLogin,displayName,loweredEmail,password,isActive,isLockedOut,createDate,algorithm)
VALUES ( 3, 'anonymous', 'Anonymous', 'anonymous@pdc.dk', '', 1, 0, getdate(), 0);
SET IDENTITY_INSERT wwUsers OFF;

INSERT INTO wwEntityModel (dataSourceId, data, dateSaved, updatedBy) VALUES ( 1, '{"EntityList":[]}', getdate(), 1);

SET IDENTITY_INSERT wwUserGroups ON;
INSERT INTO wwUserGroups (id, owner, name, description) VALUES ( 1, 1, 'Everyone', ' ');
INSERT INTO wwUserGroups (id, owner, name, description) VALUES ( 2, 1, 'Administrators', ' ');
SET IDENTITY_INSERT wwUserGroups OFF;

INSERT INTO wwUserGroupMembers (groupId, groupOrUserID) VALUES ( 1, 1);
INSERT INTO wwUserGroupMembers (groupId, groupOrUserID) VALUES ( 2, 1);

INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (-2,1);
INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (-2,2);
INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (-2,3);
INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (-2,4);
INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (-2,5);
INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (-2,6);
INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (-2,7);
INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (-2,8);
INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (-2,9);
INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (-1,9);
INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (-2,10);
INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (-2,11);
INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (-2,12);
INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (-2,13);
INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (-1,14);
INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (-2,15);
INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (-2,16);
INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (-2,17);
INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (-2,18);
INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (-2,19);

INSERT INTO wwDirPermissions (userID, dirID, permissionsAdded, permissionsDenied ) VALUES ( -1, 1, 1, 0);
INSERT INTO wwDirPermissions (userID, dirID, permissionsAdded, permissionsDenied ) VALUES ( -1, 2, 1, 0);
INSERT INTO wwDirPermissions (userID, dirID, permissionsAdded, permissionsDenied ) VALUES ( -2, 1, 15, 0);
INSERT INTO wwDirPermissions (userID, dirID, permissionsAdded, permissionsDenied ) VALUES ( -2, 2, 15, 0);
INSERT INTO wwDirPermissions (userID, dirID, permissionsAdded, permissionsDenied ) VALUES ( -1, 5, 1, 0);
INSERT INTO wwDirPermissions (userID, dirID, permissionsAdded, permissionsDenied ) VALUES ( -2, 5, 15, 0);

SET IDENTITY_INSERT wwDirTree ON;
INSERT INTO wwDirTree (dirID,name,parent,owner) VALUES (1,'WorkSpaces',0,1);
INSERT INTO wwDirTree (dirID,name,parent,owner) VALUES (2,'WidgetTemplates',0,1);
INSERT INTO wwDirTree (dirID,name,parent,owner) VALUES (4,'Users',1,1);
INSERT INTO wwDirTree (dirID,name,parent,owner) VALUES (5,'Resources',0,1);
SET IDENTITY_INSERT wwDirTree OFF;

SET IDENTITY_INSERT wwDataSources ON;
INSERT INTO wwDataSources(Id, Name, ConnectionString, TimeZone, analyzeOnStartup, serverType) VALUES (1,'Default', '', '', 0, 2);
SET IDENTITY_INSERT wwDataSources OFF;

alter table wwDirTree with nocheck add constraint wwDirTree_2_ref foreign key(parent) references wwDirTree(dirID);
CREATE UNIQUE NONCLUSTERED INDEX [wwDirTree-ParentName] ON wwDirTree([parent] ASC, [name] ASC) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
