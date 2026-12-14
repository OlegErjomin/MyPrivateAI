ALTER TABLE wwUsers ADD algorithm number(10) default 0 not null;
/

update wwVersion set versionStr='0.27'
/
