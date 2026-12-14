if exists (select 1 from sys.indexes where name = 'wwUsers_loweredEmail' and object_id = object_id('wwUsers'))
drop index wwUsers.wwUsers_loweredEmail

if exists (select 1 from sys.indexes where name = 'wwUsers-email' and object_id = object_id('wwUsers'))
drop index wwUsers.[wwUsers-email]

if not exists (select 1 from sys.indexes where name = 'wwUsers_loweredEmail' and object_id = object_id('wwUsers'))
create index wwUsers_loweredEmail on wwUsers(loweredEmail);

ALTER TABLE wwUsers ADD LastAccessDate datetime;

UPDATE [dbo].[wwVersion] SET VersionStr='0.07'
