function [Designs, PObj, Obj, Beta, Feasible] = ...
    Learning_RBDO(TL, Designs, PObj, Obj, Beta, Feasible, ...
                  target_beta_choice)

%% Apply Learning Phase

for I = 1:size(Designs,1)

    % Selection
    A = (randperm(size(Designs,1)))';

    First = A(1);
    Second = A(2);

    if Obj(First) > Obj(Second)
        First = A(2);
        Second = A(1);
    end

    BetterDesign = Designs(First,:);
    WorseDesign = Designs(Second,:);

    NewDesigns(I,:) = WorseDesign + ...
        rand(1,size(Designs,2)).*(BetterDesign-WorseDesign);

end

%% Check feasibility of design-variable bounds

for i = 1:size(Designs,1)

    for j = 1:size(Designs,2)

        if NewDesigns(i,j) < TL.LB(1,j)

            NewDesigns(i,j) = TL.LB(1,j);

        elseif NewDesigns(i,j) > TL.UB(1,j)

            NewDesigns(i,j) = TL.UB(1,j);

        end

    end

end

%% Evaluate new designs using RBDO analyser

[NewPObj, NewObj, NewBeta, NewFeasible] = ...
    Analyser_RBDO(NewDesigns, target_beta_choice);

%% Accept improved individuals

for I = 1:size(Designs,1)

    if NewObj(I,1) < Obj(I,1)

        PObj(I,1) = NewPObj(I,1);
        Obj(I,1) = NewObj(I,1);
        Beta(I,1) = NewBeta(I,1);
        Feasible(I,1) = NewFeasible(I,1);

        Designs(I,:) = NewDesigns(I,:);

    end

end

end
