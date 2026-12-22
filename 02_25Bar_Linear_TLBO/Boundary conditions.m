%% 25-Bar Truss: Metric Unit Conversion & Loading
% All units: Newtons (N) and Millimeters (mm)
% 1 MPa = 1 N/mm^2

% =========================================================================
% 1. MATERIAL PROPERTIES (Metric)
% =========================================================================
% Standard Aluminum 6061: Modulus= 68,900 MPa (N/mm^2)
% Standard Steel: E = 210,000 MPa (N/mm^2)
Modulus = 68900; 

% Density: 2.7e-6 kg/mm^3 (Aluminum)
Dens = 2.7e-6; 

% =========================================================================
% 2. FORCES (Converting Benchmark kips to Newtons)
% =========================================================================
% Benchmark loads 10 kips. 
% Conversion: 1 kip = 4448.22 Newtons
kip2N = 4448.22;

% Standard Benchmark Load Case 1 (Metric):
F_node1 = [1.0;  -10.0; -10.0] * kip2N; % [Fx; Fy; Fz] in Newtons
F_node2 = [0.0;  -10.0; -10.0] * kip2N; % [Fx; Fy; Fz] in Newtons
F_node3 = [0.0;  -0.5;   0.0]  * kip2N; % [Fx; Fy; Fz] in Newtons
F_node6 = [0.0;  -0.5;   0.0]  * kip2N; % [Fx; Fy; Fz] in Newtons

% Initialize Global Force Vector (F)
mmm = size(N,1); 
F = zeros(mmm*3, 1);

% Apply to global vector 
F(1:3)   = F_node1;
F(4:6)   = F_node2;
F(7:9)   = F_node3;  % Node 3
F(16:18) = F_node6; % Node 6 (6*3-2 : 6*3)

% =========================================================================
% 3. BOUNDARY CONSTRAINTS (Boolean)
% =========================================================================
% B = 1 (Free), B = 0 (Fixed)
B = ones(mmm*3, 1); 
Fixed_Nodes = [7, 8, 9, 10]; % The Base

for nnb = Fixed_Nodes
    B((nnb*3)-2 : nnb*3) = 0;
end

% =========================================================================
% 4. VERIFICATION OUTPUT
% =========================================================================
fprintf('\n--- METRIC SYSTEM VALIDATION (N, mm, MPa) ---\n');
fprintf('Modulus: %.0f N/mm^2 (MPa)\n', Modulus);
fprintf('Total Force on Node 1 (Magnitude): %.2f N\n', norm(F_node1));
fprintf('Total Force on Node 2 (Magnitude): %.2f N\n', norm(F_node2));
fprintf('----------------------------------------------\n');
