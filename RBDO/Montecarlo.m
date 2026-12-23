function [Pf, beta] = MonteCarlo(base_D, num_samples)
   fail_count = 0;
  
   % Coefficients of Variation (CoV) for uncertainties
   cov_load = 0.10;  % 10% variation for loads
   cov_E = 0.03;     % 3% variation for Young's Modulus (E)
  
   for k = 1:num_samples
       % 1. Create a perturbed copy of data structure D for this sample
       D_perturbed = base_D;
      
       % 2. Perturb Load and E using Normal Distribution (randn)
       D_perturbed.Load = base_D.Load * (1 + cov_load * randn());
       D_perturbed.E    = base_D.E    * (1 + cov_E    * randn());
      
       % 3. Call your single-run Reliability_GNL function
       Result = Reliability_GNL(D_perturbed);
      
       % 4. Accumulate failures (physical failure or solver non-convergence)
       if Result.Failure
           fail_count = fail_count + 1;
       end
   end
  
   % 5. Calculate Probability of Failure (Pf) and Reliability Index (beta)
   Pf = fail_count / num_samples;
   
   if Pf == 0
       beta = 6.0; % High default reliability if zero failures occur
   elseif Pf == 1
       beta = -5.0;
   else
       % Native MATLAB formula equivalent to -norminv(Pf) without needing the statistics toolbox
        beta = -sqrt (2)* erfinv(2*Pf-1);
   end
end
