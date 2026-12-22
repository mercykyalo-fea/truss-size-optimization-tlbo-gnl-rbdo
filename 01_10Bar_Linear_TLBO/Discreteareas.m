%% Step 1: Define min and max diameters
d_min = 10;     % minimum diameter (mm)
d_max = 220;    % maximum diameter (mm)

%% Step 2: Convert to circular areas
A_min = pi*(d_min^2)/4;   % min area (~79 mm²)
A_max = pi*(d_max^2)/4;   % max area (~38013 mm²)

%% Step 3: Create 50 discrete areas
num_values = 50;            % total discrete areas
area_set = linspace(A_min, A_max, num_values);   % 50 evenly spaced areas

disp(area_set)
