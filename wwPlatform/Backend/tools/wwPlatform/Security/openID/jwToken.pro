namespace wwPlatform

implement jwToken{@Payload, @Header}

facts
    payload : @Payload.

clauses
    new(Token, HeaderParser, HeaderValidator, PayloadParser, Validator) :-
        Parts = string::split(Token, "."),
        if list::length(Parts) <> 3 then
            exception::raise_definiteUser("MalformedJwTokenException")
        end if,
        HeaderJson = binary::fromBinary_utf8(cryptography::base64_decode(list::nth(0, Parts))),
        Header = HeaderParser(HeaderJson),
        if not(HeaderValidator(Header)) then
            exception::raise_definiteUser("InvalidJwTokenException")
        end if,
        PayloadJson = binary::fromBinary_utf8(cryptography::base64_decode(list::nth(1, Parts))),
        payload := PayloadParser(PayloadJson),
        Signed = binary::mkBinary(string::concat(list::nth(0, Parts), ".", list::nth(1, Parts))),
        Signature = cryptography::base64_decode(list::nth(2, Parts)),
        if not(Validator(Signed, Signature)) then
            exception::raise_definiteUser("InvalidJwTokenException")
        end if.

end implement jwToken
