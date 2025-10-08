% Defect Microscope Image Reconstruction Software
% Author: Julian Villamayor
% CSU - ERC / FIUBA
%----------------------------------------------------------------------------------------
% Code for reconstruction. Selects folder with images taken according to the scan done 
% with the "dmR" program.
%
% This code uses excerpts from the MIST software developed by NIST, modified when needed
% https://github.com/USNISTGOV/MIST
%----------------------------------------------------------------------------------------

% Set root folder
if pwd ~= "C:\RecDM\src"
    cd('C:\RecDM\src')
end
% Add to path the folder with auxiliary functions
addpath([pwd filesep 'subfunctions']);

% Select relevant directory where the previously scanned images are located
%directory = "..\imgs\testTablet2\folder2";
directory = uigetdir(pwd);

% Scanned image resolution
redX = 4024;
redY = 3036;
sizeImage = [redY,redX];

% Input scan overlap and dimensions of image grid (got from running the acquisition program)
estimated_overlap_x = 10;
estimated_overlap_y = 10;
nb_vertical_tiles = 14;
nb_horizontal_tiles = 11;

% Stage model parameters
max_repeatability = 200; %distance measured in pixels
overlap_error = 2; % percentage

% Name for writing the reconstruction images, the '_SL' indicates the one with the pattern.
nomWrite = '13-05-2025_14-56.h5';
nomWriteSL = '13-05-2025_14-56_SL.h5';
nomMatSave = 'parmRec.mat'; % for saving the global position information, relevant for corrected counting


%%%%%%%%%%%%%
% Main Code %
%%%%%%%%%%%%%

tic
% Load image paths to a cell.
[imgCell, labels]= loadImgsNoRam(directory, nb_vertical_tiles, nb_horizontal_tiles, true); % When 'true' that loads the 
                                                                                           % projected light images

% Do registration between pictures, by the Phase Correlation Image Alingment Method
[Y1, X1, Y2, X2, CC1, CC2] = compute_pciam(imgCell);

% Do optimization, according to a physical model from the accuracy and repeatibility of the stage
[Y1, X1, Y2, X2, CC1, CC2] = translation_optimization(imgCell, Y1, X1, Y2, X2, CC1, CC2, max_repeatability, overlap_error, estimated_overlap_x, estimated_overlap_y,sizeImage);

% Declare the unidirectional graph for global image composition
[tiling_indicator, tile_weights, global_y_img_pos, global_x_img_pos] = minimum_spanning_tree(Y1, X1, Y2, X2, CC1, CC2);

% Compose image with the light pattern. The method for assembly involves averaging the images, but there 
% are alternative ways of overlapping the images, like linear blending or overlay
ISL = assemble_stitched_image(imgCell, global_y_img_pos, global_x_img_pos, tile_weights, 'average');

% Save image with the light pattern
imgsize = size(ISL);
blocksize = size(ISL);
initval = uint8(0);
bim = blockedImage(nomWriteSL,imgsize,blocksize,initval, "Mode",'w');
setBlock(bim,[1,1],uint8(ISL));
bim.Mode = 'r';

% Once did the alignment with the projected light pattern now we assemble the sample surface data with
% this information

% Load image paths to a cell. This time with the sample surface images
[imgCell, labels]= loadImgsNoRam(directory, nb_vertical_tiles, nb_horizontal_tiles, false);

% Do optimization on the sample surface images
[Y1, X1, Y2, X2, CC1, CC2] = translation_optimization(imgCell, Y1, X1, Y2, X2, CC1, CC2, max_repeatability, overlap_error, estimated_overlap_x, estimated_overlap_y,sizeImage);

% Declare the unidirectional graph for global image composition
[tiling_indicator, tile_weights, global_y_img_pos, global_x_img_pos] = minimum_spanning_tree(Y1, X1, Y2, X2, CC1, CC2);

% Compose image with the sample surface images.
I = assemble_stitched_image(imgCell, global_y_img_pos, global_x_img_pos, tile_weights, 'average');

% Save image with the sample
imgsize = size(I);
blocksize = size(I);
initval = uint8(0);
bim = blockedImage(nomWrite,imgsize,blocksize,initval, "Mode",'w');
setBlock(bim,[1,1],uint8(I));
bim.Mode = 'r';

% Save information from the reconstruction to account for overlapping regions in count
save(nomMatSave, "global_x_img_pos", "global_y_img_pos", "tile_weights");

toc

% Code snippet for tile recognition in reconstruction
% figure
% imshow(uint8(I));
% hold on 
% for k=1:numel(global_x_img_pos)
%     try
%         drawrectangle(gca, "Position", [global_x_img_pos(k), global_y_img_pos(k), redX, redY], ...
%          "Color",'r', "FaceAlpha",0, "Label", string(labels(k)));
%     catch
%         continue
%     end
% end
% hold off
% 
% if writeFlag
%     imwrite(uint8(I),nomWrite);
%     exportgraphics(gca, 'graph.png');
% end