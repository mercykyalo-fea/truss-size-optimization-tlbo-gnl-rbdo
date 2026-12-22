function [NewBest, Designs, PObj, WMeanPos] = Specifier(PObj, Obj, Designs, PreviousBest)
% This function finds the best individuals and computes the weighted mean
% Inputs:
%   PObj - Penalized objective (smaller is better)
%   Obj  - Physical weight
%   Designs - Current population
%   PreviousBest - Best from previous cycle (struct)
% Outputs:
%   NewBest - struct with GBest and NP (non-penalized best)
%   Designs - sorted population
%   PObj, Obj - sorted accordingly
%   WMeanPos - weighted mean for teaching phase

% --- Sort population by PObj ---
[~, b] = sort(PObj);          
Designs = Designs(b,:);       
Obj     = Obj(b,:);           
PObj    = PObj(b);            

% --- Weighted mean of all design variables ---
WMeanPos = mean(Designs);

% --- Current best ---
GBest.PObj   = PObj(1);
GBest.Obj    = Obj(1);
GBest.Design = Designs(1,:);

% --- Non-penalized best (NP) ---
C = find(PObj == Obj, 1);
if isempty(C)
    NP.Obj = [];
    NP.Design = [];
else
    NP.Obj = PObj(C);
    NP.Design = Designs(C,:);
end

% --- Compare with previous best ---
if isempty(PreviousBest)
    NewBest.GBest = GBest;
    NewBest.NP    = NP;
else
    if GBest.PObj < PreviousBest.GBest.PObj
        NewBest.GBest = GBest;
    else
        NewBest.GBest = PreviousBest.GBest;
    end
    
    if isempty(NP.Obj)
        NewBest.NP = PreviousBest.NP;
    elseif isempty(PreviousBest.NP.Obj) || NP.Obj < PreviousBest.NP.Obj
        NewBest.NP = NP;
    else
        NewBest.NP = PreviousBest.NP;
    end
end

% --- Ensure best designs exist in population ---
if ~any(all(Designs == NewBest.GBest.Design,2))
    Designs(end,:) = NewBest.GBest.Design;
    PObj(end) = NewBest.GBest.PObj;
end
if ~isempty(NewBest.NP.Design) && ~any(all(Designs == NewBest.NP.Design,2))
    Designs(end-1,:) = NewBest.NP.Design;
    PObj(end-1) = NewBest.NP.Obj;
end

end
