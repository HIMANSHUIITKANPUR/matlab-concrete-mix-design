% =======================================================================
% Concrete Mix Design Calculator (IS 10262 inspired) - Educational Tool
% Author: Your Name
% Version: 1.0
% License: MIT
%
% This MATLAB script implements a simplified concrete mix design procedure
% inspired by IS 10262:2019 and IS 456:2000 for educational purposes.
% It uses typical/tabulated values and reasonable defaults. Always verify
% the output with the relevant Indian Standards and project requirements.
%
% HOW TO USE:
%   1) Edit the 'params' structure in the DEMO section below (lines ~60+)
%      OR call: result = mix_design(params)
%   2) Run this file in MATLAB. The script will print a summary and
%      return a 'result' struct in the workspace.
%
% DISCLAIMER:
%   This tool is for learning and portfolio use. It is NOT a replacement
%   for professional design. Consult IS codes and a qualified engineer.
% =======================================================================

function result = concrete_mix_design()
    % ---------------- DEMO: set your inputs here -----------------
    params.grade_fck           = 25;          % MPa -> e.g., M25 => 25
    params.sd                  = 5;           % standard deviation (MPa), if unknown use 5
    params.max_agg_mm          = 20;          % 10/20/40 typical
    params.slump_mm            = 100;         % desired slump in mm
    params.exposure            = "Moderate";  % Mild/Moderate/Severe/VerySevere/Extreme
    params.use_sp              = true;        % using superplasticizer?
    params.sp_water_reduce     = 0.15;        % fraction water reduction due to SP (0–0.3)
    params.target_wc           = 0.50;        % chosen water-cement ratio (user/strength-based)
    params.air_content_frac    = 0.02;        % entrapped air fraction (by volume), ~2% for 20mm
    % Material properties (Specific Gravities & moisture)
    params.SG.cement           = 3.15;
    params.SG.fineAgg          = 2.65;
    params.SG.coarseAgg        = 2.70;
    params.moisture.fineAgg    = 0.02;        % surface moisture (+) as fraction of mass
    params.moisture.coarseAgg  = 0.005;       % typically low for CA
    params.absorption.fineAgg  = 0.01;        % water absorbed inside
    params.absorption.coarseAgg= 0.005;
    % Fine aggregate proportion of total aggregate by VOLUME (initial guess)
    params.fine_frac_of_total_agg = 0.35;     % 0.33–0.40 typical for 20 mm
    
    % Call the calculator
    result = mix_design(params);
    
    % Pretty print
    print_result(result);
end


function result = mix_design(p)
    % --------- Step 1: Target Mean Strength ---------------------
    k = 1.65; % per IS for 5% defectives
    fck_target = p.grade_fck + k * p.sd;
    
    % --------- Step 2: Choose water-cement ratio ----------------
    % Here, user provides target wc; we check durability limits.
    [wc_dur_max, cement_min] = durability_limits(p.exposure);
    wc_used = min(p.target_wc, wc_dur_max);
    
    % --------- Step 3: Estimate water content (kg/m3) -----------
    % Base water for 20mm aggregate @ 25–50 mm slump per IS 10262
    base_water_20mm = 186; % kg/m3 (typical value)
    base_size = 20;
    water = size_adjusted_water(base_water_20mm, base_size, p.max_agg_mm);
    
    % Slump adjustment: +3% per 25 mm above 50 mm (approx), cap at +20%
    slump_excess = max(p.slump_mm - 50, 0);
    water = water * (1 + 0.03 * (slump_excess/25));
    water = min(water, 1.20 * base_water_20mm); % cap
    
    % Superplasticizer reduction
    if p.use_sp
        water = water * (1 - max(0, min(p.sp_water_reduce, 0.30)));
    end
    
    % Ensure cement >= durability minimum
    cement = max(water / wc_used, cement_min);
    wc_actual = water / cement;
    
    % --------- Step 4: Volume method for aggregates -------------
    Vc = cement / (p.SG.cement * 1000);
    Vw = water  / 1000;
    Vadm = 0; % not modeling liquid admixture explicitly by mass here
    Vair = p.air_content_frac; % entrapped air
    
    Vagg_total = 1 - (Vc + Vw + Vadm + Vair);
    
    Vf = p.fine_frac_of_total_agg * Vagg_total;
    VcA= (1 - p.fine_frac_of_total_agg) * Vagg_total;
    
    mass_fine = Vf  * p.SG.fineAgg  * 1000;
    mass_coarse = VcA * p.SG.coarseAgg * 1000;
    
    % Moisture corrections (delivery masses and water adjustments)
    % Delivery mass = SSD mass * (1 + surface moisture)
    % Water added at mixer = design water + (absorption*SSD mass) - (surface moisture*SSD mass)
    SSD_fine = mass_fine;
    SSD_coarse = mass_coarse;
    delivered_fine = SSD_fine * (1 + p.moisture.fineAgg);
    delivered_coarse = SSD_coarse * (1 + p.moisture.coarseAgg);
    
    water_correction = (p.absorption.fineAgg * SSD_fine + p.absorption.coarseAgg * SSD_coarse) ...
                     - (p.moisture.fineAgg * SSD_fine + p.moisture.coarseAgg * SSD_coarse);
    batch_water = water + water_correction/1000; % convert kg to m3? No: correction is kg of water; keep kg
    batch_water = water + water_correction;      % keep all in kg
    
    % Package results
    result.inputs = p;
    result.fck_target = fck_target;
    result.limits.wc_dur_max = wc_dur_max;
    result.limits.cement_min = cement_min;
    result.design.water_kg_m3 = round(water,1);
    result.design.cement_kg_m3 = round(cement,1);
    result.design.wc_actual = round(wc_actual,3);
    result.design.fineAgg_SSD_kg_m3 = round(SSD_fine,1);
    result.design.coarseAgg_SSD_kg_m3 = round(SSD_coarse,1);
    result.batch.delivered_fineAgg_kg_m3 = round(delivered_fine,1);
    result.batch.delivered_coarseAgg_kg_m3 = round(delivered_coarse,1);
    result.batch.batch_water_kg_m3 = round(batch_water,1);
