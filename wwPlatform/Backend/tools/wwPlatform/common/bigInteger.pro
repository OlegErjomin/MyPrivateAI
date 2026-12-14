% Copyright PDC

namespace wwPlatform

implement bigInteger
    open core

facts
    byteArray : binary := erroneous.

clauses
    new().

    new(Decimals) :-
        parseFromDecimalString(Decimals).

clauses
    parseFromDecimalString(Number) :-
        Chars = string::toCharList(Number),
        if Chars = ['-' | DecimalChars] then
            IsNegative = true
        else
            IsNegative = false,
            DecimalChars = Chars
        end if,
        Decimals =
            [ D ||
                C in DecimalChars,
                D = toTerm(integer, string::charToString(C))
            ],
        bits := [],
        Reversed = list::reverse(Decimals),
        Input = varM{integer*}::new(Reversed),
        Answer = varM{integer*}::new(list::map(Decimals, { (_) = 0 })),
        convertD(Input, Answer),
        Compliment = makeTwoCompliment(IsNegative, bits),
        NumBytes = math::ceil(list::length(Compliment) / 8.0),
        Binary = binary::createAtomic(NumBytes),
        bitsToBinary(Compliment, Binary),
        byteArray := Binary.

clauses
    getBytes() = byteArray.

facts
    bits : integer* := [].

predicates
    convertD : (varM{integer*} Input, varM{integer*} Answer).

class predicates
    checkLastAnswer : (integer*) determ.
clauses
    convertD(InputVar, AnswerVar) :-
        L = list::length(InputVar:value),
        foreach Index = std::downTo(L - 1, 0) do
            InputList = InputVar:value,
            Temp = list::nth(Index, InputList) div 2,
            AnswerList = AnswerVar:value,
            AnswerNext = list::setNth(Index, AnswerList, Temp),
            AnswerVar:value := AnswerNext,
            Remainder = list::nth(Index, InputList) - Temp * 2,
            if Index > 0 then
                CarryOn = list::nth(Index - 1, InputList) + 10 * Remainder,
                NewInputList = list::setNth(Index - 1, InputList, CarryOn),
                InputVar:value := NewInputList
            else
                bits := [Remainder | bits]
            end if
        end foreach,
        LastDigit = list::nth(0, AnswerVar:value),
        if checkLastAnswer(AnswerVar:value) then
            bits := [LastDigit | bits]
        else
            NextAnswer = list::map(AnswerVar:value, { (_) = 0 }),
            convertD(AnswerVar, varM{integer*}::new(NextAnswer))
        end if.

    % Only 1,0...0, or 0,...0 must remain
    checkLastAnswer([1 | Rest]) :-
        Acc = varM_integer::new(),
        foreach V in Rest do
            Acc:add(V)
        end foreach,
        0 = Acc:value,
        !.

    checkLastAnswer([0 | Rest]) :-
        Acc = varM_integer::new(),
        foreach V in Rest do
            Acc:add(V)
        end foreach,
        0 = Acc:value,
        !.

class predicates
    makeTwoCompliment : (boolean IsNegative, integer* Bits) -> integer* Compliment.
    alignToByteBoundary : (integer* Bits) -> integer* Aligned.
    addOne : (integer* In) -> integer* Out.
    addOneLoop : (integer* In, integer* Accum) -> integer* Out.

clauses
    makeTwoCompliment(true, Bits) = Compliment :-
        !,
        AlignedBits = alignToByteBoundary(Bits),
        % Invert all bits
        Inverted =
            list::map(AlignedBits,
                { (Elem) =
                    if Elem = 1 then
                        0
                    else
                        1
                    end if
                }),
        % add 1
        PlusOne = addOne(Inverted),
        Compliment = PlusOne.

    makeTwoCompliment(_, Bits) = alignToByteBoundary(Bits).

    alignToByteBoundary(Bits) = Aligned :-
        L = list::length(Bits),
        NumBytes = math::ceil(L / 8.0),
        MissedBits = NumBytes * 8 - L,
        AlignedBits0 = fillMissedBits(Bits, MissedBits),
        % if leftmost bit == 1 add another zero byte
        if [1 | _Rest] = AlignedBits0 then
            Aligned = fillMissedBits(AlignedBits0, 8)
        else
            Aligned = AlignedBits0
        end if.

clauses
    addOne(In) = Out :-
        Reversed = list::reverse(In),
        ReversedResult = addOneLoop(Reversed, []),
        Out = list::reverse(ReversedResult).

    addOneLoop([], Out) = Out :-
        !.

    addOneLoop([H | T], Accum) = Out :-
        H = 0,
        !,
        Out = list::append(Accum, [1 | T]).

    addOneLoop([H | T], Accum) = Out :-
        H = 1,
        !,
        Out = addOneLoop(T, [0 | Accum]).

    addOneLoop(_, _) = _ :-
        exception::raise_error("Only 0 or 1 digits are allowed").

class predicates
    bitsToBinary : (integer* Bits, binary).
    toBytes : (integer** BitBytes, positive Index, binary Bin).
    toByte : (integer* Bits, unsigned Index, unsigned8 Accum) -> unsigned8 Byte.
    splitBy8bits : (integer* Bits) -> integer**.
    fillMissedBits : (integer*, integer MissedBits) -> integer*.

clauses
    bitsToBinary(Bits, Binary) :-
        % start from the end
        BitsR = list::reverse(Bits),
        % split by 8 items
        BitBytes = splitBy8bits(BitsR),
        toBytes(BitBytes, 0, Binary).

    splitBy8Bits([]) = [] :-
        !.

    splitBy8bits(L) = [Head | Tail] :-
        list::split(8, L, Left, Rigth),
        Head0 = list::reverse(Left),
        MissedBits = 8 - list::length(Head0),
        Head = fillMissedBits(Head0, MissedBits),
        Tail = splitBy8Bits(Rigth).

    fillMissedBits(Bits, 0) = Bits :-
        !.

    fillMissedBits(Bits, N) = fillMissedBits([0 | Bits], N - 1).

    toBytes([], _, _).

    toBytes([H | T], Idx, Bin) :-
        Byte = toByte(list::reverse(H), 0, 0),
        binary::setIndexed_unsigned8(Bin, Idx, Byte),
        toBytes(T, Idx + 1, Bin).

    toByte([], _, Accum) = Accum.

    toByte([H | T], Index, Accum) = Result :-
        integer64(Low, _High) = core::fromInteger64(2 ^ Index),
        V = convert(unsigned8, H * Low) + Accum,
        Result = toByte(T, Index + 1, V).

end implement bigInteger
