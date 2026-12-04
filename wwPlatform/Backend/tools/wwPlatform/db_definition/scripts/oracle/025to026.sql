ALTER TABLE wwWorkspaces ADD idguid varchar2(36 char) default SYS_GUID() not null;
/

update wwVersion set versionStr='0.26'
/
