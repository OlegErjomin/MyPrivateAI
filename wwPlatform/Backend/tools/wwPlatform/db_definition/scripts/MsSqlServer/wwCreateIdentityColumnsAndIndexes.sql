-- *************************************************************************
-- Re-create identity columns, primary and foreign keys: order is important
-- *************************************************************************

-- wwAppPermissions
ALTER TABLE [dbo].[wwAppPermissions] ADD  CONSTRAINT [pk_wwAppPermissions] PRIMARY KEY CLUSTERED 
(
	[groupOrUserID] ASC,
	[permissionId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

-- wwDataPermissionsDef
-- create identity column
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON

CREATE TABLE [dbo].[wwDataPermissionsDef1](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[dataSourceId] [int] NOT NULL,
	[entity] [nvarchar](100) NOT NULL,
	[title] [nvarchar](100) NULL,
	[dataPermissions] [int] NOT NULL,
	[dataFilter] [nvarchar](max) NULL,
	[groupID] [int] NOT NULL,
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

SET IDENTITY_INSERT dbo.[wwDataPermissionsDef1] ON
IF EXISTS ( SELECT  *
            FROM    dbo.[wwDataPermissionsDef] ) 
    INSERT  INTO dbo.[wwDataPermissionsDef1] ( [id], [dataSourceId], [entity], [title], [dataPermissions], [dataFilter], [groupID] )
            SELECT  [id], [dataSourceId], [entity], [title], [dataPermissions], [dataFilter], [groupID]
			FROM    dbo.[wwDataPermissionsDef] TABLOCKX
SET IDENTITY_INSERT dbo.[wwDataPermissionsDef1] OFF
go

DROP TABLE [dbo].[wwDataPermissionsDef]
EXEC sp_rename 'wwDataPermissionsDef1', 'wwDataPermissionsDef'

-- create primary key, etc.
ALTER TABLE [dbo].[wwDataPermissionsDef] ADD  CONSTRAINT [pk_wwDataPermissionsDef] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

-- wwDataPermissions
ALTER TABLE [dbo].[wwDataPermissions]  WITH NOCHECK ADD  CONSTRAINT [wwDataPermissions_1_ref] FOREIGN KEY([dataPermissionID])
REFERENCES [dbo].[wwDataPermissionsDef] ([id])
GO

ALTER TABLE [dbo].[wwDataPermissions] CHECK CONSTRAINT [wwDataPermissions_1_ref]
GO

-- wwDataSources

-- create identity column
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON

CREATE TABLE [dbo].[wwDataSources1](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[Name] [nvarchar](100) NOT NULL,
	[ConnectionString] [nvarchar](max) NOT NULL,
	[TimeZone] [nvarchar](max) NOT NULL,
	[analyzeOnStartup] [numeric](5, 0) NOT NULL,
	[serverType] [numeric](5, 0) NOT NULL,
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

SET IDENTITY_INSERT dbo.[wwDataSources1] ON
IF EXISTS ( SELECT  *
            FROM    dbo.[wwDataSources] ) 
    INSERT  INTO dbo.[wwDataSources1] ( [Id], [Name], [ConnectionString], [TimeZone], [analyzeOnStartup], [serverType] )
            SELECT  [Id], [Name], [ConnectionString], [TimeZone], [analyzeOnStartup], [serverType]
			FROM    dbo.[wwDataSources] TABLOCKX
SET IDENTITY_INSERT dbo.[wwDataSources1] OFF
go

DROP TABLE [dbo].[wwDataSources]
EXEC sp_rename 'wwDataSources1', 'wwDataSources'

-- create primary key, etc.
ALTER TABLE [dbo].[wwDataSources] ADD  CONSTRAINT [pk_wwDataSources] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

SET ANSI_PADDING ON
GO

CREATE UNIQUE NONCLUSTERED INDEX [wwDataSources_Name] ON [dbo].[wwDataSources]
(
	[Name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

-- wwDBTableCounters
SET ANSI_PADDING ON
GO

ALTER TABLE [dbo].[wwDBTableCounters] ADD  CONSTRAINT [pk_wwDBTableCounters] PRIMARY KEY CLUSTERED 
(
	[TableName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

-- wwDirPermissions
ALTER TABLE [dbo].[wwDirPermissions] ADD  CONSTRAINT [pk_wwDirPermissions] PRIMARY KEY CLUSTERED 
(
	[userID] ASC,
	[dirID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

-- wwDirPermissionsDef
ALTER TABLE [dbo].[wwDirPermissionsDef] ADD  CONSTRAINT [pk_wwDirPermissionsDef] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

-- wwImages
-- create identity column
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON

CREATE TABLE [dbo].[wwImages1](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[name] [nvarchar](255) NOT NULL,
	[prefix] [nvarchar](1024) NOT NULL,
	[mime] [nvarchar](50) NOT NULL,
	[image] [image] NOT NULL,
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

SET IDENTITY_INSERT dbo.[wwImages1] ON
IF EXISTS ( SELECT  *
            FROM    dbo.[wwImages] ) 
    INSERT  INTO dbo.[wwImages1] ( [id], [name], [prefix], [mime], [image] )
            SELECT  [id], [name], [prefix], [mime], [image]
			FROM    dbo.[wwImages] TABLOCKX
SET IDENTITY_INSERT dbo.[wwImages1] OFF
go

DROP TABLE [dbo].[wwImages]
EXEC sp_rename 'wwImages1', 'wwImages'

-- create PK, etc.
ALTER TABLE [dbo].[wwImages] ADD  CONSTRAINT [pk_wwImages] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

-- wwResource
ALTER TABLE [dbo].[wwResource]  WITH NOCHECK ADD  CONSTRAINT [wwResource_1_ref] FOREIGN KEY([dirId])
REFERENCES [dbo].[wwDirTree] ([dirID])
GO

ALTER TABLE [dbo].[wwResource] CHECK CONSTRAINT [wwResource_1_ref]
GO

-- wwRoles
ALTER TABLE [dbo].[wwRoles] ADD  CONSTRAINT [pk_wwRoles] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

-- wwSQLTests
--create identity column
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON

CREATE TABLE [dbo].[wwSQLTests1](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[dataSourceId] [int] NOT NULL,
	[AQL] [nvarchar](max) NOT NULL,
	[SQL] [nvarchar](max) NOT NULL,
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

SET IDENTITY_INSERT dbo.[wwSQLTests1] ON
IF EXISTS ( SELECT  *
            FROM    dbo.[wwSQLTests] ) 
    INSERT  INTO dbo.[wwSQLTests1] ( [Id], [dataSourceId], [AQL], [SQL] )
            SELECT  [Id], [dataSourceId], [AQL], [SQL]
			FROM    dbo.[wwSQLTests] TABLOCKX
SET IDENTITY_INSERT dbo.[wwSQLTests1] OFF
go

DROP TABLE [dbo].[wwSQLTests]
EXEC sp_rename 'wwSQLTests1', 'wwSQLTests'

-- create PK, etc.
ALTER TABLE [dbo].[wwSQLTests] ADD  CONSTRAINT [pk_wwSQLTests] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

-- wwSQLTestsParmValues
-- create identity column
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON

CREATE TABLE [dbo].[wwSQLTestsParmValues1](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[QueryID] [int] NOT NULL,
	[ParamValueList] [nvarchar](max) NOT NULL,
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

SET IDENTITY_INSERT dbo.[wwSQLTestsParmValues1] ON
IF EXISTS ( SELECT  *
            FROM    dbo.[wwSQLTestsParmValues] ) 
    INSERT  INTO dbo.[wwSQLTestsParmValues1] ( [Id], [QueryID], [ParamValueList] )
            SELECT  [Id], [QueryID], [ParamValueList]
			FROM    dbo.[wwSQLTestsParmValues] TABLOCKX
SET IDENTITY_INSERT dbo.[wwSQLTestsParmValues1] OFF
go

DROP TABLE [dbo].[wwSQLTestsParmValues]
EXEC sp_rename 'wwSQLTestsParmValues1', 'wwSQLTestsParmValues'

-- create PK, etc.
ALTER TABLE [dbo].[wwSQLTestsParmValues] ADD  CONSTRAINT [pk_wwSQLTestsParmValues] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

ALTER TABLE [dbo].[wwSQLTestsParmValues]  WITH NOCHECK ADD  CONSTRAINT [wwSQLTestsParmValues_1_ref] FOREIGN KEY([QueryID])
REFERENCES [dbo].[wwSQLTests] ([Id])
GO

ALTER TABLE [dbo].[wwSQLTestsParmValues] CHECK CONSTRAINT [wwSQLTestsParmValues_1_ref]
GO

-- wwStateStorage
-- create identity column
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON

CREATE TABLE [dbo].[wwStateStorage1](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[data] [nvarchar](max) NOT NULL,
	[dateReferred] [datetime] NULL,
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

SET IDENTITY_INSERT dbo.[wwStateStorage1] ON
IF EXISTS ( SELECT  *
            FROM    dbo.[wwStateStorage] ) 
    INSERT  INTO dbo.[wwStateStorage1] ( [id], [data], [dateReferred] )
            SELECT  [id], [data], [dateReferred]
			FROM    dbo.[wwStateStorage] TABLOCKX
SET IDENTITY_INSERT dbo.[wwStateStorage1] OFF
go

DROP TABLE [dbo].[wwStateStorage]
EXEC sp_rename 'wwStateStorage1', 'wwStateStorage'

-- create PK, etc.
ALTER TABLE [dbo].[wwStateStorage] ADD  CONSTRAINT [pk_wwStateStorage] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO


-- wwUsers
-- create identity column
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON

CREATE TABLE [dbo].[wwUsers1](
	[userId] [int] IDENTITY(1,1) NOT NULL,
	[loweredLogin] [nvarchar](100) NOT NULL,
	[displayName] [nvarchar](100) NOT NULL,
	[loweredEmail] [nvarchar](100) NOT NULL,
	[password] [nvarchar](255) NOT NULL,
	[isActive] [numeric](5, 0) NOT NULL,
	[isLockedOut] [numeric](5, 0) NOT NULL,
	[createDate] [datetime] NOT NULL,
	[lastLoginDate] [datetime] NULL,
	[lastPasswordChangeDate] [datetime] NULL,
	[lastLockoutDate] [datetime] NULL,
	[failedPasswordAttemptCount] [int] NOT NULL,
	[timeStampPWReset] [datetime] NULL,
	[tokenForPWReset] [nvarchar](100) NULL,
	[lastAccessDate] [datetime] NULL,
	[objectGUID] [nvarchar](36) NULL,
) ON [PRIMARY]
GO

SET IDENTITY_INSERT dbo.[wwUsers1] ON
IF EXISTS ( SELECT  *
            FROM    dbo.[wwUsers] ) 
    INSERT  INTO dbo.[wwUsers1] ( [userId], [loweredLogin], [displayName], [loweredEmail], [password], [isActive], [isLockedOut], [createDate],
	                              [lastLoginDate], [lastPasswordChangeDate], [lastLockoutDate], [failedPasswordAttemptCount], 
								  [timeStampPWReset], [tokenForPWReset], [lastAccessDate], [objectGUID] )
            SELECT  [userId], [loweredLogin], [displayName], [loweredEmail], [password], [isActive], [isLockedOut], [createDate],
	                              [lastLoginDate], [lastPasswordChangeDate], [lastLockoutDate], [failedPasswordAttemptCount], 
								  [timeStampPWReset], [tokenForPWReset], [lastAccessDate], [objectGUID]
			FROM    dbo.[wwUsers] TABLOCKX
SET IDENTITY_INSERT dbo.[wwUsers1] OFF
go

DROP TABLE [dbo].[wwUsers]
EXEC sp_rename 'wwUsers1', 'wwUsers'

-- create PK, etc.
ALTER TABLE [dbo].[wwUsers] ADD  CONSTRAINT [pk_wwUsers] PRIMARY KEY CLUSTERED 
(
	[userId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

SET ANSI_PADDING ON
GO
CREATE UNIQUE NONCLUSTERED INDEX [wwUsers_displayName] ON [dbo].[wwUsers]
(
	[displayName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

SET ANSI_PADDING ON
GO
CREATE NONCLUSTERED INDEX [wwUsers_loweredEmail] ON [dbo].[wwUsers]
(
	[loweredEmail] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

SET ANSI_PADDING ON
GO
CREATE UNIQUE NONCLUSTERED INDEX [wwUsers_loweredLogin] ON [dbo].[wwUsers]
(
	[loweredLogin] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

--wwDirTree
-- create identity column
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON

CREATE TABLE [dbo].[wwDirTree1](
	[dirID] [int] IDENTITY(1,1) NOT NULL,
	[name] [nvarchar](100) NOT NULL,
	[parent] [int] NOT NULL,
	[owner] [int] NOT NULL,
) ON [PRIMARY]
GO

SET IDENTITY_INSERT dbo.[wwDirTree1] ON
IF EXISTS ( SELECT  *
            FROM    dbo.[wwDirTree] ) 
    INSERT  INTO dbo.[wwDirTree1] ( [dirID], [name], [parent], [owner] )
            SELECT  [dirID], [name], [parent], [owner]
			FROM    dbo.[wwDirTree] TABLOCKX
SET IDENTITY_INSERT dbo.[wwDirTree1] OFF
go

DROP TABLE [dbo].[wwDirTree]
EXEC sp_rename 'wwDirTree1', 'wwDirTree'

-- create primary key, etc.
ALTER TABLE [dbo].[wwDirTree] ADD  CONSTRAINT [pk_wwDirTree] PRIMARY KEY CLUSTERED 
(
	[dirID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

ALTER TABLE [dbo].[wwDirTree]  WITH NOCHECK ADD  CONSTRAINT [wwDirTree_1_ref] FOREIGN KEY([owner])
REFERENCES [dbo].[wwUsers] ([userId])
GO

ALTER TABLE [dbo].[wwDirTree] CHECK CONSTRAINT [wwDirTree_1_ref]
GO

-- wwEntityModel
ALTER TABLE [dbo].[wwEntityModel] ADD  CONSTRAINT [pk_wwEntityModel] PRIMARY KEY CLUSTERED 
(
	[dataSourceId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

ALTER TABLE [dbo].[wwEntityModel]  WITH NOCHECK ADD  CONSTRAINT [wwEntityModel_1_ref] FOREIGN KEY([updatedBy])
REFERENCES [dbo].[wwUsers] ([userId])
GO

ALTER TABLE [dbo].[wwEntityModel] CHECK CONSTRAINT [wwEntityModel_1_ref]
GO

-- wwEntityModelDiagram
ALTER TABLE [dbo].[wwEntityModelDiagram] ADD  CONSTRAINT [PK_wwEntityModelDiagram] PRIMARY KEY CLUSTERED 
(
	[dataSourceId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

ALTER TABLE [dbo].[wwEntityModelDiagram]  WITH NOCHECK ADD  CONSTRAINT [wwEntityModelDiagram_1_ref] FOREIGN KEY([dataSourceId])
REFERENCES [dbo].[wwDataSources] ([Id])
GO

ALTER TABLE [dbo].[wwEntityModelDiagram] CHECK CONSTRAINT [wwEntityModelDiagram_1_ref]
GO

-- wwTheme
-- create identity column
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON

CREATE TABLE [dbo].[wwTheme1](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[name] [nvarchar](100) NOT NULL,
	[data] [nvarchar](max) NOT NULL,
	[whenUpdated] [datetime] NOT NULL,
	[updatedBy] [int] NOT NULL,
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

SET IDENTITY_INSERT dbo.[wwTheme1] ON
IF EXISTS ( SELECT  *
            FROM    dbo.[wwTheme] ) 
    INSERT  INTO dbo.[wwTheme1] ( [id], [name], [data], [whenUpdated], [updatedBy] )
            SELECT  [id], [name], [data], [whenUpdated], [updatedBy]
			FROM    dbo.[wwTheme] TABLOCKX
SET IDENTITY_INSERT dbo.[wwTheme1] OFF
go

DROP TABLE [dbo].[wwTheme]
EXEC sp_rename 'wwTheme1', 'wwTheme'

-- create PK, etc.
ALTER TABLE [dbo].[wwTheme] ADD  CONSTRAINT [pk_wwTheme] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

ALTER TABLE [dbo].[wwTheme]  WITH NOCHECK ADD  CONSTRAINT [wwTheme_1_ref] FOREIGN KEY([updatedBy])
REFERENCES [dbo].[wwUsers] ([userId])
GO

ALTER TABLE [dbo].[wwTheme] CHECK CONSTRAINT [wwTheme_1_ref]
GO

-- wwUserGroupMembers
ALTER TABLE [dbo].[wwUserGroupMembers] ADD  CONSTRAINT [pk_wwUserGroupMembers] PRIMARY KEY CLUSTERED 
(
	[groupId] ASC,
	[groupOrUserID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

ALTER TABLE [dbo].[wwUserGroupMembers]  WITH NOCHECK ADD  CONSTRAINT [wwUserGroupMembers_1_ref] FOREIGN KEY([groupId])
REFERENCES [dbo].[wwUserGroups] ([id])
GO

ALTER TABLE [dbo].[wwUserGroupMembers] CHECK CONSTRAINT [wwUserGroupMembers_1_ref]
GO

-- wwUserGroups
-- create identity column
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON

CREATE TABLE [dbo].[wwUserGroups1](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[owner] [int] NOT NULL,
	[name] [nvarchar](100) NOT NULL,
	[description] [nvarchar](255) NOT NULL,
) ON [PRIMARY]
GO

SET IDENTITY_INSERT dbo.[wwUserGroups1] ON
IF EXISTS ( SELECT  *
            FROM    dbo.[wwUserGroups] ) 
    INSERT  INTO dbo.[wwUserGroups1] ( [id], [owner], [name], [description] )
            SELECT  [id], [owner], [name], [description]
			FROM    dbo.[wwUserGroups] TABLOCKX
SET IDENTITY_INSERT dbo.[wwUserGroups1] OFF
go

DROP TABLE [dbo].[wwUserGroups]
EXEC sp_rename 'wwUserGroups1', 'wwUserGroups'

-- create PK, etc.
ALTER TABLE [dbo].[wwUserGroups] ADD  CONSTRAINT [pk_wwUserGroups] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

ALTER TABLE [dbo].[wwUserGroups]  WITH NOCHECK ADD  CONSTRAINT [wwUserGroups_1_ref] FOREIGN KEY([owner])
REFERENCES [dbo].[wwUsers] ([userId])
GO

ALTER TABLE [dbo].[wwUserGroups] CHECK CONSTRAINT [wwUserGroups_1_ref]
GO

SET ANSI_PADDING ON
GO

CREATE UNIQUE NONCLUSTERED INDEX [wwUserGroups_name] ON [dbo].[wwUserGroups]
(
	[name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

-- wwUserTokenStore
SET ANSI_PADDING ON
GO

ALTER TABLE [dbo].[wwUserTokenStore] ADD  CONSTRAINT [pk_wwUserTokenStore] PRIMARY KEY CLUSTERED 
(
	[userToken] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

ALTER TABLE [dbo].[wwUserTokenStore]  WITH NOCHECK ADD  CONSTRAINT [wwUserTokenStore_1_ref] FOREIGN KEY([userID])
REFERENCES [dbo].[wwUsers] ([userId])
GO

ALTER TABLE [dbo].[wwUserTokenStore] CHECK CONSTRAINT [wwUserTokenStore_1_ref]
GO

-- wwWidgetTemplates
-- create identity column
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON

CREATE TABLE [dbo].[wwWidgetTemplates1](
	[wTId] [int] IDENTITY(1,1) NOT NULL,
	[dirID] [int] NOT NULL,
	[name] [nvarchar](100) NOT NULL,
	[data] [nvarchar](max) NOT NULL,
	[owner] [int] NOT NULL,
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

SET IDENTITY_INSERT dbo.[wwWidgetTemplates1] ON
IF EXISTS ( SELECT  *
            FROM    dbo.[wwWidgetTemplates] ) 
    INSERT  INTO dbo.[wwWidgetTemplates1] ( [wTID], [dirID], [name], [data], [owner] )
            SELECT  [wTID], [dirID], [name], [data], [owner]
			FROM    dbo.[wwWidgetTemplates] TABLOCKX
SET IDENTITY_INSERT dbo.[wwWidgetTemplates1] OFF
go

DROP TABLE [dbo].[wwWidgetTemplates]
EXEC sp_rename 'wwWidgetTemplates1', 'wwWidgetTemplates'

-- create PK, etc.
ALTER TABLE [dbo].[wwWidgetTemplates] ADD  CONSTRAINT [pk_wwWidgetTemplates] PRIMARY KEY CLUSTERED 
(
	[wTId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

ALTER TABLE [dbo].[wwWidgetTemplates]  WITH NOCHECK ADD  CONSTRAINT [wwWidgetTemplates_1_ref] FOREIGN KEY([dirID])
REFERENCES [dbo].[wwDirTree] ([dirID])
GO

ALTER TABLE [dbo].[wwWidgetTemplates] CHECK CONSTRAINT [wwWidgetTemplates_1_ref]
GO

SET ANSI_PADDING ON
GO
CREATE UNIQUE NONCLUSTERED INDEX [wwWidgetTemplates_name] ON [dbo].[wwWidgetTemplates]
(
	[dirID] ASC,
	[name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO


-- wwWorkSpaceFavorities
ALTER TABLE [dbo].[wwWorkSpaceFavorites] ADD  CONSTRAINT [pk_wwWorkSpaceFavorites] PRIMARY KEY CLUSTERED 
(
	[userID] ASC,
	[wSID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

ALTER TABLE [dbo].[wwWorkSpaceFavorites]  WITH NOCHECK ADD  CONSTRAINT [wwWorkSpaceFavorites_1_ref] FOREIGN KEY([userID])
REFERENCES [dbo].[wwUsers] ([userId])
GO

ALTER TABLE [dbo].[wwWorkSpaceFavorites] CHECK CONSTRAINT [wwWorkSpaceFavorites_1_ref]
GO

-- wwWorkSpaceHomeDir
ALTER TABLE [dbo].[wwWorkSpaceHomeDir] ADD  CONSTRAINT [pk_wwWorkSpaceHomeDir] PRIMARY KEY CLUSTERED 
(
	[userID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

ALTER TABLE [dbo].[wwWorkSpaceHomeDir]  WITH NOCHECK ADD  CONSTRAINT [wwWorkSpaceHomeDir_1_ref] FOREIGN KEY([userID])
REFERENCES [dbo].[wwUsers] ([userId])
GO

ALTER TABLE [dbo].[wwWorkSpaceHomeDir] CHECK CONSTRAINT [wwWorkSpaceHomeDir_1_ref]
GO

-- wwWorkSpaceRecent
ALTER TABLE [dbo].[wwWorkSpaceRecent] ADD  CONSTRAINT [pk_wwWorkSpaceRecent] PRIMARY KEY CLUSTERED 
(
	[userID] ASC,
	[wSID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

ALTER TABLE [dbo].[wwWorkSpaceRecent]  WITH NOCHECK ADD  CONSTRAINT [wwWorkSpaceRecent_1_ref] FOREIGN KEY([userID])
REFERENCES [dbo].[wwUsers] ([userId])
GO

ALTER TABLE [dbo].[wwWorkSpaceRecent] CHECK CONSTRAINT [wwWorkSpaceRecent_1_ref]
GO

-- wwWorkspaces

-- create identity column first
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON

CREATE TABLE [dbo].[wwWorkspaces1](
	[wSID] [int] NOT NULL identity(1,1),
	[dirID] [int] NOT NULL,
	[name] [nvarchar](100) NOT NULL,
	[data] [nvarchar](max) NOT NULL,
	[owner] [int] NOT NULL,
	[dateCreated] [datetime] NOT NULL,
	[dateUpdated] [datetime] NULL,
	[updatedBy] [int] NULL,
	[idguid] [nvarchar](36) NOT NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

SET IDENTITY_INSERT dbo.[wwWorkspaces1] ON
IF EXISTS ( SELECT  *
            FROM    dbo.[wwWorkspaces] ) 
    INSERT  INTO dbo.[wwWorkspaces1] ( [wSID], [dirID], [name], [data], [owner], [dateCreated], [dateUpdated], [updatedBy], [idguid] )
            SELECT  [wSID], [dirID], [name], [data], [owner], [dateCreated], [dateUpdated], [updatedBy], [idguid]
			FROM    dbo.[wwWorkspaces] TABLOCKX
SET IDENTITY_INSERT dbo.[wwWorkspaces1] OFF
go

DROP TABLE [dbo].[wwWorkspaces]
EXEC sp_rename 'wwWorkspaces1', 'wwWorkspaces'

-- create primary key, etc.
ALTER TABLE [dbo].[wwWorkspaces] ADD  CONSTRAINT [pk_wwWorkspaces] PRIMARY KEY CLUSTERED 
(
	[wSID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

ALTER TABLE [dbo].[wwWorkspaces]  WITH NOCHECK ADD  CONSTRAINT [wwWorkspaces_1_ref] FOREIGN KEY([dirID])
REFERENCES [dbo].[wwDirTree] ([dirID])
GO

ALTER TABLE [dbo].[wwWorkspaces] CHECK CONSTRAINT [wwWorkspaces_1_ref]
GO

ALTER TABLE [dbo].[wwWorkspaces]  WITH NOCHECK ADD  CONSTRAINT [wwWorkspaces_2_ref] FOREIGN KEY([owner])
REFERENCES [dbo].[wwUsers] ([userId])
GO

ALTER TABLE [dbo].[wwWorkspaces] CHECK CONSTRAINT [wwWorkspaces_2_ref]
GO

ALTER TABLE [dbo].[wwWorkspaces]  WITH NOCHECK ADD  CONSTRAINT [wwWorkspaces_3_ref] FOREIGN KEY([updatedBy])
REFERENCES [dbo].[wwUsers] ([userId])
GO

ALTER TABLE [dbo].[wwWorkspaces] CHECK CONSTRAINT [wwWorkspaces_3_ref]
GO

SET ANSI_PADDING ON
GO
CREATE UNIQUE NONCLUSTERED INDEX [wwWorkspaces1] ON [dbo].[wwWorkspaces]
(
	[dirID] ASC,
	[name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

-- end of table preparations

