% Copyright (c) 2026 BestProlog

interface gigaChatAgent
    open core

predicates
    run : (string UserPrompt) -> string Answer.
    % @short Send `UserPrompt` to GigaChat, execute any tool calls it requests through the MCP server
    % (repeating until the model answers with text) and return the final answer.
    % The conversation is remembered between calls.
    % @end

predicates
    reset : ().
    % @short Forget the conversation so far.
    % @end

properties
    maxSteps : unsigned.
    % @short Upper bound on model round trips per `run` (protects against tool-call loops). Default 8.
    % @end

properties
    diagnostic : boolean.
    % @short true: log every tool call and its result (passwords masked) to stderr while talking to the MCP server. Default false.
    % @end

/******************************************************************
    Streaming support
******************************************************************/
domains
    tokenCallback = (string Token).

properties
    streaming : boolean.
    % @short true: use stream mode and report text through `tokenHandler` as it arrives. Default false.
    % @end

properties
    tokenHandler : tokenCallback.
    % @short Called with each fragment of the answer text in streaming mode. Default prints to the console.
    % @end

/******************************************************************
 Output handlers
   Everything the agent reports goes through one of these three handlers,
   so a window can show it instead of the console.
******************************************************************/
domains
    lineCallback = (string Stamp, string Text).

properties
    lineHandler : lineCallback.
    % @short Called with every service record: a failed tool call at once, and after the run the reasons
    % of every tool that did not return a result once. `Stamp` is the time of the record.
    % Default prints to the console.
    % @end

properties
    diagnosticHandler : tokenCallback.
    % @short Called with every diagnostic record (a tool call and its result, passwords masked) while
    % `diagnostic` is true. Default writes to stderr.
    % @end

end interface gigaChatAgent
