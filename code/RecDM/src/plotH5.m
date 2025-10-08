% Defect Microscope Image Reconstruction Software
% Author: Julian Villamayor
% CSU - ERC / FIUBA
%----------------------------------------------------------------------------------------
% Code for plotting the sample measurement and selecting the region of interest (ROI).
%----------------------------------------------------------------------------------------

% Clean up before plotting
clc; clear; close all;

% When true draw circle onto the image to select the ROI
drawFlag = true;

% Get path from the reconstructed images.
% Select preferably the '_SL' version of the measurments
[file,location] = uigetfile('*.h5');
path = fullfile(location,file);

% Loading image
info = hdf5info(path);
add_data = info.GroupHierarchy.Groups(1).Datasets(1).Name;
img = hdf5read(path,add_data);
bim = blockedImage(img);
mbim = makeMultiLevel2D(bim); %clear bim;

% Plot image
figure();
bigimageshow(mbim);

% Create a circular ROI interactively
%roi = drawcircle;
if drawFlag
    h = drawcircle('Color','w','FaceAlpha',0.2);
    display(h);
end