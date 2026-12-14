create or replace procedure pdc_create_index(indexname in varchar2, uniq in varchar2, tablename in varchar2, columnlist in varchar2) is
  ic number;
  C2 INTEGER := DBMS_SQL.OPEN_CURSOR;
  fdbk INTEGER;
  uniquetxt varchar2(20);
begin
  if uniq is not null then
    uniquetxt := ' UNIQUE ';
  else
    uniquetxt := ' ';
  end if;
  select count(*) into ic from user_indexes where index_name = UPPER(indexname) ;
  if (ic = 0) then
    DBMS_SQL.PARSE(C2, 'create'|| uniquetxt||'index ' || indexname|| ' on ' || tablename || '('||columnlist||')', DBMS_SQL.NATIVE);
    fdbk := DBMS_SQL.EXECUTE (C2);
    DBMS_SQL.CLOSE_CURSOR (C2);   
    DBMS_OUTPUT.PUT_LINE(uniquetxt||upper(indexname)||' CREATED');
  ELSE
    DBMS_OUTPUT.PUT_LINE(uniquetxt||upper(indexname)||' EXISTS');
  end if;
end;
/

/*  candidate key  */
EXEC PDC_CREATE_INDEX('wwUsers_loweredLogin','','wwUsers','loweredLogin');

/*  candidate key  */
EXEC PDC_CREATE_INDEX('wwUsers_displayName','','wwUsers','displayName');

/*  candidate key  */
EXEC PDC_CREATE_INDEX('wwUsers_loweredEmail','','wwUsers','loweredEmail');

/*  candidate key  */
EXEC PDC_CREATE_INDEX('wwTheme_name','','wwTheme','name');

/*  candidate key  */
EXEC PDC_CREATE_INDEX('wwUserGroups_name','','wwUserGroups','name');

/*  candidate key  */
EXEC PDC_CREATE_INDEX('wwWorkspaces1','','wwWorkspaces','dirID,name');

/*  candidate key  */
EXEC PDC_CREATE_INDEX('wwWidgetTemplates_name','','wwWidgetTemplates','dirID,name');

/*  candidate key  */
EXEC PDC_CREATE_INDEX('wwDataSources_Name','','wwDataSources','Name');

/*  candidate key  */
EXEC PDC_CREATE_INDEX('wwStatAQL_Hash','','wwStatAQL','Hash');

/*  candidate key  */
EXEC PDC_CREATE_INDEX('wwStatSQL_Hash','','wwStatSQL','Hash');

/*  candidate key  */
EXEC PDC_CREATE_INDEX('wwStatParams_Hash','','wwStatParams','Hash');

