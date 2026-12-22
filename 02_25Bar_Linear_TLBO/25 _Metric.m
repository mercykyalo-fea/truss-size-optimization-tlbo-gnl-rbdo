%% Scaled 25-Bar Truss Node Generator and 3D Plot
% Code by: MERCY KYALO
% Purpose: Generate scalable 10-node coordinates for the 25-bar space truss
% and visualize them in 3D
% Only node coordinates are generated; width, depth, and height can be changed

clc; clear; close all;

% --- Original benchmark node coordinates (inches) ---
% Columns: [NodeNumber, x, y, z]
Nodes_in = [
1 37.5 0     200
2 37.5 0     200
3 37.5 37.5  100
4 37.5 37.5  100
5 37.5 37.5  100
6 37.5 37.5  100
7 100  100   0
8 100  100   0
9 100  100   0
10 100 100   0
];

% --- Adjustable truss dimensions (in mm) ---
Width_mm  = 5000;  % maximum x extent
Depth_mm  = 5000;  % maximum y extent
Height_mm = 2500;  % maximum z extent

% --- Scaling factors ---
scaleX = Width_mm  / 100;  % original max x = 100 in
scaleY = Depth_mm  / 100;  % original max y = 100 in
scaleZ = Height_mm / 200;  % original max z = 200 in

% --- Apply scaling to all nodes ---
Nodes_scaled = Nodes_in;               
Nodes_scaled(:,2) = Nodes_in(:,2) * scaleX;  % scale x
Nodes_scaled(:,3) = Nodes_in(:,3) * scaleY;  % scale y
Nodes_scaled(:,4) = Nodes_in(:,4) * scaleZ;  % scale z

% --- Display the result ---
disp('Scaled 25-Bar Truss Node Coordinates (mm):');
disp('Node  X(mm)  Y(mm)  Z(mm)');
disp(Nodes_scaled);

%% --- 3D Plot of nodes ---
figure('Name','25-Bar Truss Nodes','Color','w');
scatter3(Nodes_scaled(:,2), Nodes_scaled(:,3), Nodes_scaled(:,4), 100, 'r', 'filled');
text(Nodes_scaled(:,2)+50, Nodes_scaled(:,3)+50, Nodes_scaled(:,4)+50, ...
    string(Nodes_scaled(:,1)),'FontSize',10,'Color','b');

xlabel('X (mm)');
ylabel('Y (mm)');
zlabel('Z (mm)');
title('Scaled 25-Bar Truss Node Layout');
grid on; axis equal; 
view(45,30); % set a nice 3D view angle
