
function Result = Reliability_GNL(D)

% Reliability evaluation for one GNL truss analysis

[F, U, R, WE, GOAL] = ST_GNL(D);

% Initialise result structure
Result.Converged = true;
Result.Weight = WE;
Result.MaxStress = NaN;
Result.MaxDisplacement = NaN;
Result.StressFailure = false;
Result.DisplacementFailure = false;
Result.Failure = false;

% Detect non-convergence using the penalty returned by ST_GNL
if GOAL >= 1e10
    Result.Converged = false;
    Result.Failure = true;
    return;
end

% Calculate member stresses
Stress = abs(F(:)) ./ D.A(:);

% Calculate maximum stress and displacement
Result.MaxStress = max(Stress);
Result.MaxDisplacement = max(abs(U(:)));

% Check limit states
Result.StressFailure = any(Stress > D.TM);
Result.DisplacementFailure = Result.MaxDisplacement > D.DM;

% Overall failure event
Result.Failure = Result.StressFailure || ...
                 Result.DisplacementFailure;

end
