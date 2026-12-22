%% -----------------------------
% TLBO Optimization for 25-Bar Aluminum Truss
% 8 discrete design groups
%% -----------------------------
clear; clc; global D

% Load Truss Data
D = Data25();  % includes AV, StressLimits, Coord, Con, RO, E, DM

%% TLBO Parameters
TL.Itmax   = 100;      % Number of cycles
TL.PopSize = 150;       % Population size
TL.LB      = ones(1,8);   % Lower bound for indices (1–50)
TL.UB      = ones(1,8)*50; 

%% -----------------------------
% Initialize Population (random discrete indices 1-50)
%% -----------------------------
Designs = round(1 + 49*rand(TL.PopSize,8));
Best      = cell(TL.Itmax,1);
Best{1}   = [];
BestWeight= zeros(TL.Itmax,1);

%% -----------------------------
% TLBO Main Loop
%% -----------------------------
figure(1); clf; hold on; grid on;
xlabel('Cycle'); ylabel('Best Weight (kg)'); title('TLBO Convergence');

for Cycle = 2:TL.Itmax
    % 1. Evaluate population
    [PObj, Obj] = Analyser(Designs);
    
    % 2. Identify current best
    [Best{Cycle}, Designs, PObj, WMeanPos] = Specifier(PObj, Obj, Designs, Best{Cycle-1});
    
    % 3. Teaching Phase
    [Designs, PObj, Obj] = Teaching(TL, Designs, PObj, Obj, Best{Cycle}.GBest.Design, WMeanPos);
    
    % 4. Learning Phase
    [Designs, PObj, Obj] = Learning(TL, Designs, PObj, Obj);
    
    % 5. Track best weight
    BestWeight(Cycle) = Best{Cycle}.GBest.Obj;
    
    % 6. Display progress
    fprintf('Cycle=%d | Best Weight=%.3f kg\n', Cycle, BestWeight(Cycle));
    plot(Cycle, BestWeight(Cycle), 'b*'); drawnow;
end

%% -----------------------------
% Post-Processing
%% -----------------------------
FinalDesign = Best{TL.Itmax}.GBest.Design;
[F, U, R, FinalWeight, ~] = ST(Eightdesigndomains(FinalDesign)); % full 25-bar vector
[FinalAreas, ~] = Eightdesigndomains(FinalDesign);
GroupDiameters = 2*sqrt(FinalAreas/pi);

g_idx = {1,2:5,6:9,10:11,12:13,14:17,18:21,22:25};

% Stress demand per group
StressDemand = zeros(8,1);
for g = 1:8
    idxs = g_idx{g};
    s = zeros(length(idxs),1);
    for k = 1:length(idxs)
        if F(idxs(k)) < 0
            s(k) = abs(F(idxs(k)))/D.StressLimits(g,1);
        else
            s(k) = abs(F(idxs(k)))/D.StressLimits(g,2);
        end
    end
    StressDemand(g) = max(s);
end

% Display Table
GroupIndex = (1:8)'; Areas = zeros(8,1); Diameters = zeros(8,1);
for g = 1:8
    Areas(g)     = FinalAreas(g_idx{g}(1));
    Diameters(g) = GroupDiameters(g_idx{g}(1));
end

T = table(GroupIndex, Areas, Diameters, StressDemand);
disp('--- TLBO Final Optimization Results ---');
fprintf('Final Physical Weight: %.3f kg\n\n', FinalWeight);
disp(T);

%% -----------------------------
% Convergence Curve
%% -----------------------------
figure; plot(2:TL.Itmax, BestWeight(2:end), 'b-o','LineWidth',1.5);
xlabel('Cycle'); ylabel('Physical Weight (kg)');
title('Convergence Curve: 25-Bar Aluminum Truss'); grid on;

%% -----------------------------
% Stress Demand Bar Chart
%% -----------------------------
figure; bar(StressDemand, 'FaceColor', [0 0.5 1]);
xlabel('Group Index'); ylabel('Stress Demand (\sigma / \sigma_{allow})');
title('Final Stress Demand per Group'); grid on;
ylim([0 max(1.2,max(StressDemand)*1.1)]);
