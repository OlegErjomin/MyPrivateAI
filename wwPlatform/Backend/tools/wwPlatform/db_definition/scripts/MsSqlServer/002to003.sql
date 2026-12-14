SET ANSI_PADDING OFF; /* to prevent MSSQLServer from appending spaces to columns */

if not exists (select 1 from sys.objects where object_id = object_id('wwLogging') and schema_id = schema_id(N'dbo'))
create table wwLogging(
  linenumber     int          null,
  level          int          null,
  username       nvarchar(32),
  userID         int          null,
  procid         int          null,
  thread         int          null,
  datetime       datetime     null,
  time           datetime     null,
  msg            nvarchar(max),
  callerClassNameElem nvarchar(max),
  callerPredicateNameElem nvarchar(max),
  callerCursorElem nvarchar(max)
);

if not exists (select 1 from sys.objects where object_id = object_id('wwErrorLog') and schema_id = schema_id(N'dbo'))
create table wwErrorLog(
  datetime       datetime     not null,
  level          int          not null,
  username       nvarchar(32),
  method         nvarchar(max),
  msg            nvarchar(max)
);

UPDATE [dbo].[wwVersion] SET VersionStr='0.03'
