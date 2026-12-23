function [NewBest, Designs, PObj, Obj, Beta, Feasible, WMeanPos] = ...
    Specifier_RBDO(PObj, Obj, Beta, Feasible, Designs, PreviousBest)

%% Sort population by penalised objective
[~, b] = sort(Obj);

Designs = Designs(b,:);
Obj = Obj(b,:);
PObj = PObj(b,:);
Beta = Beta(b,:);
Feasible = Feasible(b,:);

%% Calculate population mean
WMeanPos = mean(Designs);

%% Identify current global best
GBest.Obj = Obj(1);
GBest.PObj = PObj(1);
GBest.Beta = Beta(1);
GBest.Feasible = Feasible(1);
GBest.Design = Designs(1,:);

%% Identify best reliability-feasible individual
C = find(Feasible);

if isempty(C)
    BestFeasible = [];
else
    [~, idx] = min(Obj(C));
    C = C(idx);

    BestFeasible.Obj = Obj(C);
    BestFeasible.PObj = PObj(C);
    BestFeasible.Beta = Beta(C);
    BestFeasible.Feasible = true;
    BestFeasible.Design = Designs(C,:);
end

%% Compare with previous population's best solutions
if isempty(PreviousBest)
    NewBest.GBest = GBest;
    NewBest.BestFeasible = BestFeasible;
else
    if GBest.Obj < PreviousBest.GBest.Obj
        NewBest.GBest = GBest;
    else
        NewBest.GBest = PreviousBest.GBest;
    end

    if isempty(BestFeasible)
        NewBest.BestFeasible = PreviousBest.BestFeasible;
    elseif isempty(PreviousBest.BestFeasible)
        NewBest.BestFeasible = BestFeasible;
    elseif BestFeasible.Obj < PreviousBest.BestFeasible.Obj
        NewBest.BestFeasible = BestFeasible;
    else
        NewBest.BestFeasible = PreviousBest.BestFeasible;
    end
end

%% Reinsert global best if missing
if ~any(all(Designs == NewBest.GBest.Design, 2))
    Designs(end,:) = NewBest.GBest.Design;
    Obj(end) = NewBest.GBest.Obj;
    PObj(end) = NewBest.GBest.PObj;
    Beta(end) = NewBest.GBest.Beta;
    Feasible(end) = NewBest.GBest.Feasible;
end

%% Reinsert best feasible design if one exists
if ~isempty(NewBest.BestFeasible)
    if ~any(all(Designs == NewBest.BestFeasible.Design, 2))
        Designs(end-1,:) = NewBest.BestFeasible.Design;
        Obj(end-1) = NewBest.BestFeasible.Obj;
        PObj(end-1) = NewBest.BestFeasible.PObj;
        Beta(end-1) = NewBest.BestFeasible.Beta;
        Feasible(end-1) = true;
    end
end

end
