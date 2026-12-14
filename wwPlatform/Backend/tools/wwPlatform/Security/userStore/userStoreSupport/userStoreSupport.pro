% Copyright PDC

namespace wwPlatform

implement userStoreSupport
    open core, userStore

facts
    enablePasswordReset : boolean := false.
    enablePasswordRetrieval : boolean := false.
    maxInvalidPasswordAttempts : integer := 3.
    minRequiredNonAlphanumericCharacters : integer := 0.
    minRequiredPasswordLength : integer := 6.
    passwordAttemptWindow : integer := 10.
    passwordFormat : userStorePasswordFormat := encrypted.
    requiresUniqueEmail : boolean := true.
%=====================================================================================================
% Listeners handling
%=====================================================================================================

class facts
    userCreateListener_db : (userCreateListener).
    beforeUserDeleteListener_db : (userDeleteListener).
    userDeleteListener_db : (userDeleteListener).
    userUpdateListener_db : (userUpdateListener).
    userAnyUpdateListener_db : (userAnyUpdateListener).
    userGroupCreateListener_db : (userGroupListener).
    userGroupDeleteListener_db : (userGroupListener).
    userGroupBeforeDeleteListener_db : (userGroupListener).
    userGroupUpdateListener_db : (userGroupListener).
    userGroupsUpdateListener_db : (userGroupsUpdatedListener).

clauses
    addUserCreateListener(P) :-
        assert(userCreateListener_db(P)).

clauses
    addUserDeleteListener(P) :-
        assert(userDeleteListener_db(P)).

clauses
    addBeforeUserDeleteListener(P) :-
        assert(beforeUserDeleteListener_db(P)).

clauses
    addUserUpdateListener(P) :-
        assert(userUpdateListener_db(P)).

clauses
    addUserAnyUpdateListener(P) :-
        assert(userAnyUpdateListener_db(P)).

clauses
    addUserGroupCreateListener(P) :-
        assert(userGroupCreateListener_db(P)).

clauses
    addUserGroupDeleteListener(P) :-
        assert(userGroupDeleteListener_db(P)).

clauses
    addUserGroupBeforeDeleteListener(P) :-
        assert(userGroupBeforeDeleteListener_db(P)).

clauses
    addUserGroupUpdateListener(P) :-
        assert(userGroupUpdateListener_db(P)).

clauses
    addUserGroupsUpdateListener(P) :-
        assert(userGroupsUpdateListener_db(P)).

clauses
    notifyUserCreate(ODBCConnection, UserID, DisplayName, CurrentUser) :-
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwUsers),
        foreach userCreateListener_db(Listener) do
            Listener(ODBCConnection, UserID, DisplayName, CurrentUser)
        end foreach.

clauses
    notifyUserDelete(ODBCConnection, UserID, CurrentUser) :-
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwUsers),
        foreach userDeleteListener_db(Listener) do
            Listener(ODBCConnection, UserID, CurrentUser)
        end foreach.

clauses
    notifyBeforeUserDelete(ODBCConnection, UserID, CurrentUser) :-
        foreach beforeUserDeleteListener_db(Listener) do
            Listener(ODBCConnection, UserID, CurrentUser)
        end foreach.

clauses
    notifyUserUpdate(ODBCConnection, UserID, OldName, NewName) :-
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwUsers),
        foreach userUpdateListener_db(Listener) do
            Listener(ODBCConnection, UserID, OldName, NewName)
        end foreach.

clauses
    notifyUserAnyUpdate(ODBCConnection, UserID) :-
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwUsers),
        foreach userAnyUpdateListener_db(Listener) do
            Listener(ODBCConnection, UserID)
        end foreach.

clauses
    notifyUserGroupCreate(ODBCConnection, UserGroup) :-
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwUserGroups),
        foreach userGroupCreateListener_db(Listener) do
            Listener(ODBCConnection, UserGroup)
        end foreach.

clauses
    notifyUserGroupDelete(ODBCConnection, UserGroup) :-
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwUserGroups),
        foreach userGroupDeleteListener_db(Listener) do
            Listener(ODBCConnection, UserGroup)
        end foreach.

clauses
    notifyUserGroupBeforeDelete(ODBCConnection, UserGroup) :-
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwUserGroups),
        foreach userGroupBeforeDeleteListener_db(Listener) do
            Listener(ODBCConnection, UserGroup)
        end foreach.

clauses
    notifyUserGroupUpdate(ODBCConnection, UserGroup) :-
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwUserGroups),
        foreach userGroupUpdateListener_db(Listener) do
            Listener(ODBCConnection, UserGroup)
        end foreach.

clauses
    notifyUserGroupsUpdate(ODBCConnection) :-
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwUserGroups),
        foreach userGroupsUpdateListener_db(Listener) do
            Listener(ODBCConnection)
        end foreach.

%=====================================================================================================
% Password Encrypt/Decrypt
%=====================================================================================================
constants
    secret : string = "YEstoTodoParaAhora".

clauses
    decryptPassword(PW, _) = PW :-
        passwordFormat = clear,
        !.

    decryptPassword(_, _) = _ :-
        passwordFormat = hashed,
        exception::raise_unsupportedPredicate().

    decryptPassword(Encrypted, EncryptionAlg) = PW :-
        if EncryptionAlg = pbkdf2 then
            PW = ""
        else
            EncryptedPWBin = cryptography::base64_decode(Encrypted),
            EncryptionAlgoritm = encAlg(EncryptionAlg),
            BinPW = cryptography::decryptWithSecret(secret, EncryptedPWBin, EncryptionAlgoritm),
            [PW] == binary::binaryToStringList(BinPW)
        end if.

class predicates
    encAlg : (integer) -> crypt_native::alg_id EncryptionAlg.
clauses
    encAlg(encryptionAlgMD5) = crypt_native::calg_md5 :-
        !.
    encAlg(encryptionAlgSHA512) = crypt_native::calg_sha_512 :-
        !.
    encAlg(_) = _ :-
        serviceException::userError("Unsupported encryption algorithm").

clauses
    encryptPassword(PW, _) = PW :-
        passwordFormat = clear,
        !.

    encryptPassword(PW, _) = cryptography::base64_encode(cryptography::sha1(binary::mkBinary(PW))) :-
        passwordFormat = hashed,
        !.

    encryptPassword(PW, pbkdf2) = cryptography::password_pbkdf2(PW) :-
        !.

    encryptPassword(PW, EncAlgFromDB) = EncryptedPWStr :-
        EncryptionAlgoritm = encAlg(EncAlgFromDB),
        PasswordBinary = toBinary(PW),
        EncryptedPW = cryptography::encryptWithSecret(secret, PasswordBinary, EncryptionAlgoritm),
        EncryptedPWStr = cryptography::base64_encode(EncryptedPW).

clauses
    getNewestEncryptionAlg() = newestEncryptionAlg.

end implement userStoreSupport
