if not exists (select * from dbo.sysobjects where id = object_id('wwSessionStore'))
create table wwSessionStore(
  SessionId      int          identity(1,1)  not null,
  userId         int          not null, /* foreign key to wwUsers.userId */
  authSourceType int          not null,
  authSourceId   nvarchar(255),
  samlSessionIndex nvarchar(50),
  samlSubject    nvarchar(255),
  oidTokens      nvarchar(4000),
  refreshToken   nvarchar(64) not null,
  prevRefreshToken nvarchar(64),
  issuedAt       datetime     not null,
  lastUsedAt     datetime     not null,
  expiresAt      datetime     not null,
  idleExpiresAt  datetime     not null,
  prevExpiresAt  datetime     null,
 constraint pk_wwSessionStore
        primary key (SessionId)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwSessionStore') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwSessionStore') and name ='userId'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwSessionStore','column','userId'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId', 'user', dbo, 'table', 'wwSessionStore','column','userId'


UPDATE [dbo].[wwVersion] SET VersionStr='0.35';
