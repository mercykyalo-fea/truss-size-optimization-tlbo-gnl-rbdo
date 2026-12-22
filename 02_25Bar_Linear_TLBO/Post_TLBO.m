%% PostProcessTLBO.m
% Post-optimization extraction and reporting for 25-bar Aluminum Truss

clear; clc;
global D

%% --- 1. Load Truss Data ---
D = Data25();

%% --- 2. TLBO Parameters ---
TL.Itmax = 100;        % Max cycles
TL.PopSize = 75;       % Population size
TL.LB = D.LB;          % Lower bound for 8 groups
TL.UB = D.UB;          % Upper bound for 8 groups

%% --- 3. Initialize Population (thicker members for stability) ---
Designs = round(20 + 30*rand(TL.PopSize,8));
Best = cell(TL.Itmax,1); Best{1} = [];
BestWeight = zeros(TL.Itmax,1);

%% --- 4. TLBO Main Loop ---
for Cycle = 2:TL.Itmax
    % Evaluate population
    [PObj, Obj] = Analyser(Designs);
    
    % Find current best and weighted mean
    [Best{Cycle}, Designs, PObj, WMeanPos] = Specifier(PObj, Obj, Designs, Best{Cycle-1});
    
    % Teaching phase (stress-guided)
    [Designs, PObj, Obj] = Teaching(TL, Designs, PObj, Obj, Best{Cycle}.GBest.Design, WMeanPos, zeros(1,8));
    
    % Learning phase
    [Designs, PObj, Obj] = Learning(TL, Designs, PObj, Obj);
    
    BestWeight(Cycle) = Best{Cycle}.GBest.Obj;  % Track convergence
    
    fprintf('Cycle=%d | Best Physical Weight=%.3f kg\n', Cycle, BestWeight(Cycle));
end

%% --- 5. Extract Final Optimized Design ---
FinalDesign = Best{TL.Itmax}.GBest.Design;

% Compute final weight and stress demand
[F, U, R, FinalWeight, GOAL, DomainDemand] = ST(FinalDesign);

% Map design group indices to actual areas and diameters
[FinalAreas, ~] = Eightdesigndomains(FinalDesign);
GroupDiameters = 2*sqrt(FinalAreas/pi);  % Diameter in mm

%% --- 6. Display Results ---
disp(' ');
disp('--- TLBO Optimization Final Results ---');
fprintf('Final Physical Weight: %.3f kg\n', FinalWeight);
disp('Group-wise Areas, Diameters, and Stress Demand:');
for g = 1:8
    fprintf('Group %d: Area = %.3f mm^2, Diameter = %.2f mm, Stress Demand = %.3f\n', ...
        g, FinalAreas(find(FinalAreas==FinalAreas(g),1)), GroupDiameters(g), DomainDemand(g));
end

%% --- 7. Plot Convergence Curve ---
figure;
plot(2:TL.Itmax, BestWeight(2:end), 'b-o', 'LineWidth',1.5);
xlabel('TLBO Cycle'); ylabel('Physical Weight (kg)');
title('TLBO Convergence: 25-Bar Aluminum Truss');
grid on;

%% --- 8. Plot Stress Demand per Group ---
figure;
bar(DomainDemand);
xlabel('Group Index'); ylabel('Stress Demand (\sigma / \sigma_{allow})');
title('Final Stress Demand per Group');
grid on;

disp('PostProcessTLBO: Completed successfully.');
