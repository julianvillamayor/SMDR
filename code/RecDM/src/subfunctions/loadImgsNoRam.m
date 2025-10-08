function [imgCell, labelPic] = loadImgsNoRam(directory, nb_vertical_tiles, nb_horizontal_tiles, SLFlag)

    % Load image paths from the MLD and the structured light pattern '_SL.png'


    imgCell = cell(nb_vertical_tiles,nb_horizontal_tiles);
    labelPic = cell(nb_vertical_tiles,nb_horizontal_tiles);

    counter = 1;
    for i=1:nb_vertical_tiles
        for j=1:nb_horizontal_tiles
            if SLFlag
            imgTemp = strjoin([directory filesep strjoin([string(counter), 'SL.png'],'')],'');
            else
            imgTemp = strjoin([directory filesep strjoin([string(counter), '.png'],'')],'');
            end
            
            %imgTemp = imcomplement(imgTemp);
            I = nb_vertical_tiles - i + 1;
            %I = i;
            %J = nb_horizontal_tiles - j + 1;
            J = j;
            imgCell{I,J} = imgTemp;
            labelPic{I,J} = counter;
            counter = counter + 1;
        end
    end
end