/*****************************************************************************

                        Copyright © Prolog Development Center A/S

******************************************************************************/
class staffCrypt
    open core


domains
    crypt_method =
        crypt_simple;
        crypt_super.

constants
    legalChars_Default : string = "0123456789ABCDEF".
    legalChars_key_generation = "MNOPQRSTUVWXYZABCDEFGHIJKL".

predicates
    crypt_string : (crypt_method, string LegalChars, string Key1, string Key2, string Uncrypt, string Crypt) procedure (i,i,i,i,i,o).
    decrypt_string : (crypt_method, string LegalChars, string Key1, string Key2, string Crypt, string Uncrypt) procedure (i,i,i,i,i,o).

    decrypt_string : (string Key1, string Key2, string Crypt, string Uncrypt) procedure (i,i,i,o).
    crypt_string : (string Key1, string Key2, string Uncrypt, string Crypt) procedure (i,i,i,o).

end class staffCrypt