end


function [wc_max, c_min] = durability_limits(exposure)
    % Approximate durability limits per IS 456 (educational)
    switch upper(string(exposure))
        case "MILD"
            wc_max = 0.60; c_min = 300;
        case "MODERATE"
            wc_max = 0.50; c_min = 300;
        case "SEVERE"
            wc_max = 0.45; c_min = 320;
        case "VERYSEVERE"
            wc_max = 0.45; c_min = 340;
        case "EXTREME"
            wc_max = 0.40; c_min = 360;
        otherwise
            wc_max = 0.50; c_min = 300; % default safe-ish
    end
end


function water = size_adjusted_water(base_water_20mm, base_size, actual_size)
    % Adjust base water content for different aggregate sizes (typical)
    % Approx per IS: for 10mm +3%, for 40mm -10% (from 20mm base)
    if actual_size == 10
        factor = 1.03;
    elseif actual_size == 20
        factor = 1.00;
    elseif actual_size == 40
        factor = 0.90;
    else
        % simple linear interpolation between 10-40
        if actual_size < 10
            factor = 1.03;
        elseif actual_size > 40
            factor = 0.90;
        else
            factor = 1.03 - (actual_size-10)*( (1.03-0.90)/(40-10) );
        end
    end
    water = base_water_20mm * factor;
end


function print_result(r)
    fprintf('\n================= MIX DESIGN SUMMARY (per m^3) =================\n');
    fprintf('Grade (fck): M%-2.0f | Target mean strength: %.1f MPa\n', ...
            r.inputs.grade_fck, r.fck_target);
    fprintf('Exposure: %s | Durability limits: w/c <= %.2f, cement >= %.0f kg/m3\n', ...
            string(r.inputs.exposure), r.limits.wc_dur_max, r.limits.cement_min);
    fprintf('Chosen w/c: %.2f -> Actual w/c: %.3f\n', r.inputs.target_wc, r.design.wc_actual);
    fprintf('---------------------------------------------------------------\n');
    fprintf('Water           : %7.1f kg/m3\n', r.design.water_kg_m3);
    fprintf('Cement          : %7.1f kg/m3\n', r.design.cement_kg_m3);
    fprintf('Fine Aggregate  : %7.1f kg/m3 (SSD)\n', r.design.fineAgg_SSD_kg_m3);
    fprintf('Coarse Aggregate: %7.1f kg/m3 (SSD)\n', r.design.coarseAgg_SSD_kg_m3);
    fprintf('---------------------------------------------------------------\n');
    fprintf('Batch (with moisture corrections):\n');
    fprintf('  Delivered Fine Agg : %7.1f kg/m3\n', r.batch.delivered_fineAgg_kg_m3);
    fprintf('  Delivered Coarse Agg: %7.1f kg/m3\n', r.batch.delivered_coarseAgg_kg_m3);
    fprintf('  Batch Water        : %7.1f kg/m3\n', r.batch.batch_water_kg_m3);
    fprintf('===============================================================\n\n');
end