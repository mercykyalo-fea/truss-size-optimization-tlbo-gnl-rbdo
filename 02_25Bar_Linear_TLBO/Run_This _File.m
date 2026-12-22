%% MASTER EXECUTION: 25-BAR SPACE TRUSS ( BENCHMARK)
% Units: Metric (N, mm, MPa)
% -------------------------------------------------------------------------
clc; clear; close all;

fprintf('============================================================\n');
fprintf('     25-BAR SPACE TRUSS ANALYSIS: METRIC SYSTEM (N, mm)     \n');
fprintf('============================================================\n');

%% 1. MATERIAL PROPERTIES
% Loads Modulus (MPa) and Density (kg/mm^3)
run('Material_Properties.m');
fprintf('>> Material Properties Loaded (E = %.0f MPa)\n', Modulus);

%% 2. GEOMETRY & SCALING
% Creates Nodes_mm, Elements, N, P, E, and mmm
run('Scaled_Twentyfivebar_coordinates.m'); 
fprintf('>> Geometry and Connectivity (P) Defined.\n');

%% 3. CROSS-SECTIONAL AREAS
% Assigns 205mm Diameter Area to all groups
run('Area_Pool.m');
fprintf('>> Sectional Areas Assigned (A = %.2f mm^2)\n', A(1));

%% 4. LOADS & BOUNDARY CONDITIONS
% Converts Kips to Newtons and applies constraints (B)
run('Boundary_constraints.m');
fprintf('>> Loading (N) and Boundary Conditions (B) Applied.\n');

%% 5. FEA (SOLVER)
% Assembles Stiffness Matrix [K] and solves for U and Stress (Sig)
run('E_TRUSS_CAL_PLOT.m');
fprintf('>> Displacement and Stress Calculations Complete.\n');

%% 6. FINAL RESULTS REPORTING
% Generates the final Table
run('F_TABLE_VIEW.m');

fprintf('\n================== ANALYSIS SUCCESSFUL =====================\n');
fprintf('Check Figure 1 for Geometry and Figure 2 for stress and Figure 3 Deformation.\n');
