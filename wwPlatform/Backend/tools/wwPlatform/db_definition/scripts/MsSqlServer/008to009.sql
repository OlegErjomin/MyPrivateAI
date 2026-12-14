if exists(SELECT 1 FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwDataPermissions') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwDataPermissions') and name ='dataPermissionID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwDataPermissions','column','dataPermissionID'
execute sp_addextendedproperty 'MS_Description', 'foreign key to wwDataPermissionsDef.id', 'user', dbo, 'table', 'wwDataPermissions','column','dataPermissionID'
alter table wwDataPermissions with nocheck add constraint wwDataPermissions_1_ref foreign key(dataPermissionID) references wwDataPermissionsDef(id);


if exists(SELECT 1 FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwDirTree') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwDirTree') and name ='parent'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwDirTree','column','parent'
execute sp_addextendedproperty 'MS_Description', 'foreign key to wwDirTree.dirId[nullable]  NULL ?', 'user', dbo, 'table', 'wwDirTree','column','parent'
if exists(SELECT 1 FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwDirTree') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwDirTree') and name ='owner'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwDirTree','column','owner'
execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId', 'user', dbo, 'table', 'wwDirTree','column','owner'
-- [nullable]  / properties 
alter table wwDirTree with nocheck add constraint wwDirTree_1_ref foreign key(parent) references wwDirTree(dirId);
alter table wwDirTree with nocheck add constraint wwDirTree_2_ref foreign key(owner) references wwUsers(userId);



if exists(SELECT 1 FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwTheme') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwTheme') and name ='updatedBy'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwTheme','column','updatedBy'
execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId[nullable]', 'user', dbo, 'table', 'wwTheme','column','updatedBy'
/*  candidate key  */
if not exists (select 1 from sys.indexes where name = 'wwTheme_name'  and object_id = object_id('wwTheme'))
if exists (select 1 from sys.objects where object_id =  object_id('wwTheme') and schema_id = schema_id(N'dbo')) -- test that table exists
create unique index wwTheme_name on wwTheme(name);
-- [nullable]  / properties 
alter table wwTheme with nocheck add constraint wwTheme_1_ref foreign key(updatedBy) references wwUsers(userId);



if exists(SELECT 1 FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwUserGroupMembers') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwUserGroupMembers') and name ='groupId'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwUserGroupMembers','column','groupId'
execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUserGroups.id', 'user', dbo, 'table', 'wwUserGroupMembers','column','groupId'
if exists(SELECT 1 FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwUserGroupMembers') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwUserGroupMembers') and name ='groupOrUserID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwUserGroupMembers','column','groupOrUserID'
execute sp_addextendedproperty 'MS_Description', 'what is this', 'user', dbo, 'table', 'wwUserGroupMembers','column','groupOrUserID'
alter table wwUserGroupMembers with nocheck add constraint wwUserGroupMembers_1_ref foreign key(groupId) references wwUserGroups(id);



if exists(SELECT 1 FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwUserGroups') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwUserGroups') and name ='owner'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwUserGroups','column','owner'
execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId', 'user', dbo, 'table', 'wwUserGroups','column','owner'
/*  candidate key  */
if not exists (select 1 from sys.indexes where name = 'wwUserGroups_name'  and object_id = object_id('wwUserGroups'))
if exists (select 1 from sys.objects where object_id =  object_id('wwUserGroups') and schema_id = schema_id(N'dbo')) -- test that table exists
create unique index wwUserGroups_name on wwUserGroups(name);
alter table wwUserGroups with nocheck add constraint wwUserGroups_1_ref foreign key(owner) references wwUsers(userId);



if exists(SELECT 1 FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwUserTokenStore') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwUserTokenStore') and name ='userID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwUserTokenStore','column','userID'
execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId', 'user', dbo, 'table', 'wwUserTokenStore','column','userID'
alter table wwUserTokenStore with nocheck add constraint wwUserTokenStore_1_ref foreign key(userID) references wwUsers(userId);



if not exists (select 1 from sys.indexes where name = 'wwUsers_loweredLogin'  and object_id = object_id('wwUsers'))
if exists (select 1 from sys.objects where object_id =  object_id('wwUsers') and schema_id = schema_id(N'dbo')) -- test that table exists
create unique index wwUsers_loweredLogin on wwUsers(loweredLogin);
/*  candidate key  */
if not exists (select 1 from sys.indexes where name = 'wwUsers_displayName'  and object_id = object_id('wwUsers'))
if exists (select 1 from sys.objects where object_id =  object_id('wwUsers') and schema_id = schema_id(N'dbo')) -- test that table exists
create unique index wwUsers_displayName on wwUsers(displayName);
/*  candidate key  */
if not exists (select 1 from sys.indexes where name = 'wwUsers_loweredEmail'  and object_id = object_id('wwUsers'))
if exists (select 1 from sys.objects where object_id =  object_id('wwUsers') and schema_id = schema_id(N'dbo')) -- test that table exists
create index wwUsers_loweredEmail on wwUsers(loweredEmail);



