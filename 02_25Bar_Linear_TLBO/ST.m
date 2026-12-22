function [F, U, R, WE, GOAL, GroupStresses] = ST(A25)
    global D

    % ----------------------------------------------------------
    % If no input is provided → use existing D.A as default
    % ----------------------------------------------------------
    if nargin < 1 || isempty(A25)
        A25 = D.A;    % fallback to global stored areas
    end

    % 1. Setup
    D.A = A25(:);                
    nNodes = size(D.Coord,2);
    nDOF   = 3*nNodes;
    nBars  = length(D.A);        
    nCases = size(D.Load,2);     
    g_idx  = {1, 2:5, 6:9, 10:11, 12:13, 14:17, 18:21, 22:25};

    K = zeros(nDOF);
    Total_Mass = 0;

    % 2. Stiffness & Mass
    for e = 1:nBars
        n1 = D.Con(1,e); n2 = D.Con(2,e);
        Lvec = D.Coord(:,n2) - D.Coord(:,n1);
        L = norm(Lvec);          
        T = Lvec/L;              
        s = T*T';                

        k_coeff = D.E * D.A(e) / L;
        dof = [3*n1-2:3*n1, 3*n2-2:3*n2];
        K(dof,dof) = K(dof,dof) + k_coeff * [s -s; -s s];

        Total_Mass = Total_Mass + L * D.A(e) * D.RO;
    end
    WE = Total_Mass; 

    % 3. Solve Displacements
    free = find(D.Re == 0);
    U_all = zeros(nDOF, nCases);
    Kff = K(free,free) + 1e-6*eye(length(free));
    for j = 1:nCases
        U_all(free,j) = Kff \ D.Load(free,j);
    end

    % 4. Stresses & Penalty Calculation
    Penalty_S = 0;
    Sigma_all = zeros(nBars, nCases);

    for j = 1:nCases
        for e = 1:nBars
            n1 = D.Con(1,e); n2 = D.Con(2,e);
            ue = [U_all(3*n1-2:3*n1, j); U_all(3*n2-2:3*n2, j)];
            Lvec = D.Coord(:,n2) - D.Coord(:,n1);
            L = norm(Lvec); T = Lvec/L;
            
            sigma = (D.E / L) * ([-T' T'] * ue);
            Sigma_all(e,j) = sigma;

            % Find group
            for g = 1:8
                if any(g_idx{g} == e)
                    C_limit = D.StressLimits(g,1); % Compression
                    T_limit = D.StressLimits(g,2); % Tension
                    
                    Penalty_S = Penalty_S + max(0, (sigma / T_limit) - 1)^2;
                    Penalty_S = Penalty_S + max(0, (abs(min(0,sigma)) / C_limit) - 1)^2;
                    break;
                end
            end
        end
    end

    % ================================================================
    % 5. CORRECT DISPLACEMENT: RESULTANT VECTOR, NOT COMPONENT-WISE
    % ================================================================
    U_node = zeros(nNodes, 1);   % resultant displacement per node

    for n = 1:nNodes
        idx = (n-1)*3 + (1:3);
        U_node(n) = norm(U_all(idx));   % sqrt(dx^2 + dy^2 + dz^2)
    end

    U = max(U_node);   % maximum physical sway in the entire structure

    % Forces (same as before)
    F = max(abs(Sigma_all .* repmat(D.A, 1, nCases)), [], 2);

    % Group stress envelope
    GroupStresses = zeros(8,1);
    Sigma_max_bars = max(abs(Sigma_all), [], 2);
    for g = 1:8
        GroupStresses(g) = max(Sigma_max_bars(g_idx{g}));
    end

    % ================================================================
    % 6. UPDATED DISPLACEMENT PENALTY (using correct resultant U)
    % ================================================================
    TS = Penalty_S * 1e8;   

    % Only penalize if U exceeds DM
    if U > D.DM
        US = ((U / D.DM) - 1)^2 * 1e9;
    else
        US = 0;
    end

    GOAL = WE + TS + US;

    R = reshape(K * U_all(:,1), 3, []);
end
