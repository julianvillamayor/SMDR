function img = createImage(imageSize, spaceR, spaceC, intensity)
    % Create spatial structured light (SL) pattern for being projected onto 
    % the optic.
    % -Input-
    %   imageSize: [H,W] in pixels. Size of expected pattern image
    %   spaceR: positive integer. Spatial frequency on Rows for the SL image. 
    %   spaceC: positive integer. Spatial frequency on Columns for the SL image.
    %   intensity: float [0,1]. Intensity of the projected pattern
    %
    % -Output-
    %   img: [H,W] matrix. Resulting image for projection
    
    %initialize binary image for creating the pattern in the columns
    img1 = zeros(imageSize(1), imageSize(2));

    
    % counters
    col = 1;
    count = 1;
    bin = 0;

    spacing = spaceC;

    % Max amount consecutive pixels turned on
    limitCount = 3;

    % Generate column pattern on initialized image
    while col < imageSize(2)

        if ~bin
            col = col + spacing;
            bin = 1;
        
        else
            img1(:,col:col+count-1) = 1;
        
            col = col + count;
            bin = 0;
            count = count + 1;

            if count > limitCount
                count = 1;
            end
        end

    end

    %initialize binary image for creating the pattern in the rows
    img2 = zeros(imageSize(1), imageSize(2));

    % counters
    row = 1;
    count = 1;
    bin = 0;

    % Max amount consecutive pixels turned on
    spacing = spaceR;
    limitCount = 3;
    
    % Generate row pattern on initialized image
    while row < imageSize(1)
        if ~bin
            row = row + spacing;
            bin = 1;
        
        else
            img2(row:row+count-1,:) = 1;
        
            row = row + count;
            bin = 0;
            count = count + 1;

            if count > limitCount
                count = 1;
            end
        end
    end

    % Final binary image generation
    imgT = img1.*img2;

    % intensity modulation
    assert(intensity<=1);
    img = intensity*imgT;
end