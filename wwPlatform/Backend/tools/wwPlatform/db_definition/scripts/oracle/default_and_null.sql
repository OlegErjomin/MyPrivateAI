CREATE OR REPLACE procedure validateColumn(doIt in varchar2, tName IN varchar2, cName IN varchar2, cLength IN number, cNull In varchar2, cDefault IN varchar2)
 IS
  sqltext varchar(16000);
  aDataType varchar(100);
  aDataLength number;
  aDataPrecision number;
  aNullable varchar(100);
  aDataDefault varchar(1000);
  no_col EXCEPTION;    
cursor COL is
    select data_type, data_length, data_precision, nullable, data_default from user_tab_columns where table_name = upper(tName) and column_name = upper(cName);
BEGIN
  open Col;
  fetch Col into aDataType, aDataLength, aDataPrecision, aNullable, aDataDefault ;
  if Col%NOTFOUND then
       DBMS_OUTPUT.PUT_LINE('-- no data for '|| tName || '.' ||cName || ';');
  else
        if aDataLength < cLength and aDataType = 'VARCHAR2' then
            sqlText := 'alter table '|| tName || ' modify ' || cName || ' varchar2(' || to_char(cLength) || ')';
             DBMS_OUTPUT.PUT_LINE(sqltext|| ';');
             if doIt = 'Y' then
                execute immediate sqltext;
            end if;
        end if;
      
        if aDataPrecision < cLength and aDataType = 'NUMBER' then
          if cLength <= 10 then            
            sqlText := 'alter table '|| tName || ' modify ' || cName || ' number(' || to_char(cLength) || ')';
          else
            if cLength = 20 then
              sqlText := 'alter table '|| tName || ' modify ' || cName || ' number(20,5)';
            else
              sqlText := '-';
            end if;
          end if;
           if sqlText <> '-' then
             DBMS_OUTPUT.PUT_LINE(sqltext|| ';');
             if doIt = 'Y' then
               execute immediate sqltext;
            end if;
          end if;
      end if;
      
        if aNullable <> cNull then
            if cNull = 'Y' then
                sqlText := 'alter table '|| tName || ' modify ' || cName || ' null';
            else
                sqlText := 'alter table '|| tName || ' modify ' || cName || ' not null';
            end if;
             DBMS_OUTPUT.PUT_LINE(sqltext|| ';');
             if doIt = 'Y' then
                execute immediate sqltext;
            end if;
      end if;
        
      if aDataDefault is null and  cDefault is not null  then
          if lower(cDefault) <> 'null' then
            if aDataType = 'VARCHAR2' or aDataType = 'CLOB'  then
                sqlText := 'alter table '|| tName || ' modify ' || cName || ' default '''||cDefault ||'''';
            else
                sqlText := 'alter table '|| tName || ' modify ' || cName || ' default '||cDefault ||'';
            end if;            
             DBMS_OUTPUT.PUT_LINE(sqltext|| ';');
             if doIt = 'Y' then
                execute immediate sqltext;
            end if;
          end if;
         end if;
      
      if aDataDefault is not null and cDefault is null  then
          if lower(aDataDefault) <> 'null' then
            sqlText := 'alter table '|| tName || ' modify ' || cName || ' default null';
             DBMS_OUTPUT.PUT_LINE(sqltext|| ';');
                 if doIt = 'Y' then
                    execute immediate sqltext;
                end if;
            end if;
      end if;
      
      if aDataDefault is not null and cDefault is not null  then
        if aDataDefault <> cDefault then
            if aDataType = 'VARCHAR2'  or aDataType = 'CLOB'  then
                if aDataDefault = ''''|| cDefault ||'''' then
                    sqlText := '-';
                else
                    sqlText := 'alter table '|| tName || ' modify ' || cName || ' default '''||cDefault ||'''';
                end if;
            else
                    sqlText := 'alter table '|| tName || ' modify ' || cName || ' default '||cDefault ||'';
            end if;            
            if sqlText <> '-' then
                DBMS_OUTPUT.PUT_LINE(sqltext|| ';');
                if doIt = 'Y' then
                    execute immediate sqltext;
                end if;
            end if;
         end if;
      end if;
      end if;
    
  close Col;
  END;
/

CREATE OR REPLACE PROCEDURE update_database(cDoIt in varchar2) IS
begin
--    validateColumn(cDoIt, 'wwVersion','dataVersion', 10, 'N', 0);
--    validateColumn(cDoIt, 'wwEntityModel','dataSourceId', 10, 'N', null);
--    validateColumn(cDoIt, 'wwEntityModel','updatedBy', 10, 'N', );
--    validateColumn(cDoIt, 'wwUsers','userId', 10, 'N', null);
--    validateColumn(cDoIt, 'wwUsers','isActive', 1, 'N', 1);
--    validateColumn(cDoIt, 'wwUsers','isLockedOut', 1, 'N', 0);
--    validateColumn(cDoIt, 'wwUsers','failedPasswordAttemptCount', 10, 'N', 0);
--    validateColumn(cDoIt, 'wwUsers','algorithm', 10, 'N', 0);
--    validateColumn(cDoIt, 'wwTheme','id', 10, 'N', null);
--    validateColumn(cDoIt, 'wwTheme','updatedBy', 10, 'N', );
--    validateColumn(cDoIt, 'wwUserGroups','id', 10, 'N', null);
--    validateColumn(cDoIt, 'wwUserGroups','owner', 10, 'N', );
--    validateColumn(cDoIt, 'wwUserGroupMembers','groupId', 10, 'N', );
--    validateColumn(cDoIt, 'wwUserGroupMembers','groupOrUserID', 10, 'N', null);
--    validateColumn(cDoIt, 'wwDirPermissionsDef','id', 10, 'N', null);
--    validateColumn(cDoIt, 'wwDBTableCounters','counter', 10, 'N', null);
--    validateColumn(cDoIt, 'wwRoles','id', 10, 'N', null);
--    validateColumn(cDoIt, 'wwRoles','permissions', 10, 'N', null);
--    validateColumn(cDoIt, 'wwDirPermissions','userID', 10, 'N', null);
--    validateColumn(cDoIt, 'wwDirPermissions','dirID', 10, 'N', null);
--    validateColumn(cDoIt, 'wwDirPermissions','permissionsAdded', 10, 'N', null);
--    validateColumn(cDoIt, 'wwDirPermissions','permissionsDenied', 10, 'N', null);
--    validateColumn(cDoIt, 'wwUserTokenStore','userID', 10, 'N', );
--    validateColumn(cDoIt, 'wwStateStorage','id', 10, 'N', null);
--    validateColumn(cDoIt, 'wwDirTree','dirID', 10, 'N', null);
--    validateColumn(cDoIt, 'wwDirTree','parent', 10, 'N', null);
--    validateColumn(cDoIt, 'wwDirTree','owner', 10, 'N', );
--    validateColumn(cDoIt, 'wwWorkspaces','wSID', 10, 'N', null);
--    validateColumn(cDoIt, 'wwWorkspaces','dirID', 10, 'N', );
--    validateColumn(cDoIt, 'wwWorkspaces','owner', 10, 'N', );
--    validateColumn(cDoIt, 'wwWorkspaces','updatedBy', 10, 'N', );
--    validateColumn(cDoIt, 'wwWorkSpaceFavorites','userID', 10, 'N', );
--    validateColumn(cDoIt, 'wwWorkSpaceFavorites','wSID', 10, 'N', );
--    validateColumn(cDoIt, 'wwWorkSpaceHomeDir','userID', 10, 'N', );
--    validateColumn(cDoIt, 'wwWorkSpaceHomeDir','dirID', 10, 'N', );
--    validateColumn(cDoIt, 'wwWorkSpaceRecent','userID', 10, 'N', );
--    validateColumn(cDoIt, 'wwWorkSpaceRecent','wSID', 10, 'N', );
--    validateColumn(cDoIt, 'wwWidgetTemplates','wTId', 10, 'N', null);
--    validateColumn(cDoIt, 'wwWidgetTemplates','dirID', 10, 'N', );
--    validateColumn(cDoIt, 'wwWidgetTemplates','owner', 10, 'N', );
--    validateColumn(cDoIt, 'wwImages','id', 10, 'N', null);
--    validateColumn(cDoIt, 'wwImages','image', 0, 'N', null);
--    validateColumn(cDoIt, 'wwAppPermissions','groupOrUserID', 10, 'N', null);
--    validateColumn(cDoIt, 'wwAppPermissions','permissionId', 10, 'N', null);
--    validateColumn(cDoIt, 'wwDataPermissions','dataPermissionID', 10, 'N', );
--    validateColumn(cDoIt, 'wwDataPermissions','userID', 10, 'N', null);
--    validateColumn(cDoIt, 'wwDataPermissionsDef','id', 10, 'N', null);
--    validateColumn(cDoIt, 'wwDataPermissionsDef','dataSourceId', 10, 'N', null);
--    validateColumn(cDoIt, 'wwDataPermissionsDef','dataPermissions', 10, 'N', null);
--    validateColumn(cDoIt, 'wwDataPermissionsDef','groupID', 10, 'N', null);
--    validateColumn(cDoIt, 'wwNewDevices','Id', 10, 'N', null);
--    validateColumn(cDoIt, 'wwNewDevices','UserID', 10, 'N', null);
--    validateColumn(cDoIt, 'wwNewDevices','Approved', 1, 'N', null);
--    validateColumn(cDoIt, 'wwDataSources','Id', 10, 'N', null);
--    validateColumn(cDoIt, 'wwDataSources','analyzeOnStartup', 1, 'N', null);
--    validateColumn(cDoIt, 'wwDataSources','serverType', 10, 'N', null);
--    validateColumn(cDoIt, 'wwResource','dirId', 10, 'N', );
--    validateColumn(cDoIt, 'wwResource','Data', 0, 'N', null);
--    validateColumn(cDoIt, 'wwResource','Thumbnail', 0, 'N', null);
--    validateColumn(cDoIt, 'wwEntityModelDiagram','dataSourceId', 10, 'N', );
--    validateColumn(cDoIt, 'wwWSUsage','UserID', 10, 'N', null);
--    validateColumn(cDoIt, 'wwWSUsage','WSID', 10, 'N', null);
--    validateColumn(cDoIt, 'wwSQLTests','Id', 10, 'N', null);
--    validateColumn(cDoIt, 'wwSQLTests','dataSourceId', 10, 'N', null);
--    validateColumn(cDoIt, 'wwSQLTestsParmValues','Id', 10, 'N', null);
--    validateColumn(cDoIt, 'wwSQLTestsParmValues','QueryID', 10, 'N', );
--    validateColumn(cDoIt, 'wwStatAQL','Id', 10, 'N', null);
--    validateColumn(cDoIt, 'wwStatSQL','Id', 10, 'N', null);
--    validateColumn(cDoIt, 'wwStatParams','Id', 10, 'N', null);
--    validateColumn(cDoIt, 'wwStatistics','ID', 10, 'N', null);
--    validateColumn(cDoIt, 'wwStatistics','AQLID', 10, 'N', );
--    validateColumn(cDoIt, 'wwStatistics','SQLID', 10, 'N', );
--    validateColumn(cDoIt, 'wwStatistics','ParamID', 10, 'N', );
--    validateColumn(cDoIt, 'wwStatistics','DataSourceID', 10, 'N', null);
--    validateColumn(cDoIt, 'wwStatistics','UserID', 10, 'N', );
--    validateColumn(cDoIt, 'wwStatistics','WSID', 10, 'N', null);
--    validateColumn(cDoIt, 'wwStatistics','WidgetID', 10, 'N', null);
--    validateColumn(cDoIt, 'wwStatistics','queryTime', 10, 'N', null);
--    validateColumn(cDoIt, 'wwStatistics','succeeded', 1, 'N', null);
--    validateColumn(cDoIt, 'wwStatErrors','Id', 10, 'N', null);
--    validateColumn(cDoIt, 'wwStatErrors','QueryID', 10, 'N', null);
--    validateColumn(cDoIt, 'wwExport','Id', 10, 'N', null);
--    validateColumn(cDoIt, 'wwSessionStore','SessionId', 10, 'N', null);
--    validateColumn(cDoIt, 'wwSessionStore','userId', 10, 'N', );
--    validateColumn(cDoIt, 'wwSessionStore','authSourceType', 10, 'N', null);
end;
/
set serveroutput on size 60000
exec update_database('N');
-- use 'Y' for immidate changes
