function [F, U, R, WE, GOAL] = ST_GNL(D)
% ST_GNL
% Geometrically nonlinear elastic analysis of a 3D truss.
%
% Formulation:
%   Corotational truss with exact current element length
%   Linear elastic axial force: N = EA/L0 * (L - L0)
%   Consistent material and geometric tangent stiffness
%   Newton-Raphson equilibrium with load stepping
%
% TLBO Integration Notes:
%   Input and output signatures are completely unchanged.
%   Replaces hard 'error' crashes with soft 'return' breaks to keep TLBO running.
   %% 1. Read model data
   Coord = D.Coord;
   Con   = D.Con;
   nNode = size(Coord, 2);
   nElem = size(Con, 2);
   nDOF  = 3 * nNode;
   A = D.A(:);
   if numel(A) ~= nElem
       error('ST_GNL:AreaSize', ...
             'D.A must contain one area per element.');
   end
   E = D.E(:);
   if isscalar(E)
       E = repmat(E, nElem, 1);
   end
   if numel(E) ~= nElem
       error('ST_GNL:ModulusSize', ...
             'D.E must be scalar or contain one value per element.');
   end
   if any(A <= 0) || any(E <= 0)
       error('ST_GNL:InvalidProperties', ...
             'All areas and Young''s moduli must be positive.');
 end
   if size(Con, 1) ~= 2 || size(Coord, 1) ~= 3
       error('ST_GNL:ModelDimensions', ...
             'Expected 3D coordinates and 2-node truss connectivity.');
   end
   if ~isequal(size(D.Re), [3, nNode]) || ...
      ~isequal(size(D.Load), [3, nNode])
       error('ST_GNL:ConstraintLoadSize', ...
             'D.Re and D.Load must both be 3 x nNodes.');
   end
   freeDOF = find(1 - D.Re(:));
   P = D.Load(:);
   %% 2. Initial geometry and weight
   L0 = zeros(nElem, 1);
   WE = 0;
   for e = 1:nElem
       i = Con(1, e);
       j = Con(2, e);
       L0(e) = norm(Coord(:, j) - Coord(:, i));
       if L0(e) <= eps
           error('ST_GNL:ZeroLength', ...
                 'Element %d has zero initial length.', e);
       end
       WE = WE + L0(e) * A(e) * D.RO;
   end
   %% 3. Nonlinear solution controls
   nSteps = 10;
   maxIter = 50;
   relTol = 1e-8;
   absTol = 1e-8;
   Uvec = zeros(nDOF, 1);
   converged = true;
   lastResidual = Inf;
   %% 4. Incremental Newton-Raphson solution
   for step = 1:nSteps
       % Proportional load stepping
       Pstep = (step / nSteps) * P;
       stepConverged = false;
       for iter = 1:maxIter
           K = zeros(nDOF, nDOF);
           Fint = zeros(nDOF, 1);
% Current nodal coordinates
           Umat = reshape(Uvec, 3, nNode);
           Xcurrent = Coord + Umat;
           % Set a flag to catch element collapse during this iteration
           elementCollapse = false;
           %% Element assembly
           for e = 1:nElem
               i = Con(1, e);
               j = Con(2, e);
               % Element DOF indices
               edof = [3*i-2, 3*i-1, 3*i, ...
                       3*j-2, 3*j-1, 3*j];
               % Current element vector and length
               dx = Xcurrent(:, j) - Xcurrent(:, i);
               L = norm(dx);
               % Safeguard: Instead of a hard error() crash if an element snaps/collapses
               % during random TLBO steps, catch it and flag a soft break.
               if L <= 0.01 * L0(e)
                   elementCollapse = true;
                   break;
               end
               n = dx / L;
               nn = n * n';
               % Corotational elastic axial force (Engineering Strain Definition)
               N = E(e) * A(e) / L0(e) * (L - L0(e));
               % Your correct analytical consistent tangent stiffness definition
               ke3 = (E(e) * A(e) / L0(e)) * nn + (N / L) * (eye(3) - nn);
 ke = [ ke3, -ke3;
                     -ke3,  ke3 ];
               % Internal nodal forces
               fint_e = N * [-n; n];
               % Assemble global internal force and tangent
               Fint(edof) = Fint(edof) + fint_e;
               K(edof, edof) = K(edof, edof) + ke;
           end
           % Exit if the physical structure inverted/collapsed
           if elementCollapse
               break;
           end
           %% Equilibrium residual
           residual = Pstep - Fint;
           Rfree = residual(freeDOF);
           residualNorm = norm(Rfree);
           referenceNorm = max(norm(Pstep(freeDOF)), 1);
           lastResidual = residualNorm;
           if residualNorm <= absTol || ...
              residualNorm / referenceNorm <= relTol
               stepConverged = true;
               break;
           end
           %% Newton correction
           Kff = K(freeDOF, freeDOF);
           if any(~isfinite(Kff(:))) || rcond(Kff) < 1e-14
               break;
           end
           deltaU = zeros(nDOF, 1);
           deltaU(freeDOF) = Kff \ Rfree;
           if any(~isfinite(deltaU))
               break;
end
           Uvec = Uvec + deltaU;
       end
       if ~stepConverged
           converged = false;
           break;
       end
   end
   %% 5. Final outputs and Penalization
   U = reshape(Uvec, 3, nNode);
   if ~converged
       warning('ST_GNL:NoConvergence', ...
           ['GNL analysis did not converge at load step %d/%d. ', ...
            'Last free-DOF residual norm = %.4g.'], ...
            step, nSteps, lastResidual);
       % Return safe structural array shapes so calling scripts don't crash
       F = zeros(1, nElem);
       R = zeros(3, nNode);
      
       % TLBO-safe adaptive penalty: Base baseline + weighted mass scaling
       GOAL = 1e10 + (WE * 1000);
       return;
   end
   % Re-evaluate member forces and internal forces at final displacement
   [F, Fint] = finalForces(Coord, Con, A, E, L0, U);
   % Support reactions: internal minus external force at restrained DOFs
   reactionVec = Fint - P;
   reactionVec(freeDOF) = 0;
   R = reshape(reactionVec, 3, nNode);
   %% 6. Objective and constraint penalty
   % Stress constraints
   TS = abs(F(:)) ./ A ./ D.TM - 1;
   PS = sum(max(TS, 0));
   % Displacement constraints
   US = abs(U(:)) ./ D.DM - 1;
   PD = sum(max(US, 0));
   % Objective evaluation combining structural mass and constraints
   GOAL = WE * (1 + PS + PD)^2;
end
function [F, Fint] = finalForces(Coord, Con, A, E, L0, U)
% Recalculate final signed member forces and global internal forces.
   nNode = size(Coord, 2);
   nElem = size(Con, 2);
   nDOF = 3 * nNode;
   Xcurrent = Coord + U;
   F = zeros(nElem, 1);
   Fint = zeros(nDOF, 1);
   for e = 1:nElem
       i = Con(1, e);
       j = Con(2, e);
       edof = [3*i-2, 3*i-1, 3*i, ...
               3*j-2, 3*j-1, 3*j];
       dx = Xcurrent(:, j) - Xcurrent(:, i);
       L = norm(dx);
       if L <= eps
           error('ST_GNL:CollapsedElementFinal', ...
                 'Element %d has near-zero final length.', e);
       end
       n = dx / L;
       % Constitutive law
       N = E(e) * A(e) / L0(e) * (L - L0(e));
       F(e) = N;
       Fint(edof) = Fint(edof) + N * [-n; n];
   end
   F = F(:).';
end

