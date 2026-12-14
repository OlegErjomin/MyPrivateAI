% Copyright PDC
%
% Exclusive XML canonicalization (http://www.w3.org/TR/xml-exc-c14n/)
%

interface xmlC14n

properties
    inclusiveNamespaces : string*.

predicates
    transform : () -> string.
    transform8 : () -> string8.

end interface xmlC14n
