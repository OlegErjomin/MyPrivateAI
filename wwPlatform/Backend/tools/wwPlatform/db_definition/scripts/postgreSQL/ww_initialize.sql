/* PostgreSQL version of ww_initialize.sql (converted from the MS-SQL version)

   SET IDENTITY_INSERT x ON  ->  INSERT ... OVERRIDING SYSTEM VALUE
   MS-SQL moves the identity seed past explicitly inserted ids; PostgreSQL does not,
   so each block is followed by a setval() that does the same.
   getdate() -> localtimestamp(3)
*/

INSERT INTO wwDirPermissionsDef (id, description) VALUES ( 1, 'View');
INSERT INTO wwDirPermissionsDef (id, description) VALUES ( 2, 'Edit Own');
INSERT INTO wwDirPermissionsDef (id, description) VALUES ( 4, 'Edit All');
INSERT INTO wwDirPermissionsDef (id, description) VALUES ( 8, 'Manage Folders');

INSERT INTO wwRoles (id, name, permissions) VALUES ( 1, 'Super User', 15);
INSERT INTO wwRoles (id, name, permissions) VALUES ( 2, 'Power User', 3);
INSERT INTO wwRoles (id, name, permissions) VALUES ( 3, 'Normal User', 1);

INSERT INTO wwUsers (userId,loweredLogin,displayName,loweredEmail,password,isActive,isLockedOut,createDate,algorithm)
OVERRIDING SYSTEM VALUE
VALUES ( 1, 'administrator', 'Administrator', 'administrator@pdc.dk', 't2NMvBNKu31qINdcESzViSb58yrmFAO/v+o0QA==', 1, 0, localtimestamp(3), 0);
INSERT INTO wwUsers (userId,loweredLogin,displayName,loweredEmail,password,isActive,isLockedOut,createDate,algorithm)
OVERRIDING SYSTEM VALUE
VALUES ( 3, 'anonymous', 'Anonymous', 'anonymous@pdc.dk', '', 1, 0, localtimestamp(3), 0);
SELECT setval(pg_get_serial_sequence('wwusers', 'userid'), (SELECT max(userId) FROM wwUsers));

INSERT INTO wwEntityModel (dataSourceId, data, dateSaved, updatedBy) VALUES ( 1, '{"EntityList":[]}', localtimestamp(3), 1);

INSERT INTO wwUserGroups (id, owner, name, description) OVERRIDING SYSTEM VALUE VALUES ( 1, 1, 'Everyone', ' ');
INSERT INTO wwUserGroups (id, owner, name, description) OVERRIDING SYSTEM VALUE VALUES ( 2, 1, 'Administrators', ' ');
SELECT setval(pg_get_serial_sequence('wwusergroups', 'id'), (SELECT max(id) FROM wwUserGroups));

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

INSERT INTO wwDirTree (dirID,name,parent,owner) OVERRIDING SYSTEM VALUE VALUES (1,'WorkSpaces',0,1);
INSERT INTO wwDirTree (dirID,name,parent,owner) OVERRIDING SYSTEM VALUE VALUES (2,'WidgetTemplates',0,1);
INSERT INTO wwDirTree (dirID,name,parent,owner) OVERRIDING SYSTEM VALUE VALUES (4,'Users',1,1);
INSERT INTO wwDirTree (dirID,name,parent,owner) OVERRIDING SYSTEM VALUE VALUES (5,'Resources',0,1);
SELECT setval(pg_get_serial_sequence('wwdirtree', 'dirid'), (SELECT max(dirID) FROM wwDirTree));

-- serverType: 1 = Oracle, 2 = MS-SQL, 3 = PostgreSQL
INSERT INTO wwDataSources(Id, Name, ConnectionString, TimeZone, analyzeOnStartup, serverType) OVERRIDING SYSTEM VALUE VALUES (1,'Default', '', '', 0, 3);
SELECT setval(pg_get_serial_sequence('wwdatasources', 'id'), (SELECT max(Id) FROM wwDataSources));

/* MS-SQL "WITH NOCHECK" = PostgreSQL "NOT VALID": existing rows (the root folders with parent 0)
   are not checked; rows inserted or updated later are. */
alter table wwDirTree add constraint wwDirTree_2_ref foreign key(parent) references wwDirTree(dirID) NOT VALID;
create unique index if not exists "wwDirTree-ParentName" on wwDirTree(parent, name);
