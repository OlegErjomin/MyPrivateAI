ALTER TABLE wwUsers ADD objectGUID nvarchar(36) null;

UPDATE [dbo].[wwVersion] SET VersionStr='0.15';
