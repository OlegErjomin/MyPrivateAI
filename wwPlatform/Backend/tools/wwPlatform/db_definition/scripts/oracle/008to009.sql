alter table wwDataPermissions add constraint wwDataPermissions_1_ref foreign key(dataPermissionID) references wwDataPermissionsDef(id)
/

alter table wwDirTree add constraint wwDirTree_1_ref foreign key(parent) references wwDirTree(dirId)
/

alter table wwDirTree add constraint wwDirTree_2_ref foreign key(owner) references wwUsers(userId)
/

alter table wwTheme add constraint wwTheme_1_ref foreign key(updatedBy) references wwUsers(userId)
/

alter table wwUserGroupMembers add constraint wwUserGroupMembers_1_ref foreign key(groupId) references wwUserGroups(id)
/

alter table wwUserGroups add constraint wwUserGroups_1_ref foreign key(owner) references wwUsers(userId)
/

alter table wwUserTokenStore add constraint wwUserTokenStore_1_ref foreign key(userID) references wwUsers(userId)
/

alter table wwWidgetTemplates add constraint wwWidgetTemplates_1_ref foreign key(dirID) references wwDirTree(dirId)
/

alter table wwWidgetTemplates add constraint wwWidgetTemplates_2_ref foreign key(owner) references wwUsers(userId)
/

alter table wwWorkSpaceHomeDir add constraint wwWorkSpaceHomeDir_1_ref foreign key(userID) references wwUsers(userId)
/

alter table wwWorkSpaceHomeDir add constraint wwWorkSpaceHomeDir_2_ref foreign key(dirID) references wwDirTree(dirId)
/

alter table wwWorkSpaceRecent add constraint wwWorkSpaceRecent_1_ref foreign key(userID) references wwUsers(userId)
/

alter table wwWorkspaces add constraint wwWorkspaces_1_ref foreign key(dirID) references wwDirTree(dirId)
/

alter table wwWorkspaces add constraint wwWorkspaces_2_ref foreign key(owner) references wwUsers(userId)
/

alter table wwWorkspaces add constraint wwWorkspaces_3_ref foreign key(updatedBy) references wwUsers(userId)
/

update wwVersion set versionStr='0.09'
/
