alter table wwWorkspaces add idguid nvarchar(36) not null default NEWID()

UPDATE [dbo].[wwVersion] SET VersionStr='0.26'
