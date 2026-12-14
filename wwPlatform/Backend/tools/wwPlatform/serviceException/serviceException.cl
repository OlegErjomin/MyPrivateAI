% Copyright PDC

namespace wwPlatform

class serviceException

predicates
    % Example: WorkSpace not found
    % Insufficient permissions
    userError : (...) erroneous [programpoint].
    userErrorf : (string FormatString [formatString], ...) erroneous [programpoint].
    % Example: TypeList and ValList must have same number of arguments
    frontendError : (...) erroneous [programpoint].
    frontendErrorf : (string FormatString [formatString], ...) erroneous [programpoint].
    % Example: Cannot connect to service
    % Example: Mail cannot be sendt
    % Example: Entity Model do not exist in DB
    infrastructureError : (...) erroneous [programpoint].
    infrastructureErrorf : (string FormatString [formatString], ...) erroneous [programpoint].
    % Backend errors
    % Example: Predicate XX not yet defined
    % Example: This clause should never be reached
    internalError : (...) erroneous [programPoint].
    serviceQueryCanceled : (...) erroneous [programpoint].

end class serviceException
