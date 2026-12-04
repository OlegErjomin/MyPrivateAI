namespace wwPlatform

class jwToken{@Payload, @Header} : jwToken{@Payload}
    open core
    [noDefaultConstructor]

constructors
    new : (string Token, function{string HeaderString, @Header} HeaderParser, predicate_dt{@Header} HeaderValidator,
        function{string PayloadString, @Payload} PayloadParser, predicate_dt{binary, binary} Validator).

end class jwToken
