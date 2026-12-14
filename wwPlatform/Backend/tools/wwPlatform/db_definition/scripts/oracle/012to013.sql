begin
  execute immediate 'create unique index wwDataSources_Name on wwDataSources(Name)';
exception when others then null;
end;
/

alter table wwDataSources  allocate extent
/

alter table wwResource ADD (dateUpdated date default sysdate not null, Thumbnail blob null)
/

update wwVersion set versionStr='0.13'
/
