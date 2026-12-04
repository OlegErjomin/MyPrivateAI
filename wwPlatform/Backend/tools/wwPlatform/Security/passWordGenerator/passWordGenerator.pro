% Copyright PDC
%
% @short Password generator generates Passwords that humans can easily remember like:  Mar76lik
% @end

namespace wwPlatform

implement passWordGenerator
    open core

clauses
    generatePassword() = Password :-
        TC1 = ranchar(consonants),
        tuple(C1, UpperDone) = ranupper(false, false, TC1),
        C2 = ranchar(vowels),
        C3 = ranchar(consonants),
        C4 = ranchar(digitChars),
        C5 = ranchar(digitChars),
        TC6 = ranchar(consonants),
        tuple(C6, _) = ranupper(true, UpperDone, TC6),
        C7 = ranchar(vowels),
        C8 = ranchar(consonants),
        MinLength = toTerm(appsettings::getKeyValue("Authentication/PWMinLength")),
        S = if MinLength > 8 then ranstr(MinLength - 8) else "" end if,
        Password = string::format("%c%c%c%c%c%c%c%c%s", C1, C2, C3, C4, C5, C6, C7, C8, S).

constants
    vowels : string = "aeiouy".
    consonants : string = "bcdfghjklmnpqrstvx".
    digitChars : string = "0123456789".
    %nonAlpha : string = "-=_/+$%#@&()<>![]".

class predicates
    ranchar : (string) -> char.
clauses
    ranchar(S) = Char :-
        N = string::length(S),
        Index = math::random(uncheckedConvert(unsigned, N)),
        Char = string::subchar(S, uncheckedConvert(charCount, Index)).

class predicates
    ranupper : (boolean IsLastChanceToBeUpper, boolean UpperAlreadyDone, char) -> tuple{char, boolean}.
clauses
    ranupper(false, UpperAlreadyDone, CH) = tuple(CH, UpperAlreadyDone) :-
        math::random(3) = 0,
        !.

    ranupper(_, _, CH) = tuple(string::charUpper(CH), true).

class predicates
    ranstr : (integer Len) -> string S.
clauses
    ranstr(Len) = S :-
        L = varM::new([]),
        foreach _ = std::iterate(Len) do
            L:value := [ranchar(consonants) | L:value]
        end foreach,
        S = string::createFromCharList(L:value).

end implement passWordGenerator
