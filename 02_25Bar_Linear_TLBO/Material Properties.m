%% 1. MATERIAL PROPERTIES (Metric: N, mm)
% Modulus and Density inputs

% Standard Aluminum 6061 benchmark: 68900 MPa (N/mm^2)
Modulus = 68900; 

% Standard Density: 2700 kg/m^3 
% IMPORTANT: To get mass in kg using mm^3 volumes, 
% we use: 2700 / 10^9 = 2.7e-6 kg/mm^3
Dens = 2700 / 1e9; 

fprintf('\n--- MATERIAL PROPERTIES LOADED ---\n');
fprintf('Young''s Modulus: %.0f MPa (N/mm^2)\n', Modulus);
fprintf('Density: %.3e kg/mm^3\n', Dens);
fprintf('----------------------------------\n');
