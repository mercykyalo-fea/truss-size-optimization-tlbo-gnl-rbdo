function [Designs, PObj, Obj, Beta, Feasible] = ...
    Teaching_RBDO(TL, Designs, PObj, Obj, Beta, Feasible, ...
                  Teacher, WMeanPos, target_beta_choice)

%% Apply Teaching Phase
for I = 1:size(Designs,1)

    TF = randi([1,2],1,size(Teacher,2));

    Diff_Mean = rand(1,size(Teacher,2)).*TF.*(Teacher-WMeanPos);

    NewDesigns(I,:) = Designs(I,:) + ...
        sign(Teacher-Designs(I,:)).*abs(Diff_Mean);

end

%% Check design-variable bounds
for i = 1:size(Designs,1)

    for j = 1:size(Teacher,2)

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
