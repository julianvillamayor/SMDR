function result = query_gcode(command)
    result = false;
    %assert(~isstring(command), "G code must be inserted");
    options = weboptions(Timeout=Inf);

    %gcode parsing. Queried to the Static IP of the CB2 board. Need to be connected in CSU engrdom network
    gcode= strcat('http://129.82.232.57/printer/gcode/script?script=', command);
    resp = webread(gcode, options);
    if resp.result == "ok"
        result = true;
    end
end