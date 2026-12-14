implement staffCrypt
    open core


% CRYPTATION
class predicates
  l_crypt_string : (
      crypt_method, string Key1,string Key2,string Uncrypt,string Crypt)
  procedure (i,i,i,i,o).
  l_decrypt_string : (
      crypt_method, string Key1,string Key2,string Crypt,string Uncrypt)
  procedure (i,i,i,i,o).

  key_mix : (unsigned, integer, string, string, string, string)
  procedure (i,i,i,i,i,o).
  l_crypt_str : (crypt_method, unsigned, string, string, string, string)
  determ (i,i,i,i,i,o).
  l_decrypt_str : (crypt_method, unsigned, string, string, string, string)
  determ (i,i,i,i,i,o).
  modify_str : (crypt_method, string Str, string StrModified)
  procedure (i,i,o)
    procedure (i,o,i).

clauses
crypt_string(K1,K2,Str, CryptStr) :-
  crypt_string(crypt_simple, legalChars_Default, K1, K2, Str, CryptStr).

crypt_string(Type, LegalChars, "",K2,Str, CryptStr) :-
  !,
  crypt_string(Type, LegalChars, "0aXy",K2,Str, CryptStr).
crypt_string(Type, LegalChars, K1,"",Str, CryptStr) :-
  !,
  crypt_string(Type, LegalChars, K1,"gU5#!",Str, CryptStr).
crypt_string(Type, LegalChars, Key1, Key2, Str, CodedCryptStr) :-
  modify_str(Type, Str, Str2),
  l_crypt_string(Type, Key1, Key2, Str2, CryptStr),
  string_code(LegalChars, CryptStr, CodedCryptStr).

l_crypt_string(Type, Key1, Key2, Str, CryptStr) :-
  L1 = string::length(Key1),
  L2 = string::length(Key2),
  L = L1+L2,
  Len = string::length(Str),
  N = Len+3,
  key_mix(1,L,Key1,Key2,"", Key),
  l_crypt_str(Type, N, Key, Str, "", CryptStr),
  !.
l_crypt_string(_, _, _, _, _) :-
    exception::raise_error().

decrypt_string(K1, K2, Str, CryptStr) :-
  decrypt_string(crypt_simple, legalChars_Default, K1, K2, Str, CryptStr).

decrypt_string(Type, LegalChars, "",K2,Str, CryptStr) :-
  !,
  decrypt_string(Type, LegalChars, "0aXy",K2,Str, CryptStr).
decrypt_string(Type, LegalChars, K1,"",Str, CryptStr) :-
  !,
  decrypt_string(Type, LegalChars, K1,"gU5#!",Str, CryptStr).
decrypt_string(Type, LegalChars, Key1, Key2, CodedCryptStr, Str) :-
  try
      string_decode(LegalChars, CodedCryptStr, CryptStr)
  catch _ do
      fail
  end try,
  try
      l_decrypt_string(Type, Key1, Key2, CryptStr, Str2)
  catch _ do
      fail
  end try,
  !,
  modify_str(Type, Str, Str2).


/*ifdef cryptationBackwardCompatible*/
    decrypt_string(_, legalChars_Default, Key1, Key2, CryptStr, Str) :-
        try
            l_decrypt_string(crypt_simple, Key1, Key2, CryptStr, Str)
        catch E do
            exception::continue_unknown(E,  CryptStr)
        end try,
        !.
/*enddef*/
    decrypt_string(_Type, LegalChars, Key1, Key2, CryptStr, _) :-
        exception::raise_error(LegalChars, Key1, Key2, CryptStr).

l_decrypt_string(Type, Key1, Key2, CryptStr, Str) :-
  L1 = string::length(Key1),
  L2 = string::length(Key2),
  L = L1+L2,
  Len = string::length(CryptStr),
  N = Len+3,
  key_mix(1,L,Key1,Key2,"", Key),
  l_decrypt_str(Type,  N, Key, CryptStr, "", Str),
  !.
