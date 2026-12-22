function [Designs, PObj, Obj] = Learning(TL, Designs, PObj, Obj)
%% Corrected Learning Phase for TLBO
[nPop, nVar] = size(Designs);
NewDesigns = Designs; 

for I = 1:nPop
    % 1. Select a random student (J) that is NOT the current student (I)
    J = I;
    while J == I
        J = randi(nPop);
    end
    
    % 2. Determine direction of learning
    % If Student J is better than Student I, move TOWARD J.
    % If Student I is better than Student J, move AWAY from J.
    if PObj(J) < PObj(I)
        Step = rand(1, nVar) .* (Designs(J,:) - Designs(I,:));
    else
        Step = rand(1, nVar) .* (Designs(I,:) - Designs(J,:));
    end
    
    % 3. Update current student's position
    NewRow = round(Designs(I,:) + Step);
    
    % 4. Bound check [1, 50]
    NewDesigns(I,:) = max(TL.LB, min(TL.UB, NewRow));
end

%% Evaluate all new candidates
[NPObj, NObj] = Analyser(NewDesigns);

%% Greedy Selection: Update only if the new student is better than their old self
for I = 1:nPop
    if NPObj(I) < PObj(I)
        Designs(I,:) = NewDesigns(I,:);
        PObj(I) = NPObj(I);
        Obj(I)  = NObj(I);
    end
end
end
