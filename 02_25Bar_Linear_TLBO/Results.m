clc; clear;

% 1. Run TLBO optimization
[Best, TL] = TLBOTruss;  % Best stores history in cell array

% 2. Plot TLBO convergence
weights = cellfun(@(x) x.GBest.Obj*9.81, Best);  % Convert kg -> N
figure('Color','w');
plot(1:length(weights), weights, 'b-', 'LineWidth', 2);
grid on; xlabel('Iteration'); ylabel('Best Weight (N)');
title('TLBO Convergence: 25-Bar Truss');

% 3. Post-process the final result
PostProcesTLBO(Best);  % Correctly passes Best