l_decrypt_string(_, _, _, _, _) :-
        exception::raise_error().

class predicates
    string_char_vaule : (unsigned,string, unsigned)
    procedure (i,i,o).

  clauses
  key_mix(N,M,_,_,Key, Key) :-
    N>M,
    !.
  key_mix(N,M,Key1,Key2,S1, Key) :-
    %N<=M,
    string_char_vaule(N,Key1, V1),
    string_char_vaule(N,Key2, V2),
    %
    V = (((V1+11)*(V2+3)+7) rem 255)+1,
    C = string::getCharFromValue(convert(unsigned16, V)),
    S2 = string::concat(string::charToString(C),S1),
    N1 = N+1,
    key_mix(N1,M,Key1,Key2,S2, Key).

    string_char_vaule(N,Key, V) :-
      L = string::length(Key),
      Pos = (N rem L)+1,
      C = string::subchar(Key,Pos - 1),
      V = convert(unsigned, string::getCharValue(C)).

class predicates
    char_random : () -> char
    procedure ().

  clauses
  modify_str(crypt_simple, Str, Str) :-
    !.
  modify_str(crypt_super, Str1, Str6) :-
    bound(Str1),
%    !,
    C1 = char_random(),
    Str2 = string::concat(string::charToString(C1), Str1),
    L = string::length(Str2),
    H = (L quot 2) + 1,
    string5x::frontstr(H, Str2, Str3, Str4),
    !,
    C2 = char_random(),
    Str5 = string::concat(string::charToString(C2), Str4),
    Str6 = string::concat(Str3, Str5).
  modify_str(crypt_super, StrOut, StrIn) :-
    bound(StrIn),
    L = string::length(StrIn),
    H = ((L-1) quot 2) + 1,
    string5x::frontstr(H, StrIn, Str1, Str2),
    string::frontChar(Str1, _C1, Str3),
    string::frontChar(Str2, _C2, Str4),
    !,
    StrOut = string::concat(Str3, Str4).
  modify_str(_, _, _) :-
        exception::raise_error().

  char_random() = C :-
    %todo: weird code
    platformSupport5x::time(_Hours,_Minutes,Seconds,Hundredths),
    R = math::random(100),
    I = (Seconds*37+Hundredths*7+R) rem 255+1,
    C = string::getCharFromValue(convert(core::unsigned16, I)).

class predicates
    next_keys : (crypt_method, unsigned, string, char, unsigned, string)
     procedure(i,i,i,i,o,o).
    crypt_char : (unsigned,string,char, char)
    determ(i,i,i,o) determ(i,i,o,i).

  clauses
  l_crypt_str(_, _, _, "", S, S) :-
      !.
  l_crypt_str(Type, N, K, S1, CS, CryptS) :-
    string::frontChar(S1, C, S2),
    crypt_char(N, K, C, CC),
    CS1 = string::concat(string::charToString(CC), CS),
    next_keys(Type, N, K, C, N1, K1),
    l_crypt_str(Type, N1, K1, S2, CS1, CryptS).

  l_decrypt_str(_, _, _, "", S, S) :-
    !.
  l_decrypt_str(Type, N, K, S1, S, Str) :-
    L = string::length(S1),
    L>0,
    L1=L-1,
    string5x::frontstr(L1, S1, S2, CCS),
    conversion5x::str_char(CCS, CC),
    crypt_char(N, K, C, CC),
    CS = string::charToString( C),
    SS = string::concat(S, CS),
    next_keys(Type, N, K, C, N1, K1),
    l_decrypt_str(Type, N1, K1, S2, SS, Str).

class predicates
      char_map : (unsigned,unsigned,char, char)  determ (i,i,i,o) determ (i,i,o,i).

    clauses
    crypt_char(N,K,C, NC) :-
      L = string::length(K),
      I = (N rem L)+1,
      KC = string::subchar(K,I - 1),
      KO = convert(unsigned, string::getCharValue(KC)),
      char_map(N,KO,C, NC).

