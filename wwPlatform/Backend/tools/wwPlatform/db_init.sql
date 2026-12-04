


SET IDENTITY_INSERT wwEntityModel ON;
INSERT INTO wwEntityModel
           (ID, Data, DateSaved)
     VALUES
           ( 1, '{"EntityList":}', getdate() )
SET IDENTITY_INSERT wwEntityModel OFF;
GO



SET IDENTITY_INSERT wwUserGroups ON;
INSERT INTO wwUserGroups
           (ID, Owner, Name, Description)
     VALUES
           ( 1, 1, 'Everyone', ''),
           ( 2, 1, 'Administrators', '')
SET IDENTITY_INSERT wwUserGroups OFF;
GO



INSERT INTO wwUserGroupMembers
           (GroupID, GroupOrUserID)
     VALUES
           ( 1, 1),  /* Add administrator to both Administrators and everyone */
           ( 2, 1)
GO


SET IDENTITY_INSERT wwUsers ON;
INSERT INTO wwUsers
           (UserID,LoweredLogin,DisplayName,LoweredEmail,Password,IsActive,IsLockedOut,CreateDate)
     VALUES
           ( 1, 'administrator', 'Administrator', 'pdc@pdc.dk', 't2NMvBNKu31qINdcESzViSb58yrmFAO/v+o0QA==', 1, 0, getdate() )
SET IDENTITY_INSERT wwUsers OFF;
GO


INSERT INTO wwPermissions
           (ID, Description)
     VALUES
           ( 1, 'View'),
           ( 2, 'Edit Own'),
           ( 4, 'Edit All'),
           ( 8, 'Manage Folders')
GO


INSERT INTO wwRoles
           (ID, Name, Permissions)
     VALUES
	   ( 1, 'Super User', 15),
	   ( 2, 'Power User', 3),
	   ( 3, 'Normal User', 1)
GO


INSERT INTO wwDirPermissions
           (UserID, DirID, PermissionsAdded, PermissionsDenied )
     VALUES
	   ( -1, 1, 1, 0),  /* Everyone has view permissions */
	   ( -1, 2, 1, 0),
	   ( -2, 1, 15, 0),  /* Administrators has all permissions */
	   ( -2, 2, 15, 0)
GO


INSERT INTO wwDirTree
	(Name,Parent,Owner)
     VALUES
	('WorkSpaces',0,1),
	('WidgetTemplates',0,1),
	('Default',1,1),
	('Users',1,1)
GO

