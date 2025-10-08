function z = calculateSLPatternFocus(X, Y, paramsTablet)
    % Function to calculate the z value from a set of coeficients
    % and (XY) position, given that a plane follows a formula
    %   a*X+b*Y+c*Z+d=0

    % Parameters obtained through the DefectMicSL app
    a = paramsTablet(1);
    b = paramsTablet(2);
    c = paramsTablet(3);
    d = paramsTablet(4);

    % Calculate value
    z = -(d/c) - (a/c)*X - (b/c)*Y;
end
