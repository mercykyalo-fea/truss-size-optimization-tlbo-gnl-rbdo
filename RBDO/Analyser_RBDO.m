function [PObj, Obj, Beta, Feasible] = Analyser_RBDO(Designs, target_beta_choice)
% ANALYSER_RBDO Evaluates a batch of designs using Monte Carlo reliability
% and GNL analysis.
global D
nDesigns = size(Designs, 1);
Obj = zeros(nDesigns, 1);
PObj = zeros(nDesigns, 1);
Beta = zeros(nDesigns, 1);
Feasible = false(nDesigns, 1);
% Target reliability options based on your supervisor's roadmap notes:
% 1: beta = 3.0, 2: beta = 4.5, 3: beta = 5.0
target_betas = [3.0, 4.5, 5.0];
beta_target = target_betas(target_beta_choice);
for I = 1:nDesigns
   % 1. Assign current design variables (cross-sectional areas)
   D.A = Designs(I,:);
   % 2. Run a baseline deterministic GNL check first to get weight (WE)
   [~, ~, ~, weight, GOAL] = ST_GNL(D);
  
   % If the deterministic run itself completely diverges, penalize heavily immediately
   if GOAL >= 1e10
       Beta(I) = -Inf;
Feasible(I) = false;
       Obj(I) = 1e15;   % penalty for non-convergence
       PObj(I) = 1e15;
       continue;
   end
   % 3. Run Monte Carlo Simulation Reliability Assessment using your Reliability_GNL
  num_samples = 150;
[Pf, beta] = MonteCarlo(D, num_samples);

Beta(I) = beta;
Feasible(I) = (beta >= beta_target);

penalty_factor = 1e14;
reliability_violation = max(0, beta_target - beta);

Obj(I) = weight + penalty_factor * reliability_violation^2;
PObj(I) = weight;
end
end

