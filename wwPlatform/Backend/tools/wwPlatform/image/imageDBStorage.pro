% Copyright PDC

namespace wwPlatform

implement imageDBStorage
    open core

facts
    db_ConnectionString : string.

clauses
    new(Connection) :-
        db_ConnectionString := Connection.

constants
    sql_InsertImage = @"INSERT INTO [dbo].[wwImages]([name],[prefix],[mime],[image]) VALUES (?,?,?,?)".
    sql_InsertImageSystemVersioned = @"INSERT INTO [dbo].[wwImages]([name],[prefix],[mime],[image],[SysUser]) VALUES (?,?,?,?,?)".
    sql_UpdateImage = @"UPDATE [dbo].[wwImages] SET [mime] = ? [image] = ?        WHERE name=? AND prefix=?".
    sql_UpdateImageSystemVersioned = @"UPDATE [dbo].[wwImages] SET [mime] = ?, [image] = ?, [SysUser] = ?  WHERE name=? AND prefix=?".

predicates
    doUpdate : (string Name, string Kind, string Mime, binary Data, integer CurrentUser).
    doInsert : (string Name, string Kind, string Mime, binary Data, integer CurrentUser).

clauses
    update(Name, Kind, MIME, Data, CurrentUser) :-
        if existsImage(Name, Kind) then
            doUpdate(Name, Kind, Mime, Data, CurrentUser)
        else
            doInsert(Name, Kind, MIME, Data, CurrentUser)
        end if.

    doUpdate(Name, Kind, MIME, Data, CurrentUser) :-
        OdbcConnection = connect(),
        try
            if dataSources::isSysUserExists(ODBCConnection, "wwImages") then
                Stmt =
                    OdbcConnection:execDirect(sql_UpdateImageSystemVersioned,
                        [string(MIME), binary(Data), string(Name), string(Kind), integer(CurrentUser)])
            else
                Stmt = OdbcConnection:execDirect(sql_UpdateImage, [string(MIME), binary(Data), string(Name), string(Kind)])
            end if,
            Stmt:free()
        finally
            OdbcConnection:disconnect()
        end try.

    doInsert(Name, Kind, MIME, Data, CurrentUser) :-
        OdbcConnection = connect(),
        try
            if dataSources::isSysUserExists(ODBCConnection, "wwImages") then
                Stmt =
                    OdbcConnection:execDirect(sql_InsertImageSystemVersioned,
                        [string(Name), string(Kind), string(MIME), binary(Data), integer(CurrentUser)])
            else
                Stmt = OdbcConnection:execDirect(sql_InsertImage, [string(Name), string(Kind), string(MIME), binary(Data)])
            end if,
            Stmt:free()
        finally
            OdbcConnection:disconnect()
        end try.

constants
    sql_DeleteImage = @"DELETE dbo.wwImages WHERE name=? AND prefix=?".

clauses
    delete(Name, Kind) :-
        OdbcConnection = connect(),
        try
            Stmt = OdbcConnection:execDirect(sql_DeleteImage, [string(Name), string(Kind)]),
            Stmt:free()
        finally
            OdbcConnection:disconnect()
        end try.

constants
    sql_RenameImage = @"UPDATE [dbo].[wwImages] SET [name] = ? WHERE name=? AND prefix=?".
    sql_RenameImageSystemVersioned = @"UPDATE [dbo].[wwImages] SET [name] = ?, [SysUser]  ? WHERE name=? AND prefix=?".

clauses
    rename(OldName, Kind, NewName, CurrentUser) :-
        OdbcConnection = connect(),
        try
            if dataSources::isSysUserExists(ODBCConnection, "wwImages") then
                Stmt =
                    OdbcConnection:execDirect(sql_RenameImageSystemVersioned, [string(OldName), string(Kind), string(NewName), integer(CurrentUser)])
            else
                Stmt = OdbcConnection:execDirect(sql_RenameImage, [string(OldName), string(Kind), string(NewName)])
            end if,
            Stmt:free()
        finally
            OdbcConnection:disconnect()
        end try.

constants
    sql_getAllImagesOfKind = @"SELECT name FROM dbo.wwImages WHERE prefix=?".

clauses
    getAll(Kind) = List :-
        OdbcConnection = connect(),
        try
            Stmt = OdbcConnection:execDirect(sql_getAllImagesOfKind, [string(Kind)]),
            try
                List =
                    [ Name ||
                        Stmt:fetch_nd(),
                        Name = Stmt:getColumnValue_string(1)
                    ]
            finally
                Stmt:free()
            end try
        finally
            OdbcConnection:disconnect()
        end try.

constants
    sql_GetImage = @"SELECT mime, image FROM dbo.wwImages WHERE name=? AND prefix=?".

clauses
    get(Name, Kind) = tuple(MIME, Data) :-
        OdbcConnection = connect(),
        try
            Stmt = OdbcConnection:execDirect(sql_GetImage, [string(Name), string(Kind)]),
            try
                if not(Stmt:fetch()) then
                    serviceException::userError("Image not found")
                end if,
                MIME = Stmt:getColumnValue_string(1),
                Data = Stmt:getColumnValue_binary(2)
            finally
                Stmt:free()
            end try
        finally
            OdbcConnection:disconnect()
        end try.

predicates
    connect : () -> odbcConnection.
clauses
    connect() = OdbcConnection :-
        OdbcConnection = odbcConnection::new(),
        if not(_ = OdbcConnection:driverConnect(nullHandle, db_ConnectionString, odbc_native::sql_driver_noprompt)) then
            exception::raise_error()
        end if.

predicates
    existsImage : (string Name, string Kind) determ.

constants
    sql_ExistsImage = @"select Res=(case when EXISTS(select * from dbo.wwImages where name = ? and prefix=?) then 1 else 0 end)".

clauses
    existsImage(Name, Kind) :-
        OdbcConnection = connect(),
        try
            Stmt = OdbcConnection:execDirect(sql_ExistsImage, [string(Name), string(Kind)]),
            try
                if not(Stmt:fetch()) then
                    serviceException::userError("Image not found")
                end if,
                Res = Stmt:getColumnValue_integer(1),
                Res = 1
            finally
                Stmt:free()
            end try
        finally
            OdbcConnection:disconnect()
        end try.

end implement imageDBStorage
