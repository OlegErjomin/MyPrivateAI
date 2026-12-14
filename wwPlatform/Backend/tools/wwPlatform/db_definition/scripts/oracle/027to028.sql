create table wwNewDevices(
  Id             number(10)   not null,
  UserID         number(10)   not null,
  Fingerprint    clob         not null,
  Time           date         not null,
  Token          clob         null,
  DeviceName     clob         not null,
  Approved       number(5)    not null
)
/

update wwVersion set versionStr='0.28'
/
