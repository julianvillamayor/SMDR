function imgCell = doScanTablet(grid,velg,nb_vertical_tiles,nb_horizontal_tiles, cam, debugFlag,overrideFlag,overrideFocus,overrideFocusSL,paramsTablet)
    % Create spatial structured light (SL) pattern for being projected onto 
    % the optic.
    % -Input-
    % grid: cell. Grid of points to scan
    % velg: float. Velocity of the scan. In mm/min
    % nb_vertical_tiles: positive integer. Number of vertical tiles corresponding to the grid.
    % nb_horizontal_tiles: positive integer. Number of horizontal tiles corresponding to the grid.
    % cam: Camera Object
    % debugFlag: bool. For writing images in drive during the scan.
    % overrideFlag: bool. For overriding the inclination model of the scanned surface.
    % overrideFocus: float. Override value for the coating surface
    % overrideFocusSL: float. Override value for the LED screen
    % paramsTablet: array dim=4. Fitted plane parameters.
    %
    % -Output-
    % imgCell: cell. Cell with the scanned images.

    imgCell = cell(nb_vertical_tiles,nb_horizontal_tiles);

    %counter for name of picture
    counterPic = 1;
    %len = size(grid,1);

    % Scan through the grid
    for i=1:nb_vertical_tiles
        for j=1:nb_horizontal_tiles

            % declare point of grid 
            disp = grid{i,j}(:);

            Xg = disp(1);
            Yg = disp(2);
            Zg = disp(3);

            %Xg = transformScaleFactor(Xg,1.015);
            %Yg = transformScaleFactor(Yg,1.01);

            % calculate z position of the SL pattern with the LED screen
            zPattern = calculateSLPatternFocus(Xg,Yg,paramsTablet);

            if overrideFlag
                Zg = overrideFocus;
                zPattern = overrideFocusSL;
            end

            % Perform movement
            zInterm = zPattern + 1; % Intermediate point to align backlash
            performMovement(Xg,Yg,zInterm,velg);
            %Move to LED screen
            performMovement(Xg,Yg,zPattern,velg);
            %Get image of pattern
            img1 = getsnapshot(cam);
            pause(0.5);
            %Move to sample and get image
            performMovement(Xg,Yg,Zg,velg);
            img = getsnapshot(cam);
            
            
            % If writing in drive enabled
            if debugFlag
                name = strjoin([string(counterPic), 'SL.png'],'');
                imwrite(uint8(img1), name);
                name = strjoin([string(counterPic), '.png'],'');
                imwrite(uint8(img), name);
            end

            % output coordinates for reconstruction
            J = j;
            I = nb_vertical_tiles - i + 1;
            %imgCell{I,J} = double(img);
            counterPic = counterPic + 1;
        end
    end
    

end

function performMovement(x,y,z, velg)
    % generate the movement
    query_gcode('G90');
    query_coord(x,y,z,velg);
    % wait until previous command finishes
    query_gcode('M400');
end

function elem = transformScaleFactor(coord,scale)
    % for testing. input scale factor for systematic errors
    elem= coord*scale;
end