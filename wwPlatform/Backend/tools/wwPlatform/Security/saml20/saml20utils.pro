% Copyright PDC

implement saml20utils
    open core

clauses
    guidToHex(nativeGuid(U, S1, S2, B1, B2, B3, B4, B5, B6, B7, B8)) =
        string::concatList(
            [
                string::format("%x", U),
                string::format("%x", S1),
                string::format("%x", S2),
                string::format("%x", B1),
                string::format("%x", B2),
                string::format("%x", B3),
                string::format("%x", B4),
                string::format("%x", B5),
                string::format("%x", B6),
                string::format("%x", B7),
                string::format("%x", B8)
            ]).

clauses
    formatDateXML(Date) = DateStr :-
        TF = timeFormatter::new_UTC(),
        DateStr = string::concatList([TF:formatDate(Date, "yyyy-MM-dd"), "T", TF:formatTime(Date, "HH:mm:ss"), "Z"]).

clauses
    inflate(Input) = Output :-
        SrcLen = binary::getSize(Input),
        OutLen = SrcLen * 8,
        % output buffer must be at least 8 times bigger than input
        OutBlock = memory::allocAtomicHeap(OutLen),
        %InPtr = convert(pointer, Input),
        PActualDestLen = memory::mk_pUnsigned(uncheckedConvert(unsigned, OutLen)),
        %_PSrcLen = memory::mk_pUnsigned(uncheckedConvert(unsigned, SrcLen - 2)),
        R = zlib::uncompress_withoutHeader(OutBlock, PActualDestLen, Input),
        if R = zLib::z_ok then
            ActualDestLen = memory::getUnsigned(PActualDestLen),
            Output = binary::createAtomicFromPointer(OutBlock, uncheckedConvert(byteCount, ActualDestLen))
        else
            exception::raise_errorf("ZLIB inflate error: %", R)
        end if.

    deflate(Input) = Output :-
        SrcLen = binary::getSize(Input),
        OutBlock = memory::allocAtomicHeap(SrcLen),
        InPtr = convert(pointer, Input),
        DestLen = zlib::compressBound(uncheckedConvert(unsigned, SrcLen)),
        PActualDestLen = memory::mk_pUnsigned(DestLen),
        R = zlib::compress(OutBlock, PActualDestLen, InPtr, uncheckedConvert(unsigned, SrcLen)),
        if R = zlib::z_ok then
            % skip firts 2 bytes
            ActualDestLen = memory::getUnsigned(PActualDestLen),
            OutPtr = memory::pointerAdd(OutBlock, 2),
            Output = binary::createAtomicFromPointer(OutPtr, uncheckedConvert(byteCount, ActualDestLen - 2))
        else
            exception::raise_errorf("ZLIB deflate error: %", R)
        end if.

end implement saml20utils
