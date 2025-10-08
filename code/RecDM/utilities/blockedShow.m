% Defect Microscope Image Reconstruction Software
% Author: Julian Villamayor
% CSU - ERC / FIUBA
%----------------------------------------------------------------------------------------
% Code for ploting big images and having it with microscopy bars
%----------------------------------------------------------------------------------------


% if pwd ~= "C:\RecDM\src"
%     cd('C:\RecDM\src')
% end
% 
% addpath([pwd filesep 'subfunctions']);

%path = '..\Data\9x9mm-3x3-0.5ovp.h5';
path = '..\src\imgSL.png';

% For having the image inverted, better for printing
flagPrint = false;

pixsize = 0.7326; %um
pixPerUm = 1/pixsize;
scalebarLength = 1000;

% For saving the image 
flagWrite = false;
save_name= 'reconstruccion_subsquares3x3.png';

% Load picture
bim = blockedImage(path);

if flagPrint
    fun = @(block_struct) imcomplement(block_struct.Data);
    bim = apply(bim,fun);
    c = 'black';
else
    c = 'white';
end

% Plot figure
f = figure();
hAx = axes(f);
bigimageshow(bim, 'Parent', hAx);
label = sprintf('%sm', '\mu'); % micrometer
hScalebar = scalebar(hAx, 'x', scalebarLength, label, 'Location', 'southeast', ...
            'ConversionFactor', pixPerUm, 'Margin', [20,20], 'Color', c);
if flagWrite
            exportgraphics(hAx,save_name);
end
