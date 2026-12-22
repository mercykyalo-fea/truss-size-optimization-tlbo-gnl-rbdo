%% ===============================================================
%  25-Bar Space Truss – Stress & Deformation Visualization

%% ===============================================================

%% ------------------ RESULTS TABLE ------------------

Results = table((1:E)', M(:), A(:), L(:), Sig(:), ...
    'VariableNames', {'Element','Mass_kg','Area_mm2','Length_mm','Stress_MPa'});

fprintf('\n================== ELEMENT RESULTS ==================\n');
disp(Results)

TotalMass = sum(M);
fprintf('TOTAL TRUSS MASS: %.4f kg\n', TotalMass);

%% ------------------ DISPLACEMENTS ------------------

sc = 500;   % deformation scale factor

N_def = N + reshape(Q_disp*sc,3,mmm)';

% displacement magnitude
U = sqrt(Q_disp(1:3:end).^2 + Q_disp(2:3:end).^2 + Q_disp(3:3:end).^2);

Umax = max(U);
Umin = min(U);

fprintf('\n================ NODE DISPLACEMENTS =================\n')
disp(table((1:mmm)',U,'VariableNames',{'Node','Displacement_mm'}))

fprintf('MAX DISPLACEMENT = %.6f mm\n',Umax);
fprintf('MIN DISPLACEMENT = %.6f mm\n',Umin);

%% ------------------ STRESS RANGE ------------------

SigMax = max(Sig);
SigMin = min(Sig);

fprintf('\n================ STRESS RANGE =================\n')
fprintf('MAX STRESS = %.3f MPa\n',SigMax);
fprintf('MIN STRESS = %.3f MPa\n',SigMin);


%% ===============================================================
%%  FIGURE 1 : STRESS DISTRIBUTION
%% ===============================================================

figure('Color','w','Name','25-Bar Truss Stress Distribution');

hold on
grid on
axis equal
view(45,25)

xlabel('X (mm)')
ylabel('Y (mm)')
zlabel('Z (mm)')

title({'25-Bar Truss Stress Distribution',...
['Stress Range: ',num2str(SigMin,'%.2f'),' MPa  to  ',num2str(SigMax,'%.2f'),' MPa']})

cMap = jet(256);

for i = 1:E
    
    n1 = P(1,i);
    n2 = P(2,i);

    orig = [N(n1,:);N(n2,:)];

    idx = round(1 + 255*(Sig(i)-SigMin)/(max(eps,SigMax-SigMin)));
    idx = max(1,min(256,idx));

    color = cMap(idx,:);

    plot3(orig(:,1),orig(:,2),orig(:,3),'Color',color,'LineWidth',3);

end

scatter3(N(:,1),N(:,2),N(:,3),60,'k','filled')

for n = 1:mmm
    text(N(n,1)+80,N(n,2)+80,N(n,3),num2str(n),...
        'FontSize',10,'Color','r','FontWeight','bold');
end

colormap(jet)
caxis([SigMin SigMax])

cb=colorbar;
ylabel(cb,'Axial Stress (MPa)')

annotation('textbox',[0.15 0.02 0.7 0.05],...
'String','Blue = Compression | Green = Moderate Stress | Red = High Tension',...
'EdgeColor','none','HorizontalAlignment','center','FontSize',10);


%% ===============================================================
%%  FIGURE 2 : DISPLACEMENT MAGNITUDE
%% ===============================================================

figure('Color','w','Name','25-Bar Truss Displacement Magnitude');

hold on
grid on
axis equal
view(45,25)

xlabel('X (mm)')
ylabel('Y (mm)')
zlabel('Z (mm)')

title({'25-Bar Truss Displacement Distribution',...
['Min Disp = ',num2str(Umin,'%.6f'),' mm | Max Disp = ',num2str(Umax,'%.6f'),' mm'],...
['Deformation Scale = ',num2str(sc),'x']})

cMap = jet(256);

for i = 1:E
    
    n1 = P(1,i);
    n2 = P(2,i);

    def = [N_def(n1,:);N_def(n2,:)];

    % average displacement of element nodes
    Uavg = (U(n1) + U(n2))/2;

    idx = round(1 + 255*(Uavg-Umin)/(max(eps,Umax-Umin)));
    idx = max(1,min(256,idx));

    color = cMap(idx,:);

    plot3(def(:,1),def(:,2),def(:,3),'Color',color,'LineWidth',3);

end

scatter3(N_def(:,1),N_def(:,2),N_def(:,3),60,'k','filled')

for n = 1:mmm
    text(N_def(n,1)+80,N_def(n,2)+80,N_def(n,3),num2str(n),...
        'FontSize',10,'Color','k','FontWeight','bold');
end

colormap(jet)
caxis([Umin Umax])

cb = colorbar;
ylabel(cb,'Displacement Magnitude (mm)')

annotation('textbox',[0.15 0.02 0.7 0.05],...
'String','Blue = Minimum Displacement | Green = Medium | Red = Maximum Displacement',...
'EdgeColor','none','HorizontalAlignment','center','FontSize',10);
