% Defect Microscope Image Reconstruction Software
% Author: Julian Villamayor
% CSU - ERC / FIUBA
%----------------------------------------------------------------------------------------
% Code for ploting images (not *.h5) and having it with microscopy bars
%----------------------------------------------------------------------------------------



if pwd ~= "C:\RecDM\src"
        cd('C:\RecDM\src')
end
addpath([pwd filesep 'subfunctions']);


path = '..\imgs\StrucLight2.png';

% For having the image inverted, better for printing
flagPrint = false;

% Flag for having the microscopy bar
flagBar=true;


pixsize = 0.7326; %um
pixPerUm = 1/pixsize;
scalebarLength = 2;

% For saving the image 
flagWrite = true;
save_name= 'imgRecComputingGlobal.png';


if flagPrint
        f = figure();
        hAx = axes(f);
        imshow(padarray(imcomplement(imread(path)),[7 7], 0,'both'), 'Parent', hAx);
        label = sprintf('%sm', '\mu'); % micrometer
        if flagBar
        hScalebar = scalebar(hAx, 'x', scalebarLength, label, 'Location', 'southeast', ...
                'ConversionFactor', pixPerUm, 'Margin', [20,20], 'Color', 'black');
        end
        if flagWrite
                exportgraphics(hAx,save_name);
        end
else
        f = figure();
        hAx = axes(f);
        imshow(imread(path), 'Parent', hAx);
        label = sprintf('%sm', '\mu'); % micrometer
        if flagBar
        hScalebar = scalebar(hAx, 'x', scalebarLength, label, 'Location', 'southeast', ...
                'ConversionFactor', pixPerUm, 'Margin', [20,20], 'Color', 'white');
        end
        if flagWrite
                exportgraphics(hAx,save_name);
        end
end