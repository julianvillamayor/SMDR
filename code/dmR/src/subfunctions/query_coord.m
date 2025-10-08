function result = query_coord(x,y,z,vel)
    %Generate gcode for the Klipper Software.
    gcode = strcat('G1X', num2str(x),'Y',num2str(y),'Z', num2str(z),'F', num2str(vel));
    %Query gcode
    resp = query_gcode(gcode);
    %HTTP protocol response
    result = resp;
end
            