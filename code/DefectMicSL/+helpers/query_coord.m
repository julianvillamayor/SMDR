function result = query_coord(x,y,z,vel)
gcode = strcat('G1X', num2str(x),'Y',num2str(y),'Z', num2str(z),'F', num2str(vel));
resp = helpers.query_gcode(gcode);
result = resp;
end
            