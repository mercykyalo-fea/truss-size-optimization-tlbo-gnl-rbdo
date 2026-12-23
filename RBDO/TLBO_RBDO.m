function TLBOTruss_RBDO
    % TLBOTruss_RBDO Master script for Reliability-Based Design Optimization using TLBO
    clear; clc;
    global D

    %% 1. Optimization Parameters & Setup
    D = Data10();                                                                  
    TL.Itmax = 150;                                                                
    TL.PopSize = 50;                                                               
    TL.LB = D.LB;                                                                  
    TL.UB = D.UB;                                                                  

    %% 2. Select Target Reliability Index (beta) per Supervisor's Roadmap
    % Choose: 1 for beta = 3.0, 2 for beta = 4.5, 3 for beta = 5.0
    target_beta_choice = 1; 

    target_betas = [3.0, 4.5, 5.0];
    current_target_beta = target_betas(target_beta_choice);

    fprintf('====================================================\n');
    fprintf('Starting RBDO-TLBO Optimization for 10-Bar Truss\n');
    fprintf('Target Reliability Index (Beta Target): %.1f\n', current_target_beta);
    fprintf('====================================================\n');

    %% 3. Randomly generate initial designs between LB and UB
    for I = 1:TL.PopSize
        Designs(I,:) = TL.LB + rand(1, size(TL.LB, 2)) .* (TL.UB - TL.LB);         
    end

    %% 4. TLBO main loop
    Best{1} = [];
    figure;
    for Cycle = 2:TL.Itmax
        %% Evaluate designs using RBDO Analyzer
        [PObj, Obj, Beta, Feasible] = Analyser_RBDO(Designs, target_beta_choice);
        
        %% Specify best designs and track feasibility using Specifier_RBDO
        [Best{Cycle}, Designs, PObj, Obj, Beta, Feasible, WMeanPos] = ...
            Specifier_RBDO(PObj, Obj, Beta, Feasible, Designs, Best{Cycle-1});
        
        %% Apply Teaching Phase
        [Designs, PObj, Obj, Beta, Feasible] = ...
            Teaching_RBDO(TL, Designs, PObj, Obj, Beta, Feasible, ...
                          Best{Cycle}.GBest.Design, WMeanPos, target_beta_choice);
                      
        [Best{Cycle}, Designs, PObj, Obj, Beta, Feasible, WMeanPos] = ...
            Specifier_RBDO(PObj, Obj, Beta, Feasible, Designs, Best{Cycle-1});
        
        %% Apply Learning Phase
        [Designs, PObj, Obj, Beta, Feasible] = ...
            Learning_RBDO(TL, Designs, PObj, Obj, Beta, Feasible, target_beta_choice);
            
        [Best{Cycle}, Designs, PObj, Obj, Beta, Feasible, WMeanPos] = ...
            Specifier_RBDO(PObj, Obj, Beta, Feasible, Designs, Best{Cycle-1});
        
        %% Track and plot the Best Feasible Safe Solution
        if ~isempty(Best{Cycle}.BestFeasible)
            safe_weight = Best{Cycle}.BestFeasible.PObj;
            safe_beta = Best{Cycle}.BestFeasible.Beta;
            
            % Plot time history of the best safe weight vs. iteration
            hold on; plot(Cycle, safe_weight, 'b*'); 
            xlabel('Iteration'); ylabel('Best Safe Weight Solution (N)'); title('RBDO Convergence');
            grid on; pause(0.0001);
            
            % Print current best safe solution weight and its actual reliability index beta
            fprintf('Cycle = %3d | Best Safe Weight = %8.2f N | Current Beta = %5.2f (Target: %.1f)\n', ...
                Cycle, safe_weight, safe_beta, current_target_beta);
        else
            fprintf('Cycle = %3d | Searching for feasible design meeting target...\n', Cycle);
        end
    end

    %% Save results
    save('TimeHist_RBDO.mat', 'Best');
    disp('Optimization completed and results saved to TimeHist_RBDO.mat.');
end
