%% MASTER ANALYSIS: 25-BAR TRUSS

clc;

% --- 1. SETUP: Run your previous modules to load data ---
run('Scaled_Twentyfivebar_coordinates.m');
run('Area_Pool.m');
run('Boundary_constraints.m');
run('Material_Properties.m');
run('D_SETTINGS.m');

% --- 2. VISUALIZATION SETTINGS ---
if max(max(N)) <= 100
    scale = max((max(N)/5)); 
    set = min(max(N)/40);
else
    scale = max((max(N)/20)); 
    set = min(max(N)/40);
end
factor = 4/max(A);

% --- 3. BENCHMARK ANALYTICAL SOLVER ---
SEL_D = 3; % Force 3D Mode
E = size(P,2); % Number of elements from Geometry script

GLK = zeros(3*mmm);
k_elem = cell(1,E);
L = zeros(1,E);
l = zeros(1,E); m = zeros(1,E); n = zeros(1,E);

for i = 1:E
    % Calculate length and direction cosines
    node1 = P(1,i); node2 = P(2,i);
    L(i) = sqrt(sum((N(node2,:) - N(node1,:)).^2));
    l(i) = (N(node2,1) - N(node1,1))/L(i);
    m(i) = (N(node2,2) - N(node1,2))/L(i);
    n(i) = (N(node2,3) - N(node1,3))/L(i);
    
    % Transformation vector (Direction Cosines)
    T = [l(i) m(i) n(i)];
    
    % Correct 6x6 Local Stiffness Matrix for 3D Truss
    ke_local = (Modulus * A(i) / L(i)) * [T'*T, -T'*T; -T'*T, T'*T];
    
    % Global Assembly
    dof = [3*node1-2, 3*node1-1, 3*node1, 3*node2-2, 3*node2-1, 3*node2];
    GLK(dof, dof) = GLK(dof, dof) + ke_local;
end

% --- 4. MASS & BOUNDARY SOLVER ---
M = L .* A * Dens; % Vectorized mass calculation (kg)

% Apply Boundary Conditions (Penalty or Reduction method)
fixed_dof = find(B == 0);
free_dof = find(B == 1);

K_red = GLK(free_dof, free_dof);
F_red = F(free_dof);

% Solve for Displacements (U = K\F)
U_free = K_red \ F_red;
Q_disp = zeros(mmm*3, 1);
Q_disp(free_dof) = U_free;

% --- 5. STRESS CALCULATION (N/mm^2 or MPa) ---
Sig = zeros(1,E);
for k = 1:E
    u_elem = [Q_disp(3*P(1,k)-2:3*P(1,k)); Q_disp(3*P(2,k)-2:3*P(2,k))];
    T_mat = [-l(k) -m(k) -n(k) l(k) m(k) n(k)];
    Sig(k) = (Modulus/L(k)) * T_mat * u_elem;
end
