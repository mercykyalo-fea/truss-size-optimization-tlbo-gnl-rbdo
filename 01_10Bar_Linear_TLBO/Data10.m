function D = Data10()
% Data10: Returns design parameters for the benchmark 10-bar truss
% Units: Force [N], Length [mm], Stress/Modulus [N/mm^2]
% We transpose this to get a 3x6 matrix (Rows: X, Y, Z | Columns: Nodes 1-6)
L_grid =2500;
Coord = (L_grid * [2 1 0;
                 2 0 0;
                 1 1 0;
                 1 0 0;
                 0 1 0;
                 0 0 0])';
% 2. Connectivity (Con)
% Row 1: Start node | Row 2: End node
Con = [5 3 6 4 3 1 6 5 4 3;   % start nodes
     3 1 4 2 4 2 3 4 1 2];  % end nodes
% 3. Restraints (Re) 1 is Fixed, 0 is Free
% Transposed to 3x6 to match Coord dimensions
Re = [0 0 1; 0 0 1; 0 0 1; 0 0 1; 1 1 1; 1 1 1]';
% 4. Applied Loads (Converted 100kips -> 444822 N)
P = -444822 ;
Load = zeros(size(Coord));
% Load(Dimension, Node)
Load(2, 2) = P; % Node 2 downward (Y-axis)
Load(2, 4) = P; % Node 4 downward (Y-axis)
% 5. Material Properties (68 900N/mm^2)
E = ones(1, size(Con, 2)) * 68900;
% 6. Available Sections (mm^2)
AV = [79,853, 1,627, 2,401, 3,175, 3,949, 4,724, 5,498, 6,272, 7,046, 7,820, 8,594, 9,369, 10,143, 10,917, 11,691, 12,465, 13,240, 14,014, 14,788, 15,562, 16,336, 17,110, 17,885, 18,659, 19,433, 20,207, 20,981, 21,756, 22,530, 23,304, 24,078, 24,852, 25,626, 26,401, 27,175, 27,949, 28,723, 29,497, 30,271, 31,046, 31,820, 32,594, 33,368, 34,142, 34,917, 35,691, 36,465, 37,239, 38,013
];
% 7. Design Constraints
TM = 172.3689;   % Allowable Stress (N/mm^2)
DM = 50.8;     % Allowable Displacement (mm)
% 8. Density in N/mm³
RO = 2.71427 * 10^-5; % Adjusted to N/mm³ for weight calculation (approx 0.1 lb/in^3)
LB = ones(1, 10) * 79;    % Lower Bound (mm^2)
UB = ones(1, 10) * 38013; % Upper Bound (mm^2)
% Initial Area Assignment
A = ones(1, 10) * AV(1);
% Store in struct
D = struct('Coord', Coord, 'Con', Con, 'Re', Re, 'Load', Load, ...
         'E', E, 'A', A, 'AV', AV, 'TM', TM, 'DM', DM, 'RO', RO, ...
         'LB', LB, 'UB', UB);
disp('Truss parameters successfully loaded into structure D.');
end

