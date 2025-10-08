% Defect Microscope Software
% Author: Julian Villamayor
% CSU - ERC / FIUBA
%----------------------------------------------------------------------------------------
% The use of this software goes with the the defect microscope developed at ERC-CSU.
% By running this program, having previously set an optic with the TI-DLP projector
% as structured light source, the surface is scanned in a grid-like fashion, alternating
% between pictures with the SL pattern and without it. 
%
% Please, set correctly the declared variables before runing.
%----------------------------------------------------------------------------------------


function mainAcq(varargin)

  if pwd ~= "C:\dmR\src"
    cd('C:\dmR\src')
  end

  % add the folder 'Sub_Functions' to the Matlab search path so it finds any
  % functions placed in that subfolder
  if ~isdeployed
    addpath([pwd filesep 'subfunctions']);
  end

  % folder for storing scanning data
  cd('../data')

  % make directory for measurement
  t = datetime('now','TimeZone','local','Format','dd-MM-y_HH-mm');
  disp(string(t));
  mkdir(string(t));
  cd(string(t));


  %-----------------
  % Variable declaration:
  % Change according to scan
  %-----------------

  % To write images on memory
  debugFlag = true;

  % To make a uniform grid between subsquares
  uniform = true; 

  % For controlling the structured light pattern
  patternFlag = true; 

  % Until the focus control is developed, there are two ways of setting the z
  % axis. One is to fit a plane with the focus positions. And other is to set 
  % a fixed value for z (when overrideFlag is true)
  overrideFlag = false;
  overrideFocus = 250;

  % params are the parameters from the fit plane done MATLAB app "DefectMicSL".
  params = [1.6375e-05, -4.7539e-08, -0.007108, 1.0001];


  %%% Scan parameters %%%
  % First set an initial xy coordinate and the size of the optic in inches (inDiameter)
  % Check manual for position reference.
  sqParameter = 3; % divide each side of de scan area in #sqParameter subsquares
  initialPosition = [216.5 262];%mm 
  inDiameter = 1;%inches 
  sampleDiameter = 25.4*inDiameter; %mm 
  overlap = 0.50; % from 0 to 1, fraction of overlap expected between images
  velocityScan = 50; %mm/min
  lenSq = sampleDiameter/sqParameter; %mm

  % Camera parameters
  pixelsize = 0.7326/1000; %mm - 5X Objective calibration- change with different magnifications
  expTime= 160000;  %us - exposure time for measurements
  sizeImage = [3036, 4024]; %camera resolution


  %%% SL Pattern initialization %%%
  % Functions to call for the image of the second screen (proyected by the TI-DLP)
  [devices, resolutions] = fullscreenInfo();
  display(devices);
  screenNumber = 2; 

  try
      [~,res] = fullscreenInfo();
      imageSize = res(:,:,screenNumber); 
  catch
      disp("No projector");
      imageSize = [1080 1920];
  end

  % Pattern creation
  spaceR = 2; %pixel spacing in the rows
  spaceC = 3; %pixel spacing in the columns
  intensity = 0.2; %set from 0 to 1
  slPattern = createImage(imageSize, spaceR, spaceC,intensity);


  %-----------------
  % Grid Generation
  %-----------------

  %scanning grid generation, with z inclination correction
  [subgrid, vertex, numGrid] = generateSquareAndGrid(sqParameter, initialPosition, sampleDiameter, overlap, pixelsize, params, uniform);
  [nbSubSquareX, nbSubSquareY, ~] = size(subgrid);
  disp(numGrid);

  %Plotting and checking values before operating
  maxZ = NaN;
  minZ = NaN;

  figure
  hold on
  for l=1:nbSubSquareX
    for j=1:nbSubSquareY
      data = subgrid{j,l};
      data = data.';
      data = cell2mat(data(:));
      x = data(:,1);
      y = data(:,2);
      z = data(:,3);

      if isnan(maxZ), maxZ = max(z); end
      if isnan(minZ), minZ = min(z); end
      if min(z)< minZ, minZ = min(z); end
      if max(z)> maxZ, maxZ = max(z); end

      scatter3(x,y,z, 'Color', 'b');
    end
  end
  for i=1:size(vertex,1)
      plot(vertex{i,1},vertex{i,2}, 'Color', 'r')
  end
  hold off

  display(["min", minZ, " max", maxZ]);
  if overrideFlag
    disp("The override value has been set to: ");
    disp(overrideFocus)
  end

  %Control of the grid. Important for development. To avoid collisions until
  %the final configuration for the voron is reached.
  prompt = "Press y to continue or n to break";
  display([prompt]);
  in = input(prompt, "s");

  if in == 'y'
    disp("GO");
  elseif in == 'n'
    error('Check the grid');
  else
    error('Wrong input');
  end

  %-----------------
  % Scanning 
  %-----------------

  %Camera initialization
  id="2";
  cam = initCamera(expTime,id);

  counter = 1;

  % generate folders for storing data corresponding to each subsquare
  if debugFlag
    for nFold=1:sqParameter*sqParameter
        name = strjoin(['folder', string(nFold)],'');
        mkdir(name)
    end
  end

  % Main loop on subsquares
  try    
      for nSY=1:nbSubSquareY
        for nSX=1:nbSubSquareX
          tic;
          
          if debugFlag
              nameFolder = strjoin(['folder', string(counter)],'');
              cd(nameFolder);
          end

          sizeSubSq= numGrid{nSY,nSX};
          if uniform
            nXGrid = sizeSubSq(1); 
            nYGrid = sizeSubSq(2);
          else
            nXGrid = sizeSubSq(2); 
            nYGrid = sizeSubSq(1);
          end

          %Does the scan of the subregion and image acquisition
          grid = subgrid{nSY,nSX};
          imgCell = doScan(grid,velocityScan,nYGrid,nXGrid,cam,debugFlag,patternFlag,slPattern,screenNumber,overrideFlag,overrideFocus);

          if debugFlag
              cd(['..' filesep]);
          end
      
          counter = counter+1;
          toc;
        end
      end
  catch ME
      delete(cam);
      rethrow(ME)
  end

  %close camera to avoid errors 
  delete(cam);
end