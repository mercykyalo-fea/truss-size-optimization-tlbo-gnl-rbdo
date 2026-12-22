%% 25-Bar Space Truss:  Benchmark
% This script scales the standard Table 1 benchmark (inches) to mm

clc; clear; close all;

% =========================================================================
% 1. DIMENSIONAL SCALING
% =========================================================================
% The standard benchmark height for one stage is 100 inches.
% To convert to mm, we use a Scaling Factor (SF).
SF = 25.4*1

% =========================================================================
% 2. NODE COORDINATE DEFINITION (Table 1 Ratios)
% =========================================================================
% Baseline coordinates [NodeID, X, Y, Z]
% Proportions derived from Camp & Farshchin (2014) 25-bar benchmark
Nodes_Base = [
    1,   37.5,   0.0,   200.0;    % Level 2: Top Chord
    2,  -37.5,   0.0,   200.0;    
    3,  100.0,  100.0,  100.0;    % Level 1: Intermediate Stage
    4,  100.0, -100.0,  100.0;    
    5, -100.0, -100.0,  100.0;    
    6, -100.0,  100.0,  100.0;    
    7,  200.0,  200.0,    0.0;    % Level 0: Foundation/Base
    8,  200.0, -200.0,    0.0;    
    9, -200.0, -200.0,    0.0;    
    10,-200.0,  200.0,    0.0     
];

% Apply Scaling Factor to convert all units to mm
Nodes_mm = Nodes_Base;
Nodes_mm(:, 2:4) = Nodes_Base(:, 2:4) * SF;

% --- COMMAND WINDOW OUTPUT ---
% This prints your XYZ coordinates .
fprintf('\n============================================================\n');
fprintf('TABLE 1: NODE COORDINATES FOR 25-BAR TRUSS (mm)\n');
fprintf('============================================================\n');
fprintf(' Node ID |   X (mm)   |   Y (mm)   |   Z (mm) \n');
fprintf('------------------------------------------------------------\n');
fprintf('   %2d    |  %8.1f  |  %8.1f  |  %8.1f \n', Nodes_mm');
fprintf('------------------------------------------------------------\n');

% =========================================================================
% 3. ELEMENT CONNECTIVITY (8 Domains)
% =========================================================================
Elements = [
    1, 1, 2, 1;                               
    2, 1, 4, 2; 3, 2, 3, 2; 4, 1, 5, 2; 5, 2, 6, 2; 
    6, 1, 3, 3; 7, 2, 4, 3; 8, 2, 5, 3; 9, 1, 6, 3; 
    10, 3, 6, 4; 11, 4, 5, 4;                       
    12, 3, 4, 5; 13, 5, 6, 5;                       
    14, 3, 10, 6; 15, 6, 7, 6; 16, 4, 9, 6; 17, 5, 8, 6; 
    18, 3, 7, 7; 19, 6, 10, 7; 20, 4, 8, 7; 21, 5, 9, 7; 
    22, 3, 8, 8; 23, 4, 7, 8; 24, 6, 9, 8; 25, 5, 10, 8  
];

% =========================================================================
% 4. VISUALIZATION & LEGEND
% =========================================================================
figure('Color', 'w', 'Name', '25-Bar Truss Model');
hold on; grid on; axis equal; view(45, 20);
cmap = lines(8); 

% Domain Labels for the Legend
domain_labels = {'Domain 1', 'Domain 2', 'Domain 3', 'Domain 4', ...
                 'Domain 5', 'Domain 6', 'Domain 7', 'Domain 8'};
h = zeros(8, 1); % To store plot handles for the legend

for i = 1:size(Elements,1)
    n1 = Elements(i,2); n2 = Elements(i,3); d = Elements(i,4);
    p1 = Nodes_mm(n1, 2:4); p2 = Nodes_mm(n2, 2:4);
    
    line_h = plot3([p1(1) p2(1)], [p1(2) p2(2)], [p1(3) p2(3)], ...
             'Color', cmap(d,:), 'LineWidth', 2.5);
    h(d) = line_h; % Assign handle for each unique domain
end

% Plot Nodes
scatter3(Nodes_mm(:,2), Nodes_mm(:,3), Nodes_mm(:,4), 100, 'k', 'filled');
for i = 1:size(Nodes_mm,1)
    text(Nodes_mm(i,2)+100, Nodes_mm(i,3)+100, Nodes_mm(i,4), num2str(Nodes_mm(i,1)), ...
        'FontSize', 11, 'FontWeight', 'bold');
end

% --- PLOT LEGEND ---
legend(h, domain_labels, 'Location', 'northeastoutside', 'FontSize', 10);
xlabel('X (mm)'); ylabel('Y (mm)'); zlabel('Z (mm)');
title('25-Bar Space Truss: Analytical Model'); 
N = Nodes_mm(:, 2:4); 
mmm = size(N, 1);
% Create the Connectivity Matrix P [2 x 25]
% This pulls the start (col 2) and end (col 3) nodes from Elements
P = Elements(:, 2:3)'; 

% Define total number of bars
E = size(Elements, 1); 

% Handover the Coordinates matrix N
N = Nodes_mm(:, 2:4); 

% Handover the total number of nodes
mmm = size(N, 1);

