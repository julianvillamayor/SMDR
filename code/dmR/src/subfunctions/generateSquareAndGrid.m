function [grid, vertex, dimensionGrid] = generateSquareAndGrid(sqParameter, initialPosition, sampleDiameter, overlap, pixelsize, params, uniform)
    % Generate grid for scanning 
    % -Input-
    %   sqParameter: positive integer. Separate scanning area in subsquares, ie. if  sqParameter=3 the total area
    %                               is divided in 3x3 subsquares.
    %   initialPosition: 2d array. Initial coordinates to start scan. Must be the bottom left corner (son the minimun X
    %                           and Y values of the grid) 
    %   sampleDiameter: float. Size of optic in mm. 
    %   overlap: float in [0,1]. Fractional image superposition between pictures.
    %   pixelsize: float. Calibration of camera pixel for a given magnification. In mm.
    %   params: 4d array. Fitted incline plane coefficients.
    %   uniform: bool. If the grid is uniform between subgrids.
    % -Output-
    %   grid: Cell. With the points [X,Y,Z] for scanning the surface.
    %   vertex: Cell. Vertex from each subsquare.
    %   dimensionGrid: Cell. number of horizontal and vertical tiles from each subsquare.

    %initialize each subsquare vertex
    numRec = 1; %Subsquare counter
    diff = sampleDiameter/sqParameter;
    xV = initialPosition(1) + (0:(sqParameter-1))*diff;
    yV = initialPosition(2) + (0:(sqParameter-1))*diff;
    
    vertex = cell(sqParameter*sqParameter,2);
    grid = cell(sqParameter,sqParameter);
    dimensionGrid = cell(sqParameter,sqParameter);
    
    % Case if uniform is wanted:
    % First in the total area is generated the uniform grid and then is asigned
    % Each point to the corresponding subsquare
    if uniform
        xin = initialPosition(1);
        xend = xin + sampleDiameter;
        yin = initialPosition(2);
        yend = yin + sampleDiameter;

        gridChunck = genGrid(xin,xend,yin,yend,overlap,pixelsize,params);
       
        gridChunck = gridChunck.';

        % For each subsquare
        while numRec <= sqParameter*sqParameter
            for i=1:sqParameter %Y coordinate

                yRec = [yV(i), yV(i),yV(i)+diff,yV(i)+diff,yV(i)]; % Set Y Values of the corners of a rectangle
                for j=1:sqParameter %X coordinate

                    xRec = [xV(j), xV(j)+diff,xV(j)+diff,xV(j),xV(j)]; % Set X Values of the corners of a rectangle
                    
                    vertex{numRec,1}= xRec;
                    vertex{numRec,2}= yRec;

                    data = gridChunck(:);
                    data = cell2mat(data);
                    x = data(:,1);
                    y = data(:,2);

                    % Check if XY point is in declared subsquare
                    in = inpolygon(x,y,xRec,yRec);

                    % Associate points to grid
                    grid{i,j} = gridChunck(in); %y,x
                    temp = cell2mat(grid{i,j});

                    %determine number of rows and columns
                    numRow = numel(find(temp(:,2)==temp(1,2)));
                    numCol = uint8(size(grid{i,j},1)/numRow);
                    grid{i,j} = reshape(grid{i,j},numRow, numCol);
                    grid{i,j} = grid{i,j}.';
                    dimensionGrid{i,j} = [numRow, numCol];
                    
                    numRec = numRec+1;
                end
            end
        end
    % Non uniform case.
    % A grid is generated inside each subsquare
    else
        while numRec <= sqParameter*sqParameter
            for i=1:sqParameter %y
                yin = yV(i);
                yend = yV(i)+diff;
                
                yRec = [yV(i), yV(i),yV(i)+diff,yV(i)+diff,yV(i)];
                
                for j=1:sqParameter %x
                    xin = xV(j);
                    xend = xV(j)+diff;
                    xRec = [xV(j), xV(j)+diff,xV(j)+diff,xV(j),xV(j)];
                    vertex{numRec,1}= xRec;
                    vertex{numRec,2}= yRec;
                    

                    gridChunck = genGrid(xin,xend,yin,yend,overlap,pixelsize,params);
                    grid{i,j} = gridChunck; %y,x
                    dimensionGrid{i,j} = size(gridChunck);

                    numRec = numRec+1;
                end
            end
        end
    end
end

function grid = genGrid(xin,xend,yin,yend,overlap,pixelsize,params)

    % Camera data
    pixelX = 4024;
    pixelY = 3036;
    fov = [pixelX*pixelsize,pixelY*pixelsize];
    
    % Grid displacement acording to overlap
    displacementX = fov(1)*(1-overlap);
    displacementY = fov(2)*(1-overlap);

    % Area X and Y range
    dX = xend-xin;
    dY = yend-yin;
    
    % Number of points in area
    numX = ceil(dX/displacementX);
    numY = ceil(dY/displacementY);

    % init grid
    grid = cell(numY, numX);
    
    % Array of values
    xPointsImages = xin + (0:numX-1)*displacementX;
    yPointsImages = yin + (0:numY-1)*displacementY;

    % Compose [X,Y,Z] points of the grid
    for i=1:numY
        for j=1:numX
            zeta = focusPlane(xPointsImages(j),yPointsImages(i), params);
            grid{i,j} = [xPointsImages(j),yPointsImages(i),zeta];
            %counter = counter+1;
        end
    end
    
end

function zeta = focusPlane(x,y, params)
    if ~isempty(params) 
        a = params(1);
        b = params(2);
        c = params(3);
        d = params(4);
        zeta = -(d/c) - (a/c)*x - (b/c)*y;
    else
        zeta = 0;
    end
end