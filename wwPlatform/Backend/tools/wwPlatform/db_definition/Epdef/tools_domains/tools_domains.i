interface val
    open core
domains

stddate             =  string.
stdtime             =  string.

time                =  time(hour,minute,seconds,hseconds).
hour                =  integer.
minute              =  integer.
seconds              =  integer.
hseconds             =  integer.

value =
    int(integer);         % integer
    uns(unsigned);
    str(string);          % String
    real(real);           % Real
    bin(binary);
    null_value;
    infinite;
    minus_infinite;
    object(object Obj);
    pointer(pointer Ptr).

valueType =
    integers;
    strings;
    ulongs;
    binaries;
    reals;
    nulls;
    infinites;
    minus_infinites;
    datetime; /* used by epdef - stored in comment_db */
    object;
    pointer.

namedValue = nv(string Name, value Value).

value_quote_type =
    noquotes;
    quotes;
    dblquotes.

% FUNCTION DOMAINS
value_reln =
    (value,value) determ  (i,i).
value_string_fct =
    (value) -> string  procedure  (i).

value_reln_object =
    /*object*/ (value,value) determ  (i,i).

value_MonadFct   = (val::value) -> val::value  procedure (i).

integer_integer_fct     =
    (integer) -> integer  procedure  (i).
stringorderingpredicate =
    (string,string) determ  (i,i).
real_reln =
    (real,real) determ  (i,i).
real_fct =
    (real,real) -> real  procedure  (i,i).


% LIST DOMAINS
value_list                =  value*.
value_list_list           =  value_list*.
value_list_list_list      =  value_list_list*.
value_list_list_list_list =  value_list_list_list*.
namedValue_list = namedValue*.
namedValue_list_list = namedValue_list*.
value_pair = p(value, value).
value_pair_list = value_pair*.
value_trio = t(value, value, value).
value_trio_list = value_trio*.
valuetype_list        =  valuetype*.

time_list = time*.
ref_list = pointer*.

domains
charlist         = char*.
stringinteger            = str_int(string,integer).
stringinteger_list       = stringinteger*.
stringinteger_list_list  = stringinteger_list*.

string_reln              = (string,string) determ.
integer_reln             = (integer,integer) determ.
long_reln                = (integer,integer) determ.
stringinteger_reln       = (stringinteger,stringinteger) determ.
stringlist_reln          = (string*,string*) determ.
value_list_reln          = (value_list,value_list) determ.
%value_list_reln_object   = object determ (value_list,value_list) - (i,i)
value_list_subset_dyad_result_pred =
    (integer Offset, integer* EqSubset,
               value_list, value_list, value_list) procedure  (i,i,i,i,o).

domains
  procedureCallback = () procedure  ().

  procedureString = (string) procedure  (i).

  procedureString_Real = (string) -> real  procedure  (i).

  procedureString_Real_list = procedureString_Real*.

  procedureStringList_String = (string*) -> string  procedure  (i).

  procedureString_StringString = (string, string, string) procedure  (i,o,o).

  updateopr =
    insertopr();
    deleteopr();
    updateopr().

  updateopr_list = updateopr*.

domains
  real_list = real*.
  real_list_list = real_list*.
  boolean_list = core::booleanInt*.

domains
  binaryList = binary*.



  objectCallback =
      /*object*/ () determ  ().

  objectDeterm =
      /*object*/ () determ  ().

  objectdetermlong =
      /*object*/ (integer) determ  (i).

  objectProcedure =
      /*object*/ () procedure  ().

%  procedureObject = procedure (generalObject) - (i)

  objectProcedureString =
      /*object*/ (string) procedure  (i).

  objectProcedureReal =
      /*object*/ (real) procedure  (i).

  objectProcedureLongLong =
      /*object*/ (integer, integer) procedure  (i,i).

  objectProcedure4Long =
      /*object*/ (integer, integer, integer, integer) procedure  (i,i,i,i).

  objectProcedureString_Real =
      /*object*/ (string) -> real  procedure  (i).

  objectProcedureStringList_String =
      /*object*/ (string*) -> string  procedure  (i).

  objectProcedureString_StringString =
      /*object*/ (string, string, string) procedure  (i,o,o).

  objectProcedureString_Real_list = objectProcedureString_Real*.

domains
% DOMAINS --------------------------------------------
  searchRestriction =
      relevant;
      all.

end interface val