% Defect Microscope Image Reconstruction Software
% Author: Julian Villamayor
% CSU - ERC / FIUBA
%----------------------------------------------------------------------------------------
% Code for the defect count statistics
%----------------------------------------------------------------------------------------

%------------%
% Parameters %
%------------%

% If true show blocked image at end of the run
showBIM = true;

% If true show binarized image at end of the run
showBinary = false;

% Binarization threshold
threshold = 0.70; % from [0,1]

% Pixel calibration.
% Usual values:
% MTID (5X magnification): 0.00148973617/4024
% SMDR (5X magnification): 0.7326/1e6
pixel_x = 0.7326/1e6; %in meters


%Circle mask data. Taken from the ROI from 'plotH5.m' just as printed in there..
center = [2.2835e+04 1.7161e+04]; %in pixels
radius = 1.000e+04; %in pixels

% Name for saving the connected components (CC) data
nameSave = 'dataCC.mat';

%-----------%
% Main Code %
%-----------%

% Load image path
[file,location] = uigetfile('*.h5');
path = fullfile(location,file);

disp("Loading image")
info = hdf5info(path);
add_data = info.GroupHierarchy.Groups(1).Datasets(1).Name;
img = hdf5read(path,add_data);

% Create mask for isolating the relevant ROI
x = size(img,2); y = size(img,1); %clear img;
mask = createCircle(y,x, center(1), center(2), radius); % Create circular binary image
                                                        % From the ROI parameters

% Apply mask onto sample measurment
img = bsxfun(@times, img, cast(mask, 'like', img));


disp('Get defects...')
% Separate connected regions in the binary image from the sample
rp = regionprops(imbinarize(img,threshold));
% bin_img = img>230; % Alternative for setting threshold
% rp = regionprops(bin_img);


% Get count normalized by area and defects area
area_total = sum(mask,"all"); 
area_total_m = area_total*(pixel_x*pixel_x)*1e+06; % Area from the mask in mm2
disp('Defects per Area (mm2)')
disp(size(rp,1)/(area_total_m)); % Normalized count
area = [rp.Area]*pixel_x*pixel_x; %Connected components in mm2


% Defect Histogram
name = "";
edges = [0 1:1:100];
f1 = figure();
histogram(area.*1e12, edges); hold on
title(name)
xlabel("Tamaño Defecto ({\mu}m^{2})", 'FontSize',16)
ylabel("Frecuencia",'FontSize',16)
exportgraphics(f1, 'histogramaMed.png')

% Option to plot the binary image or the bigimage after the mask
if showBIM
    if showBinary
        bim = blockedImage(imbinarize(img,threshold));
    else
        bim = blockedImage(img);
    end
        
    mbim = makeMultiLevel2D(bim); %clear bim;
    figure();
    bigimageshow(mbim);
end

displayPixelHeatmap(imbinarize(img,0.5),135,pixel_x,center, radius,""); % Heatmap for area occupied by defects
                                                                        % on the surface
displayCountHeatmap(rp,size(img),135,size(rp,1),pixel_x,center, radius,""); % Heatmap for count of defects
                                                                            % on the surface
drawnow

% Save the data from CC
save(nameSave,"rp", "area_total_m", "pixel_x");



function mask = createCircle(xDim, yDim, xc, yc, radius)
    % This function creates the circular mask having the data
    % that is obtained in the plotH5 code.
    [xx,yy] = meshgrid(1:yDim,1:xDim);
    mask = false(xDim,yDim);
    mask = mask | hypot(xx - xc, yy - yc) <= radius;

end

function displayCountHeatmap(rp,img_size,bin_size,count,pixel,center, radius,name)
    mod_x = floor(mod(img_size(2),bin_size));
    mod_y = floor(mod(img_size(1),bin_size));
    w = img_size(2) - mod_x;
    h = img_size(1) - mod_y;
    cHm = zeros(h / bin_size + 1, w / bin_size + 1);

    temp = [rp.Centroid];
    xy = temp(1:2:end)';
    xy(:,2) = temp(2:2:end)';    
    
    for idx = 1:size(xy,1)
        cHm(ceil(xy(idx,2) / bin_size), ceil(xy(idx,1) / bin_size)) = cHm(ceil(xy(idx,2) / bin_size), ceil(xy(idx,1) / bin_size)) + 1;
    end

    f= figure('Position',[900 1 1600 1400]);
    imagesc([w/bin_size w-w/bin_size],[h/bin_size h-h/bin_size], cHm, ...
            'XData', [0 w*pixel*1000], 'YData', [0 h*pixel*1000]);    
    hold on
    title(name + " Heatmap Conteo (# de defectos), " + num2str(count) + " total", 'FontSize',18)
    xlabel('[mm]', 'FontSize',16);
    ylabel('[mm]', 'FontSize',16);
    %drawcircle('Center', center,'Radius', radius,'Color', 'w', 'FaceAlpha', 0.2);
    load("HeatCM1000.mat");
    colormap(HeatCM1000); cb = colorbar(); 
    ylabel(cb, 'Conteo [#]', 'FontSize',16,'Rotation',270)
    hold off
    exportgraphics(f, 'conteoHeat.png');

end

function displayPixelHeatmap(img, bin_size,pixel,center, radius, name)
    w = width(img);
    h = height(img);
    % bin = 30;
    mod_x_f = floor(mod(w,bin_size) / 2);
    mod_x_c = ceil(mod(w,bin_size) / 2);
    mod_y_f = floor(mod(h,bin_size) / 2);
    mod_y_c = ceil(mod(h,bin_size) / 2);
    img_rs = img(mod_y_f+1:h-mod_y_c,mod_x_f+1:w-mod_x_c);
    w = width(img_rs);
    h = height(img_rs);


    s = size(img_rs);
    bs = [bin_size bin_size]; % blocksize
    B = reshape(img_rs.',bs(1),s(2)/bs(1),[]);%floor(s(1)/bs(1)),[]);
    B = reshape(permute(B,[1 3 2]),bs(1),bs(2),[]);
    B = sum(sum(B,1),2);
    hm = reshape(B,s./bs)*pixel*pixel*1e12;
    
    f = figure('Position',[1 1 1600 1400]);
    imagesc([w/bin_size w-w/bin_size],[h/bin_size h-h/bin_size], hm, ...
            'XData', [0 w*pixel*1000], 'YData', [0 h*pixel*1000]);    
    hold on
    title(name + " Heatmap Area", 'FontSize',18)
    xlabel('[mm]', 'FontSize',16);
    ylabel('[mm]', 'FontSize',16);
    %drawcircle('Center', center,'Radius', radius,'Color', 'w', 'FaceAlpha', 0.2);
    load("HeatCM1000.mat");
    colormap(HeatCM1000); cb = colorbar(); 
    ylabel(cb, 'Area [\mum^2]', 'FontSize',16,'Rotation',270)
    hold off
    exportgraphics(f, 'conteoArea.png');
end