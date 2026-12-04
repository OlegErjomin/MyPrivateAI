-- wwAppPermissions

-- Add identity column and SysUser/SysDeleted
ALTER Table [wwAppPermissions] Add Id int Identity(1,1) -- check if already exists
ALTER TABLE [wwAppPermissions] ADD SysDeleted numeric(5,0) NOT NULL default 0;
ALTER TABLE [wwAppPermissions] ADD SysUser numeric(10,0) NOT NULL default 0;

-- Make table system-versioned
alter table [wwAppPermissions]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);
alter table dbo.[wwAppPermissions]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwAppPermissions_jnl]));

-- wwTheme

-- Make table system-versioned
alter table [wwTheme]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);
alter table dbo.[wwTheme]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwTheme_jnl]));

-- wwWorkSpaceRecent

-- Add identity column and SysUser/SysDeleted
ALTER Table [wwWorkSpaceRecent] Add Id int Identity(1,1) -- check if already exists
ALTER TABLE [wwWorkSpaceRecent] ADD SysDeleted numeric(5,0) NOT NULL default 0;
ALTER TABLE [wwWorkSpaceRecent] ADD SysUser numeric(10,0) NOT NULL default 0;

-- Make table system-versioned
alter table [wwWorkSpaceRecent]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);
alter table dbo.[wwWorkSpaceRecent]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwWorkSpaceRecent_jnl]));

-- wwWorkSpaceFavorites

-- Add identity column and SysUser/SysDeleted
ALTER Table [wwWorkSpaceFavorites] Add Id int Identity(1,1) -- check if already exists
ALTER TABLE [wwWorkSpaceFavorites] ADD SysDeleted numeric(5,0) NOT NULL default 0;
ALTER TABLE [wwWorkSpaceFavorites] ADD SysUser numeric(10,0) NOT NULL default 0;

-- Make table system-versioned
alter table [wwWorkSpaceFavorites]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);
alter table dbo.[wwWorkSpaceFavorites]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwWorkSpaceFavorites_jnl]));

-- wwWorkSpaces

-- Add identity column and SysUser/SysDeleted
ALTER TABLE [wwWorkSpaces] ADD SysDeleted numeric(5,0) NOT NULL default 0;
ALTER TABLE [wwWorkSpaces] ADD SysUser numeric(10,0) NOT NULL default 0;

-- Make table system-versioned
alter table [wwWorkSpaces]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);
alter table dbo.[wwWorkSpaces]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwWorkSpaces_jnl]));

-- wwWidgetTemplates

-- Add identity column and SysUser/SysDeleted
ALTER TABLE [wwWidgetTemplates] ADD SysDeleted numeric(5,0) NOT NULL default 0;
ALTER TABLE [wwWidgetTemplates] ADD SysUser numeric(10,0) NOT NULL default 0;

-- Make table system-versioned
alter table [wwWidgetTemplates]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);
alter table dbo.[wwWidgetTemplates]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwWidgetTemplates_jnl]));

-- wwStateStorage

-- Add identity column and SysUser/SysDeleted
ALTER TABLE [wwStateStorage] ADD SysDeleted numeric(5,0) NOT NULL default 0;
ALTER TABLE [wwStateStorage] ADD SysUser numeric(10,0) NOT NULL default 0;

-- Make table system-versioned
alter table [wwStateStorage]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);
alter table dbo.[wwStateStorage]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwStateStorage_jnl]));

-- wwDataPermissions

-- Add identity column and SysUser/SysDeleted
ALTER Table [wwDataPermissions] Add Id int Identity(1,1) -- check if already exists
ALTER TABLE [wwDataPermissions] ADD SysDeleted numeric(5,0) NOT NULL default 0;
ALTER TABLE [wwDataPermissions] ADD SysUser numeric(10,0) NOT NULL default 0;

-- Make table system-versioned
alter table [wwDataPermissions]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);

-- primary key should be defined
ALTER TABLE [dbo].[wwDataPermissions] ADD  CONSTRAINT [pk_wwDataPermissions] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

alter table dbo.[wwDataPermissions]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwDataPermissions_jnl]));

-- wwDataPermissionsDef

-- Add identity column and SysUser/SysDeleted
ALTER TABLE [wwDataPermissionsDef] ADD SysDeleted numeric(5,0) NOT NULL default 0;
ALTER TABLE [wwDataPermissionsDef] ADD SysUser numeric(10,0) NOT NULL default 0;

-- Make table system-versioned
alter table [wwDataPermissionsDef]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);

alter table dbo.[wwDataPermissionsDef]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwDataPermissionsDef_jnl]));

-- wwAppSettings

-- Add identity column and SysUser/SysDeleted
ALTER Table [wwAppSettings] Add Id int Identity(1,1) -- check if already exists
ALTER TABLE [wwAppSettings] ADD SysDeleted numeric(5,0) NOT NULL default 0;
ALTER TABLE [wwAppSettings] ADD SysUser numeric(10,0) NOT NULL default 0;

-- Make table system-versioned
alter table [wwAppSettings]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);

-- primary key should be defined
ALTER TABLE [dbo].[wwAppSettings] ADD  CONSTRAINT [pk_wwAppSettings] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

alter table dbo.[wwAppSettings]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwAppSettings_jnl]));


-- wwDataSources

-- Add identity column and SysUser/SysDeleted
ALTER TABLE [wwDataSources] ADD SysDeleted numeric(5,0) NOT NULL default 0;
ALTER TABLE [wwDataSources] ADD SysUser numeric(10,0) NOT NULL default 0;

