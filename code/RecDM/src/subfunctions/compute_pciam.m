% Disclaimer: IMPORTANT: This software was developed at the National
% Institute of Standards and Technology by employees of the Federal
% Government in the course of their official duties. Pursuant to
% title 17 Section 105 of the United States Code this software is not
% subject to copyright protection and is in the public domain. This
% is an experimental system. NIST assumes no responsibility
% whatsoever for its use by other parties, and makes no guarantees,
% expressed or implied, about its quality, reliability, or any other
% characteristic. We would appreciate acknowledgement if the software
% is used. This software can be redistributed and/or modified freely
% provided that any derivative works bear some notice that they are
% derived from it, and any modified versions bear some notice that
% they have been modified.




function [t_Y1, t_X1, t_Y2, t_X2, CC1, CC2] = compute_pciam(imgCell)



assert(isa(imgCell,'cell'), 'Grid of Image file names must be a cell array of strings');


[nb_vertical_tiles, nb_horizontal_tiles] = size(imgCell);

% initialize the translation matricies
%North                                                    %West
t_Y1 = NaN(nb_vertical_tiles,nb_horizontal_tiles);        t_Y2 = NaN(nb_vertical_tiles,nb_horizontal_tiles);
t_X1 = NaN(nb_vertical_tiles,nb_horizontal_tiles);        t_X2 = NaN(nb_vertical_tiles,nb_horizontal_tiles);
CC1 = NaN(nb_vertical_tiles,nb_horizontal_tiles);         CC2 = NaN(nb_vertical_tiles,nb_horizontal_tiles);




for j = 1:nb_horizontal_tiles
  disp(j);
  parfor i = 1:nb_vertical_tiles
    % read image from disk
    I1 = double(imread(imgCell{i,j}));
    if i > 1
      % compute pciam north
      I2 = double(imread(imgCell{i-1,j}));
      [t_Y1(i,j), t_X1(i,j), CC1(i,j)] = pciam(I2, I1, StitchingConstants.NORTH, StitchingConstants.NB_FFT_PEAKS, 0);

    end
    if j > 1
      % perform pciam west
      I2 = double(imread(imgCell{i,j-1}));
      [t_Y2(i,j), t_X2(i,j), CC2(i,j)] = pciam(I2, I1, StitchingConstants.WEST, StitchingConstants.NB_FFT_PEAKS, 0);
    end
  end
end
  

end