clauses
    next_keys(crypt_simple, N, K, _C, N1, K1) :-
      L = string::length(K),
      N1 = N+L+1,
      K1 = K.
    next_keys(crypt_super, N, K, C, N1, K1) :-
      I = convert(integer, string::getCharValue(C)),
      L = string::length(K),
      N1 = N+L+I+1,
      K1 = K.


class predicates
        nr_map : (integer,integer) determ (i,o) determ (o,i).
        mod_inv : (integer,integer) -> integer .

clauses % TODO: CBJ incoding in 8bit format instead of 16 bit.
    char_map(N,M,C, NC) :-
        bound(C),
        !,
        P = N*M rem 255,
        O1 = convert(integer, string::getCharValue(C)),
        O2 = ((O1+P) rem 255)+1,
        nr_map(O2,O3),
        NC = string::getCharFromValue(convert(unsigned16, O3)).
      char_map(N,M,C, NC) :-
        bound(NC),
        !,
        O3 = convert(integer, string::getCharValue(NC)),
        nr_map(O2,O3),
        P = N*M rem 255,
        O12 = O2-P-1,
        O1 = mod_inv(O12,255),
        C = string::getCharFromValue(convert(unsigned16, O1)).

class predicates
  indexmember : (A [out], A*, integer Idx) determ.
  indexmember : (integer Offset, A [out], A*, integer Idx) determ.
  memberindex : (A, A*, integer [out]) determ.

clauses
    indexmember(Offset,_,_,M) :-
        M < Offset,
        !,
        fail.
    indexmember(Offset,E,[E|_],Offset) :-
        !.
    indexmember(Offset,E,[_|L],N) :-
        M = N-1,
        indexmember(Offset,E,L,M).

clauses
    indexmember(E,L,M) :-
        indexmember(1,E,L,M).

clauses
memberindex(E,[E|_],1) :-
  !.
memberindex(E,[_|L],N) :-
  memberindex(E,L,M),
  !,
  N = M+1.

constants
      charnrlist : integer* = [1,3,2,4,121,122,32,31,30,123,10,11,12,13,102,107,104,105,106,103,14,17,16,15,18,28,27,26,29,33,34,53,51,52,50,54,66,67,110,62,63,115,19,20,21,25,23,55,56,57,58,59,60,61,64,65,24,22,112,113,114,111,68,69,70,71,72,73,74,75,76,78,79,80,81,82,83,84,85,86,87,88,89,90,91,117,120,118,119,92,93,94,95,96,97,35,36,37,38,39,40,43,47,41,42,48,44,45,46,49,98,99,100,101,108,109,116,124,126,127,6,5,125,7,8,77,9].
  clauses
        nr_map(128,128) :-
          !.
        nr_map(Q,C1) :-
          bound(Q),
          Q>0,
          Q<128,
          !,
          indexmember(C,charnrlist,Q),
          C1=C+128.
        nr_map(Q,C)  :-
          bound(Q),
          Q>128,
          Q<=255,
          !,
          Q1 = 256-Q,
          indexmember(C,charnrlist,Q1).
        nr_map(Q,C)  :-
          bound(C),
          C>0,
          C<128,
          !,
          memberindex(C,charnrlist,Q1),
          Q=256-Q1.
        nr_map(Q,C)  :-
          bound(C),
          C>128,
          C<=255,
          !,
          C1 = C-128,
          memberindex(C1,charnrlist,Q).

        /*ifdef Runtime_check
          mod_inv(_,0, V) :-
            errtl::error_raise_internal(predicate_name(), ["error_mod_inv",module,"mod_inv"]),
            !.
        enddef*/
        mod_inv(V,_) = V :-
          V>0,
          !.
        mod_inv(V,I) = V2:-
          V1=V+I,
          V2=mod_inv(V1,I).



% string_code/string_decode -------------------------------
class predicates
  str_code1 : (
      string Inp, string Legalchars, charCount Len,
      charCount Chars, string S1, string S)
  procedure (i,i,i,i,i,o).

