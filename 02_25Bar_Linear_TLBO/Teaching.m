function [Designs, PObj, Obj] = Teaching(TL, Designs, PObj, Obj, Teacher, WMeanPos)
%% Teaching phase optimized for 25-bar Discrete Optimization
[nPop, nVar] = size(Designs);
NewDesigns = Designs;

for I = 1:nPop
    % 1. Standard Teaching Factor (1 or 2)
    TF = randi([1, 2]); 
    
    % 2. Calculate Step toward the Teacher
    % WMeanPos should be the mean of the top 20% for best results
    Step = rand(1, nVar) .* (Teacher - (TF * WMeanPos));
    
    % 3. Update and Round for discrete indices
    NewRow = round(Designs(I, :) + Step);
    
    % 4. Bound Check [1, 50]
    NewRow = max(TL.LB, min(TL.UB, NewRow));
    NewDesigns(I, :) = NewRow;
end

%% Evaluate all new designs at once
[NPObj, NObj] = Analyser(NewDesigns);

%% Greedy Selection: Update only if the new design is strictly better
for I = 1:nPop
    if NPObj(I) < PObj(I)
        PObj(I) = NPObj(I);
        Obj(I) = NObj(I);
        Designs(I, :) = NewDesigns(I, :);
    end
end
end
