implement tools
    open core

% TOKENLIST PRÆDIKATER ------------------------------------
class facts - tokens
 token_db : (string).
 tokenlist_temp_db : (string).

class predicates
  tokenlist_fast1 : (string, string*)  procedure (i,o).

clauses
    tokenlist_fast(S, L) :-
        tokenlist_fast1(S, L).

clauses
    tokenlist_fast1(S, [FT|L]) :-
        FT = fronttokenstring(S, S1),
        !,
        tokenlist_fast1(S1, L).
    tokenlist_fast1(_, []).

class predicates
  tokenlistx : ().

clauses
    tokenlist_slow(S, L) :-
        retractall(token_db(_)),
        retractall(tokenlist_temp_db(_)),
        assert(tokenlist_temp_db(S)),
        tokenlistx(),
        !,
        L = [Str || token_db(Str)],
        retractall(token_db(_)).
%tokenlist_slow(_, _) :-
%        retractall(tokenlist_temp_db(_)),
%        retractall(token_db(_)),
%        errtl::error_raise(tool_error_overflow_tokenlist, predicate_name()).

clauses
    tokenlistx() :-
          retract(tokenlist_temp_db(S)),
            FT = fronttokenstring(S, S1),
            assert(tokenlist_temp_db(S1)),
            assert(token_db(FT)),
          fail.
    tokenlistx().


class predicates
  tokenlist1 : (string,string, string,string)
  determ (i,i,o,o).

clauses
fronttokenstring(S, S2) = FT2 :-
  string::frontToken(S,FT1,S1),
  tokenlist1(FT1,S1, S2, FT2).

class predicates
   restlist : (string,char,string,string,string)
   determ (i,i,i,o,o).
 clauses
 tokenlist1("'",S1, S3,FT)  :-
   !,
   restlist(S1,'\'',"",S2,S3),
   S4 = string::concat("\"",S2),
   FT = string::concat(S4,"\"").%,
   %term_str(string,FT1,FT).
 tokenlist1("\"",S1, S3,FT) :-
   !,
   restlist(S1,'"',"",S2,S3),
   S4 = string::concat("\"",S2),
   FT = string::concat(S4,"\"").%,
   %term_str(string,FT1,FT).
 tokenlist1("{",S1, S3, Rest) :-
   restlist(S1,'}',"", Rest,S3),
   !.
 tokenlist1("/",S1, S3,FT4) :-
   string5x::frontchar(S1, '*',Rest),
   string5x::searchstring(Rest, "*/", Pos),
   !,
   string5x::frontstr(Pos-1, Rest, S, S30),
   string5x::frontstr(2, S30, _ , S3), % skip */
   string5x::concat("{", S, S00),
   string5x::concat(S00, "}", FT4).
 tokenlist1("/",S1, S4,FT4) :-
   string5x::frontchar(S1, '#',Rest),
   string5x::searchstring(Rest, "#/", Pos),
   !,
   string5x::frontstr(Pos+1, Rest, _, S3), % skip #/
   FT4 = fronttokenstring(S3, S4).
% tokenlist1("#",S1, S4,FT4) :-
%   !,
%   restlist(S1,'#',"",_,S3),
%   FT4 = fronttokenstring(S3, S4).
 tokenlist1(H,S1, S1,H).

class predicates
     str_sub : (string,integer,integer, string)
      procedure(i,i,i,o).

   clauses
   % Escaped chars
   restlist(S1,C,S, S5,S6) :-
     string5x::searchchar(S1,C,Pos),
     Pos>1,
     Pos1  = Pos+1,
     PosM1 = Pos-1,
     C1 = string::subchar(S1,PosM1 - 1), C1='\\',
     !,
     str_sub(S1,Pos1,1000000, S4),
     str_sub(S1,1,Pos, S3),
     S31 = string::concat(S,S3),
     restlist(S4,C,S31, S5,S6).
   restlist(S1,C,S, S31,S4) :-
     string5x::searchchar(S1,C,Pos),
     Pos1  = Pos+1,
     PosM1 = Pos-1,
     str_sub(S1,Pos1,1000000, S4),
     str_sub(S1,1,PosM1, S3),
     S31 = string::concat(S,S3).

     str_sub(_,F,T, "") :- F>T,!.
     str_sub(S1,F,T, S) :- F<=0,!, str_sub(S1,1,T, S).
     str_sub(S1,F,T, S) :- Len = string::length(S1), T>Len,!, str_sub(S1,F,Len, S).
     str_sub(S1,F,T, S) :- L = T-F+1, S = string::subString(S1,F - 1,L).


/*****************************************************************************/
constants
      str1_max                       : string = "\uFFFF". % "\255".

clauses
    tool_value_str(V,Q) = S :-
        tool_value_str(V,Q,S).

class predicates
    tool_value_str : (val::value,val::value_quote_type, string [out]).
clauses
    tool_value_str(val::int(I),_, toString(I)) :-
        !.
    tool_value_str(val::uns(U),_, toString(U)) :-
        !.
    tool_value_str(val::str(S),val::quotes, Str)         :-
        !,
        Str = string::concat("'", string::replaceAll(S, "'", @"\'"),  "'").
    tool_value_str(val::str(S),val::dblquotes, Str)      :-
        !,
        Str = string::concat("\"", string::replaceAll(S, "\"", "\\\""),  "\"").
    tool_value_str(val::str(S),_ /*val::noquotes*/, S) :-
       !.
    tool_value_str(val::real(R),_, SR)              :-
        !,
        SR = toString(R).
    tool_value_str(val::bin(B),_, SB)             :-
        !,
        SB = toString(B).
    tool_value_str(val::infinite,val::noquotes, str1_max)   :-
        !.
    tool_value_str(val::minus_infinite,val::noquotes, "") :-
        !.
    tool_value_str(val::null_value,_, "") :-
        !.
    tool_value_str(Val,_, _):-
        exception::raise_error(Val).
/* ************* */
clauses
  tool_str_value(SB,val::binaries,   val::bin(B))     :-
    !,
    B = toTerm(binary, SB).
  tool_str_value(S,val::strings,    val::str(S2))       :-
    string5x::frontchar(S,'"',S1),
    string5x::concat(S2,"\"",S1),
    !.
  tool_str_value(S,val::strings,    val::str(S2))       :-
    string5x::frontchar(S,'\'',S1),
    string5x::concat(S2,"'",S1),
    !.
  tool_str_value(S,val::strings,    val::str(S))        :-
    !.
  tool_str_value(SI,val::integers,  val::int(I))        :-
    I = tryToTerm(integer, SI),
    !.
  tool_str_value(SU,val::ulongs,     val::uns(U))       :-
    !,
    U = toTerm(SU).
  tool_str_value(SR,val::reals,     val::real(R))       :-
    R = tryToTerm(real, SR),
    !.
  tool_str_value(S, ValType, _) :-
    exception::raise_error(S, "/", ValType).

end implement tools
