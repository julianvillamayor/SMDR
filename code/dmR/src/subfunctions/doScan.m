function imgCell = doScan(grid,velg,nb_vertical_tiles,nb_horizontal_tiles, cam, debugFlag, patternFlag, patternImage, screenNumber, overrideFlag, overrideFocus)
    % Create spatial structured light (SL) pattern for being projected onto 
    % the optic.
    % -Input-
    % grid: cell. Grid of points to scan
    % velg: float. Velocity of the scan. In mm/min
    % nb_vertical_tiles: positive integer. Number of vertical tiles corresponding to the grid.
    % nb_horizontal_tiles: positive integer. Number of horizontal tiles corresponding to the grid.
    % cam: Camera Object
    % debugFlag: bool. For writing images in drive during the scan.
    % patternFlag: bool. For proyecting the SL pattern with the TI-DLP projector
    % patternImage: image. SL pattern to be projected.
    % screenNumber: positive integer. Number of the corresponding screen projected.
    % overrideFlag: bool. For overriding the inclination model of the scanned surface.
    % overrideFocus: float. Override value
    % -Output-
    % imgCell: cell. Cell with the scanned images.

    %init output
    imgCell = cell(nb_vertical_tiles,nb_horizontal_tiles);
    
    sizePImg = size(patternImage);
    zeroImg = zeros(sizePImg(1), sizePImg(2)); 

    %counter for name of picture
    counterPic = 1;
    %len = size(grid,1);

    % Scan through the grid
    for i=1:nb_vertical_tiles
        for j=1:nb_horizontal_tiles

            % declare point of grid and move there
            disp = grid{i,j}(:);

            Xg = disp(1);
            Yg = disp(2);
            Zg = disp(3);
            if overrideFlag
                Zg = overrideFocus;
            end
            
            performMovement(Xg,Yg,Zg,velg);

            pause(0.5);
            
            % Case if SL pattern is enabled
            if patternFlag 
                %Project pattern
                fullscreen(patternImage, screenNumber);
                pause(0.2);

                %acquire resulting image with pattern
                img1 = getsnapshot(cam);

                %Project null screen
                fullscreen(zeroImg, screenNumber);
                pause(0.2);

                %acquire resulting image without pattern
                img = getsnapshot(cam);
                
                % If writing in drive enabled
                if debugFlag
                    namea = strjoin([string(counterPic), 'SL.png'],''); %With SL pattern
                    nameb = strjoin([string(counterPic), '.png'],''); % Without
                    imwrite(uint8(img1), namea);
                    imwrite(uint8(img), nameb);
                end
            % Case with no pattern
            else
                img = getsnapshot(cam);
                % If writing in drive enabled
                if debugFlag
                    name = strjoin([string(counterPic), '.png'],'');
                    imwrite(uint8(img), name);
                end
            end

            % output coordinates for reconstruction
            J = j;
            I = nb_vertical_tiles - i + 1;
            imgCell{I,J} = double(img);

            %for name of picture
            counterPic = counterPic + 1;
        end
    end
    

end

function performMovement(x,y,z, velg)
    % generate the movement
    query_coord(x,y,z,velg);
    % wait until previous command finishes
    query_gcode('M400');
end


