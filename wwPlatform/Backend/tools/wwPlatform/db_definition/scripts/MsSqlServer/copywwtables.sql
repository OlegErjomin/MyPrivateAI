-- Copy from CADSTAT5_wwTables_dev to CADSTAT

INSERT  INTO CADSTAT.dbo.wwAppPermissions
        SELECT  *
		FROM    CADSTAT5_wwTables_dev.dbo.wwAppPermissions TABLOCKX


INSERT  INTO CADSTAT.dbo.wwAppSettings
        SELECT  *
		FROM    CADSTAT5_wwTables_dev.dbo.wwAppSettings TABLOCKX


SET IDENTITY_INSERT CADSTAT.dbo.wwDataPermissionsDef ON
INSERT  INTO CADSTAT.dbo.wwDataPermissionsDef ( [id], [dataSourceId], [entity], [title], [dataPermissions], [dataFilter], [groupID] )
        SELECT  [id], [dataSourceId], [entity], [title], [dataPermissions], [dataFilter], [groupID]
		FROM    CADSTAT5_wwTables_dev.dbo.wwDataPermissionsDef TABLOCKX
SET IDENTITY_INSERT CADSTAT.dbo.wwDataPermissionsDef OFF


INSERT  INTO CADSTAT.dbo.wwDataPermissions
        SELECT  *
		FROM    CADSTAT5_wwTables_dev.dbo.wwDataPermissions TABLOCKX


SET IDENTITY_INSERT CADSTAT.dbo.wwDataSources ON
    INSERT  INTO CADSTAT.dbo.wwDataSources ( [Id], [Name], [ConnectionString], [TimeZone], [analyzeOnStartup], [serverType] )
            SELECT  [Id], [Name], [ConnectionString], [TimeZone], [analyzeOnStartup], [serverType]
			FROM    CADSTAT5_wwTables_dev.dbo.wwDataSources TABLOCKX
SET IDENTITY_INSERT CADSTAT.dbo.wwDataSources OFF


INSERT  INTO CADSTAT.dbo.wwDirPermissions
        SELECT  *
		FROM    CADSTAT5_wwTables_dev.dbo.wwDirPermissions TABLOCKX


INSERT  INTO CADSTAT.dbo.wwDirPermissionsDef
        SELECT  *
		FROM    CADSTAT5_wwTables_dev.dbo.wwDirPermissionsDef TABLOCKX


SET IDENTITY_INSERT CADSTAT.dbo.wwUsers ON
    INSERT  INTO CADSTAT.dbo.wwUsers ( [userId], [loweredLogin], [displayName], [loweredEmail], [password], [isActive], [isLockedOut], [createDate],
	                              [lastLoginDate], [lastPasswordChangeDate], [lastLockoutDate], [failedPasswordAttemptCount], 
								  [timeStampPWReset], [tokenForPWReset], [lastAccessDate], [objectGUID] )
            SELECT  [userId], [loweredLogin], [displayName], [loweredEmail], [password], [isActive], [isLockedOut], [createDate],
	                              [lastLoginDate], [lastPasswordChangeDate], [lastLockoutDate], [failedPasswordAttemptCount], 
								  [timeStampPWReset], [tokenForPWReset], [lastAccessDate], [objectGUID]
			FROM    CADSTAT5_wwTables_dev.dbo.wwUsers TABLOCKX
SET IDENTITY_INSERT CADSTAT.dbo.wwUsers OFF


SET IDENTITY_INSERT CADSTAT.dbo.wwDirTree ON
    INSERT  INTO CADSTAT.dbo.wwDirTree ( [dirID], [name], [parent], [owner] )
            SELECT  [dirID], [name], [parent], [owner]
			FROM    CADSTAT5_wwTables_dev.dbo.wwDirTree TABLOCKX
SET IDENTITY_INSERT CADSTAT.dbo.wwDirTree OFF


INSERT  INTO CADSTAT.dbo.wwEntityModel
        SELECT  *
		FROM    CADSTAT5_wwTables_dev.dbo.wwEntityModel TABLOCKX


INSERT  INTO CADSTAT.dbo.wwEntityModelDiagram
        SELECT  *
		FROM    CADSTAT5_wwTables_dev.dbo.wwEntityModelDiagram TABLOCKX