class predicates
    string_code : (string LegalChars, string Str, string Code) procedure (i,i,o).
    string_decode : (string LegalChars, string Code, string Str) procedure (i,i,o).

clauses
    string_code(LegalChars, Inp, Outp) :-
        Len = string::length(LegalChars),
        Len > 1,
        !,
        Chars = convert(charCount, math::round(math::ln(256)/math::ln(convert(real, Len))+0.4999999999)),
        %ToDo: CBJ 8bit computations
        str_code1(Inp, Legalchars, Len, Chars, "", Outp).
    string_code(Str, "", Str) :-
        !.
    string_code(LegalChars, Inp,  _Outp) :-
        exception::raise_error(LegalChars, "; ",Inp).

class predicates
    unsigned_code : (
        unsigned Num, string LegalChars, charCount Len,
        charCount Chars, string Inp, string Outp)
    procedure (i,i,i,i,i,o).

  clauses
  str_code1(Inp, Legalchars, Len, Chars, S1, S) :-
    string::frontChar(Inp, FrontChar, RestInp),
    !,
    FrontCharNr = convert(unsigned, string::getCharValue(FrontChar)),
    unsigned_code(FrontCharNr, LegalChars, Len, Chars, S1, S2),
    str_code1(RestInp, LegalChars, Len, Chars, S2, S).
  str_code1(_Inp, _Legalchars, _Len, _Chars, S, S).

    unsigned_code(_Nr, _LegalChars, _Len, 0, S, S) :-
      !.
    unsigned_code(Nr, LegalChars, Len, Chars, S1, S) :-
      Nr1 = (Nr rem Len) + 1,
      Nr2 = Nr quot Len,
      Char = string::subchar(LegalChars, Nr1 - 1),
      S2 = string::concat(string::charToString(Char), S1),
      Chars1 = Chars-1,
      unsigned_code(Nr2, LegalChars, Len, Chars1, S2, S).

class predicates
  str_decode1 : (
      string Inp, string Legalchars, charCount Len,
      charCount Chars, string S, string Outp)
  procedure (i,i,i,i,i,o).

clauses
    string_decode(LegalChars, Inp, Outp) :-
        Len = string::length(LegalChars),
        Len > 1,
        Chars = convert(charCount, math::round(math::ln(256)/math::ln(convert(real, Len))+0.4999999999)),
        % todo: CBJ 8bit computations
        str_decode1(Inp, Legalchars, Len, Chars, "", Outp),
        !.
    string_decode("", Str, Str) :-
        !.
    string_decode(LegalChars, Inp, _Outp) :-
        exception::raise_error(LegalChars, "; ",Inp).

class predicates
    str_decode2 : (string Inp, string LegalChars, charCount Len,
    unsigned I, unsigned Outp)
    determ (i,i,i,i,o).

  clauses
  str_decode1("", _Legalchars, _Len, _Chars, S, S) :-
    !.
  str_decode1(Inp, Legalchars, Len, Chars, S1, S) :-
    string5x::frontstr(Chars, Inp, CharStr, RestInp),
    str_decode2(CharStr, Legalchars, Len, 0, Int),
    Char = string::getCharFromValue(convert(unsigned16, Int)),
    S2 = string::concat(string::charToString(Char), S1),
    !,
    str_decode1(RestInp, Legalchars, Len, Chars, S2, S).
  str_decode1(Inp, LegalChars, _, _, _, _) :-
        exception::raise_error(LegalChars, "; ",Inp).

    str_decode2("", _Legalchars, _Len, I, I) :-
      !.
    str_decode2(Str, Legalchars, Len, I1, I) :-
      string::frontChar(Str, Char, RestStr),
      string5x::searchchar(Legalchars, Char, FoundPos),
      Int = FoundPos - 1,
      I2 = I1*Len + Int,
      str_decode2(RestStr, LegalChars, Len, I2, I).

end implement staffCrypt
