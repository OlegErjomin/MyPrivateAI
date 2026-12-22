% Copyright (c) 2026 BestProlog

interface chatWindow supports formWindow
    open core, json

domains
    configResult = config(jsonValue Config); noConfig(string Problem).
    % the parsed configuration file, or the reason why there is none

predicates
    start : (configResult Result).
    % @short Starts the session with the configuration `Result` and returns at once: the session reports
    % through the page. Without a configuration the session stays closed and the reason is shown.
    % Call it after show.
    % @end

predicates
    showLine : (string Stamp, string Text).
    % @short Shows a service record in the transcript, shaped like the records of the agent.
    % @end

predicates
    shutdown : ().
    % @short Ends the session. Call it after the message loop has ended.
    % @end

end interface chatWindow