SET IDENTITY_INSERT CADSTAT.dbo.wwImages ON
INSERT  INTO CADSTAT.dbo.wwImages ( [id], [name], [prefix], [mime], [image] )
        SELECT   [id], [name], [prefix], [mime], [image] 
		FROM    CADSTAT5_wwTables_dev.dbo.wwImages TABLOCKX
SET IDENTITY_INSERT CADSTAT.dbo.wwImages OFF


INSERT  INTO CADSTAT.dbo.wwResource
        SELECT  *
		FROM    CADSTAT5_wwTables_dev.dbo.wwResource TABLOCKX


INSERT  INTO CADSTAT.dbo.wwRoles
        SELECT  *
		FROM    CADSTAT5_wwTables_dev.dbo.wwRoles TABLOCKX


SET IDENTITY_INSERT CADSTAT.dbo.wwStateStorage ON
INSERT  INTO CADSTAT.dbo.wwStateStorage ( [id], [data], [dateReferred] )
        SELECT  [id], [data], [dateReferred]
		FROM    CADSTAT5_wwTables_dev.dbo.wwStateStorage TABLOCKX
SET IDENTITY_INSERT CADSTAT.dbo.wwStateStorage OFF


SET IDENTITY_INSERT CADSTAT.dbo.wwTheme ON
INSERT  INTO CADSTAT.dbo.wwTheme ( [id], [name], [data], [whenUpdated], [updatedBy] )
        SELECT  [id], [name], [data], [whenUpdated], [updatedBy]
		FROM    CADSTAT5_wwTables_dev.dbo.wwTheme TABLOCKX
SET IDENTITY_INSERT CADSTAT.dbo.wwTheme OFF


SET IDENTITY_INSERT CADSTAT.dbo.wwUserGroups ON
INSERT  INTO CADSTAT.dbo.wwUserGroups ( [id], [owner], [name], [description] )
        SELECT  [id], [owner], [name], [description]
		FROM    CADSTAT5_wwTables_dev.dbo.wwUserGroups TABLOCKX
SET IDENTITY_INSERT CADSTAT.dbo.wwUserGroups OFF


INSERT  INTO CADSTAT.dbo.wwUserGroupMembers
        SELECT  *
		FROM    CADSTAT5_wwTables_dev.dbo.wwUserGroupMembers TABLOCKX


INSERT  INTO CADSTAT.dbo.wwUserTokenStore
        SELECT  *
		FROM    CADSTAT5_wwTables_dev.dbo.wwUserTokenStore TABLOCKX


INSERT  INTO CADSTAT.dbo.wwVersion
        SELECT  *
		FROM    CADSTAT5_wwTables_dev.dbo.wwVersion TABLOCKX


SET IDENTITY_INSERT CADSTAT.dbo.wwWidgetTemplates ON
INSERT  INTO CADSTAT.dbo.wwWidgetTemplates ( [wTId], [dirID], [name], [data], [owner] )
        SELECT  [wTId], [dirID], [name], [data], [owner] 
		FROM    CADSTAT5_wwTables_dev.dbo.wwWidgetTemplates TABLOCKX
SET IDENTITY_INSERT CADSTAT.dbo.wwWidgetTemplates OFF


SET IDENTITY_INSERT CADSTAT.dbo.wwWorkspaces ON
INSERT  INTO CADSTAT.dbo.wwWorkspaces ( [wSID], [dirID], [name], [data], [owner], [dateCreated], [dateUpdated], [updatedBy], [idguid] )
        SELECT  [wSID], [dirID], [name], [data], [owner], [dateCreated], [dateUpdated], [updatedBy], [idguid]
		FROM    CADSTAT5_wwTables_dev.dbo.wwWorkspaces TABLOCKX
SET IDENTITY_INSERT CADSTAT.dbo.wwWorkspaces OFF


INSERT  INTO CADSTAT.dbo.wwWorkSpaceFavorites
        SELECT  *
		FROM    CADSTAT5_wwTables_dev.dbo.wwWorkSpaceFavorites TABLOCKX


INSERT  INTO CADSTAT.dbo.wwWorkSpaceHomeDir
        SELECT  *
		FROM    CADSTAT5_wwTables_dev.dbo.wwWorkSpaceHomeDir TABLOCKX


INSERT  INTO CADSTAT.dbo.wwWorkSpaceRecent
        SELECT  *
		FROM    CADSTAT5_wwTables_dev.dbo.wwWorkSpaceRecent TABLOCKX
