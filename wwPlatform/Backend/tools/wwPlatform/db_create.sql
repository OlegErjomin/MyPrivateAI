
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


/****** Object:  UserDefinedFunction [dbo].[EnumeratedDaysfromTo]    *********************************************/

CREATE Function [dbo].[EnumeratedDaysfromTo](@DateFrom date, @DateTo date)
  RETURNS @Array TABLE (Value date)
AS 
BEGIN
DECLARE
  @I date = @DateFrom
  WHILE @I <= @DateTo BEGIN
    INSERT @Array (Value) VALUES (@I)
    SET @I = DATEADD(day, 1, @I)
  END
  RETURN
END
GO


/****** Object:  Table [dbo].[wwVersion]    ************************************************************************/
CREATE TABLE [dbo].[wwVersion](
	[VersionStr] [nvarchar](10) NOT NULL
) ON [PRIMARY]

INSERT INTO [dbo].[wwVersion]
           ([VersionStr])
     VALUES
           ( '0.02' )
GO



/****** Object:  Table [dbo].[wwEntityModel]    Script Date: 09-03-2015 21:03:57 ******/

CREATE TABLE [dbo].[wwEntityModel](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[Data] [ntext] NOT NULL,
	[DateSaved] [datetime] NOT NULL,
 CONSTRAINT [PK_wwEntityModel] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO

SET IDENTITY_INSERT [dbo].[wwEntityModel] ON;
INSERT INTO [dbo].[wwEntityModel]
           ([ID], [Data], [DateSaved])
     VALUES
           ( 1, '{"EntityList":[]}', getdate() )
SET IDENTITY_INSERT [dbo].[wwEntityModel] OFF;



/****** Object:  Table [dbo].[wwTheme]    ************************************************************************/
CREATE TABLE [dbo].wwTheme(
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[Name] [nvarchar](100) NOT NULL,
	[Data] [ntext] NOT NULL,
	[WhenUpdated] [datetime] NOT NULL,
	[UpdatedBy] [int] NOT NULL,
 CONSTRAINT [PK_wwTheme] PRIMARY KEY CLUSTERED
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

CREATE UNIQUE NONCLUSTERED INDEX [wwTheme-Name] ON [dbo].[wwTheme]
(
	[Name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO


/****** Object:  Table [dbo].[wwUserGroups]    ************************************************************************/
CREATE TABLE [dbo].[wwUserGroups](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[Owner] [int]  NOT NULL,
	[Name] [nvarchar](100) NOT NULL,
	[Description] [nvarchar](255) NOT NULL,
 CONSTRAINT [PK_wwUserGroups] PRIMARY KEY CLUSTERED
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

CREATE UNIQUE NONCLUSTERED INDEX [wwUserGroups-Name] ON [dbo].[wwUserGroups]
(
	[Name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO



SET IDENTITY_INSERT [dbo].[wwUserGroups] ON;
INSERT INTO [dbo].[wwUserGroups]
           ([ID], [Owner], [Name], [Description])
     VALUES
           ( 1, 1, 'Everyone', ''),
           ( 2, 1, 'Administrators', '')
SET IDENTITY_INSERT [dbo].[wwUserGroups] OFF;

GO


/****** Object:  Table [dbo].[wwUserGroupMembers]    ************************************************************************/
CREATE TABLE [dbo].[wwUserGroupMembers](
	[GroupID] [int] NOT NULL,
	[GroupOrUserID] [int] NOT NULL
) ON [PRIMARY]
GO

INSERT INTO [dbo].[wwUserGroupMembers]
           ([GroupID], [GroupOrUserID])
     VALUES
           ( 1, 1),  /* Add administrator to both Administrators and everyone */
           ( 2, 1)
GO


/****** Object:  Table [dbo].[wwUsers]    ************************************************************************/
CREATE TABLE [dbo].[wwUsers](
	[UserID] [int] IDENTITY(1,1) NOT NULL,
	[LoweredLogin] [nvarchar](100) NOT NULL,
	[DisplayName] [nvarchar](100) NOT NULL,
	[LoweredEmail] [nvarchar](100) NOT NULL,
	[Password] [nvarchar](255) NOT NULL,
	[IsActive] [bit] NOT NULL,
	[IsLockedOut] [bit] NOT NULL,
	[CreateDate] [datetime] NOT NULL,
	[LastLoginDate] [datetime] NULL,
	[LastPasswordChangeDate] [datetime] NULL,
	[LastLockoutDate] [datetime] NULL,
	[FailedPasswordAttemptCount] [int] NULL,
	[TimeStampPWReset] [datetime] NULL,
	[TokenForPWReset] [nvarchar](100) NULL,
 CONSTRAINT [PK_Users] PRIMARY KEY CLUSTERED 
(
	[UserID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE UNIQUE NONCLUSTERED INDEX [wwUsers-login] ON [dbo].[wwUsers]
(
	[LoweredLogin] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

CREATE UNIQUE NONCLUSTERED INDEX [wwUsers-displayname] ON [dbo].[wwUsers]
(
	[DisplayName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

CREATE UNIQUE NONCLUSTERED INDEX [wwUsers-email] ON [dbo].[wwUsers]
(
	[LoweredEmail] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO


SET IDENTITY_INSERT [dbo].[wwUsers] ON;
INSERT INTO [dbo].[wwUsers]
           ([UserID],[LoweredLogin],[DisplayName],[LoweredEmail],[Password],[IsActive],[IsLockedOut],[CreateDate])
     VALUES
           ( 1, 'administrator', 'Administrator', 'pdc@pdc.dk', 't2NMvBNKu31qINdcESzViSb58yrmFAO/v+o0QA==', 'true', 'false', getdate() )
SET IDENTITY_INSERT [dbo].[wwUsers] OFF;
GO


/****** Object:  Table [dbo].[wwPermissions]    ************************************************************************/
CREATE TABLE [dbo].[wwPermissions](
	[ID] [int] NOT NULL,
	[Description] [nvarchar](20) NOT NULL,
 CONSTRAINT [PK_wwPermissions] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

INSERT INTO [dbo].[wwPermissions]
           ([ID], [Description])
     VALUES
           ( 1, 'View'),
           ( 2, 'Edit Own'),
           ( 4, 'Edit All'),
           ( 8, 'Manage Folders')
GO



/****** Object:  Table [dbo].[wwRoles]    ************************************************************************/
CREATE TABLE [dbo].[wwRoles](
	[ID] [int] NOT NULL,
	[Name] [nvarchar](100) NOT NULL,
	[Permissions] [int] NOT NULL,
 CONSTRAINT [PK_wwRoles] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

INSERT INTO [dbo].[wwRoles]
           ([ID], [Name], [Permissions])
     VALUES
	   ( 1, 'Super User', 15),
	   ( 2, 'Power User', 3),
	   ( 3, 'Normal User', 1)
GO



/****** Object:  Table [dbo].[wwDirPermissions]    ************************************************************************/
CREATE TABLE [dbo].[wwDirPermissions](
	[UserID] [int] NOT NULL,
	[DirID] [int] NOT NULL,
	[PermissionsAdded] [int] NOT NULL,
	[PermissionsDenied] [int] NOT NULL,
 CONSTRAINT [PK_wwFolderPermissions] PRIMARY KEY CLUSTERED 
(
	[UserID] ASC,
	[DirID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

INSERT INTO [dbo].[wwDirPermissions]
           ([UserID], [DirID], [PermissionsAdded], [PermissionsDenied] )
     VALUES
	   ( -1, 1, 1, 0),  /* Everyone has view permissions */
	   ( -1, 2, 1, 0),
	   ( -2, 1, 15, 0),  /* Administrators has all permissions */
	   ( -2, 2, 15, 0)
GO



/****** Object:  Table [dbo].[wwUserTokenStore]  ************************************************************************/
CREATE TABLE [dbo].[wwUserTokenStore](
	[UserToken] [nchar](22) NOT NULL,
	[LastUsed] [datetime] NOT NULL,
	[UserID] [int] NOT NULL,
 CONSTRAINT [PK_wwUserTokenStore] PRIMARY KEY CLUSTERED 
(
	[UserToken] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO



/****** Object:  Table [dbo].[wwStateStorage]  ************************************************************************/
CREATE TABLE [dbo].[wwStateStorage](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[Data] [ntext] NOT NULL,
	[DateReferred] [datetime] NULL,
 CONSTRAINT [PK_wwStateStorage] PRIMARY KEY CLUSTERED
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO




/****** Object:  Table [dbo].[wwDirTree]     ************************************************************************/
CREATE TABLE [dbo].[wwDirTree](
	[DirID] [int] IDENTITY(1,1) NOT NULL,
	[Name] [nvarchar](100) NOT NULL,
	[Parent] [int] NOT NULL,
	[Owner] [int] NOT NULL,
 CONSTRAINT [PK_wwDirTree] PRIMARY KEY CLUSTERED
(
	[DirID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO


CREATE UNIQUE NONCLUSTERED INDEX [wwDirTree-ParentName] ON [dbo].[wwDirTree]
(
	[Parent] ASC,
	[Name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO


INSERT INTO [dbo].[wwDirTree]
	([Name],[Parent],[Owner])
     VALUES
	('WorkSpaces',0,0),
	('WidgetTemplates',0,0),
	('Default',1,0),
	('Users',1,0)
GO



/****** Object:  Table [dbo].[wwWorkSpaceHomeDir]    ************************************************************************/
CREATE TABLE [dbo].[wwWorkSpaceHomeDir](
	[UserID] [int] NOT NULL,
	[DirID] [int] NOT NULL,
 CONSTRAINT [PK_wwWorkSpaceHomeDir] PRIMARY KEY CLUSTERED
(
	[UserID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO



/****** Object:  Table [dbo].[wwWorkSpaceFavorites]    ************************************************************************/
CREATE TABLE [dbo].[wwWorkSpaceFavorites](
	[UserID] [int] NOT NULL,
	[WSID] [int] NOT NULL,
	[Name] [nchar](100) NOT NULL,
 CONSTRAINT [PK_wwWorkSpaceFavorites] PRIMARY KEY CLUSTERED
(
	[UserID] ASC,
	[WSID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO



/****** Object:  Table [dbo].[wwWorkSpaceRecent]    ************************************************************************/
CREATE TABLE [dbo].[wwWorkSpaceRecent](
	[UserID] [int] NOT NULL,
	[WSID] [int] NOT NULL,
	[TimeAccessed] [datetime] NOT NULL,
 CONSTRAINT [PK_wwWorkSpaceRecent] PRIMARY KEY CLUSTERED 
(
	[UserID] ASC,
	[WSID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO



/****** Object:  Table [dbo].[wwWidgetTemplates]     ************************************************************************/
CREATE TABLE [dbo].[wwWidgetTemplates](
	[WTId] [int] IDENTITY(1000,1) NOT NULL,
	[DirID] [int] NOT NULL,
	[Name] [nvarchar](100) NOT NULL,
	[Data] [ntext] NOT NULL,
	[Owner] [int] NOT NULL,
 CONSTRAINT [PK_wwWidgetTemplates] PRIMARY KEY CLUSTERED
(
	[WTId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


CREATE UNIQUE NONCLUSTERED INDEX [wwWidgetTemplates-DirIDName] ON [dbo].[wwWidgetTemplates]
(
	[DirID] ASC,
	[Name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO




/****** Object:  Table [dbo].[wwWorkspaces]    ************************************************************************/
CREATE TABLE [dbo].[wwWorkspaces](
	[WSID] [int] IDENTITY(1,1) NOT NULL,
	[DirID] [int] NOT NULL,
	[Name] [nvarchar](100) NOT NULL,
	[Data] [ntext] NOT NULL,
	[Owner] [int] NOT NULL,
	[DateCreated] [datetime] NOT NULL,
	[DateUpdated] [datetime] NULL,
	[UpdatedBy] [int] NULL,
 CONSTRAINT [PK_wwWorkspaces] PRIMARY KEY CLUSTERED
(
	[WSID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO


CREATE UNIQUE NONCLUSTERED INDEX [wwWorkspaces-DirIDName] ON [dbo].[wwWorkspaces]
(
	[DirID] ASC,
	[Name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

/****** Object:  Table [dbo].[wwImages]    Script Date: 2/6/2015 2:40:14 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[wwImages](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[Name] [nvarchar](255) NOT NULL,
	[Prefix] [nvarchar](1024) NOT NULL,
	[MIME] [nvarchar](50) NOT NULL,
	[Image] [image] NOT NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

