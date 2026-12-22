function D = Data25()
%% -----------------------------
% 25-Bar Aluminum Truss Data
% Units: mm, N, MPa (N/mm^2)
%% -----------------------------

%% 1. Node Coordinates (mm)
D.Coord = [ 952.5 -952.5  952.5  952.5 -952.5 -952.5  2540.0  2540.0 -2540.0 -2540.0;
             0.0    0.0  952.5 -952.5 -952.5  952.5  2540.0 -2540.0 -2540.0  2540.0;
          5080.0 5080.0 2540.0 2540.0 2540.0 2540.0     0.0     0.0     0.0     0.0];

%% 2. Corrected Connectivity (25 Bars)
D.Con = [1 1 2 2 1 2 1 2 3 3 4 4 5 5 6 6 3 4 5 6 3 6 3 4 5;
         3 4 5 6 2 1 4 3 7 8 9 10 8 7 10 9 4 5 6 3 5 10 7 8 9];

%% 3. Boundary Conditions (Nodes 7–10 fixed)
Re_matrix = zeros(3,10);
Re_matrix(:,7:10) = 1;
D.Re = Re_matrix(:);

%% 4. Load Vector (30x1)
D.Load = zeros(30,1);

% -------------------------
% New Loading Scheme (N)
% -------------------------
% Node 1 → DOFs 1,2,3
D.Load(1:3) = [0; -20000; 0];          % [0, 20 kN, 0] downward

% Node 2 → DOFs 4,5,6
D.Load(4:6) = [5000; 5000; 5000];      % [5,5,5] kN

% Node 5 → DOFs 13,14,15
D.Load(13:15) = [10000; 10000; 0];     % [10,10,0] kN

%% 5. Material Properties
D.E  = 68900;     
D.RO = 2.768e-6;  
D.DM = 8.89;      

%% 6. Stress Limits [Compression, Tension]
D.StressLimits = [241.96, 275.79;
                   79.91, 275.79;
                  119.31, 275.79;
                  241.96, 275.79;
                  241.96, 275.79;
                   46.60, 275.79;
                   47.98, 275.79;
                   76.45, 275.79];

%% 7. Discrete Areas (50 diameters)
d = linspace(10,205,50);
D.AV = pi*(d.^2)/4;
D.LB = ones(1,8);
D.UB = ones(1,8)*50;

disp('Data25 updated with new loads');
end