-- Make table system-versioned
alter table [wwDataSources]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);

alter table dbo.[wwDataSources]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwDataSources_jnl]));

-- wwEntityModel

-- Add identity column and SysUser/SysDeleted
ALTER TABLE [wwEntityModel] ADD SysDeleted numeric(5,0) NOT NULL default 0;
ALTER TABLE [wwEntityModel] ADD SysUser numeric(10,0) NOT NULL default 0;

-- Make table system-versioned
alter table [wwEntityModel]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);

alter table dbo.[wwEntityModel]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwEntityModel_jnl]));

-- wwEntityModelDiagram

-- Add identity column and SysUser/SysDeleted
ALTER TABLE [wwEntityModelDiagram] ADD SysDeleted numeric(5,0) NOT NULL default 0;
ALTER TABLE [wwEntityModelDiagram] ADD SysUser numeric(10,0) NOT NULL default 0;

-- Make table system-versioned
alter table [wwEntityModelDiagram]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);

alter table dbo.[wwEntityModelDiagram]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwEntityModelDiagram_jnl]));

-- wwDirTree

-- Add identity column and SysUser/SysDeleted
ALTER TABLE [wwDirTree] ADD SysDeleted numeric(5,0) NOT NULL default 0;
ALTER TABLE [wwDirTree] ADD SysUser numeric(10,0) NOT NULL default 0;

-- Make table system-versioned
alter table [wwDirTree]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);

alter table dbo.[wwDirTree]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwDirTree_jnl]));

-- wwDirPermissionsDef

-- Add identity column and SysUser/SysDeleted
ALTER TABLE [wwDirPermissionsDef] ADD SysDeleted numeric(5,0) NOT NULL default 0;
ALTER TABLE [wwDirPermissionsDef] ADD SysUser numeric(10,0) NOT NULL default 0;

-- Make table system-versioned
alter table [wwDirPermissionsDef]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);

alter table dbo.[wwDirPermissionsDef]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwDirPermissionsDef_jnl]));

-- wwDirPermissions

-- Add identity column and SysUser/SysDeleted
ALTER TABLE [wwDirPermissions] ADD SysDeleted numeric(5,0) NOT NULL default 0;
ALTER TABLE [wwDirPermissions] ADD SysUser numeric(10,0) NOT NULL default 0;

-- Make table system-versioned
alter table [wwDirPermissions]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);

alter table dbo.[wwDirPermissions]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwDirPermissions_jnl]));

-- wwImages

-- Add identity column and SysUser/SysDeleted
ALTER TABLE [wwImages] ADD SysDeleted numeric(5,0) NOT NULL default 0;
ALTER TABLE [wwImages] ADD SysUser numeric(10,0) NOT NULL default 0;

-- Make table system-versioned
alter table [wwImages]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);

alter table dbo.[wwImages]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwImages_jnl]));

-- wwResource

-- Add identity column and SysUser/SysDeleted
ALTER Table [wwResource] Add Id int Identity(1,1) -- check if already exists
ALTER TABLE [wwResource] ADD SysDeleted numeric(5,0) NOT NULL default 0;
ALTER TABLE [wwResource] ADD SysUser numeric(10,0) NOT NULL default 0;

-- Make table system-versioned
alter table [wwResource]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);

-- primary key should be defined
ALTER TABLE [dbo].[wwResource] ADD  CONSTRAINT [pk_wwResource] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

alter table dbo.[wwResource]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwResource_jnl]));

-- wwUserTokenStore

-- Add identity column and SysUser/SysDeleted
ALTER TABLE [wwUserTokenStore] ADD SysDeleted numeric(5,0) NOT NULL default 0;
ALTER TABLE [wwUserTokenStore] ADD SysUser numeric(10,0) NOT NULL default 0;

-- Make table system-versioned
alter table [wwUserTokenStore]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);

alter table dbo.[wwUserTokenStore]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwUserTokenStore_jnl]));

-- wwUserGroupMembers

-- Add identity column and SysUser/SysDeleted
ALTER TABLE [wwUserGroupMembers] ADD SysDeleted numeric(5,0) NOT NULL default 0;
ALTER TABLE [wwUserGroupMembers] ADD SysUser numeric(10,0) NOT NULL default 0;

-- Make table system-versioned
alter table [wwUserGroupMembers]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);

alter table dbo.[wwUserGroupMembers]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwUserGroupMembers_jnl]));

-- wwUserGroups

-- Add identity column and SysUser/SysDeleted
ALTER TABLE [wwUserGroups] ADD SysDeleted numeric(5,0) NOT NULL default 0;
ALTER TABLE [wwUserGroups] ADD SysUser numeric(10,0) NOT NULL default 0;

-- Make table system-versioned
alter table [wwUserGroups]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);

alter table dbo.[wwUserGroups]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwUserGroups_jnl]));

-- wwUsers

-- Add identity column and SysUser/SysDeleted
ALTER TABLE [wwUsers] ADD SysDeleted numeric(5,0) NOT NULL default 0;
ALTER TABLE [wwUsers] ADD SysUser numeric(10,0) NOT NULL default 0;

-- Make table system-versioned
alter table [wwUsers]
  add
    SysStartTime datetime2 generated always as row start not null default getutcdate(),
    SysEndTime   datetime2 generated always as row end   not null default convert(datetime2, '9999-12-31 23:59:59.9999999'),
    period for system_time (SysStartTime, SysEndTime);

alter table dbo.[wwUsers]
  set (system_versioning = on (HISTORY_TABLE = dbo.[wwUsers_jnl]));
