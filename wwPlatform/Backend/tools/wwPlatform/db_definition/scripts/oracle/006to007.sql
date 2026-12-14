begin
  execute immediate 'drop index wwUsers_loweredEmail';
exception when others then null;
end;
/
begin
  execute immediate 'create index wwUsers_loweredEmail on wwUsers(loweredEmail)';
exception when others then null;
end;
/
/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwUsers  allocate extent
/

alter table wwUsers add LastAccessDate date null
/

update wwVersion set versionStr='0.07'
/
