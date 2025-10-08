% Defect Microscope Image Reconstruction Software
% Author: Julian Villamayor
% CSU - ERC / FIUBA
%----------------------------------------------------------------------------------------
% Code for having the efective defect count, accounting the overlap error 
%----------------------------------------------------------------------------------------

if pwd ~= "C:\RecDM\src"
    cd('C:\RecDM\src')
end

% Add to path the folder with auxiliary functions
addpath([pwd filesep 'subfunctions']);

% Load reconstruction data
load("..\data\dataThesis\hfsiox25.mat");
% Load segmentation data
load("..\data\dataThesis\hfsiox25_CC70.mat")

% Set CC object and the total area of the measurement
totareaSmdr = area_total_m;
rpSmdr = rp;

% Declare the position of the defects according to the regionprops()
positions = cat(1,rpSmdr.Centroid);
areas = cat(1,rpSmdr.Area);
x = positions(:,2);
y = positions(:,1);

% Area threshold (lower bound of areas)
arTh = 4;

[count,~,st]  = correctByOverlap(global_x_img_pos,global_y_img_pos,tile_weights,y,x);
%[count,~,stat]  = correctByOverlapAndArea(global_x_img_pos,global_y_img_pos,tile_weights,y,x,areas,arTh)

cmax = size(rpSmdr,1);

disp(["Conteo Ajustado Por Overlap: ", count]);
disp(["Conteo Normal SMDR: ",cmax]);


disp("Count by region SMDR");
disp("1   2   3   4");
disp(st)

disp(["Measurment: ", 0.5*(cmax+count)]);
disp(["Error: ", 0.5*(cmax-count)]);


disp(["Normalized Measurment: ", 0.5*(cmax+count)/totareaSmdr]);
disp(["Error: ", 0.5*(cmax-count)/totareaSmdr]);


function [count,countsI,stat]  = correctByOverlap(global_x,global_y,tile_weights,x,y)
    %Function for correcting count given overlap
    nb_img_tiles = numel(global_x);
    
    % Camera data
    img_width = 4024;
    img_height= 3036;
    % translate the positions to (1,1)
    global_y = round(global_y - min(global_y(:)) + 1);
    global_x = round(global_x - min(global_x(:)) + 1);

    stitched_img_height = max(global_y(:)) + img_height + 1;
    stitched_img_width = max(global_x(:)) + img_width + 1;

    [~,assemble_ordering] = sort(tile_weights(:), 'ascend');

    countsI = zeros(stitched_img_height, stitched_img_width, 'single');

    % For generatinf a matrix that has the same size as the image and associates
    % Each pixel with the numer of images that it averages
    for k = 1:nb_img_tiles
        img_idx = assemble_ordering(k);
        % Assemble the image to the global one
        x_st = global_x(img_idx);
        x_end = global_x(img_idx)+img_width-1;
        y_st = global_y(img_idx);
        y_end = global_y(img_idx)+img_height-1;
        countsI(y_st:y_end,x_st:x_end) = countsI(y_st:y_end,x_st:x_end) + 1;
    end

    %Number of defects
    numPosition = size(x,1);

    count = 0;
    stat = zeros(1,4);

    % Check position of defect and the zone it belongs to correct count
    for j=1:numPosition

        xtemp = round(x(j));
        ytemp = round(y(j));

        count = count + 1/countsI(ytemp,xtemp);
        stat(countsI(ytemp,xtemp)) = stat(countsI(ytemp,xtemp)) + 1;
    end

end

function [count,countsI,stat]  = correctByOverlapAndArea(global_x,global_y,tile_weights,x,y,areas,areaTh)
    % The same as correcting by overlap, but filtering by area of defects
    % As input it is declared a lower bound on the areas.
    nb_img_tiles = numel(global_x);
    img_width = 4024;
    img_height= 3036;
    % translate the positions to (1,1)
    global_y = round(global_y - min(global_y(:)) + 1);
    global_x = round(global_x - min(global_x(:)) + 1);

    stitched_img_height = max(global_y(:)) + img_height + 1;
    stitched_img_width = max(global_x(:)) + img_width + 1;

    [~,assemble_ordering] = sort(tile_weights(:), 'ascend');

    countsI = zeros(stitched_img_height, stitched_img_width, 'single');

    for k = 1:nb_img_tiles
        img_idx = assemble_ordering(k);
        % Assemble the image to the global one
        x_st = global_x(img_idx);
        x_end = global_x(img_idx)+img_width-1;
        y_st = global_y(img_idx);
        y_end = global_y(img_idx)+img_height-1;
        countsI(y_st:y_end,x_st:x_end) = countsI(y_st:y_end,x_st:x_end) + 1;
    end

    numPosition = size(x,1);

    count = 0;
    stat = zeros(1,4);

    for j=1:numPosition

        xtemp = round(x(j));
        ytemp = round(y(j));
        areatemp = areas(j);

        if areatemp > areaTh
        count = count + 1/countsI(ytemp,xtemp);
        stat(countsI(ytemp,xtemp)) = stat(countsI(ytemp,xtemp)) + 1;
        end
    end

end