
create table wwSessionStore(
  SessionId      number(10)   not null,
  userId         number(10)   not null, /* foreign key to wwUsers.userId */
  authSourceType number(10)   not null,
  authSourceId   varchar2(255 char),
  samlSessionIndex varchar2(50 char),
  samlSubject    varchar2(255 char),
  oidTokens      varchar2(4000 char),
  refreshToken   varchar2(64 char) not null,
  prevRefreshToken varchar2(64 char),
  issuedAt       date         not null,
  lastUsedAt     date         not null,
  expiresAt      date         not null,
  idleExpiresAt  date         not null,
  prevExpiresAt  date         null,
 constraint pk_wwSessionStore
        primary key (SessionId)  /* defined as databasekey */ )
/

comment on column wwSessionStore.userId IS 'foreign key to wwUsers.userId'
/


create sequence seq_wwSessionStore Start With 3601
/

create or replace trigger trg_id_wwSessionStore
  before insert on wwSessionStore
  for each row
  begin
    select seq_wwSessionStore.nextval into :new.SessionId from dual;
  end;
/

/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwSessionStore  allocate extent
/

update wwVersion set versionStr='0.35'
/
