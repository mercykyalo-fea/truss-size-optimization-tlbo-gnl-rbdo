%% MapTLBOToDiscrete_RBDO.m
% Maps RBDO-optimized areas to the nearest discrete areas and calculates diameters
% Labels members for a 10-bar truss

clc; clear;

%% Step 1: Load latest RBDO results automatically from TimeHist_RBDO.mat
load('TimeHist_RBDO.mat', 'Best'); % contains the RBDO 'Best' cell array
numIter = length(Best);

% Find the final valid cycle that contains a safe feasible design
final_cycle = find(~cellfun(@isempty, Best), 1, 'last');

% Extract the final optimized areas from the BestFeasible safe structure
best_areas = Best{final_cycle}.BestFeasible.Design(:)';

%% Step 2: Define discrete area pool (from your discretearea code)
d_min = 10; d_max = 220;         % min and max diameters (mm)
A_min = pi*(d_min^2)/4;
A_max = pi*(d_max^2)/4;
num_values = 50;
discrete_areas = linspace(A_min, A_max, num_values);

%% Step 3: Map each TLBO area to nearest discrete area
best_discrete = zeros(size(best_areas));
for i = 1:length(best_areas)
    [~, idx] = min(abs(discrete_areas - best_areas(i)));
    best_discrete(i) = discrete_areas(idx);
end

%% Step 4: Calculate corresponding diameters (mm)
diameters = sqrt((4 .* best_discrete) ./ pi);

%% Step 5: Label members
Member = (1:10)';

%% Step 6: Create table
T = table(Member, best_areas', best_discrete', diameters', ...
    'VariableNames', {'Member', 'TLBO_Area_mm2', 'Discrete_Area_mm2', 'Diameter_mm'});

%% Step 7: Display results
disp('Mapped discrete areas for AxisVM and corresponding diameters (RBDO):');
disp(T);
