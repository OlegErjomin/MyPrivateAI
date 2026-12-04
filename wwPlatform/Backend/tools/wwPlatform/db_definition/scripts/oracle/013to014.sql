ALTER TABLE wwVersion ADD dataVersion integer default 1 not null;
/

update wwVersion set versionStr='0.14'
/
