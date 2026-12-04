USE [Helpdesk]
GO

DELETE FROM dbo.wwDirPermissions
DELETE FROM dbo.wwDirTree
DELETE FROM dbo.wwEntityModel
DELETE FROM dbo.wwPermissions
DELETE FROM dbo.wwRoles
DELETE FROM dbo.wwStateStorage
DELETE FROM dbo.wwTheme
DELETE FROM dbo.wwUserTokenStore
DELETE FROM dbo.wwVersion
DELETE FROM dbo.wwWidgetTemplates
DELETE FROM dbo.wwWorkSpaceFavorites
DELETE FROM dbo.wwWorkspaceHomeDir
DELETE FROM dbo.wwWorkSpaceRecent
DELETE FROM dbo.wwWorkspaces
GO

SET IDENTITY_INSERT dbo.wwDirTree ON
SET IDENTITY_INSERT dbo.wwEntityModel ON
SET IDENTITY_INSERT dbo.wwStateStorage ON
SET IDENTITY_INSERT dbo.wwTheme ON
SET IDENTITY_INSERT dbo.wwWidgetTemplates ON
SET IDENTITY_INSERT dbo.wwWorkspaces ON
GO

INSERT INTO dbo.wwDirPermissions SELECT * FROM [Helpdesk_test].dbo.wwDirPermissions
INSERT INTO dbo.wwDirTree(DirID,[Name],Parent,[Owner]) SELECT DirID,[Name],Parent,[Owner] FROM [Helpdesk_test].dbo.wwDirTree
INSERT INTO dbo.wwEntityModel(ID,Data,DateSaved) SELECT ID,Data,DateSaved FROM [Helpdesk_test].dbo.wwEntityModel
INSERT INTO dbo.wwPermissions SELECT * FROM [Helpdesk_test].dbo.wwPermissions
INSERT INTO dbo.wwRoles SELECT * FROM [Helpdesk_test].dbo.wwRoles
INSERT INTO dbo.wwStateStorage (ID,Data,WhenAccessed) SELECT ID,Data,WhenAccessed FROM [Helpdesk_test].dbo.wwStateStorage
INSERT INTO dbo.wwTheme(ID,Name,Data,WhenUpdated,UpdatedBy) SELECT ID,Name,Data,WhenUpdated,UpdatedBy FROM [Helpdesk_test].dbo.wwTheme
INSERT INTO dbo.wwUserTokenStore SELECT * FROM [Helpdesk_test].dbo.wwUserTokenStore
INSERT INTO dbo.wwVersion SELECT * FROM [Helpdesk_test].dbo.wwVersion
INSERT INTO dbo.wwWidgetTemplates(WTId,DIrId,[Name],Data,[Owner]) SELECT WTId,DIrId,[Name],Data,[Owner] FROM [Helpdesk_test].dbo.wwWidgetTemplates
INSERT INTO dbo.wwWorkSpaceFavorites SELECT * FROM [Helpdesk_test].dbo.wwWorkspaceFavorites
INSERT INTO dbo.wwWorkspaceHomeDir SELECT * FROM [Helpdesk_test].dbo.wwWorkSpaceHomeDir
INSERT INTO dbo.wwWorkSpaceRecent SELECT * FROM [Helpdesk_test].dbo.wwWorkSpaceRecent
INSERT INTO dbo.wwWorkspaces (WSID,DirID,[Name],Data,[Owner],DateCreated,DateUpdated,UpdatedBy) SELECT WSID,DirID,[Name],Data,[Owner],DateCreated,DateUpdated,UpdatedBy FROM [Helpdesk_test].dbo.wwWorkSpaces
GO

SET IDENTITY_INSERT dbo.wwDirTree OFF
SET IDENTITY_INSERT dbo.wwEntityModel OFF
SET IDENTITY_INSERT dbo.wwStateStorage OFF
SET IDENTITY_INSERT dbo.wwTheme OFF
SET IDENTITY_INSERT dbo.wwWidgetTemplates OFF
SET IDENTITY_INSERT dbo.wwWorkspaces OFF
GO