if exists(SELECT 1 FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwWidgetTemplates') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwWidgetTemplates') and name ='dirID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwWidgetTemplates','column','dirID'
execute sp_addextendedproperty 'MS_Description', 'foreign key to wwDirTree.dirId', 'user', dbo, 'table', 'wwWidgetTemplates','column','dirID'
if exists(SELECT 1 FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwWidgetTemplates') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwWidgetTemplates') and name ='owner'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwWidgetTemplates','column','owner'
execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId', 'user', dbo, 'table', 'wwWidgetTemplates','column','owner'
/*  candidate key  */
if not exists (select 1 from sys.indexes where name = 'wwWidgetTemplates_name'  and object_id = object_id('wwWidgetTemplates'))
if exists (select 1 from sys.objects where object_id =  object_id('wwWidgetTemplates') and schema_id = schema_id(N'dbo')) -- test that table exists
create unique index wwWidgetTemplates_name on wwWidgetTemplates(dirID,name);
alter table wwWidgetTemplates with nocheck add constraint wwWidgetTemplates_1_ref foreign key(dirID) references wwDirTree(dirId);
alter table wwWidgetTemplates with nocheck add constraint wwWidgetTemplates_2_ref foreign key(owner) references wwUsers(userId);



if exists(SELECT 1 FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwWorkSpaceHomeDir') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwWorkSpaceHomeDir') and name ='userID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwWorkSpaceHomeDir','column','userID'
execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId', 'user', dbo, 'table', 'wwWorkSpaceHomeDir','column','userID'
if exists(SELECT 1 FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwWorkSpaceHomeDir') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwWorkSpaceHomeDir') and name ='dirID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwWorkSpaceHomeDir','column','dirID'
execute sp_addextendedproperty 'MS_Description', 'foreign key to wwDirTree.dirId', 'user', dbo, 'table', 'wwWorkSpaceHomeDir','column','dirID'
alter table wwWorkSpaceHomeDir with nocheck add constraint wwWorkSpaceHomeDir_1_ref foreign key(userID) references wwUsers(userId);
alter table wwWorkSpaceHomeDir with nocheck add constraint wwWorkSpaceHomeDir_2_ref foreign key(dirID) references wwDirTree(dirId);



if exists(SELECT 1 FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwWorkSpaceRecent') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwWorkSpaceRecent') and name ='userID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwWorkSpaceRecent','column','userID'
execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId', 'user', dbo, 'table', 'wwWorkSpaceRecent','column','userID'
alter table wwWorkSpaceRecent with nocheck add constraint wwWorkSpaceRecent_1_ref foreign key(userID) references wwUsers(userId);



if exists(SELECT 1 FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwWorkspaces') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwWorkspaces') and name ='dirID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwWorkspaces','column','dirID'
execute sp_addextendedproperty 'MS_Description', 'foreign key to wwDirTree.dirId', 'user', dbo, 'table', 'wwWorkspaces','column','dirID'
if exists(SELECT 1 FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwWorkspaces') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwWorkspaces') and name ='owner'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwWorkspaces','column','owner'
execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId', 'user', dbo, 'table', 'wwWorkspaces','column','owner'
if exists(SELECT 1 FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwWorkspaces') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwWorkspaces') and name ='updatedBy'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwWorkspaces','column','updatedBy'
execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId[nullable]', 'user', dbo, 'table', 'wwWorkspaces','column','updatedBy'
/*  candidate key  */
if not exists (select 1 from sys.indexes where name = 'wwWorkspaces1'  and object_id = object_id('wwWorkspaces'))
if exists (select 1 from sys.objects where object_id =  object_id('wwWorkspaces') and schema_id = schema_id(N'dbo')) -- test that table exists
create unique index wwWorkspaces1 on wwWorkspaces(dirID,name);
alter table wwWorkspaces with nocheck add constraint wwWorkspaces_1_ref foreign key(dirID) references wwDirTree(dirId);
alter table wwWorkspaces with nocheck add constraint wwWorkspaces_2_ref foreign key(owner) references wwUsers(userId);
-- [nullable]  / properties 
alter table wwWorkspaces with nocheck add constraint wwWorkspaces_3_ref foreign key(updatedBy) references wwUsers(userId);


UPDATE [dbo].[wwVersion] SET VersionStr='0.09'
