function result = query_state()
result = false;
%assert(~isstring(command), "G code must be inserted");
options = weboptions(Timeout=Inf);
gcode= 'http://129.82.232.57/printer/objects/query?gcode_move';
result = webread(gcode, options);
end