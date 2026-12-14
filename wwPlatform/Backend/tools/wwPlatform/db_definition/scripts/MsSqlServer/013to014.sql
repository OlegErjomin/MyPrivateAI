ALTER TABLE wwVersion ADD dataVersion integer NOT NULL default 1;

UPDATE [dbo].[wwVersion] SET VersionStr='0.14';
