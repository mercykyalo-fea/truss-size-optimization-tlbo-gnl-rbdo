%% 3. AREA POOL & GROUP MAPPING (Metric: mm^2)
% This script defines the 8 Design Groups for the 25-bar truss
% and assigns areas based on your diameter pool (Max 205mm).

% -------------------------------------------------------------------------
% 1. DEFINE YOUR DISCRETE POOL (Example diameters in mm)
% -------------------------------------------------------------------------
% You can update this list with your actual available structural sections
D_pool = [10, 20, 30, 40, 50, 75, 100, 150, 200, 205]; % Diameters in mm
A_pool = (pi * (D_pool.^2)) / 4; % Areas in mm^2

% -------------------------------------------------------------------------
% 2. ASSIGN AREAS TO THE 8 GROUPS
% -------------------------------------------------------------------------
% For now, let's initialize each group with a starting area (e.g., 50mm diameter)
% In optimization, these values will change.
Group_Areas = ones(1, 8) * ((pi * 50^2) / 4); 

% -------------------------------------------------------------------------
% 3. MAP GROUPS TO THE 25 ELEMENTS (Research Benchmark Standard)
% -------------------------------------------------------------------------
A = zeros(1, 25); % Initialize area vector for 25 bars

A(1) = Group_Areas(1);                                   % Group 1: Bar 1
A(2:5) = Group_Areas(2);                                 % Group 2: Bars 2,3,4,5
A(6:9) = Group_Areas(3);                                 % Group 3: Bars 6,7,8,9
A(10:11) = Group_Areas(4);                               % Group 4: Bars 10,11
A(12:13) = Group_Areas(5);                               % Group 5: Bars 12,13
A(14:17) = Group_Areas(6);                               % Group 6: Bars 14,15,16,17
A(18:21) = Group_Areas(7);                               % Group 7: Bars 18,19,20,21
A(22:25) = Group_Areas(8);                               % Group 8: Bars 22,23,24,25

fprintf('\n--- AREA POOL & GROUP MAPPING LOADED ---\n');
fprintf('Design Groups: 8 | Total Elements: 25\n');
fprintf('Max Diameter in Pool: %.1f mm\n', max(D_pool));
fprintf('------------------------------------------\n');
