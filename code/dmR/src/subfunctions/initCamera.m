function cam = initCamera(expTime, id)
    % -Input-
    %   expTime: positive float. Exposure time in microseconds 
    %   id: positive integer. Number of camera
    % -Output-
    %   cam: Camera object from MATLAB
    cam = videoinput("gentl",id);

    video = getselectedsource(cam);
    video.ExposureTime = expTime;
end
