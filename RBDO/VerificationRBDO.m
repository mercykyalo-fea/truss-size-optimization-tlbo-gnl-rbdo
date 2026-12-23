clc;
clear;
close all;

%% 1. Load optimization results
load('TimeHist_RBDO.mat', 'Best');

%% 2. Extract Beta history from the saved Best structures
D = Data10(); % Load base structure definition
num_cycles = length(Best);
BetaHistory = zeros(num_cycles, 1);

for i = 2:num_cycles
    if ~isempty(Best{i})
        D_best = D;
        D_best.A = Best{i}.GBest.Design;
        % Re-evaluate beta for the best design of each cycle
        [~, BetaHistory(i)] = MonteCarlo(D_best, 50); 
    end
end

%% 3. Define target reliability
target_beta = 3.0;

%% 4. Plot reliability convergence
figure;
plot(2:num_cycles, BetaHistory(2:end), 'b-o', 'LineWidth', 1.5);
hold on;

yline(target_beta, 'r--', 'Target \beta = 3.0', 'LineWidth', 1.5);

xlabel('Iteration');
ylabel('Reliability Index (\beta)');
title('Reliability Index Convergence');
legend('Calculated Reliability Index', 'Target Reliability Index', 'Location', 'best');
grid on;
box on;
